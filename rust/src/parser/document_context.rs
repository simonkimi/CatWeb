use super::{context::HtmlContext, json_context::JsonContext};
use crate::{
    errors::ParseError,
    models::{
        runtime::ParserEnvironmentPatch, selector::SelectorRule, string_result::StringResult,
    },
};

/// Shared extraction interface; HTML retains parallel collection execution.
pub(super) trait DocumentContext: Sized {
    type Node: Copy;
    fn root(&self) -> Self::Node;
    fn nodes(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Vec<Self::Node>;
    fn string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String>;
    fn display_string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult>;
    fn integer(&mut self, node: Self::Node, rule: Option<&SelectorRule>, path: &str)
    -> Option<i64>;
    fn double(&mut self, node: Self::Node, rule: Option<&SelectorRule>, path: &str) -> Option<f64>;
    fn record_extra(&mut self, id: &str, global: bool, value: &Option<String>);
    fn finish(self) -> (Vec<ParseError>, ParserEnvironmentPatch);
    fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<Self::Node>,
        map: impl Fn(&mut Self, Self::Node, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        nodes
            .into_iter()
            .enumerate()
            .map(|(index, node)| map(self, node, index))
            .collect()
    }
}

impl DocumentContext for HtmlContext {
    type Node = xmloxide::NodeId;
    fn root(&self) -> Self::Node {
        self.root
    }
    fn nodes(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Vec<Self::Node> {
        HtmlContext::nodes(self, node, rule, path)
    }
    fn string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String> {
        HtmlContext::string(self, node, rule, path)
    }
    fn display_string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult> {
        HtmlContext::display_string(self, node, rule, path)
    }
    fn integer(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        HtmlContext::integer(self, node, rule, path)
    }
    fn double(&mut self, node: Self::Node, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        HtmlContext::double(self, node, rule, path)
    }
    fn record_extra(&mut self, id: &str, global: bool, value: &Option<String>) {
        HtmlContext::record_extra(self, id, global, value);
    }
    fn finish(self) -> (Vec<ParseError>, ParserEnvironmentPatch) {
        self.log_timing();
        (self.errors, self.environment)
    }
    fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<Self::Node>,
        map: impl Fn(&mut Self, Self::Node, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        HtmlContext::map_parallel(self, nodes, map)
    }
}

impl<'a> DocumentContext for JsonContext<'a> {
    type Node = &'a serde_json::Value;
    fn root(&self) -> Self::Node {
        self.root
    }
    fn nodes(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Vec<Self::Node> {
        rule.map(|rule| JsonContext::nodes(self, node, rule, path))
            .unwrap_or_default()
    }
    fn string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String> {
        self.field(node, rule, path, false, |_| Ok(()))
            .map(|value| value.raw_value)
    }
    fn display_string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult> {
        self.field(node, rule, path, true, |_| Ok(()))
    }
    fn integer(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        self.field(node, rule, path, false, |value| value.to_i64().map(|_| ()))
            .and_then(|value| value.to_i64().ok())
    }
    fn double(&mut self, node: Self::Node, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        self.field(node, rule, path, false, |value| value.to_f64().map(|_| ()))
            .and_then(|value| value.to_f64().ok())
    }
    fn record_extra(&mut self, id: &str, global: bool, value: &Option<String>) {
        JsonContext::record_extra(self, id, global, value);
    }
    fn finish(self) -> (Vec<ParseError>, ParserEnvironmentPatch) {
        (self.errors, self.environment)
    }
}

// Keep the document outside its context so selected nodes can be borrowed.
macro_rules! with_document {
    ($content:expr, $runtime:expr, $dictionary:expr, |$context:ident| $body:expr) => {{
        let content = $content.trim_start();
        if content.starts_with(['{', '[']) {
            let root = serde_json::from_str(content).map_err(|error| {
                crate::errors::ParseError::new(
                    crate::errors::PARSER_ERROR,
                    format!("invalid JSON: {error}"),
                )
            })?;
            let $context = super::json_context::JsonContext::new(&root, $runtime, $dictionary)?;
            $body
        } else {
            let $context =
                super::context::HtmlContext::with_dictionary(content, $runtime, $dictionary)?;
            $body
        }
    }};
}
pub(super) use with_document;
