use boa_engine::{Context, JsNativeError, JsResult, JsString, JsValue, NativeFunction, js_string};
use serde_json::{Value, json};
use std::{cell::RefCell, collections::HashMap, time::Instant};
use xmloxide::{
    Document, NodeId, css,
    html5::parse_html5,
    xpath::{self, XPathNode, XPathValue},
};

struct Dom {
    doc: Document,
    nodes: Vec<NodeId>,
    base: reqwest::Url,
    owner: u64,
}
#[derive(Default)]
struct Local {
    docs: HashMap<u64, Dom>,
    next: u64,
    events: Vec<Vec<u8>>,
}
thread_local! {
 static LOCAL:RefCell<Local>=RefCell::new(Local::default());
 static CLOCK:Instant=Instant::now();
}
fn micros() -> u64 {
    CLOCK.with(|t| t.elapsed().as_micros() as u64)
}
pub(crate) fn sent_trace(raw: &[u8]) -> Option<Vec<u8>> {
    if !raw.starts_with(br#"{"type":"updateBatch""#) {
        return None;
    }
    let value: Value = serde_json::from_slice(raw).ok()?;
    Some(json!({"type":"sent","at":micros(),"runtimeId":value["runtimeId"],"instanceId":value["instanceId"],"batchId":value["batchId"],"bytes":raw.len()}).to_string().into_bytes())
}
fn dom_op(state: &mut Local, input: Value) -> Result<Value, String> {
    let op = input[0].as_str().unwrap_or_default();
    let key = input[1].as_u64().unwrap_or_default();
    if op == "release" {
        state.docs.retain(|_, d| d.owner != key);
        return Ok(Value::Null);
    }
    let arg = input[3].as_str().unwrap_or_default();
    if op == "parse" {
        let doc =
            parse_html5(input[2].as_str().ok_or("HTML missing")?).map_err(|e| e.to_string())?;
        let base = reqwest::Url::parse(arg).map_err(|e| e.to_string())?;
        state.next += 1;
        state.docs.insert(
            state.next,
            Dom {
                nodes: vec![doc.root_element().ok_or("missing HTML root")?],
                doc,
                base,
                owner: key,
            },
        );
        return Ok(json!(state.next));
    }
    let dom = state.docs.get_mut(&key).ok_or("expired document")?;
    let id = *dom
        .nodes
        .get(input[2].as_u64().unwrap_or_default() as usize)
        .ok_or("invalid node")?;
    let doc = &dom.doc;
    let nodes = match op {
        "text" => return Ok(json!(doc.text_content(id))),
        "attr" => return Ok(json!(doc.attribute(id, arg))),
        "url" => {
            return Ok(json!(
                doc.attribute(id, arg)
                    .filter(|s| !s.is_empty())
                    .and_then(|s| dom.base.join(s).ok())
                    .map(|u| u.to_string())
            ));
        }
        "css" => css::select(doc, id, arg).map_err(|e| e.to_string())?,
        "nodes" | "number" | "boolean" | "string" => {
            let expr = if op == "nodes" {
                arg.to_owned()
            } else {
                format!("{op}({arg})")
            };
            match xpath::evaluate(doc, id, &expr).map_err(|e| e.to_string())? {
                XPathValue::Boolean(x) => return Ok(json!(x)),
                XPathValue::String(x) => return Ok(json!(x)),
                XPathValue::Number(x) => return Ok(json!(x)),
                XPathValue::NodeSet(nodes) => {
                    let mut result = vec![];
                    for node in nodes {
                        match node {
                            XPathNode::Node(n) => {
                                dom.nodes.push(n);
                                result.push(json!([
                                    dom.nodes.len() - 1,
                                    if doc.node_name(n).is_some() { 1 } else { 3 }
                                ]))
                            }
                            XPathNode::Attribute { owner, index } => result.push(json!([
                                0,
                                2,
                                doc.attributes(owner)[index as usize].value
                            ])),
                        }
                    }
                    return Ok(json!(result));
                }
            }
        }
        _ => return Err("unknown DOM operation".into()),
    };
    let mut result = vec![];
    for node in nodes {
        dom.nodes.push(node);
        result.push(json!([dom.nodes.len() - 1, 1]));
    }
    Ok(json!(result))
}
fn native(_: &JsValue, args: &[JsValue], _: &mut Context) -> JsResult<JsValue> {
    let Some(s) = args.first().and_then(JsValue::as_string) else {
        return Ok((micros() as f64).into());
    };
    let raw = s.to_std_string_escaped();
    LOCAL.with_borrow_mut(|state| {
        if raw.starts_with('{') {
            state.events.push(raw.into_bytes());
            return Ok(JsValue::undefined());
        }
        let input = serde_json::from_str(&raw)
            .map_err(|e| JsNativeError::typ().with_message(e.to_string()))?;
        let result = dom_op(state, input).map_err(|e| JsNativeError::typ().with_message(e))?;
        Ok(JsString::from(result.to_string()).into())
    })
}

