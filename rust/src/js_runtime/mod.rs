//! A site owns exactly one JS worker. Only owned messages cross its boundary.
mod boa;
mod host;
pub(crate) use host::sent_trace;
use host::{Host, LOCAL, micros};
use serde_json::{Value, json};
use std::{
    collections::{HashMap, VecDeque},
    sync::{
        Arc,
        atomic::{AtomicBool, AtomicU64, Ordering},
    },
};

#[derive(Default)]
pub(crate) struct Control {
    closed: AtomicBool,
    generation: AtomicU64,
    reset: AtomicU64,
}
impl Control {
    pub(crate) fn closing(&self) -> bool {
        self.closed.load(Ordering::Acquire)
    }
    pub(crate) fn close(&self) {
        self.closed.store(true, Ordering::Release);
    }
    // A delayed cancellation for an old environment must not stop its successor.
    pub(crate) fn interrupt(&self, generation: u64) {
        if self.generation.load(Ordering::Acquire) == generation {
            self.reset.fetch_max(generation, Ordering::AcqRel);
        }
    }
    fn interrupted(&self) -> bool {
        let generation = self.generation.load(Ordering::Acquire);
        generation != 0 && self.reset.load(Ordering::Acquire) == generation
    }
}
#[derive(Clone, Copy)]
struct Limits {
    loops: u64,
    recursion: usize,
    stack: usize,
    jobs: usize,
}
impl Default for Limits {
    fn default() -> Self {
        Self {
            loops: 1_000_000,
            recursion: 256,
            stack: 10_240,
            jobs: 16_384,
        }
    }
}
trait Engine: Sized {
    fn load(
        id: &str,
        sdk: &str,
        site: &str,
        limits: Limits,
        control: Arc<Control>,
    ) -> Result<(Self, [u64; 3]), String>;
    fn call(&mut self, input: &str) -> Result<(), String>;
    fn drain(&mut self) -> Result<Vec<String>, String>;
    fn collect(&mut self);
    fn pending(&self) -> usize;
}

