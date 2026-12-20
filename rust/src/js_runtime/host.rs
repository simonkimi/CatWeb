use serde_json::{Value, json};
use std::{cell::RefCell, collections::HashMap, time::Instant};
use xmloxide::{
    Document, NodeId, css,
    html5::parse_html5,
    xpath::{self, XPathNode, XPathValue},
};

struct Dom {
    lease: std::rc::Weak<()>,
    handles: HashMap<NodeId, usize>,
    doc: Document,
    nodes: Vec<NodeId>,
    base: reqwest::Url,
    owner: u64,
}
#[derive(Default)]
pub(super) struct Host {
    docs: HashMap<u64, Dom>,
    next: u64,
    pub uploads: HashMap<u64, Vec<u8>>,
    pub download: Option<Vec<u8>>,
    pub scope: (u64, u64),
    pub(super) events: Vec<Vec<u8>>,
}
thread_local! {
 pub(super) static LOCAL:RefCell<Host>=RefCell::new(Host::default());
 static CLOCK:Instant=Instant::now();
}
pub(super) fn micros() -> u64 {
    CLOCK.with(|t| t.elapsed().as_micros() as u64)
}
pub(crate) fn sent_trace(raw: &[u8], delivery: &Value) -> Option<Vec<u8>> {
    if !raw.starts_with(br#"{"type":"updateBatch""#) {
        return None;
    }
    let value: Value = serde_json::from_slice(raw).ok()?;
    Some(json!({"type":"sent","actionId":delivery,"origin":value["actionId"],"at":micros(),"runtimeId":value["runtimeId"],"instanceId":value["instanceId"],"batchId":value["batchId"],"bytes":raw.len()}).to_string().into_bytes())
}
fn dom_op(state: &mut Host, input: Value) -> Result<Value, String> {
    let op = input[0].as_str().unwrap_or_default();
    let key = input[1].as_u64().unwrap_or_default();
    if op == "release" {
        state.docs.retain(|_, d| d.owner != key);
        return Ok(Value::Null);
    }
    let arg = input[3].as_str().unwrap_or_default();
    if op == "scope" {
        if input[1].is_number() {
            state.scope = (key, input[2].as_u64().unwrap_or_default());
        }
        return Ok(json!(state.scope));
    }
    if op == "join" {
        let raw = input[2].as_str().ok_or("missing url")?;
        let url = reqwest::Url::parse(raw)
            .or_else(|_| reqwest::Url::parse(arg)?.join(raw))
            .map_err(|_| "invalid URL")?;
        return Ok(json!(url.as_str()));
    }
    if op == "json" {
        let path =
            serde_json_path::JsonPath::parse(arg).map_err(|e| format!("json.query({arg}): {e}"))?;
        return Ok(json!(path.query(&input[2]).all()));
    }
    if matches!(op, "parse" | "xml") {
        let source = input[2].as_str().ok_or("missing source")?;
        let doc = if op == "xml" {
            Document::parse_str(source).map_err(|e| e.to_string())?
        } else {
            parse_html5(source).map_err(|e| e.to_string())?
        };
        let mut base = reqwest::Url::parse(arg).map_err(|e| e.to_string())?;
        let root = doc.root_element().ok_or("missing root")?;
        if op == "parse"
            && let Ok(bases) = css::select(&doc, root, "base[href]")
            && let Some(u) = bases
                .into_iter()
                .filter_map(|n| doc.attribute(n, "href"))
                .find_map(|href| {
                    base.join(href)
                        .ok()
                        .filter(|v| matches!(v.scheme(), "http" | "https"))
                })
        {
            base = u;
        }
        state.next += 1;
        state.docs.insert(
            state.next,
            Dom {
                nodes: vec![root],
                handles: HashMap::from([(root, 0)]),
                lease: Default::default(),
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
        "css" => css::select(doc, id, arg).map_err(|e| format!("querySelector({arg}): {e}"))?,
        "nodes" | "number" | "boolean" | "string" => {
            let expr = if op == "nodes" {
                arg.to_owned()
            } else {
                format!("{op}({arg})")
            };
            match xpath::evaluate(doc, id, &expr).map_err(|e| format!("xpath({arg}): {e}"))? {
                XPathValue::Boolean(_) if op == "nodes" => {
                    return Err(format!("xpath({arg}): use xpathBoolean()"));
                }
                XPathValue::Number(_) if op == "nodes" => {
                    return Err(format!("xpath({arg}): use xpathNumber()"));
                }
                XPathValue::String(_) if op == "nodes" => {
                    return Err(format!("xpath({arg}): use xpathString()"));
                }
                XPathValue::Boolean(x) => return Ok(json!(x)),
                XPathValue::String(x) => return Ok(json!(x)),
                XPathValue::Number(x) => return Ok(json!(x)),
                XPathValue::NodeSet(nodes) => {
                    let mut result = vec![];
                    for node in nodes {
                        match node {
                            XPathNode::Node(n) => {
                                let handle = intern(&mut dom.handles, &mut dom.nodes, n);
                                result.push(json!([
                                    handle,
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
        let handle = intern(&mut dom.handles, &mut dom.nodes, node);
        result.push(json!([handle, 1]));
    }
    Ok(json!(result))
}

fn intern(handles: &mut HashMap<NodeId, usize>, nodes: &mut Vec<NodeId>, node: NodeId) -> usize {
    *handles.entry(node).or_insert_with(|| {
        nodes.push(node);
        nodes.len() - 1
    })
}

impl Host {
    pub(super) fn invoke(&mut self, raw: String) -> Result<Option<String>, String> {
        if raw.starts_with('{') {
            self.events.push(raw.into_bytes());
            return Ok(None);
        }
        let input = serde_json::from_str(&raw).map_err(|e| e.to_string())?;
        dom_op(self, input).map(|v| Some(v.to_string()))
    }
    pub(super) fn lease(&mut self, id: u64) -> Result<std::rc::Rc<()>, String> {
        let doc = self.docs.get_mut(&id).ok_or("expired document")?;
        let token = doc.lease.upgrade().unwrap_or_default();
        doc.lease = std::rc::Rc::downgrade(&token);
        Ok(token)
    }
    pub(super) fn sweep(&mut self) {
        self.docs.retain(|_, d| d.lease.strong_count() > 0);
    }
    pub(super) fn counts(&self) -> (usize, usize) {
        (
            self.docs.len(),
            self.docs.values().map(|d| d.nodes.len()).sum(),
        )
    }
}