pub(crate) struct Host {
    sdk: String,
    site: String,
    routes: HashMap<String, String>,
    context: Option<Context>,
    dispatch: Option<boa_engine::object::JsObject>,
}
impl Host {
    pub(crate) fn new(sdk: String, site: String, routes: HashMap<String, String>) -> Self {
        Self {
            sdk,
            site,
            routes,
            context: None,
            dispatch: None,
        }
    }
    fn execute(&mut self, command: &str) -> Result<(), String> {
        let mut cmd: Value = serde_json::from_str(command).map_err(|e| e.to_string())?;
        if matches!(cmd["type"].as_str(), Some("start" | "reset")) {
            self.dispatch = None;
            self.context = None;
            LOCAL.with_borrow_mut(|s| *s = Local::default());
            let mut ctx = Context::default();
            ctx.register_global_builtin_callable(
                js_string!("__native"),
                1,
                NativeFunction::from_fn_ptr(native),
            )
            .map_err(|e| e.to_string())?;
            let bootstrap = ctx
                .eval(boa_engine::Source::from_bytes(self.sdk.as_bytes()))
                .map_err(|e| format!("SDK: {e}"))?;
            let call = bootstrap
                .as_callable()
                .ok_or("SDK did not return command handler")?;
            ctx.eval(boa_engine::Source::from_bytes(self.site.as_bytes()))
                .map_err(|e| format!("site: {e}"))?;
            self.dispatch = Some(call.clone());
            self.context = Some(ctx);
            cmd["type"] = json!("start");
        }
        let ctx = self.context.as_mut().ok_or("runtime not started")?;
        let call = self.dispatch.as_ref().ok_or("no handler")?;
        let mut queue = std::collections::VecDeque::from([cmd]);
        while let Some(mut input) = queue.pop_front() {
            if input["type"] == "respond" {
                let url = input["url"].as_str().unwrap_or_default();
                if let Some(body) = url
                    .strip_prefix("https://fixture.invalid")
                    .and_then(|p| self.routes.get(p))
                {
                    input["body"] = json!(body);
                } else {
                    input["error"] = json!("未匹配的本地请求");
                }
            }
            let start = LOCAL.with_borrow(|s| s.events.len());
            call.call(
                &JsValue::undefined(),
                &[JsString::from(input.to_string()).into()],
                ctx,
            )
            .map_err(|e| format!("command: {e}"))?;
            ctx.run_jobs().map_err(|e| format!("jobs: {e}"))?;
            LOCAL.with_borrow(|s| {
                for raw in &s.events[start..] {
                    if let Ok(v) = serde_json::from_slice::<Value>(raw)
                        && v["type"] == "read"
                    {
                        queue.push_back(
                            json!({"type":"respond","url":v["url"],"requestId":v["requestId"]}),
                        );
                    }
                }
            });
        }
        Ok(())
    }
    pub(crate) fn dispatch(&mut self, command: &str) -> Vec<Vec<u8>> {
        let result = self.execute(command);
        let mut out = LOCAL.with_borrow_mut(|s| std::mem::take(&mut s.events));
        if let Err(message) = result {
            out.push(
                json!({"type":"diagnostic","message":message})
                    .to_string()
                    .into_bytes(),
            );
        }
        out
    }
}
