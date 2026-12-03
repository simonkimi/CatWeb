use std::{
    cell::RefCell,
    collections::HashMap,
    rc::Rc,
    sync::Arc,
    time::{Duration, Instant},
};

use boa_engine::{
    Context, JsData, JsNativeError, JsResult, JsString, JsValue, NativeFunction, Script, Source,
    js_string,
    object::{JsObject, ObjectInitializer, builtins::JsArray},
};
use boa_gc::{Finalize, Trace};
use xmloxide::{
    Document, NodeId, css,
    xpath::{self, XPathNode, XPathValue},
};

use crate::api::dictionary::Dictionary;
use crate::models::runtime::{
    ParserEnvironmentPatch, ParserFetchContext, ParserRuntimeContext, ParserScalar,
};

use super::fetch::{self, FetchState};
use crate::models::string_result::StringResult;

/// The context owns the document, so native callbacks never borrow a parser stack frame.
struct Host {
    doc: Arc<Document>,
    variables: Rc<RefCell<FieldVariables>>,
    dictionary: Option<Dictionary>,
    dark: bool,
    fetch: Rc<RefCell<FetchState>>,
}

struct FieldVariables {
    runtime: ParserRuntimeContext,
    patch: ParserEnvironmentPatch,
    display_set: bool,
    display_value: Option<String>,
    result_set: bool,
    result: String,
    diagnostics: Vec<String>,
}

#[derive(Debug, Trace, Finalize, JsData)]
struct ScriptNode {
    #[unsafe_ignore_trace]
    id: NodeId,
}

fn type_error(message: &'static str) -> boa_engine::JsError {
    JsNativeError::typ().with_message(message).into()
}

fn string_arg(args: &[JsValue], index: usize) -> JsResult<String> {
    args.get(index)
        .and_then(JsValue::as_string)
        .map(|value| value.to_std_string_escaped())
        .ok_or_else(|| type_error("expected a string argument"))
}

fn node_id(value: &JsValue) -> JsResult<NodeId> {
    value
        .as_object()
        .and_then(|object| object.downcast_ref::<ScriptNode>().map(|node| node.id))
        .ok_or_else(|| type_error("expected a parser node as the first argument"))
}

fn document(context: &Context) -> Arc<Document> {
    context
        .get_data::<Host>()
        .expect("script host installed")
        .doc
        .clone()
}

fn node(id: NodeId, context: &mut Context) -> JsValue {
    ObjectInitializer::with_native_data(ScriptNode { id }, context)
        .function(
            NativeFunction::from_fn_ptr(|this, args, ctx| {
                query_css(node_id(this)?, &string_arg(args, 0)?, ctx)
            }),
            js_string!("css"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, args, ctx| {
                query_xpath(node_id(this)?, &string_arg(args, 0)?, ctx)
            }),
            js_string!("xpath"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, _, ctx| {
                Ok(JsString::from(document(ctx).text_content(node_id(this)?)).into())
            }),
            js_string!("text"),
            0,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, _, ctx| {
                Ok(JsString::from(document(ctx).outer_html(node_id(this)?)).into())
            }),
            js_string!("html"),
            0,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, args, ctx| {
                Ok(document(ctx)
                    .attribute(node_id(this)?, &string_arg(args, 0)?)
                    .map(|value| JsString::from(value).into())
                    .unwrap_or_else(JsValue::null))
            }),
            js_string!("attr"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, _, ctx| {
                Ok(document(ctx)
                    .parent(node_id(this)?)
                    .map(|id| node(id, ctx))
                    .unwrap_or_else(JsValue::null))
            }),
            js_string!("parent"),
            0,
        )
        .function(
            NativeFunction::from_fn_ptr(|this, _, ctx| {
                let doc = document(ctx);
                let children = doc
                    .children(node_id(this)?)
                    .map(|id| node(id, ctx))
                    .collect::<Vec<_>>();
                Ok(JsArray::from_iter(children, ctx).into())
            }),
            js_string!("children"),
            0,
        )
        .build()
        .into()
}