pub(crate) struct SiteRuntime {
    sdk: String,
    site: String,
    routes: HashMap<String, String>,
    control: Arc<Control>,
    engine: Option<boa::Boa>,
    id: String,
    perf: bool,
}
fn emit(event: Value) {
    LOCAL.with_borrow_mut(|h| h.events.push(event.to_string().into_bytes()));
}
impl SiteRuntime {
    pub(crate) fn new(
        sdk: String,
        site: String,
        routes: HashMap<String, String>,
        control: Arc<Control>,
    ) -> Self {
        Self {
            sdk,
            site,
            routes,
            control,
            engine: None,
            id: String::new(),
            perf: false,
        }
    }
    pub(crate) fn take_upload(&self, task: u64) -> Option<Vec<u8>> {
        LOCAL.with_borrow_mut(|h| h.uploads.remove(&task))
    }
    pub(crate) fn download(&self, bytes: Option<Vec<u8>>) {
        LOCAL.with_borrow_mut(|h| h.download = bytes);
    }
    pub(crate) fn clear(&mut self) {
        self.engine = None;
        LOCAL.with_borrow_mut(|h| *h = Host::default());
    }
    pub(crate) fn shutdown(&mut self) -> Value {
        // Run synchronous disposal hooks, then drop even unreachable queued jobs.
        if let Some(engine) = self.engine.as_mut() {
            let _ = engine.call(r#"{"type":"shutdown"}"#);
        }
        self.clear();
        let (documents, nodes) = LOCAL.with_borrow(Host::counts);
        json!({"type":"runtimeClosed","documents":documents,"nodes":nodes,
          "environments":usize::from(self.engine.is_some()),"queued":self.engine.as_ref().map_or(0,Engine::pending)})
    }
    fn start(&mut self, cmd: &mut Value) -> Result<(), String> {
        static IDS: AtomicU64 = AtomicU64::new(1);
        self.shutdown();
        let id = IDS.fetch_add(1, Ordering::Relaxed);
        self.id = id.to_string();
        self.control.generation.store(id, Ordering::Release);
        self.perf = cmd["performance"] == true;
        let (engine, [context, sdk, site]) = boa::Boa::load(
            &self.id,
            &self.sdk,
            &self.site,
            Limits::default(),
            self.control.clone(),
        )?;
        if self.perf {
            emit(json!({"type":"boot","contextUs":context,"sdkUs":sdk,"siteUs":site}));
        }
        self.engine = Some(engine);
        cmd["type"] = json!("start");
        Ok(())
    }
    fn execute(&mut self, mut cmd: Value) -> Result<(), String> {
        if (cmd["type"] == "start" && self.id.is_empty())
            || (cmd["type"] == "reset"
                && (cmd["runtimeId"] == self.id
                    || (self.engine.is_none() && cmd["runtimeId"].is_null())))
        {
            self.start(&mut cmd)?;
        } else if cmd["runtimeId"] != self.id || cmd["type"] == "start" {
            emit(
                json!({"type":"discarded","runtimeId":self.id,"actionId":cmd["actionId"],"reason":"generation"}),
            );
            return Ok(());
        }
        let engine = self.engine.as_mut().ok_or("runtime not started")?;
        let mut queue = VecDeque::from([cmd]);
        let mut turns = 0;
        while let Some(mut input) = queue.pop_front() {
            if self.control.closing() || self.control.interrupted() {
                return Err("runtime closing or cancelled".into());
            }
            turns += 1;
            if turns > 1024 {
                return Err("response budget exhausted".into());
            }
            if input["type"] == "respond" {
                let route = input["url"]
                    .as_str()
                    .and_then(|url| url.strip_prefix("https://fixture.invalid"))
                    .and_then(|p| self.routes.get(p));
                if let Some(body) = route {
                    input["body"] = json!(body);
                } else {
                    input["error"] = json!("未匹配的本地请求");
                }
            }
            let start = LOCAL.with_borrow(|h| h.events.len());
            let t = micros();
            engine.call(&input.to_string())?;
            let t1 = micros();
            let errors = engine.drain()?;
            let end = micros();
            for message in errors {
                emit(
                    json!({"type":"diagnostic","message":message,"runtimeId":self.id,"actionId":input["actionId"],"instanceId":input["instanceId"]}),
                );
            }
            if self.perf && input["type"] == "resources" && input["gc"] == true {
                engine.collect();
            }
            LOCAL.with_borrow_mut(Host::sweep);
            LOCAL.with_borrow(|h| {
                for raw in &h.events[start..] {
                    if raw.starts_with(br#"{"type":"read""#)
                        && let Ok(mut request) = serde_json::from_slice::<Value>(raw)
                        && request["runtimeId"] == self.id
                        && request.get("status").is_none()
                    {
                        request["type"] = json!("respond");
                        queue.push_back(request);
                    }
                }
            });
            if self.perf {
                emit(
                    json!({"type":"execution","commandUs":t1-t,"jobsUs":end-t1,"actionId":input["actionId"]}),
                );
                if input["type"] == "resources" {
                    let (documents, nodes) = LOCAL.with_borrow(Host::counts);
                    emit(
                        json!({"type":"hostStats","environments":1,"documents":documents,"nodes":nodes,"queued":queue.len()+engine.pending()}),
                    );
                }
            }
        }
        Ok(())
    }
    pub(crate) fn dispatch(&mut self, cmd: Value) -> Vec<Vec<u8>> {
        let action = cmd["actionId"].clone();
        let result = self.execute(cmd);
        let mut out = LOCAL.with_borrow_mut(|h| std::mem::take(&mut h.events));
        if let Err(message) = result {
            self.clear();
            out.push(json!({"type":"diagnostic","fatal":true,"runtimeId":self.id,"actionId":action,"message":message}).to_string().into_bytes());
        }
        out
    }
}

#[cfg(test)]
mod tests;
