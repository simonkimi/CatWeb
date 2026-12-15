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

use super::variables::{ResultValues, read_variable as lookup_variable};
use crate::api::dictionary::Dictionary;
use crate::models::runtime::{
    ParserEnvironmentPatch, ParserRuntimeContext, ParserScalar, VariableLifetime,
};

use crate::models::string_result::StringResult;

/// Native callbacks read the node they were given, so one script can hold several documents.
pub(super) struct Host {
    pub(super) variables: Rc<RefCell<FieldVariables>>,
    pub(super) dictionary: Option<Dictionary>,
    pub(super) dark: bool,
}

pub(super) struct FieldVariables {
    pub(super) runtime: ParserRuntimeContext,
    pub(super) results: ResultValues,
    pub(super) patch: ParserEnvironmentPatch,
    pub(super) display_set: bool,
    pub(super) display_value: Option<String>,
    pub(super) diagnostics: Vec<String>,
}

#[derive(Debug, Trace, Finalize, JsData)]
struct ScriptNode {
    #[unsafe_ignore_trace]
    doc: Arc<Document>,
    #[unsafe_ignore_trace]
    id: NodeId,
}

pub(super) fn type_error(message: &'static str) -> boa_engine::JsError {
    JsNativeError::typ().with_message(message).into()
}

pub(super) fn string_arg(args: &[JsValue], index: usize) -> JsResult<String> {
    args.get(index)
        .and_then(JsValue::as_string)
        .map(|value| value.to_std_string_escaped())
        .ok_or_else(|| type_error("expected a string argument"))
}

pub(super) fn node_ref(value: &JsValue) -> JsResult<(Arc<Document>, NodeId)> {
    value
        .as_object()
        .and_then(|object| {
            object
                .downcast_ref::<ScriptNode>()
                .map(|node| (Arc::clone(&node.doc), node.id))
        })
        .ok_or_else(|| type_error("expected a parser node as the first argument"))
}

pub(super) fn node(doc: Arc<Document>, id: NodeId, context: &mut Context) -> JsValue {
    ObjectInitializer::with_native_data(
        ScriptNode {
            doc: Arc::clone(&doc),
            id,
        },
        context,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, args, ctx| {
            let (doc, id) = node_ref(this)?;
            query_css(doc, id, &string_arg(args, 0)?, ctx)
        }),
        js_string!("css"),
        1,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, args, ctx| {
            let (doc, id) = node_ref(this)?;
            query_xpath(doc, id, &string_arg(args, 0)?, ctx)
        }),
        js_string!("xpath"),
        1,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, _, _ctx| {
            let (doc, id) = node_ref(this)?;
            Ok(JsString::from(doc.text_content(id)).into())
        }),
        js_string!("text"),
        0,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, _, _ctx| {
            let (doc, id) = node_ref(this)?;
            Ok(JsString::from(doc.outer_html(id)).into())
        }),
        js_string!("html"),
        0,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, args, _ctx| {
            let (doc, id) = node_ref(this)?;
            Ok(doc
                .attribute(id, &string_arg(args, 0)?)
                .map(|value| JsString::from(value).into())
                .unwrap_or_else(JsValue::null))
        }),
        js_string!("attr"),
        1,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, _, ctx| {
            let (doc, id) = node_ref(this)?;
            Ok(doc
                .parent(id)
                .map(|parent| node(doc, parent, ctx))
                .unwrap_or_else(JsValue::null))
        }),
        js_string!("parent"),
        0,
    )
    .function(
        NativeFunction::from_fn_ptr(|this, _, ctx| {
            let (doc, id) = node_ref(this)?;
            let children = doc
                .children(id)
                .map(|child| node(Arc::clone(&doc), child, ctx))
                .collect::<Vec<_>>();
            Ok(JsArray::from_iter(children, ctx).into())
        }),
        js_string!("children"),
        0,
    )
    .build()
    .into()
}

pub(super) fn query_css(
    doc: Arc<Document>,
    id: NodeId,
    selector: &str,
    context: &mut Context,
) -> JsResult<JsValue> {
    let nodes = css::select(&doc, id, selector)
        .map_err(|error| JsNativeError::syntax().with_message(error.to_string()))?;
    let values = nodes
        .into_iter()
        .map(|id| node(Arc::clone(&doc), id, context))
        .collect::<Vec<_>>();
    Ok(JsArray::from_iter(values, context).into())
}

