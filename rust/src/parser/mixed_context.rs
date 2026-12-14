use super::{
    context::HtmlContext, document_context::DocumentContext, json_context::JsonContext,
    variables::ResultValues,
};
use crate::{
    api::dictionary::Dictionary,
    errors::{PARSER_ERROR, ParseError},
    models::{
        runtime::{ParserEnvironmentPatch, ParserRuntimeContext, VariableLifetime},
        selector::{DocumentFormat, DocumentFragment, ParseDocuments, SelectorRule},
        string_result::StringResult,
    },
};
use serde_json::Value;
use std::collections::HashMap;
use xmloxide::NodeId;

enum Tree<'a> {
    Markup(HtmlContext),
    Json(JsonContext<'a>),
}
#[derive(Clone, Copy)]
pub(super) enum Node<'a> {
    Markup(usize, NodeId),
    Json(usize, &'a Value),
}
pub(super) struct Documents<'a> {
    trees: Vec<Tree<'a>>,
    names: HashMap<String, usize>,
    sequential: bool,
}
impl<'a> Tree<'a> {
    fn root(&self, i: usize) -> Node<'a> {
        match self {
            Self::Markup(c) => Node::Markup(i, c.root),
            Self::Json(c) => Node::Json(i, c.root),
        }
    }
    // Move the transaction between document-specific evaluators, keeping the main
    // document authoritative between fields and for the final result script.
    fn state(
        &mut self,
    ) -> (
        &mut ParserRuntimeContext,
        &mut ResultValues,
        &mut ParserEnvironmentPatch,
        &mut Vec<ParseError>,
    ) {
        match self {
            Self::Markup(c) => (
                &mut c.runtime,
                &mut c.results,
                &mut c.environment,
                &mut c.errors,
            ),
            Self::Json(c) => (
                &mut c.runtime,
                &mut c.results,
                &mut c.environment,
                &mut c.errors,
            ),
        }
    }
}
impl<'a> Documents<'a> {
    fn exchange(&mut self, i: usize) {
        if i == 0 {
            return;
        }
        let (main, rest) = self.trees.split_at_mut(1);
        let (a, b, c, d) = main[0].state();
        let (w, x, y, z) = rest[i - 1].state();
        std::mem::swap(a, w);
        std::mem::swap(b, x);
        std::mem::swap(c, y);
        std::mem::swap(d, z);
    }
    fn resolve(&self, node: Node<'a>, rule: Option<&SelectorRule>) -> Option<Node<'a>> {
        if let Some(name) = rule?.source.as_ref() {
            let i = *self.names.get(&name.to_ascii_lowercase())?;
            Some(self.trees[i].root(i))
        } else {
            Some(node)
        }
    }
}

macro_rules! dispatch {
    ($self:ident,$node:expr,$ctx:ident,$id:ident,$idx:ident,$wrap:ident,$body:expr) => {{
        let node = $node;
        let $idx = match node {
            Node::Markup(i, _) | Node::Json(i, _) => i,
        };
        $self.exchange($idx);
        let result = match (&mut $self.trees[$idx], node) {
            (Tree::Markup($ctx), Node::Markup(_, $id)) => {
                let $wrap = Node::Markup;
                $body
            }
            (Tree::Json($ctx), Node::Json(_, $id)) => {
                let $wrap = Node::Json;
                $body
            }
            _ => unreachable!(),
        };
        $self.exchange($idx);
        result
    }};
}
macro_rules! field {
    ($method:ident,$ty:ty,$fallback:expr) => {
        fn $method(
            &mut self,
            node: Self::Node,
            rule: Option<&SelectorRule>,
            path: &str,
        ) -> Option<$ty> {
            let Some(target) = self.resolve(node, rule) else {
                let value = rule
                    .filter(|r| !r.default_value.is_empty())
                    .and_then(|r| ($fallback)(&r.default_value));
                if rule.is_some() {
                    self.publish(path, serde_json::json!(value));
                }
                return value;
            };
            let start = self.trees[0].state().3.len();
            let output = dispatch!(
                self,
                target,
                ctx,
                id,
                i,
                _wrap,
                DocumentContext::$method(ctx, id, rule, path)
            );
            if let Some(name) = rule
                .and_then(|r| r.source.as_deref())
                .filter(|n| !n.eq_ignore_ascii_case("main"))
            {
                for error in &mut self.trees[0].state().3[start..] {
                    error.message = format!("source[{name}]: {}", error.message);
                }
            }
            output
        }
    };
}
macro_rules! main_call{
 ($self:ident,$method:ident $(,$arg:expr)*)=>{match &mut $self.trees[0]{
 Tree::Markup(c)=>DocumentContext::$method(c,$($arg),*),
 Tree::Json(c)=>DocumentContext::$method(c,$($arg),*),
 }};
}
impl<'a> DocumentContext for Documents<'a> {
    type Node = Node<'a>;
    fn root(&self) -> Self::Node {
        self.trees[0].root(0)
    }
    fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<Self::Node>,
        map: impl Fn(&mut Self, Self::Node, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        let parent = self.result_values().clone();
        let workers = if self.sequential {
            1
        } else {
            super::context::worker_count(nodes.len())
        };
        if workers == 1 {
            let values = nodes
                .into_iter()
                .enumerate()
                .map(|(i, node)| {
                    *self.result_values() = parent.clone();
                    map(self, node, i)
                })
                .collect();
            *self.result_values() = parent;
            return values;
        }
        // Only immutable trees and the normalized runtime cross thread boundaries.
        let runtime = self.trees[0].state().0.clone();
        let snapshots = self
            .trees
            .iter()
            .map(|tree| match tree {
                Tree::Markup(c) => (
                    Some((c.doc.clone(), c.root, c.format)),
                    None,
                    c.dictionary.clone(),
                ),
                Tree::Json(c) => (None, Some(c.root), c.dictionary.clone()),
            })
            .collect::<Vec<_>>();
        let names = &self.names;
        let size = nodes.len().div_ceil(workers);
        let finished = std::thread::scope(|scope| {
            let tasks = nodes
                .chunks(size)
                .enumerate()
                .map(|(chunk, batch)| {
                    let (snapshots, runtime, parent, map) = (&snapshots, &runtime, &parent, &map);
                    scope.spawn(move || {
                        let trees = snapshots
                            .iter()
                            .map(|(markup, json, dict)| match markup {
                                Some((doc, root, format)) => Tree::Markup(HtmlContext::worker(
                                    doc.clone(),
                                    *root,
                                    *format,
                                    runtime.clone(),
                                    runtime.dark,
                                    dict.clone(),
                                )),
                                None => Tree::Json(
                                    JsonContext::new(json.unwrap(), runtime.clone(), dict.clone())
                                        .expect("validated runtime"),
                                ),
                            })
                            .collect();
                        let mut worker = Documents {
                            trees,
                            names: names.clone(),
                            sequential: true,
                        };
                        let values = batch
                            .iter()
                            .enumerate()
                            .map(|(i, node)| {
                                *worker.result_values() = parent.clone();
                                map(&mut worker, *node, chunk * size + i)
                            })
                            .collect::<Vec<_>>();
                        (values, worker.finish().0)
                    })
                })
                .collect::<Vec<_>>();
            tasks
                .into_iter()
                .map(|task| task.join().expect("parser worker panicked"))
                .collect::<Vec<_>>()
        });
        let mut output = Vec::with_capacity(nodes.len());
        for (values, errors) in finished {
            output.extend(values);
            self.trees[0].state().3.extend(errors);
        }
        output
    }
    fn result_values(&mut self) -> &mut ResultValues {
        self.trees[0].state().1
    }
    fn record_error(&mut self, error: ParseError) {
        self.trees[0].state().3.push(error)
    }
    fn nodes(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Vec<Self::Node> {
        let Some(target) = self.resolve(node, rule) else {
            return vec![];
        };
        dispatch!(
            self,
            target,
            ctx,
            id,
            i,
            wrap,
            DocumentContext::nodes(ctx, id, rule, path)
                .into_iter()
                .map(|n| wrap(i, n))
                .collect()
        )
    }
    field!(fragment, DocumentFragment, |_: &String| None);
    field!(string, String, |s: &String| Some(s.clone()));
    field!(display_string, StringResult, |s: &String| Some(
        StringResult::new(s)
    ));
    field!(integer, i64, |s: &String| s.parse().ok());
    field!(double, f64, |s: &String| s.parse().ok());
    fn record_extra(&mut self, id: &str, lifetime: VariableLifetime, value: &Option<String>) {
        main_call!(self, record_extra, id, lifetime, value)
    }
    fn evaluate_result(
        &mut self,
        source: &str,
        arg: &Value,
    ) -> Result<(Value, ParserEnvironmentPatch), ParseError> {
        main_call!(self, evaluate_result, source, arg)
    }
    fn apply_environment(&mut self, patch: ParserEnvironmentPatch) {
        main_call!(self, apply_environment, patch)
    }
    fn finish(mut self) -> (Vec<ParseError>, ParserEnvironmentPatch) {
        match self.trees.swap_remove(0) {
            Tree::Markup(c) => c.finish(),
            Tree::Json(c) => c.finish(),
        }
    }
}

pub(super) fn build<'a>(
    docs: &ParseDocuments,
    roots: &'a mut Vec<Value>,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    sequential: bool,
) -> Result<Option<Documents<'a>>, ParseError> {
    let mut names = HashMap::new();
    let mut errors = vec![];
    let mut pending = vec![];
    let sources = std::iter::once((
        "main",
        docs.main.format,
        Some(docs.main.content.as_str()),
        None,
        true,
    ))
    .chain(docs.additional.iter().map(|(name, d)| {
        (
            name.as_str(),
            d.format,
            d.content.as_deref(),
            d.error.as_deref(),
            d.is_required,
        )
    }));
    for (name, format, body, error, required) in sources {
        if body.is_none() && error.is_none() {
            continue;
        }
        let parsed = (|| {
            let text = body.ok_or_else(|| error.unwrap_or("unavailable").to_string())?;
            if text.trim().is_empty() {
                return Err("empty body".to_string());
            }
            if format == DocumentFormat::Json {
                roots.push(serde_json::from_str(text).map_err(|e| format!("invalid JSON: {e}"))?);
                Ok(None)
            } else {
                let mut c =
                    HtmlContext::with_dictionary(format, text, runtime.clone(), dictionary.clone())
                        .map_err(|e| e.message)?;
                c.sequential = sequential;
                Ok(Some(c))
            }
        })();
        match parsed {
            Ok(tree) => {
                names.insert(name.to_ascii_lowercase(), pending.len());
                pending.push(tree);
            }
            Err(message) => {
                if name == "main" {
                    return Err(ParseError::new(
                        PARSER_ERROR,
                        format!("document: {message}"),
                    ));
                }
                let error = ParseError::new(PARSER_ERROR, format!("source[{name}]: {message}"));
                if required {
                    return Err(error);
                }
                errors.push(error);
            }
        }
    }
    let mut json = roots.iter();
    let mut trees = vec![];
    for entry in pending {
        trees.push(match entry {
            Some(c) => Tree::Markup(c),
            None => Tree::Json(JsonContext::new(
                json.next().unwrap(),
                runtime.clone(),
                dictionary.clone(),
            )?),
        });
    }
    trees[0].state().3.extend(errors);
    Ok(Some(Documents {
        trees,
        names,
        sequential,
    }))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::models::selector::{NamedDocument, ParserConfig};
    use serde_json::json;
    #[test]
    fn mixed_collections_keep_order_and_explicit_roots() {
        let config: ParserConfig = serde_json::from_value(json!({"format":"json","selectors":{
        "item":{"source":"ROWS","selector":"article"},
        "title":{"selector":"b"},
        "parentData":{"queryType":"self"},
        "idCode":{"source":"main","queryType":"jsonPath","selector":"id"},
        "subtitle":{"source":"xml","queryType":"xpath","selector":"//name"},
        "language":{"source":"missing","queryType":"self","defaultValue":"fallback"}
        }}))
        .unwrap();
        let mut docs = super::super::document_context::test_documents(r#"{"id":"42"}"#, &config);
        for (key, format, content) in [
            (
                "rows",
                DocumentFormat::Html,
                "<article><b>B</b></article><article><b>A</b></article>",
            ),
            ("xml", DocumentFormat::Xml, "<root><name>cat</name></root>"),
            ("missing", DocumentFormat::Json, "{bad"),
        ] {
            docs.additional.insert(
                key.into(),
                NamedDocument {
                    format,
                    is_required: false,
                    content: Some(content.into()),
                    error: None,
                },
            );
        }
        let parse = |docs: &ParseDocuments| {
            super::super::list_parser_with_dictionary(docs, &config, Default::default(), None)
        };
        let result = parse(&docs).unwrap();
        assert_eq!(result.items.len(), 2);
        for (item, title) in result.items.iter().zip(["B", "A"]) {
            assert_eq!(item.title.as_ref().unwrap().raw(), title);
            assert_eq!(item.id_code.as_deref(), Some("42"));
            assert_eq!(item.subtitle.as_ref().unwrap().raw(), "cat");
            assert_eq!(item.language.as_ref().unwrap().raw(), "fallback");
            assert_eq!(
                item.parent_data.as_ref().unwrap().format,
                DocumentFormat::Html
            );
        }
        assert_eq!(
            result
                .errors
                .iter()
                .filter(|e| e.message.starts_with("source[missing]"))
                .count(),
            1
        );
        docs.additional.get_mut("missing").unwrap().is_required = true;
        assert!(
            parse(&docs)
                .unwrap_err()
                .message
                .starts_with("source[missing]")
        );
    }
}