fn query_css(id: NodeId, selector: &str, context: &mut Context) -> JsResult<JsValue> {
    let nodes = css::select(&document(context), id, selector)
        .map_err(|error| JsNativeError::syntax().with_message(error.to_string()))?;
    let values = nodes
        .into_iter()
        .map(|id| node(id, context))
        .collect::<Vec<_>>();
    Ok(JsArray::from_iter(values, context).into())
}

fn query_xpath(id: NodeId, expression: &str, context: &mut Context) -> JsResult<JsValue> {
    let doc = document(context);
    let result = xpath::evaluate(&doc, id, expression)
        .map_err(|error| JsNativeError::syntax().with_message(error.to_string()))?;
    Ok(match result {
        XPathValue::Boolean(value) => value.into(),
        XPathValue::Number(value) => value.into(),
        XPathValue::String(value) => JsString::from(value).into(),
        XPathValue::NodeSet(nodes) => {
            let values = nodes
                .into_iter()
                .map(|selected| match selected {
                    XPathNode::Node(id) => node(id, context),
                    XPathNode::Attribute { owner, index } => {
                        JsString::from(doc.attributes(owner)[index as usize].value.as_str()).into()
                    }
                })
                .collect::<Vec<_>>();
            JsArray::from_iter(values, context).into()
        }
    })
}

fn scalar_to_js(value: &ParserScalar) -> JsValue {
    match value {
        ParserScalar::Null => JsValue::null(),
        ParserScalar::Boolean(value) => (*value).into(),
        ParserScalar::Integer(value) => (*value as f64).into(),
        ParserScalar::Number(value) => (*value).into(),
        ParserScalar::String(value) => JsString::from(value.as_str()).into(),
    }
}

fn scalar_from_js(value: &JsValue) -> JsResult<ParserScalar> {
    if value.is_null() {
        return Ok(ParserScalar::Null);
    }
    if let Some(value) = value.as_boolean() {
        return Ok(ParserScalar::Boolean(value));
    }
    if let Some(value) = value.as_string() {
        return Ok(ParserScalar::String(value.to_std_string_escaped()));
    }
    if let Some(value) = value.as_number().filter(|number| number.is_finite()) {
        // The upper bound is exclusive: i64::MAX rounds up when represented as f64.
        return Ok(
            if value.fract() == 0.0
                && value >= i64::MIN as f64
                && value < -(i64::MIN as f64)
                && !(value == 0.0 && value.is_sign_negative())
            {
                ParserScalar::Integer(value as i64)
            } else {
                ParserScalar::Number(value)
            },
        );
    }
    Err(type_error(
        "variables must be null, boolean, string, or a finite number",
    ))
}

fn variable_args(
    args: &[JsValue],
    scope_index: usize,
    default_scope: &str,
) -> JsResult<(String, String)> {
    let name = string_arg(args, 0)?;
    if name.trim().is_empty() {
        return Err(type_error("variable name must not be empty"));
    }
    let scope = if args.get(scope_index).is_none_or(JsValue::is_undefined) {
        default_scope.to_string()
    } else {
        string_arg(args, scope_index)?
    };
    Ok((name, scope))
}

fn read_variable(args: &[JsValue], context: &mut Context, has: bool) -> JsResult<JsValue> {
    let (name, scope) = variable_args(args, 1, "merged")?;
    let variables = context
        .get_data::<Host>()
        .expect("script host installed")
        .variables
        .borrow();
    let runtime = &variables.runtime;
    let value = match scope.as_str() {
        "global" => runtime.global.get(&name),
        "local" => runtime.local.get(&name),
        "merged" => runtime
            .overrides
            .get(&name)
            .or_else(|| runtime.local.get(&name))
            .or_else(|| runtime.global.get(&name)),
        _ => return Err(type_error("read scope must be merged, local, or global")),
    };
    Ok(if has {
        value.is_some().into()
    } else {
        value.map(scalar_to_js).unwrap_or_else(JsValue::undefined)
    })
}