pub(super) fn query_xpath(
    doc: Arc<Document>,
    id: NodeId,
    expression: &str,
    context: &mut Context,
) -> JsResult<JsValue> {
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
                    XPathNode::Node(id) => node(Arc::clone(&doc), id, context),
                    XPathNode::Attribute { owner, index } => {
                        JsString::from(doc.attributes(owner)[index as usize].value.as_str()).into()
                    }
                })
                .collect::<Vec<_>>();
            JsArray::from_iter(values, context).into()
        }
    })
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
    let (name, namespace) = variable_args(args, 1, "js")?;
    let namespace = namespace.to_lowercase();
    if !["js", "extra", "default", "parent", "auto"].contains(&namespace.as_str()) {
        return Err(type_error("unknown variable namespace"));
    }
    if name.contains(':') {
        return Err(type_error("pass the namespace as the second argument"));
    }
    let value = {
        let variables = context
            .get_data::<Host>()
            .expect("script host installed")
            .variables
            .borrow();
        lookup_variable(
            &variables.runtime,
            &variables.results,
            &name.to_lowercase(),
            &namespace,
        )
    };
    if has {
        return Ok(value.is_some().into());
    }
    value
        .map(|value| JsValue::from_json(&value, context))
        .unwrap_or_else(|| Ok(JsValue::undefined()))
}

fn set_variable(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    let name = string_arg(args, 0)?;
    static KEY_PATTERN: std::sync::LazyLock<regex::Regex> =
        std::sync::LazyLock::new(|| regex::Regex::new(r"^[a-zA-Z_][a-zA-Z0-9_.-]*$").unwrap());
    if !KEY_PATTERN.is_match(&name) {
        return Err(type_error(
            "set accepts a nonempty key in the js namespace only",
        ));
    }
    let key = format!("js:{}", name.to_lowercase());
    let value = scalar_from_js(args.get(1).unwrap_or(&JsValue::undefined()))?;
    let explicit = args
        .get(2)
        .filter(|value| !value.is_undefined())
        .map(|_| string_arg(args, 2))
        .transpose()?;
    if args.len() > 3 {
        return Err(type_error("set accepts key, value, and optional lifetime"));
    }
    let mut variables = context
        .get_data::<Host>()
        .expect("script host installed")
        .variables
        .borrow_mut();
    let lifetime = match explicit.as_deref() {
        None => variables.runtime.lifetime(&key),
        Some("default") => VariableLifetime::Context,
        Some("scope") => VariableLifetime::Scope,
        Some("global") => VariableLifetime::Global,
        _ => return Err(type_error("lifetime must be default, scope, or global")),
    };
    let mut patch = ParserEnvironmentPatch::default();
    patch.write(key, value, lifetime);
    variables.runtime.apply(&patch);
    variables.patch.extend(patch);
    Ok(JsValue::undefined())
}

pub(super) fn install_mirror(ctx: &mut Context) -> JsResult<()> {
    let mirror = ObjectInitializer::new(ctx)
        .function(
            NativeFunction::from_fn_ptr(|_, args, ctx| {
                let id = string_arg(args, 0)?.to_ascii_lowercase();
                let host = ctx
                    .get_data::<Host>()
                    .ok_or_else(|| type_error("Missing mirror context"))?;
                let vars = host.variables.borrow();
                let origin = vars.runtime.mirrors.get(&id).ok_or_else(|| {
                    JsNativeError::typ().with_message(format!("Unknown mirror group: {id}"))
                })?;
                Ok(JsString::from(origin.as_str()).into())
            }),
            js_string!("get"),
            1,
        )
        .build();
    mirror.set_integrity_level(boa_engine::object::IntegrityLevel::Frozen, ctx)?;
    ctx.register_global_property(
        js_string!("$mirror"),
        mirror,
        boa_engine::property::Attribute::empty(),
    )
}

