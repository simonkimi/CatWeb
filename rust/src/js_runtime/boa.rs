//! Only this adapter deals with Boa values and GC roots.
use super::{
    Control, Engine, Limits,
    host::{LOCAL, micros},
};
use boa_engine::{
    Context, JsData, JsNativeError, JsResult, JsString, JsValue, NativeFunction, Source,
    builtins::{
        promise::Promise,
        promise::{OperationType, PromiseState},
    },
    context::HostHooks,
    job::{Job, JobCallback, JobExecutor},
    js_string,
    object::{
        JsObject,
        builtins::{JsPromise, JsUint8Array},
    },
};
use boa_gc::{Finalize, Trace};
use std::{
    cell::RefCell,
    collections::{HashSet, VecDeque},
    rc::Rc,
    sync::Arc,
};

#[derive(Debug, Trace, Finalize, JsData)]
struct Lease {
    #[unsafe_ignore_trace]
    _token: Rc<()>,
}

fn native(_: &JsValue, args: &[JsValue], ctx: &mut Context) -> JsResult<JsValue> {
    let Some(arg) = args.first() else {
        return Ok((micros() as f64).into());
    };
    if arg.as_boolean() == Some(true) {
        let bytes = LOCAL
            .with_borrow_mut(|h| h.download.take())
            .ok_or_else(JsNativeError::typ)?;
        return Ok(JsUint8Array::from_iter(bytes, ctx)?.into());
    }
    if let Some(id) = arg.as_number() {
        let token = LOCAL
            .with_borrow_mut(|h| h.lease(id as u64))
            .map_err(|e| JsNativeError::typ().with_message(e))?;
        return Ok(JsObject::from_proto_and_data(None, Lease { _token: token }).into());
    }
    if let Some(obj) = arg.as_object() {
        // Binary fixture round trip: no string conversion or shared buffer.
        let array = JsUint8Array::from_object(obj)?;
        let bytes: Vec<u8> = array.iter(ctx).collect();
        if let Some(task) = args.get(1).and_then(JsValue::as_number) {
            LOCAL.with_borrow_mut(|h| h.uploads.insert(task as u64, bytes));
            return Ok(JsValue::undefined());
        }
        return Ok(JsUint8Array::from_iter(bytes, ctx)?.into());
    }
    let raw = arg
        .as_string()
        .ok_or_else(JsNativeError::typ)?
        .to_std_string_escaped();
    let result = LOCAL
        .with_borrow_mut(|h| h.invoke(raw))
        .map_err(|e| JsNativeError::typ().with_message(e))?;
    Ok(result.map_or_else(JsValue::undefined, |r| JsString::from(r).into()))
}

struct Jobs {
    queue: RefCell<VecDeque<(Job, (u64, u64))>>,
    rejected: RefCell<HashSet<JsObject>>,
    control: Arc<Control>,
    budget: usize,
}
#[derive(Debug, Trace, Finalize, JsData)]
struct Origin(u64, u64);

impl HostHooks for Jobs {
    // Capture at registration: a shared promise can resume handlers from different pages.
    fn make_job_callback(
        &self,
        callback: boa_engine::object::builtins::JsFunction,
        _: &mut Context,
    ) -> JobCallback {
        let (owner, operation) = LOCAL.with_borrow(|h| h.scope);
        JobCallback::new(callback, Origin(owner, operation))
    }

    fn call_job_callback(
        &self,
        job: &JobCallback,
        this: &JsValue,
        args: &[JsValue],
        ctx: &mut Context,
    ) -> JsResult<JsValue> {
        let previous = LOCAL.with_borrow(|h| h.scope);
        if let Some(origin) = job.host_defined().downcast_ref::<Origin>() {
            LOCAL.with_borrow_mut(|h| h.scope = (origin.0, origin.1));
        }
        let result = job.callback().call(this, args, ctx);
        LOCAL.with_borrow_mut(|h| h.scope = previous);
        result
    }