fn set_result(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    let value = args.first().cloned().unwrap_or(JsValue::undefined());
    let text = value.to_string(context)?.to_std_string_escaped();
    let mut variables = context
        .get_data::<Host>()
        .expect("script host installed")
        .variables
        .borrow_mut();
    variables.result_set = true;
    variables.result = text;
    Ok(JsValue::undefined())
}

fn set_variable(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    let (name, scope) = variable_args(args, 2, "local")?;
    let value = scalar_from_js(args.get(1).unwrap_or(&JsValue::undefined()))?;
    let mut variables = context
        .get_data::<Host>()
        .expect("script host installed")
        .variables
        .borrow_mut();
    match scope.as_str() {
        "local" => {
            variables.runtime.local.insert(name.clone(), value.clone());
            variables.patch.local.insert(name, value);
        }
        "global" => {
            variables.runtime.global.insert(name.clone(), value.clone());
            variables.patch.global.insert(name, value);
        }
        _ => return Err(type_error("write scope must be local or global")),
    }
    Ok(JsValue::undefined())
}

fn variables_object(context: &mut Context) -> JsObject {
    ObjectInitializer::new(context)
        .function(
            NativeFunction::from_fn_ptr(|_, args, ctx| read_variable(args, ctx, false)),
            js_string!("get"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, args, ctx| read_variable(args, ctx, true)),
            js_string!("has"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(set_variable),
            js_string!("set"),
            2,
        )
        .build()
}

fn search_dictionary(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    // An absent dictionary is always an empty data source, even for invalid arguments.
    let dictionary = context
        .get_data::<Host>()
        .expect("script host installed")
        .dictionary
        .clone();
    let Some(dictionary) = dictionary else {
        return Ok(JsArray::new(context)?.into());
    };
    let table = string_arg(args, 0)?;
    let text = string_arg(args, 1)?;
    let mut field = "any".to_string();
    let mut mode = "prefix".to_string();
    let mut limit = 20;
    if let Some(options) = args.get(2).filter(|value| !value.is_undefined()) {
        let options = options
            .as_object()
            .ok_or_else(|| type_error("options must be an object"))?;
        for (name, target) in [("field", &mut field), ("mode", &mut mode)] {
            let value = options.get(js_string!(name), context)?;
            if !value.is_undefined() {
                *target = value
                    .as_string()
                    .ok_or_else(|| type_error("option must be a string"))?
                    .to_std_string_escaped();
            }
        }
        let value = options.get(js_string!("limit"), context)?;
        if !value.is_undefined() {
            let number = value
                .as_number()
                .filter(|n| n.is_finite())
                .ok_or_else(|| type_error("limit must be a finite number"))?;
            if number >= 1.0 {
                limit = number.min(50.0) as usize;
            }
        }
    }
    let hits = dictionary
        .search(&table, &text, &field, &mode, limit)
        .map_err(|message| JsNativeError::typ().with_message(message))?;
    let hits = hits
        .into_iter()
        .map(|hit| {
            ObjectInitializer::new(context)
                .property(
                    js_string!("raw"),
                    JsString::from(hit.raw),
                    boa_engine::property::Attribute::all(),
                )
                .property(
                    js_string!("display"),
                    JsString::from(hit.display),
                    boa_engine::property::Attribute::all(),
                )
                .build()
                .into()
        })
        .collect::<Vec<JsValue>>();
    Ok(JsArray::from_iter(hits, context).into())
}

/// One Boa context for the page. Each script is compiled once into a function, so
/// `const` and `let` stay inside that call while global bindings are shared.
#[derive(Default)]
pub(super) struct Engine {
    context: Option<Context>,
    functions: HashMap<String, JsObject>,
    fetch: Option<Rc<RefCell<FetchState>>>,
}

#[derive(Default)]
pub(super) struct JsTiming {
    pub calls: u32,
    pub source_bytes: u64,
    pub init: Duration,
    pub parse: Duration,
    pub compile: Duration,
    pub exec: Duration,
}

impl JsTiming {
    pub(super) fn absorb_workers(&mut self, workers: impl IntoIterator<Item = Self>) {
        let mut slowest: Option<Self> = None;
        for worker in workers {
            self.calls += worker.calls;
            self.source_bytes += worker.source_bytes;
            let cost = worker.init + worker.parse + worker.compile + worker.exec;
            let slower = slowest.as_ref().is_none_or(|current| {
                cost > current.init + current.parse + current.compile + current.exec
            });
            if slower {
                slowest = Some(Self {
                    calls: 0,
                    source_bytes: 0,
                    init: worker.init,
                    parse: worker.parse,
                    compile: worker.compile,
                    exec: worker.exec,
                });
            }
        }
        if let Some(slowest) = slowest {
            self.init += slowest.init;
            self.parse += slowest.parse;
            self.compile += slowest.compile;
            self.exec += slowest.exec;
        }
    }
}

fn record<T>(slot: &mut Duration, action: impl FnOnce() -> T) -> T {
    let started = Instant::now();
    let value = action();
    *slot += started.elapsed();
    value
}

pub(super) struct ScriptInput<'a> {
    pub doc: Arc<Document>,
    pub root: NodeId,
    pub scope: NodeId,
    pub selected: Option<NodeId>,
    pub runtime: &'a ParserRuntimeContext,
    pub dark: bool,
    pub dictionary: Option<Dictionary>,
    pub fetch: &'a ParserFetchContext,
}

