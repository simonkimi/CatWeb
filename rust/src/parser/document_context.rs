use super::{context::HtmlContext, json_context::JsonContext};
use crate::{
    errors::ParseError,
    models::{
        runtime::{ParserEnvironmentPatch, VariableLifetime},
        selector::{DocumentFragment, SelectorRule},
        string_result::StringResult,
    },
};

/// Shared extraction interface; HTML retains parallel collection execution.
pub(super) trait DocumentContext: Sized {
    type Node: Copy;
    fn root(&self) -> Self::Node;
    fn result_values(&mut self) -> &mut super::variables::ResultValues;
    fn publish(&mut self, path: &str, value: serde_json::Value) {
        self.result_values()
            .publish(path, super::variables::raw_result(value));
    }
    fn fragment(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<DocumentFragment>;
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
    fn record_extra(&mut self, id: &str, lifetime: VariableLifetime, value: &Option<String>);
    fn evaluate_result(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
    ) -> Result<(serde_json::Value, ParserEnvironmentPatch), ParseError>;
    fn apply_environment(&mut self, patch: ParserEnvironmentPatch);
    fn finish(self) -> (Vec<ParseError>, ParserEnvironmentPatch);
    fn record_error(&mut self, error: ParseError);
    fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<Self::Node>,
        map: impl Fn(&mut Self, Self::Node, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        let parent = self.result_values().clone();
        let values = nodes
            .into_iter()
            .enumerate()
            .map(|(index, node)| {
                *self.result_values() = parent.clone();
                map(self, node, index)
            })
            .collect();
        *self.result_values() = parent;
        values
    }
}

impl DocumentContext for HtmlContext {
    type Node = xmloxide::NodeId;
    fn record_error(&mut self, error: ParseError) {
        self.errors.push(error);
    }
    fn result_values(&mut self) -> &mut super::variables::ResultValues {
        &mut self.results
    }
    fn fragment(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<DocumentFragment> {
        let value = HtmlContext::fragment(self, node, rule, path);
        if rule.is_some() {
            self.publish(path, serde_json::json!(value));
        }
        value
    }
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
    fn record_extra(&mut self, id: &str, lifetime: VariableLifetime, value: &Option<String>) {
        HtmlContext::record_extra(self, id, lifetime, value);
    }
    fn evaluate_result(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
    ) -> Result<(serde_json::Value, ParserEnvironmentPatch), ParseError> {
        HtmlContext::evaluate_result(self, source, arg)
    }
    fn apply_environment(&mut self, patch: ParserEnvironmentPatch) {
        HtmlContext::apply_environment(self, patch);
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
    fn record_error(&mut self, error: ParseError) {
        self.errors.push(error);
    }
    fn result_values(&mut self) -> &mut super::variables::ResultValues {
        &mut self.results
    }
    fn fragment(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<DocumentFragment> {
        let value = JsonContext::fragment(self, node, rule, path);
        if rule.is_some() {
            self.publish(path, serde_json::json!(value));
        }
        value
    }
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
        let value = self
            .field(node, rule, path, false, |_| Ok(()))
            .map(|value| value.raw_value);
        if rule.is_some() {
            self.publish(path, serde_json::json!(value));
        }
        value
    }
    fn display_string(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult> {
        let value = self.field(node, rule, path, true, |_| Ok(()));
        if rule.is_some() {
            self.publish(path, serde_json::json!(value));
        }
        value
    }
    fn integer(
        &mut self,
        node: Self::Node,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        let value = self
            .field(node, rule, path, false, |value| value.to_i64().map(|_| ()))
            .and_then(|value| value.to_i64().ok());
        if rule.is_some() {
            self.results.publish(path, serde_json::json!(value));
        }
        value
    }
    fn double(&mut self, node: Self::Node, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        let value = self
            .field(node, rule, path, false, |value| value.to_f64().map(|_| ()))
            .and_then(|value| value.to_f64().ok());
        if rule.is_some() {
            self.results.publish(path, serde_json::json!(value));
        }
        value
    }
    fn record_extra(&mut self, id: &str, lifetime: VariableLifetime, value: &Option<String>) {
        JsonContext::record_extra(self, id, lifetime, value);
    }
    fn evaluate_result(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
    ) -> Result<(serde_json::Value, ParserEnvironmentPatch), ParseError> {
        JsonContext::evaluate_result(self, source, arg)
    }
    fn apply_environment(&mut self, patch: ParserEnvironmentPatch) {
        JsonContext::apply_environment(self, patch);
    }
    fn finish(self) -> (Vec<ParseError>, ParserEnvironmentPatch) {
        (self.errors, self.environment)
    }
}

/// A document failure has no payload or environment writes, but keeps diagnostics.
pub(super) trait EmptyDocument: Default {
    fn empty_document(error: ParseError) -> Self;
}
macro_rules! empty_document_impl {
    ($($ty:ty),*) => {$(impl EmptyDocument for $ty {
        fn empty_document(error: ParseError) -> Self {
            Self { errors: vec![error], ..Self::default() }
        }
    })*};
}
empty_document_impl!(
    crate::models::result::ListParserResult,
    crate::models::result::GalleryParserResult,
    crate::models::result::ImageReaderResult,
    crate::models::result::AutoCompleteResult,
    crate::errors::HtmlParseResult
);
pub(super) fn empty_document<T: EmptyDocument>(message: String) -> T {
    T::empty_document(ParseError::new(
        crate::errors::PARSER_ERROR,
        format!("document: {message}"),
    ))
}

// The document lives outside the context so selected JSON nodes can be borrowed.
macro_rules! with_document {
    ($content:expr, $config:expr, $runtime:expr, $dictionary:expr, |$context:ident| $body:expr) => {{
        let content = $content;
        super::context::validate_runtime(&$runtime)?;
        if content.trim().is_empty() {
            return Ok(super::document_context::empty_document("empty body".into()));
        }
        match $config.format {
            crate::models::selector::DocumentFormat::Json => {
                let root = match serde_json::from_str(content) {
                    Ok(root) => root,
                    Err(error) => {
                        return Ok(super::document_context::empty_document(format!(
                            "invalid JSON: {error}"
                        )));
                    }
                };
                let $context = super::json_context::JsonContext::new(&root, $runtime, $dictionary)?;
                $body
            }
            format => {
                let mut $context = match super::context::HtmlContext::with_dictionary(
                    format,
                    content,
                    $runtime,
                    $dictionary,
                ) {
                    Ok(context) => context,
                    Err(error) => {
                        return Ok(super::document_context::empty_document(error.message));
                    }
                };
                $context.sequential = $config.has_scripts();
                $body
            }
        }
    }};
}
pub(super) use with_document;
