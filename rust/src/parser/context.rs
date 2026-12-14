use super::variables::ResultValues;
use crate::models::runtime::VariableLifetime;
use regex::Regex;
use std::{
    sync::Arc,
    time::{Duration, Instant},
};
use xmloxide::{
    Document, NodeId, css,
    html5::parse_html5,
    parser::parse_str as parse_xml,
    tree::NodeKind,
    xpath::{self, XPathNode, XPathValue},
};

use crate::api::dictionary::Dictionary;
use crate::models::string_result::StringResult;

use super::script::{Engine, JsTiming, ScriptDom, ScriptInput};
use crate::errors::{CONVERTER_ERROR, ELEMENT_NOT_FOUND, INTERNAL_ERROR, PARSER_ERROR, ParseError};
use crate::models::runtime::{ParserEnvironmentPatch, ParserRuntimeContext, ParserScalar};
use crate::models::selector::{
    DocumentFormat, DocumentFragment, SelectorFunctionType, SelectorQueryType, SelectorRule,
    SelectorScript,
};

/// One parsed document per request. Nodes always retain their original XPath context.
pub(super) struct HtmlContext {
    pub(super) doc: Arc<Document>,
    pub root: NodeId,
    pub errors: Vec<ParseError>,
    pub(super) runtime: ParserRuntimeContext,
    pub results: ResultValues,
    dark: bool,
    pub(super) dictionary: Option<Dictionary>,
    pub environment: ParserEnvironmentPatch,
    started: Instant,
    html_parse: Duration,
    js: JsTiming,
    engine: Engine,
    trace_label: Option<&'static str>,
    pub(super) format: DocumentFormat,
    pub sequential: bool,
}

impl HtmlContext {
    #[cfg(test)]
    pub fn new(html: &str) -> Result<Self, ParseError> {
        Self::with_runtime(html, ParserRuntimeContext::default())
    }

    #[cfg(test)]
    pub fn with_runtime(html: &str, runtime: ParserRuntimeContext) -> Result<Self, ParseError> {
        Self::with_dictionary(DocumentFormat::Html, html, runtime, None)
    }

    pub fn with_dictionary(
        format: DocumentFormat,
        html: &str,
        runtime: ParserRuntimeContext,
        dictionary: Option<Dictionary>,
    ) -> Result<Self, ParseError> {
        Self::parse(format, html, runtime, dictionary)
    }

    fn parse(
        format: DocumentFormat,
        html: &str,
        runtime: ParserRuntimeContext,
        dictionary: Option<Dictionary>,
    ) -> Result<Self, ParseError> {
        validate_runtime(&runtime)?;
        let started = Instant::now();
        let html_started = Instant::now();
        let doc = match format {
            DocumentFormat::Html if runtime.is_fragment => parse_html_fragment(html),
            DocumentFormat::Html => parse_html5(html),
            DocumentFormat::Xml => parse_xml(html),
            DocumentFormat::Json => unreachable!("JSON uses JsonContext"),
        }
        .map_err(|err| ParseError::new(PARSER_ERROR, err.to_string()))?;
        let html_parse = html_started.elapsed();
        let root = doc
            .root_element()
            .ok_or_else(|| ParseError::new(INTERNAL_ERROR, "document has no root element"))?;
        let mut runtime = runtime;
        runtime.normalize();
        let dark = runtime.dark;
        Ok(Self {
            doc: Arc::new(doc),
            root,
            errors: Vec::new(),
            runtime,
            results: ResultValues::default(),
            dark,
            dictionary,
            environment: ParserEnvironmentPatch::default(),
            started,
            html_parse,
            js: JsTiming::default(),
            engine: Engine::default(),
            trace_label: super::trace_label(),
            format,
            sequential: true,
        })
    }

    pub(super) fn worker(
        doc: Arc<Document>,
        root: NodeId,
        format: DocumentFormat,
        runtime: ParserRuntimeContext,
        dark: bool,
        dictionary: Option<Dictionary>,
    ) -> Self {
        Self {
            doc,
            root,
            errors: Vec::new(),
            runtime,
            results: ResultValues::default(),
            dark,
            dictionary,
            environment: ParserEnvironmentPatch::default(),
            started: Instant::now(),
            html_parse: Duration::ZERO,
            js: JsTiming::default(),
            engine: Engine::default(),
            trace_label: None,
            format,
            sequential: true,
        }
    }