impl Engine {
    pub(super) fn evaluate(
        &mut self,
        source: &str,
        arg: &str,
        input: ScriptInput<'_>,
        timing: &mut JsTiming,
    ) -> JsResult<(StringResult, ParserEnvironmentPatch, Vec<String>)> {
        timing.calls += 1;
        timing.source_bytes += source.len() as u64;
        self.ensure(timing)?;
        let variables = Rc::new(RefCell::new(FieldVariables {
            runtime: input.runtime.clone(),
            patch: ParserEnvironmentPatch::default(),
            display_set: false,
            display_value: None,
            result_set: false,
            result: String::new(),
            diagnostics: Vec::new(),
        }));
        let function = self.function(source, timing)?;
        let fetch = self.fetch_state(input.fetch);
        record(&mut timing.exec, || -> JsResult<_> {
            let context = self.context.as_mut().expect("engine installed");
            context.insert_data(Host {
                doc: input.doc,
                variables: variables.clone(),
                dictionary: input.dictionary,
                dark: input.dark,
                fetch: fetch.clone(),
            });
            let root = node(input.root, context);
            let scope = node(input.scope, context);
            let selected = input
                .selected
                .map(|id| node(id, context))
                .unwrap_or_else(JsValue::null);
            let vars = variables_object(context);
            let dict = ObjectInitializer::new(context)
                .function(
                    NativeFunction::from_fn_ptr(search_dictionary),
                    js_string!("search"),
                    2,
                )
                .build();
            let global = context.global_object();
            for (name, value) in [
                ("$arg", JsString::from(arg).into()),
                ("$root", root),
                ("$scope", scope),
                ("$self", selected),
                ("$vars", vars.into()),
                ("$dict", dict.into()),
            ] {
                global.set(js_string!(name), value, true, context)?;
            }
            let value = function.call(&JsValue::undefined(), &[], context)?;
            let captured = {
                let vars = variables.borrow();
                vars.result_set.then(|| vars.result.clone())
            };
            // toString can execute user code and write variables, so it is part of the transaction.
            let result = if let Some(text) = captured {
                text
            } else if value.is_undefined() && variables.borrow().display_set {
                arg.to_owned()
            } else {
                value.to_string(context)?.to_std_string_escaped()
            };
            let patch = variables.borrow().patch.clone();
            let variables = variables.borrow();
            Ok((
                StringResult {
                    raw_value: result,
                    display_value: variables.display_value.clone(),
                },
                patch,
                variables.diagnostics.clone(),
            ))
        })
    }

