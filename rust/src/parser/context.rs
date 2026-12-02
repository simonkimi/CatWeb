use regex::Regex;
use std::{
    sync::Arc,
    time::{Duration, Instant},
};
use xmloxide::{
    Document, NodeId, css,
    html5::parse_html5,
    xpath::{self, XPathNode, XPathValue},
};

use crate::api::translation::TranslationDictionary;
use crate::models::string_result::StringResult;

use super::script::{Engine, JsTiming, ScriptInput};
use crate::errors::{CONVERTER_ERROR, ELEMENT_NOT_FOUND, INTERNAL_ERROR, PARSER_ERROR, ParseError};
use crate::models::runtime::{ParserEnvironmentPatch, ParserRuntimeContext, ParserScalar};
use crate::models::selector::{
    SelectorFunctionType, SelectorQueryType, SelectorRule, SelectorScript,
};

/// One parsed document per request. Nodes always retain their original XPath context.
pub(super) struct HtmlContext {
    doc: Arc<Document>,
    pub root: NodeId,
    pub errors: Vec<ParseError>,
    runtime: ParserRuntimeContext,
    dark: bool,
    dictionary: Option<TranslationDictionary>,
    pub environment: ParserEnvironmentPatch,
    started: Instant,
    html_parse: Duration,
    js: JsTiming,
    engine: Engine,
    trace_label: Option<&'static str>,
}

impl HtmlContext {
    pub fn new(html: &str) -> Result<Self, ParseError> {
        Self::with_runtime(html, ParserRuntimeContext::default())
    }

    pub fn with_runtime(html: &str, runtime: ParserRuntimeContext) -> Result<Self, ParseError> {
        Self::with_dictionary(html, runtime, None)
    }