    fn promise_rejection_tracker(&self, p: &JsObject<Promise>, op: OperationType, _: &mut Context) {
        let key = p.clone().upcast();
        match op {
            OperationType::Reject => {
                self.rejected.borrow_mut().insert(key);
            }
            OperationType::Handle => {
                self.rejected.borrow_mut().remove(&key);
            }
        }
    }
}
impl JobExecutor for Jobs {
    fn enqueue_job(self: Rc<Self>, job: Job, _: &mut Context) {
        // Cleanup callbacks are optional and may otherwise wait forever.
        if !matches!(job, Job::FinalizationRegistryCleanupJob(_)) {
            self.queue
                .borrow_mut()
                .push_back((job, LOCAL.with_borrow(|h| h.scope)));
        }
    }
    fn run_jobs(self: Rc<Self>, ctx: &mut Context) -> JsResult<()> {
        let mut n = 0;
        while !self.queue.borrow().is_empty() {
            if n % 256 == 0 {
                if self.control.closing() || (n > 0 && self.control.interrupted()) {
                    return Err(JsNativeError::error()
                        .with_message("interrupted microtasks")
                        .into());
                }
                if n >= self.budget {
                    return Err(JsNativeError::range()
                        .with_message("microtask budget exhausted")
                        .into());
                }
            }
            let (job, scope) = self.queue.borrow_mut().pop_front().expect("queued");
            LOCAL.with_borrow_mut(|h| h.scope = scope);
            match job {
                Job::PromiseJob(j) => j.call(ctx)?,
                Job::GenericJob(j) => j.call(ctx)?,
                _ => {
                    return Err(JsNativeError::typ()
                        .with_message("unsupported host job")
                        .into());
                }
            };
            ctx.clear_kept_objects();
            n += 1;
        }
        Ok(())
    }
}
pub(super) struct Boa {
    ctx: Context,
    handler: JsObject,
    jobs: Rc<Jobs>,
}
impl Engine for Boa {
    fn load(
        id: &str,
        sdk: &str,
        site: &str,
        limits: Limits,
        control: Arc<Control>,
    ) -> Result<(Self, [u64; 3]), String> {
        let t = micros();
        let jobs = Rc::new(Jobs {
            queue: RefCell::default(),
            rejected: RefCell::default(),
            control,
            budget: limits.jobs,
        });
        let mut ctx = Context::builder()
            .job_executor(jobs.clone())
            .host_hooks(jobs.clone())
            .build()
            .map_err(|e| e.to_string())?;
        let l = ctx.runtime_limits_mut();
        l.set_loop_iteration_limit(limits.loops);
        l.set_recursion_limit(limits.recursion);
        l.set_stack_size_limit(limits.stack);
        ctx.register_global_property(
            js_string!("__session"),
            JsString::from(id),
            boa_engine::property::Attribute::empty(),
        )
        .map_err(|e| e.to_string())?;
        ctx.register_global_builtin_callable(
            js_string!("__native"),
            1,
            NativeFunction::from_fn_ptr(native),
        )
        .map_err(|e| e.to_string())?;
        crate::parser::install_rule_tools(&mut ctx).map_err(|e|e.to_string())?;
        let one = micros();
        let handler = ctx
            .eval(Source::from_bytes(sdk))
            .map_err(|e| format!("SDK: {e}"))?
            .as_callable()
            .ok_or("SDK did not return command handler")?
            .clone();
        let two = micros();
        ctx.eval(Source::from_bytes(site))
            .map_err(|e| format!("site: {e}"))?;
        Ok((
            Self { ctx, handler, jobs },
            [one - t, two - one, micros() - two],
        ))
    }
    fn call(&mut self, input: &str) -> Result<(), String> {
        self.handler
            .call(
                &JsValue::undefined(),
                &[JsString::from(input).into()],
                &mut self.ctx,
            )
            .map_err(|e| format!("command: {e}"))?;
        Ok(())
    }
    fn drain(&mut self) -> Result<Vec<String>, String> {
        self.ctx.run_jobs().map_err(|e| format!("jobs: {e}"))?;
        self.ctx.clear_kept_objects();
        let mut messages = vec![];
        for obj in self.jobs.rejected.borrow_mut().drain() {
            if let Ok(p) = JsPromise::from_object(obj)
                && let PromiseState::Rejected(reason) = p.state()
            {
                messages.push(format!("unhandled promise: {}", reason.display()));
            }
        }
        Ok(messages)
    }
    fn collect(&mut self) {
        boa_gc::force_collect();
    }
    fn pending(&self) -> usize {
        self.jobs.queue.borrow().len()
    }
}
