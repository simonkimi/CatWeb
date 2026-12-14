use super::variables::ResultValues;
use crate::models::runtime::VariableLifetime;
use serde_json::Value;
use serde_json_path::JsonPath;

use super::{
    context::{finish_field, validate_runtime},
    script::{Engine, JsTiming, ScriptInput},
};
use crate::{
    api::dictionary::Dictionary,
    errors::{CONVERTER_ERROR, ELEMENT_NOT_FOUND, PARSER_ERROR, ParseError},
    models::{
        runtime::{ParserEnvironmentPatch, ParserRuntimeContext, ParserScalar},
        selector::{
            DocumentFormat, DocumentFragment, SelectorFunctionType, SelectorQueryType, SelectorRule,
        },
        string_result::StringResult,
    },
};

/// JSON selection shares field transforms and script transactions with HTML.
pub(super) struct JsonContext<'d> {
    pub root: &'d Value,
    pub(super) runtime: ParserRuntimeContext,
    pub results: ResultValues,
    dark: bool,
    pub(super) dictionary: Option<Dictionary>,
    engine: Engine,
    timing: JsTiming,
    pub errors: Vec<ParseError>,
    pub environment: ParserEnvironmentPatch,
}

impl<'d> JsonContext<'d> {
    pub fn new(
        root: &'d Value,
        mut runtime: ParserRuntimeContext,
        dictionary: Option<Dictionary>,
    ) -> Result<Self, ParseError> {
        validate_runtime(&runtime)?;
        runtime.normalize();
        let dark = runtime.dark;
        Ok(Self {
            root,
            runtime,
            results: ResultValues::default(),
            dark,
            dictionary,
            engine: Engine::default(),
            timing: JsTiming::default(),
            errors: Vec::new(),
            environment: ParserEnvironmentPatch::default(),
        })
    }

    pub fn nodes<'a>(
        &mut self,
        scope: &'a Value,
        rule: &SelectorRule,
        path: &str,
    ) -> Vec<&'a Value> {
        // Empty collection queries are editor placeholders unless self is selected.
        if rule.selector.trim().is_empty() && rule.query_type != SelectorQueryType::This {
            return Vec::new();
        }
        match select(scope, rule) {
            Ok(values) => values,
            Err(message) => {
                self.errors
                    .push(ParseError::new(PARSER_ERROR, format!("{path}: {message}")));
                Vec::new()
            }
        }
    }

    pub fn fragment(
        &mut self,
        scope: &Value,
        rule: Option<&SelectorRule>,
        path: &str,
    ) -> Option<DocumentFragment> {
        let rule = rule.filter(|rule| !rule.is_placeholder())?;
        match select(scope, rule) {
            Ok(values) => values.first().map(|value| DocumentFragment {
                format: DocumentFormat::Json,
                content: value.to_string(),
            }),
            Err(message) => {
                self.errors
                    .push(ParseError::new(PARSER_ERROR, format!("{path}: {message}")));
                None
            }
        }
    }

    pub fn field(
        &mut self,
        scope: &Value,
        rule: Option<&SelectorRule>,
        path: &str,
        keep_display: bool,
        validate: impl Fn(&StringResult) -> Result<(), String>,
    ) -> Option<StringResult> {
        let rule = rule?;
        self.results.path = path.to_lowercase();
        if rule.is_placeholder() {
            return None;
        }
        let values = match select(scope, rule) {
            Ok(values) => values,
            Err(message) => {
                self.errors
                    .push(ParseError::new(PARSER_ERROR, format!("{path}: {message}")));
                return None;
            }
        };
        if rule.function == SelectorFunctionType::Attribute {
            self.errors.push(ParseError::new(
                PARSER_ERROR,
                format!("{path}: attributes are not supported for JSON"),
            ));
            return None;
        }
        let extracted = match values.first() {
            Some(Value::String(value)) => value.clone(),
            Some(Value::Null) if !rule.default_value.is_empty() => rule.default_value.clone(),
            Some(Value::Null) if !scope.is_null() => return None,
            Some(value) => value.to_string(),
            None if !rule.default_value.is_empty() => rule.default_value.clone(),
            None => {
                self.errors.push(ParseError::new(
                    ELEMENT_NOT_FOUND,
                    format!("{path}: Selector {} not found any elements", rule.selector),
                ));
                return None;
            }
        };
        let start = self.errors.len();
        let mut patch = ParserEnvironmentPatch::default();
        let value = finish_field(
            extracted,
            rule,
            &mut self.errors,
            ScriptInput {
                dom: None,
                runtime: &self.runtime,
                results: &self.results,
                dark: self.dark,
                dictionary: self.dictionary.clone(),
            },
            &mut patch,
            &mut self.engine,
            &mut self.timing,
        );
        for error in &mut self.errors[start..] {
            error.message = format!("{path}: {}", error.message);
        }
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
                Some(self.root),
                ScriptInput {
                    dom: None,
                    runtime: &self.runtime,
                    results: &self.results,
                    dark: self.dark,
                    dictionary: self.dictionary.clone(),
                },
                &mut self.timing,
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
}

fn select<'a>(scope: &'a Value, rule: &SelectorRule) -> Result<Vec<&'a Value>, String> {
    if rule.query_type == SelectorQueryType::This {
        return Ok(vec![scope]);
    }
    let selector = rule.selector.trim();
    if rule.query_type != SelectorQueryType::JsonPath {
        return Err("JSON fields require a JSONPath query".to_owned());
    }
    let normalized = if selector.starts_with('$') {
        selector.to_owned()
    } else if let Some(relative) = selector.strip_prefix('@') {
        format!("${relative}")
    } else if selector.starts_with(['[', '.']) {
        format!("${selector}")
    } else {
        format!("$.{selector}")
    };
    let query = JsonPath::parse(&normalized).map_err(|error| error.to_string())?;
    Ok(query.query(scope).all())
}
