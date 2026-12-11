use std::{collections::HashMap, sync::Arc};

use boa_engine::{
    Context, JsString, js_string,
    object::builtins::{JsPromise, JsRegExp},
    property::Attribute,
};
use reqwest::header::{HeaderName, HeaderValue};
use serde::Deserialize;

use crate::{
    api::dictionary::Dictionary,
    errors::{PARSER_ERROR, ParseError},
    models::runtime::{
        HeaderScriptOutput, PageScriptOutput, ParserEnvironmentPatch, ParserFetchContext,
        ParserRuntimeContext,
    },
};

use super::{
    page_script::{self, PageFetch},
    script::Host,
};

pub(super) type HeaderCommit =
    Arc<dyn Fn(&ParserEnvironmentPatch) -> Result<(), String> + Send + Sync>;

#[derive(Clone, Default)]
pub(super) struct HeaderConfig {
    pub rules: Vec<HeaderRule>,
    pub script: String,
    pub commit: Option<HeaderCommit>,
}

#[derive(Clone, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub(super) struct HeaderRule {
    mode: String,
    pattern: String,
    value: String,
}

impl Default for HeaderRule {
    fn default() -> Self {
        Self {
            mode: "regex".into(),
            pattern: String::new(),
            value: String::new(),
        }
    }
}

impl HeaderConfig {
    pub(super) fn fixed(
        &self,
        host: &str,
        context: &mut Context,
    ) -> Result<Vec<(String, String)>, String> {
        let mut headers = Vec::new();
        for rule in &self.rules {
            let pattern = rule.pattern.trim().to_ascii_lowercase();
            let domain = pattern.trim_matches('.');
            let matches = match rule.mode.as_str() {
                "all" => true,
                "exact" => !domain.is_empty() && host.eq_ignore_ascii_case(domain),
                "suffix" => {
                    !domain.is_empty()
                        && (host.eq_ignore_ascii_case(domain)
                            || host.to_ascii_lowercase().ends_with(&format!(".{domain}")))
                }
                "keyword" => !pattern.is_empty() && host.to_ascii_lowercase().contains(&pattern),
                "regex" if !rule.pattern.trim().is_empty() => {
                    let pattern = if rule.pattern.trim() == "*" {
                        ".*"
                    } else {
                        rule.pattern.trim()
                    };
                    // Boa and Dart both use ECMAScript regexes, including lookarounds.
                    JsRegExp::new(JsString::from(pattern), js_string!("i"), context)
                        .and_then(|regex| regex.test(JsString::from(host), context))
                        .unwrap_or(false)
                }
                _ => false,
            };
            if matches && let Some((name, value)) = rule.value.split_once('=') {
                let name = name.trim();
                if !name.is_empty() {
                    validate_header(name, value.trim())?;
                    headers.push((name.to_owned(), value.trim().to_owned()));
                }
            }
        }
        Ok(headers)
    }
}

pub fn run_header_script(
    source: &str,
    url: &str,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    mut fetch: ParserFetchContext,
) -> Result<HeaderScriptOutput, ParseError> {
    fetch.page_url = url.to_owned();
    let mut context = page_script::create_context(runtime, dictionary, &fetch)?;
    context
        .get_data::<PageFetch>()
        .unwrap()
        .state
        .borrow_mut()
        .manual_headers = true;
    context
        .register_global_property(js_string!("$url"), JsString::from(url), Attribute::empty())
        .map_err(error)?;
    let mut headers = HashMap::new();
    if !source.trim().is_empty() {
        let value = page_script::call(&mut context, source).map_err(error)?;
        let empty = value.is_null()
            || value.is_undefined()
            || value
                .as_string()
                .is_some_and(|s| s.to_std_string_escaped().trim().is_empty());
        if !empty {
            let object = value
                .as_object()
                .filter(|o| {
                    !o.is_array() && !o.is_callable() && JsPromise::from_object(o.clone()).is_err()
                })
                .ok_or_else(|| error("Header script must return an object of strings"))?;
            for key in object.own_property_keys(&mut context).map_err(error)? {
                if matches!(key, boa_engine::property::PropertyKey::Symbol(_)) {
                    return Err(error("Header names must be strings"));
                }
                let name = key.to_string();
                let value = object.get(key, &mut context).map_err(error)?;
                let value = value
                    .as_string()
                    .ok_or_else(|| error("Header values must be strings"))?
                    .to_std_string()
                    .map_err(error)?;
                validate_header(&name, &value).map_err(error)?;
                // Header names are case insensitive, including within one result.
                headers.insert(name.to_ascii_lowercase(), value);
            }
        }
    }
    let environment = context
        .get_data::<Host>()
        .unwrap()
        .variables
        .borrow()
        .patch
        .clone();
    Ok(HeaderScriptOutput {
        headers,
        environment,
    })
}

pub(super) fn validate_header(name: &str, value: &str) -> Result<(), String> {
    HeaderName::from_bytes(name.as_bytes()).map_err(|_| format!("Invalid Header name: {name}"))?;
    HeaderValue::from_str(value).map_err(|_| format!("Invalid Header value: {name}"))?;
    Ok(())
}

pub fn run_page_script_with_headers(
    source: &str,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    fetch: ParserFetchContext,
    headers_json: &str,
    header_script: &str,
    commit: HeaderCommit,
) -> Result<PageScriptOutput, ParseError> {
    let rules = serde_json::from_str(headers_json).map_err(error)?;
    let mut context = page_script::create_context(runtime, dictionary, &fetch)?;
    context
        .get_data::<PageFetch>()
        .unwrap()
        .state
        .borrow_mut()
        .headers = HeaderConfig {
        rules,
        script: header_script.to_owned(),
        commit: Some(commit),
    };
    page_script::finish_page(&mut context, source)
}

fn error(value: impl ToString) -> ParseError {
    ParseError::new(
        PARSER_ERROR,
        format!("Header script: {}", value.to_string()),
    )
}