    pub(super) fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<NodeId>,
        map: impl Fn(&mut HtmlContext, NodeId, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        let workers = if self.sequential {
            1
        } else {
            worker_count(nodes.len())
        };
        if workers == 1 {
            let parent = self.results.clone();
            let values = nodes
                .into_iter()
                .enumerate()
                .map(|(index, node)| {
                    self.results = parent.clone();
                    map(self, node, index)
                })
                .collect();
            self.results = parent;
            return values;
        }

        let doc = Arc::clone(&self.doc);
        let root = self.root;
        let format = self.format;
        let runtime = self.runtime.clone();
        let results = self.results.clone();
        let dark = self.dark;
        let dictionary = self.dictionary.clone();
        let chunks = contiguous_chunks(nodes, workers);
        let map = &map;
        let finished = std::thread::scope(|scope| {
            let mut handles = Vec::with_capacity(chunks.len());
            for chunk in chunks {
                let doc = Arc::clone(&doc);
                let runtime = runtime.clone();
                let results = results.clone();
                let dictionary = dictionary.clone();
                handles.push(scope.spawn(move || {
                    let mut context =
                        HtmlContext::worker(doc, root, format, runtime, dark, dictionary);
                    context.results = results.clone();
                    let values = chunk
                        .into_iter()
                        .map(|(index, node)| {
                            context.results = results.clone();
                            map(&mut context, node, index)
                        })
                        .collect::<Vec<_>>();
                    (values, context.errors, context.environment, context.js)
                }));
            }
            handles
                .into_iter()
                .map(|handle| handle.join().expect("parser worker panicked"))
                .collect::<Vec<_>>()
        });

        let mut values = Vec::new();
        let mut timings = Vec::new();
        for (chunk_values, errors, environment, timing) in finished {
            values.extend(chunk_values);
            self.errors.extend(errors);
            self.runtime.apply(&environment);
            self.environment.extend(environment);
            timings.push(timing);
        }
        self.js.absorb_workers(timings);
        values
    }

    pub(super) fn log_timing(&self) {
        let Some(label) = self.trace_label else {
            return;
        };
        let js = self.js.init + self.js.parse + self.js.compile + self.js.exec;
        let other = self.started.elapsed().saturating_sub(self.html_parse + js);
        eprintln!(
            "[load] rust-js {label} calls={} source={}B html={}ms init={}ms parse={}ms compile={}ms exec={}ms other={}ms",
            self.js.calls,
            self.js.source_bytes,
            self.html_parse.as_millis(),
            self.js.init.as_millis(),
            self.js.parse.as_millis(),
            self.js.compile.as_millis(),
            self.js.exec.as_millis(),
            other.as_millis(),
        );
    }

