use regex::Regex;
use std::rc::Rc;
use xmloxide::{
    Document, NodeId, css,
    html5::parse_html5,
    xpath::{self, XPathNode, XPathValue},
};

use super::script::{self, ScriptInput};
use crate::errors::{CONVERTER_ERROR, ELEMENT_NOT_FOUND, INTERNAL_ERROR, PARSER_ERROR, ParseError};
use crate::models::runtime::{ParserEnvironmentPatch, ParserRuntimeContext, ParserScalar};
use crate::models::selector::{
    SelectorFunctionType, SelectorQueryType, SelectorRule, SelectorScript,
};

/// One parsed document per request. Nodes always retain their original XPath context.
pub(super) struct HtmlContext {
    doc: Rc<Document>,
    pub root: NodeId,
    pub errors: Vec<ParseError>,
    runtime: ParserRuntimeContext,
    pub environment: ParserEnvironmentPatch,
}

impl HtmlContext {
    pub fn new(html: &str) -> Result<Self, ParseError> {
        Self::with_runtime(html, ParserRuntimeContext::default())
    }

    pub fn with_runtime(html: &str, runtime: ParserRuntimeContext) -> Result<Self, ParseError> {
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
        let doc =
            parse_html5(html).map_err(|err| ParseError::new(PARSER_ERROR, err.to_string()))?;
        let root = doc
            .root_element()
            .ok_or_else(|| ParseError::new(INTERNAL_ERROR, "document has no root element"))?;
        Ok(Self {
            doc: Rc::new(doc),
            root,
            errors: Vec::new(),
            runtime,
            environment: ParserEnvironmentPatch::default(),
        })
    }

    pub fn string(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<String> {
        self.field(root, rule, path, |value| Ok(value.to_string()))
    }

    pub fn integer(
        &mut self,
        root: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<i64> {
        self.field(root, rule, path, |value| {
            value
                .parse::<i64>()
                .map_err(|err| format!("cannot convert {value:?} to integer: {err}"))
        })
    }

    pub fn double(&mut self, root: NodeId, rule: Option<&SelectorRule>, path: &str) -> Option<f64> {
        self.field(root, rule, path, |value| match value.parse::<f64>() {
            Ok(number) if number.is_finite() => Ok(number),
            _ => Err(format!("cannot convert {value:?} to a finite number")),
        })
    }

    fn field<T>(
        &mut self,
        scope: NodeId,
        rule: Option<&SelectorRule>,
        path: &str,
        convert: impl Fn(&str) -> Result<T, String>,
    ) -> Option<T> {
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
            },
            rule,
            &mut self.errors,
            &mut patch,
        );
        self.annotate_errors(start, path);
        let value = value?;
        match convert(&value) {
            Ok(value) => {
                self.runtime.apply(&patch);
                self.environment.extend(patch);
                Some(value)
            }
            Err(message) => {
                self.errors.push(ParseError::new(
                    CONVERTER_ERROR,
                    format!("{path}: {message}"),
                ));
                // A numeric fallback may recover the field, but never its failed writes.
                if !rule.default_value.is_empty() {
                    convert(&rule.default_value).ok()
                } else {
                    None
                }
            }
        }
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
    for i in (1..caps.len()).rev() {
        let captured = caps.get(i).map(|m| m.as_str()).unwrap_or("");
        let token = format!("${i}");
        replaced = replaced.replace(&token, captured);
    }
    Some(replaced)
}

fn transform(
    input: Option<String>,
    rule: &SelectorRule,
    errors: &mut Vec<ParseError>,
    script_input: ScriptInput<'_>,
    patch: &mut ParserEnvironmentPatch,
) -> Option<String> {
    let result = input?;
    match &rule.script {
        SelectorScript::Output => Some(result),
        SelectorScript::Replace { values } => match values.get(&result) {
            Some(value) => Some(value.clone()),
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
            match script::evaluate(source, &result, script_input) {
                Ok((value, writes)) => {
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
) -> Option<String> {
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
    let value = transform(value, rule, errors, script_input, patch);
    if value.is_some() {
        return value;
    }
    if !rule.default_value.is_empty() {
        return Some(rule.default_value.clone());
    }
    None
}