pub(super) fn variables_object(context: &mut Context) -> JsObject {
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

pub(super) fn search_dictionary(
    _: &JsValue,
    args: &[JsValue],
    context: &mut Context,
) -> JsResult<JsValue> {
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

pub(super) struct ScriptDom {
    pub doc: Arc<Document>,
    pub root: NodeId,
    pub scope: NodeId,
    pub selected: Option<NodeId>,
}

pub(super) struct ScriptInput<'a> {
    pub dom: Option<ScriptDom>,
    pub runtime: &'a ParserRuntimeContext,
    pub results: &'a ResultValues,
    pub dark: bool,
    pub dictionary: Option<Dictionary>,
}

impl Engine {
    pub(super) fn evaluate(
        &mut self,
        source: &str,
        arg: &str,
        input: ScriptInput<'_>,
        timing: &mut JsTiming,
    ) -> JsResult<(StringResult, ParserEnvironmentPatch, Vec<String>)> {
        let (value, variables) = self.execute(
            source,
            &serde_json::Value::String(arg.to_owned()),
            None,
            input,
            timing,
        )?;
        record(&mut timing.exec, || -> JsResult<_> {
            let context = self.context.as_mut().expect("engine installed");
            // Conversion can execute user code and is part of the transaction.
            let keep_arg = value.is_undefined() && {
                let vars = variables.borrow();
                vars.display_set
            };
            let result = if keep_arg {
                arg.to_owned()
            } else {
                value.to_string(context)?.to_std_string_escaped()
            };
            let variables = variables.borrow();
            Ok((
                StringResult {
                    raw_value: result,
                    display_value: variables.display_value.clone(),
                },
                variables.patch.clone(),
                variables.diagnostics.clone(),
            ))
        })
    }

    pub(super) fn evaluate_result(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
        json_root: Option<&serde_json::Value>,
        input: ScriptInput<'_>,
        timing: &mut JsTiming,
    ) -> JsResult<(serde_json::Value, ParserEnvironmentPatch)> {
        let (value, variables) = self.execute(source, arg, json_root, input, timing)?;
        record(&mut timing.exec, || {
            let context = self.context.as_mut().expect("engine installed");
            let value = result_json(&value, context, &mut Vec::new())?;
            if !value.is_object() {
                return Err(type_error("result script must return an object"));
            }
            let patch = variables.borrow().patch.clone();
            Ok((value, patch))
        })
    }

    fn execute(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
        json_root: Option<&serde_json::Value>,
        input: ScriptInput<'_>,
        timing: &mut JsTiming,
    ) -> JsResult<(JsValue, Rc<RefCell<FieldVariables>>)> {
        timing.calls += 1;
        timing.source_bytes += source.len() as u64;
        self.ensure(timing)?;
        let variables = Rc::new(RefCell::new(FieldVariables {
            runtime: input.runtime.clone(),
            results: input.results.clone(),
            patch: ParserEnvironmentPatch::default(),
            display_set: false,
            display_value: None,
            diagnostics: Vec::new(),
        }));
        let function = self.function(source, timing)?;
        record(&mut timing.exec, || -> JsResult<_> {
            let context = self.context.as_mut().expect("engine installed");
            context.insert_data(Host {
                variables: variables.clone(),
                dictionary: input.dictionary,
                dark: input.dark,
            });
            let (root, scope, selected) = match input.dom {
                Some(dom) => (
                    node(Arc::clone(&dom.doc), dom.root, context),
                    node(Arc::clone(&dom.doc), dom.scope, context),
                    dom.selected
                        .map(|id| node(Arc::clone(&dom.doc), id, context))
                        .unwrap_or_else(JsValue::null),
                ),
                None => (
                    json_root
                        .map(|value| JsValue::from_json(value, context))
                        .transpose()?
                        .unwrap_or_else(JsValue::null),
                    JsValue::null(),
                    JsValue::null(),
                ),
            };
            let arg = JsValue::from_json(arg, context)?;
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
                ("$arg", arg),
                ("$root", root),
                ("$scope", scope),
                ("$self", selected),
                ("$var", vars.into()),
                ("$dict", dict.into()),
            ] {
                global.set(js_string!(name), value, true, context)?;
            }
            let value = function.call(&JsValue::undefined(), &[], context)?;
            Ok((value, variables))
        })
    }

    fn ensure(&mut self, timing: &mut JsTiming) -> JsResult<()> {
        if self.context.is_some() {
            return Ok(());
        }
        let context = record(&mut timing.init, || -> JsResult<Context> {
            let mut context = Context::default();
            install_mirror(&mut context)?;
            context.register_global_builtin_callable(
                js_string!("$css"),
                2,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    let (doc, id) = node_ref(args.first().unwrap_or(&JsValue::undefined()))?;
                    query_css(doc, id, &string_arg(args, 1)?, ctx)
                }),
            )?;
            context.register_global_builtin_callable(
                js_string!("$xpath"),
                2,
                NativeFunction::from_fn_ptr(|_, args, ctx| {
                    let (doc, id) = node_ref(args.first().unwrap_or(&JsValue::undefined()))?;
                    query_xpath(doc, id, &string_arg(args, 1)?, ctx)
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

// Snapshot once, including getters, so validation and the committed variable patch
// describe the same returned value. Reject values JSON would silently discard.
fn result_json(
    value: &JsValue,
    context: &mut Context,
    ancestors: &mut Vec<JsObject>,
) -> JsResult<serde_json::Value> {
    if let Some(object) = value.as_object() {
        if object.is_callable() {
            return Err(type_error("result must contain JSON values, not functions"));
        }
        if ancestors.len() >= 128 || ancestors.contains(&object) {
            return Err(type_error("result is cyclic or nested too deeply"));
        }
        ancestors.push(object.clone());
        let result = if object.is_array() {
            let length = JsArray::from_object(object.clone())?.length(context)?;
            let mut values = Vec::new();
            for index in 0..length {
                values.push(result_json(
                    &object.get(index, context)?,
                    context,
                    ancestors,
                )?);
            }
            serde_json::Value::Array(values)
        } else {
            let mut values = serde_json::Map::new();
            for key in object.own_property_keys(context)? {
                if matches!(key, boa_engine::property::PropertyKey::Symbol(_)) {
                    return Err(type_error("result must not contain symbol keys"));
                }
                let value = object.get(key.clone(), context)?;
                values.insert(key.to_string(), result_json(&value, context, ancestors)?);
            }
            serde_json::Value::Object(values)
        };
        ancestors.pop();
        return Ok(result);
    }
    if value.as_number().is_some_and(|number| !number.is_finite()) {
        return Err(type_error("result numbers must be finite"));
    }
    value.to_json(context)?.ok_or_else(|| {
        type_error("result script must return JSON values; undefined is not allowed")
    })
}