    fn ensure(&mut self, timing: &mut JsTiming) -> JsResult<()> {
        if self.context.is_some() {
            return Ok(());
        }
        let context = record(&mut timing.init, || -> JsResult<Context> {
            let mut context = Context::default();
            context.register_global_builtin_callable(
                js_string!("$css"),
                2,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    query_css(
                        node_id(args.first().unwrap_or(&JsValue::undefined()))?,
                        &string_arg(args, 1)?,
                        ctx,
                    )
                }),
            )?;
            context.register_global_builtin_callable(
                js_string!("$xpath"),
                2,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    query_xpath(
                        node_id(args.first().unwrap_or(&JsValue::undefined()))?,
                        &string_arg(args, 1)?,
                        ctx,
                    )
                }),
            )?;
            context.register_global_builtin_callable(
                js_string!("$isDark"),
                0,
                NativeFunction::from_fn_ptr(|_, _, ctx| {
                    Ok(ctx
                        .get_data::<Host>()
                        .expect("script host installed")
                        .dark
                        .into())
                }),
            )?;
            context.register_global_builtin_callable(
                js_string!("$setResult"),
                1,
                NativeFunction::from_fn_ptr(set_result),
            )?;
            context.register_global_builtin_callable(
                js_string!("$fetch"),
                1,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    let fetch = ctx
                        .get_data::<Host>()
                        .expect("script host installed")
                        .fetch
                        .clone();
                    fetch::invoke(&fetch, args, ctx)
                }),
            )?;
            context.register_global_builtin_callable(
                js_string!("$setDisplay"),
                1,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    let value = args.first().unwrap_or(&JsValue::undefined()).clone();
                    let display_value = if value.is_null() || value.is_undefined() {
                        None
                    } else {
                        Some(string_arg(args, 0)?).filter(|value| !value.trim().is_empty())
                    };
                    let mut variables = ctx
                        .get_data::<Host>()
                        .expect("script host installed")
                        .variables
                        .borrow_mut();
                    variables.display_set = true;
                    variables.display_value = display_value;
                    Ok(JsValue::undefined())
                }),
            )?;
            Ok(context)
        })?;
        self.context = Some(context);
        Ok(())
    }

    fn fetch_state(&mut self, fetch: &ParserFetchContext) -> Rc<RefCell<FetchState>> {
        if let Some(state) = &self.fetch {
            return state.clone();
        }
        let state = Rc::new(RefCell::new(FetchState::new(fetch)));
        self.fetch = Some(state.clone());
        state
    }

    fn function(&mut self, source: &str, timing: &mut JsTiming) -> JsResult<JsObject> {
        if let Some(function) = self.functions.get(source) {
            return Ok(function.clone());
        }
        let index = self.functions.len();
        let function = {
            let context = self.context.as_mut().expect("engine installed");
            let wrapped = format!("(function() {{\n{source}\n}})");
            let script = record(&mut timing.parse, || {
                Script::parse(Source::from_bytes(wrapped.as_bytes()), None, context)
            })?;
            let function = record(&mut timing.compile, || -> JsResult<JsObject> {
                script.codeblock(context)?;
                let value = script.evaluate(context)?;
                value
                    .as_object()
                    .ok_or_else(|| type_error("compiled script is not a function"))
            })?;
            let global = context.global_object();
            global.set(
                JsString::from(format!("__catwebFn{index}")),
                function.clone(),
                true,
                context,
            )?;
            function
        };
        self.functions.insert(source.to_owned(), function.clone());
        Ok(function)
    }
}