    pub fn fragment(
        &mut self,
        scope: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<DocumentFragment> {
        let rule = rule.filter(|rule| !rule.is_placeholder())?;
        let node = self.nodes(scope, Some(rule), path).into_iter().next()?;
        if !matches!(self.doc.node(node).kind, NodeKind::Element { .. }) {
            self.errors.push(ParseError::new(
                PARSER_ERROR,
                format!("{path}: fragment must select an element"),
            ));
            return None;
        }
        let doc = subtree_document(&self.doc, node);
        let xml = xmloxide::serial::serialize(&doc);
        let content = xml
            .split_once("?>\n")
            .map(|(_, body)| body)
            .unwrap_or(&xml)
            .trim_end()
            .to_string();
        Some(DocumentFragment {
            format: self.format,
            content,
        })
    }

    pub fn string(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String> {
        let value = self
            .field(root, rule, path, false, |_| Ok(()))
            .map(|value| value.raw_value);
        if rule.is_some() {
            self.results.publish(path, serde_json::json!(value));
        }
        value
    }

    pub fn display_string(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult> {
        let value = self.field(root, rule, path, true, |_| Ok(()));
        if rule.is_some() {
            self.results.publish(
                path,
                serde_json::json!(value.as_ref().map(|value| &value.raw_value)),
            );
        }
        value
    }

    pub fn integer(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        let value = self
            .field(root, rule, path, false, |value| value.to_i64().map(|_| ()))
            .and_then(|value| value.to_i64().ok());
        if rule.is_some() {
            self.results.publish(path, serde_json::json!(value));
        }
        value
    }

    pub fn double(&mut self, root: NodeId, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        let value = self
            .field(root, rule, path, false, |value| value.to_f64().map(|_| ()))
            .and_then(|value| value.to_f64().ok());
        if rule.is_some() {
            self.results.publish(path, serde_json::json!(value));
        }
        value
    }

    fn field(
        &mut self,
        scope: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
        keep_display: bool,
        validate: impl Fn(&StringResult) -> Result<(), String>,
    ) -> Option<StringResult> {
        let rule = rule?;
        self.results.path = path.to_lowercase();
        let start = self.errors.len();
        let mut patch = ParserEnvironmentPatch::default();
        let value = apply_rule(
            ScriptInput {
                dom: Some(ScriptDom {
                    doc: self.doc.clone(),
                    root: self.root,
                    scope,
                    selected: None,
                }),
                runtime: &self.runtime,
                results: &self.results,
                dark: self.dark,
                dictionary: self.dictionary.clone(),
            },
            rule,
            self.format,
            &mut self.errors,
            &mut patch,
            &mut self.engine,
            &mut self.js,
        );
        self.annotate_errors(start, path);
        let mut value = value?;
        match validate(&value) {
            Ok(()) => {
                self.runtime.apply(&patch);
                self.environment.extend(patch);
            }
            Err(message) => {
                self.errors.push(ParseError::new(
                    CONVERTER_ERROR,
                    format!("{path}: {message}"),
                ));
                if rule.default_value.is_empty() {
                    return None;
                }
                value = StringResult::new(rule.default_value.clone());
                if validate(&value).is_err() {
                    return None;
                }
            }
        }
        if !keep_display {
            value.display_value = None;
        }
        self.results.publish(path, value.raw_value.clone().into());
        Some(value)
    }

    pub(super) fn evaluate_result(
        &mut self,
        source: &str,
        arg: &serde_json::Value,
    ) -> Result<(serde_json::Value, ParserEnvironmentPatch), ParseError> {
        self.results.path.clear();
        if let Some(values) = arg.as_object() {
            for (key, value) in values {
                self.results
                    .publish(key, super::variables::raw_result(value.clone()));
            }
        }
        self.engine
            .evaluate_result(
                source,
                arg,
                None,
                ScriptInput {
                    dom: Some(ScriptDom {
                        doc: self.doc.clone(),
                        root: self.root,
                        scope: self.root,
                        selected: None,
                    }),
                    runtime: &self.runtime,
                    results: &self.results,
                    dark: self.dark,
                    dictionary: self.dictionary.clone(),
                },
                &mut self.js,
            )
            .map_err(super::post_process::error)
    }

    pub(super) fn apply_environment(&mut self, patch: ParserEnvironmentPatch) {
        self.runtime.apply(&patch);
        self.environment.extend(patch);
    }

    pub fn record_extra(&mut self, id: &str, lifetime: VariableLifetime, value: &Option<String>) {
        if id.trim().is_empty() {
            return;
        }
        if let Some(value) = value {
            let mut patch = ParserEnvironmentPatch::default();
            patch.write(
                format!("extra:{}", id.to_lowercase()),
                ParserScalar::String(value.clone()),
                lifetime,
            );
            self.runtime.apply(&patch);
            self.environment.extend(patch);
        }
    }

    /// Collections consume only the query; extraction and transformations are ignored.
    pub fn nodes(&mut self, root: NodeId, rule: Option<&SelectorRule>, path: &str) -> Vec<NodeId> {
        let Some(rule) = rule else { return Vec::new() };
        let result = match rule.query_type {
            SelectorQueryType::This => Ok(vec![root]),
            SelectorQueryType::Css if self.format == DocumentFormat::Xml => {
                Err("CSS is not supported for XML".to_string())
            }
            SelectorQueryType::Css | SelectorQueryType::Xpath
                if rule.selector.trim().is_empty() =>
            {
                return Vec::new();
            }
            SelectorQueryType::Css => {
                css::select(&self.doc, root, &rule.selector).map_err(|err| err.to_string())
            }
            SelectorQueryType::Xpath => match xpath::evaluate(&self.doc, root, &rule.selector) {
                Ok(XPathValue::NodeSet(nodes)) => nodes
                    .into_iter()
                    .map(|node| match node {
                        XPathNode::Node(node) => Ok(node),
                        XPathNode::Attribute { .. } => {
                            Err("collection queries cannot select attributes".to_string())
                        }
                    })
                    .collect(),
                Ok(_) => Err("collection queries must return a node set".to_string()),
                Err(err) => Err(err.to_string()),
            },
            SelectorQueryType::JsonPath => Err("JSONPath is not supported for markup".to_string()),
        };
        match result {
            Ok(nodes) => nodes,
            Err(message) => {
                self.errors
                    .push(ParseError::new(PARSER_ERROR, format!("{path}: {message}")));
                Vec::new()
            }
        }
    }

    fn annotate_errors(&mut self, start: usize, path: &str) {
        for error in &mut self.errors[start..] {
            error.message = format!("{path}: {}", error.message);
        }
    }
}

// Canonical well-formed subtree snapshots also preserve HTML table/foreign nodes.
fn subtree_document(source: &Document, node: NodeId) -> Document {
    fn copy(source: &Document, node: NodeId, target: &mut Document) -> NodeId {
        let id = target.create_node(source.node(node).kind.clone());
        for child in source.children(node) {
            let child = copy(source, child, target);
            target.append_child(id, child);
        }
        id
    }
    let mut target = Document::new();
    target.encoding = Some("UTF-8".into());
    let root = copy(source, node, &mut target);
    // Namespace declarations can live on ancestors outside the exported subtree.
    let mut current = source.parent(node);
    let mut inherited = std::collections::HashMap::new();
    while let Some(parent) = current {
        for attr in source.attributes(parent) {
            if attr.name == "xmlns" || attr.prefix.as_deref() == Some("xmlns") {
                inherited
                    .entry((attr.prefix.clone(), attr.name.clone()))
                    .or_insert_with(|| attr.clone());
            }
        }
        current = source.parent(parent);
    }
    for ((prefix, name), attr) in inherited {
        if target
            .attributes(root)
            .iter()
            .any(|existing| existing.prefix == prefix && existing.name == name)
        {
            continue;
        }
        let qualified = prefix
            .map(|prefix| format!("{prefix}:{name}"))
            .unwrap_or(name);
        target.set_attribute(root, &qualified, &attr.value);
    }
    target.append_child(target.root(), root);
    target
}

fn parse_html_fragment(content: &str) -> Result<Document, xmloxide::error::ParseError> {
    // Our snapshots are XML-compatible, including void tags and escaped script text.
    if let Ok(doc) = parse_xml(content) {
        return Ok(doc);
    }
    // Page scripts may provide ordinary HTML fragments instead of canonical snapshots.
    let tag = content
        .trim_start()
        .strip_prefix('<')
        .unwrap_or("")
        .split(|c: char| !c.is_ascii_alphanumeric())
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    let context = match tag.as_str() {
        "tr" => "tbody",
        "td" | "th" => "tr",
        "tbody" | "thead" | "tfoot" | "caption" | "colgroup" => "table",
        "col" => "colgroup",
        "option" | "optgroup" => "select",
        _ => "body",
    };
    let doc = xmloxide::html5::parse_html5_with_options(
        content,
        &xmloxide::html5::Html5ParseOptions {
            scripting: false,
            fragment_context: Some(context.into()),
        },
    )?;
    let node = doc
        .root_element()
        .and_then(|root| {
            doc.children(root)
                .find(|node| matches!(doc.node(*node).kind, NodeKind::Element { .. }))
        })
        .ok_or_else(|| xmloxide::error::ParseError {
            message: "HTML fragment has no root element".into(),
            location: Default::default(),
            diagnostics: Vec::new(),
        })?;
    Ok(subtree_document(&doc, node))
}

pub(super) fn worker_count(len: usize) -> usize {
    if len <= 1 {
        return 1;
    }
    std::thread::available_parallelism()
        .map(|count| count.get())
        .unwrap_or(1)
        .clamp(1, len)
}

fn contiguous_chunks(nodes: Vec<NodeId>, workers: usize) -> Vec<Vec<(usize, NodeId)>> {
    let mut chunks = Vec::with_capacity(workers);
    let base = nodes.len() / workers;
    let extra = nodes.len() % workers;
    let mut rest = nodes.into_iter().enumerate();
    for index in 0..workers {
        let size = base + usize::from(index < extra);
        chunks.push(rest.by_ref().take(size).collect());
    }
    chunks
}

enum SelectResult {
    Dom(NodeId),
    Text(String, Option<NodeId>),
}

enum SelectOutcome {
    Hit(SelectResult),
    Miss,
    Failed,
}

fn select(
    doc: &Document,
    root: NodeId,
    rule: &SelectorRule,
    format: DocumentFormat,
    errors: &mut Vec<ParseError>,
) -> SelectOutcome {
    if rule.query_type == SelectorQueryType::This {
        return SelectOutcome::Hit(SelectResult::Dom(root));
    }
    if format == DocumentFormat::Xml && rule.query_type != SelectorQueryType::Xpath {
        errors.push(ParseError::new(PARSER_ERROR, "XML fields require XPath"));
        return SelectOutcome::Failed;
    }
    if rule.selector.trim().is_empty() && !matches!(rule.query_type, SelectorQueryType::JsonPath) {
        return SelectOutcome::Hit(SelectResult::Dom(root));
    }

    match rule.query_type {
        SelectorQueryType::This => SelectOutcome::Hit(SelectResult::Dom(root)),
        SelectorQueryType::Css if format == DocumentFormat::Xml => {
            errors.push(ParseError::new(
                PARSER_ERROR,
                "CSS is not supported for XML",
            ));
            SelectOutcome::Failed
        }
        SelectorQueryType::Css => match css::select(doc, root, &rule.selector) {
            Ok(nodes) => nodes
                .first()
                .copied()
                .map(|node| SelectOutcome::Hit(SelectResult::Dom(node)))
                .unwrap_or(SelectOutcome::Miss),
            Err(err) => {
                errors.push(ParseError::new(PARSER_ERROR, err.to_string()));
                SelectOutcome::Failed
            }
        },
        SelectorQueryType::Xpath => match xpath::evaluate(doc, root, &rule.selector) {
            Ok(XPathValue::NodeSet(nodes)) => match nodes.first().copied() {
                None => SelectOutcome::Miss,
                Some(XPathNode::Node(node)) => SelectOutcome::Hit(SelectResult::Dom(node)),
                Some(XPathNode::Attribute { owner, index }) => {
                    let value = doc
                        .attributes(owner)
                        .get(index as usize)
                        .map(|attr| attr.value.clone())
                        .unwrap_or_default();
                    SelectOutcome::Hit(SelectResult::Text(value, Some(owner)))
                }
            },
            Ok(value) => SelectOutcome::Hit(SelectResult::Text(value.to_xpath_string(), None)),
            Err(err) => {
                errors.push(ParseError::new(PARSER_ERROR, err.to_string()));
                SelectOutcome::Failed
            }
        },
        SelectorQueryType::JsonPath => {
            errors.push(ParseError::new(
                PARSER_ERROR,
                "JSONPath is not supported for HTML",
            ));
            SelectOutcome::Failed
        }
    }
}

fn first_attribute(doc: &Document, node: NodeId, parameter: &str) -> Option<String> {
    for key in parameter.split(',') {
        let key = key.trim();
        if key.is_empty() {
            continue;
        }
        if let Some(value) = doc.attribute(node, key)
            && !value.is_empty()
        {
            return Some(value.to_string());
        }
    }
    None
}

fn extract(
    doc: &Document,
    rule: &SelectorRule,
    selected: SelectResult,
    errors: &mut Vec<ParseError>,
) -> Option<String> {
    match selected {
        SelectResult::Text(value, _) => Some(value),
        SelectResult::Dom(node) => match rule.function {
            SelectorFunctionType::Text => Some(doc.text_content(node)),
            SelectorFunctionType::Raw => Some(doc.outer_html(node)),
            SelectorFunctionType::Attribute => {
                if let Some(value) = first_attribute(doc, node, &rule.parameter) {
                    Some(value)
                } else if !rule.default_value.is_empty() {
                    Some(rule.default_value.clone())
                } else {
                    errors.push(ParseError::new(
                        ELEMENT_NOT_FOUND,
                        format!(
                            "Selector {} not found any {} attributes. reg: {}, replace: {}",
                            rule.selector, rule.parameter, rule.regex, rule.replace
                        ),
                    ));
                    None
                }
            }
        },
    }
}

fn regex_replace(
    rule: &SelectorRule,
    input: Option<String>,
    errors: &mut Vec<ParseError>,
) -> Option<String> {
    let value = input?;
    if rule.regex.is_empty() {
        if rule.replace.is_empty() {
            return Some(value);
        }
        return Some(rule.replace.replace("${0}", &value));
    }
    let re = match Regex::new(&rule.regex) {
        Ok(re) => re,
        Err(err) => {
            errors.push(ParseError::new(
                PARSER_ERROR,
                format!("Selector {} regex error: {}", rule.selector, err),
            ));
            return None;
        }
    };
    let Some(caps) = re.captures(&value) else {
        errors.push(ParseError::new(
            ELEMENT_NOT_FOUND,
            format!("Selector {} regex not match", rule.selector),
        ));
        return None;
    };
    if rule.replace.is_empty() {
        // A capture defaults to ${1}. Without one, keep the whole match.
        if let Some(captured) = caps.get(1) {
            return Some(captured.as_str().to_string());
        }
        return caps.get(0).map(|matched| matched.as_str().to_string());
    }

    let mut replaced = rule.replace.clone();
    for i in 1..caps.len() {
        let captured = caps.get(i).map(|m| m.as_str()).unwrap_or("");
        replaced = replaced.replace(&format!("${{{i}}}"), captured);
    }
    // ${0} is the extracted value, including text outside the match.
    Some(replaced.replace("${0}", &value))
}

fn transform(
    input: Option<String>,
    rule: &SelectorRule,
    errors: &mut Vec<ParseError>,
    script_input: ScriptInput<'_>,
    patch: &mut ParserEnvironmentPatch,
    engine: &mut Engine,
    timing: &mut JsTiming,
) -> Option<StringResult> {
    let result = input?;
    match &rule.script {
        SelectorScript::Output => Some(result.into()),
        SelectorScript::Replace { values } => match values.get(&result) {
            Some(value) => Some(value.clone().into()),
            None => {
                errors.push(ParseError::new(
                    ELEMENT_NOT_FOUND,
                    format!(
                        "Selector {} script replace not found: {result}",
                        rule.selector
                    ),
                ));
                None
            }
        },
        SelectorScript::JavaScript { source } => {
            match engine.evaluate(source, &result, script_input, timing) {
                Ok((value, writes, diagnostics)) => {
                    errors.extend(
                        diagnostics
                            .into_iter()
                            .map(|message| ParseError::new(PARSER_ERROR, message)),
                    );
                    *patch = writes;
                    Some(value)
                }
                Err(err) => {
                    errors.push(ParseError::new(
                        PARSER_ERROR,
                        format!("Selector {} script error: {err}", rule.selector),
                    ));
                    None
                }
            }
        }
    }
}

fn apply_rule(
    mut script_input: ScriptInput<'_>,
    rule: &SelectorRule,
    format: DocumentFormat,
    errors: &mut Vec<ParseError>,
    patch: &mut ParserEnvironmentPatch,
    engine: &mut Engine,
    timing: &mut JsTiming,
) -> Option<StringResult> {
    if rule.is_placeholder() {
        return None;
    }

    let dom = script_input.dom.as_mut().expect("HTML field has a DOM");
    let extracted = match select(&dom.doc, dom.scope, rule, format, errors) {
        SelectOutcome::Failed => return None,
        SelectOutcome::Miss => {
            if !rule.default_value.is_empty() {
                rule.default_value.clone()
            } else {
                errors.push(ParseError::new(
                    ELEMENT_NOT_FOUND,
                    format!("Selector {} not found any elements", rule.selector),
                ));
                return None;
            }
        }
        SelectOutcome::Hit(selected) => {
            dom.selected = match &selected {
                SelectResult::Dom(node) => Some(*node),
                SelectResult::Text(_, owner) => *owner,
            };
            extract(&dom.doc, rule, selected, errors)?
        }
    };

    finish_field(extracted, rule, errors, script_input, patch, engine, timing)
}

/// Common post-extraction pipeline for HTML and JSON fields.
pub(super) fn finish_field(
    extracted: String,
    rule: &SelectorRule,
    errors: &mut Vec<ParseError>,
    script_input: ScriptInput<'_>,
    patch: &mut ParserEnvironmentPatch,
    engine: &mut Engine,
    timing: &mut JsTiming,
) -> Option<StringResult> {
    let value = regex_replace(rule, Some(extracted), errors);
    let value = transform(value, rule, errors, script_input, patch, engine, timing);
    if value.is_some() {
        return value;
    }
    if !rule.default_value.is_empty() {
        return Some(rule.default_value.clone().into());
    }
    None
}

pub(super) fn validate_runtime(runtime: &ParserRuntimeContext) -> Result<(), ParseError> {
    for (scope, values) in [
        ("global", &runtime.global),
        ("scope", &runtime.scope),
        ("local", &runtime.local),
        ("overrides", &runtime.overrides),
    ] {
        for (name, value) in values {
            if matches!(value, ParserScalar::Number(number) if !number.is_finite()) {
                return Err(ParseError::new(
                    PARSER_ERROR,
                    format!("runtime.{scope}.{name}: variables must contain finite numbers"),
                ));
            }
        }
    }
    Ok(())
}