    pub fn with_dictionary(
        html: &str,
        runtime: ParserRuntimeContext,
        dictionary: Option<TranslationDictionary>,
    ) -> Result<Self, ParseError> {
        for (scope, values) in [
            ("global", &runtime.global),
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
        let started = Instant::now();
        let html_started = Instant::now();
        let doc =
            parse_html5(html).map_err(|err| ParseError::new(PARSER_ERROR, err.to_string()))?;
        let html_parse = html_started.elapsed();
        let root = doc
            .root_element()
            .ok_or_else(|| ParseError::new(INTERNAL_ERROR, "document has no root element"))?;
        let mut runtime = runtime;
        let dark = runtime.take_dark();
        Ok(Self {
            doc: Arc::new(doc),
            root,
            errors: Vec::new(),
            runtime,
            dark,
            dictionary,
            environment: ParserEnvironmentPatch::default(),
            started,
            html_parse,
            js: JsTiming::default(),
            engine: Engine::default(),
            trace_label: super::trace_label(),
        })
    }

    fn worker(
        doc: Arc<Document>,
        root: NodeId,
        runtime: ParserRuntimeContext,
        dark: bool,
        dictionary: Option<TranslationDictionary>,
    ) -> Self {
        Self {
            doc,
            root,
            errors: Vec::new(),
            runtime,
            dark,
            dictionary,
            environment: ParserEnvironmentPatch::default(),
            started: Instant::now(),
            html_parse: Duration::ZERO,
            js: JsTiming::default(),
            engine: Engine::default(),
            trace_label: None,
        }
    }

    pub(super) fn map_parallel<T: Send>(
        &mut self,
        nodes: Vec<NodeId>,
        map: impl Fn(&mut HtmlContext, NodeId, usize) -> T + Send + Sync,
    ) -> Vec<T> {
        let workers = worker_count(nodes.len());
        if workers == 1 {
            return nodes
                .into_iter()
                .enumerate()
                .map(|(index, node)| map(self, node, index))
                .collect();
        }

        let doc = Arc::clone(&self.doc);
        let root = self.root;
        let runtime = self.runtime.clone();
        let dark = self.dark;
        let dictionary = self.dictionary.clone();
        let chunks = contiguous_chunks(nodes, workers);
        let map = &map;
        let finished = std::thread::scope(|scope| {
            let mut handles = Vec::with_capacity(chunks.len());
            for chunk in chunks {
                let doc = Arc::clone(&doc);
                let runtime = runtime.clone();
                let dictionary = dictionary.clone();
                handles.push(scope.spawn(move || {
                    let mut context = HtmlContext::worker(doc, root, runtime, dark, dictionary);
                    let values = chunk
                        .into_iter()
                        .map(|(index, node)| map(&mut context, node, index))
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

    pub fn string(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String> {
        self.field(root, rule, path, false, |_| Ok(()))
            .map(|value| value.raw_value)
    }

    pub fn translated_string(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<StringResult> {
        self.field(root, rule, path, true, |_| Ok(()))
    }

    pub fn integer(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        self.field(root, rule, path, false, |value| value.to_i64().map(|_| ()))
            .and_then(|value| value.to_i64().ok())
    }

    pub fn double(&mut self, root: NodeId, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        self.field(root, rule, path, false, |value| value.to_f64().map(|_| ()))
            .and_then(|value| value.to_f64().ok())
    }

    fn field(
        &mut self,
        scope: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
        translate: bool,
        validate: impl Fn(&StringResult) -> Result<(), String>,
    ) -> Option<StringResult> {
        let rule = rule?;
        let start = self.errors.len();
        let mut patch = ParserEnvironmentPatch::default();
        let value = apply_rule(
            ScriptInput {
                doc: self.doc.clone(),
                root: self.root,
                scope,
                selected: None,
                runtime: &self.runtime,
                dark: self.dark,
                dictionary: self.dictionary.clone(),
            },
            rule,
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
        if translate && rule.enable_translate {
            if value
                .translate
                .as_deref()
                .is_none_or(|text| text.trim().is_empty())
            {
                let key = rule
                    .translate_key
                    .as_deref()
                    .filter(|key| !key.trim().is_empty())
                    .map(|key| key.replace("${0}", value.raw()))
                    .unwrap_or_else(|| value.raw_value.clone());
                value.translate = match self
                    .dictionary
                    .as_ref()
                    .map(|dict| dict.lookup(&key))
                    .transpose()
                {
                    Ok(value) => value.flatten(),
                    Err(error) => {
                        self.errors.push(ParseError::new(
                            PARSER_ERROR,
                            format!("{path}: translation lookup: {error}"),
                        ));
                        None
                    }
                };
            }
        } else {
            value.translate = None;
        }
        Some(value)
    }

    pub fn record_extra(&mut self, id: &str, global: bool, value: &Option<String>) {
        if id.trim().is_empty() {
            return;
        }
        if let Some(value) = value {
            let mut patch = ParserEnvironmentPatch::default();
            let target = if global {
                &mut patch.global
            } else {
                &mut patch.local
            };
            target.insert(id.to_string(), ParserScalar::String(value.clone()));
            self.runtime.apply(&patch);
            self.environment.extend(patch);
        }
    }

    /// Collections consume only the query; extraction and transformations are ignored.
    pub fn nodes(&mut self, root: NodeId, rule: Option<&SelectorRule>, path: &str) -> Vec<NodeId> {
        let Some(rule) = rule else { return Vec::new() };
        let result = match rule.query_type {
            SelectorQueryType::This => return vec![root],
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
            SelectorQueryType::JsonPath => Err("JSONPath is not supported for HTML".to_string()),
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

fn worker_count(len: usize) -> usize {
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
    errors: &mut Vec<ParseError>,
) -> SelectOutcome {
    if matches!(rule.query_type, SelectorQueryType::This)
        || (rule.selector.trim().is_empty()
            && !matches!(rule.query_type, SelectorQueryType::JsonPath))
    {
        return SelectOutcome::Hit(SelectResult::Dom(root));
    }

    match rule.query_type {
        SelectorQueryType::This => SelectOutcome::Hit(SelectResult::Dom(root)),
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
        return Some(value);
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
        let last = caps
            .get(caps.len().saturating_sub(1))
            .map(|m| m.as_str().to_string())
            .unwrap_or_default();
        return Some(last);
    }

    let mut replaced = rule.replace.clone();
    for i in 1..caps.len() {
        let captured = caps.get(i).map(|m| m.as_str()).unwrap_or("");
        replaced = replaced.replace(&format!("${{{i}}}"), captured);
    }
    Some(replaced)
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
    errors: &mut Vec<ParseError>,
    patch: &mut ParserEnvironmentPatch,
    engine: &mut Engine,
    timing: &mut JsTiming,
) -> Option<StringResult> {
    if rule.is_placeholder() {
        return None;
    }

    let extracted = match select(&script_input.doc, script_input.scope, rule, errors) {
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
            script_input.selected = match &selected {
                SelectResult::Dom(node) => Some(*node),
                SelectResult::Text(_, owner) => *owner,
            };
            extract(&script_input.doc, rule, selected, errors)?
        }
    };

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
