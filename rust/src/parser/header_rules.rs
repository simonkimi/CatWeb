use boa_engine::{Context, JsString, js_string, object::builtins::JsRegExp};
use reqwest::header::{HeaderName, HeaderValue};
use serde::Deserialize;
#[derive(Clone, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub(super) struct DomainValueRule {
    mode: String,
    pattern: String,
    value: String,
}

impl Default for DomainValueRule {
    fn default() -> Self {
        Self {
            mode: "regex".into(),
            pattern: String::new(),
            value: String::new(),
        }
    }
}

pub(super) fn fixed(
    rules: &[DomainValueRule],
    host: &str,
    context: &mut Context,
) -> Result<Vec<(String, String)>, String> {
    let mut headers = Vec::new();
    for rule in rules {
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

pub(super) fn validate_header(name: &str, value: &str) -> Result<(), String> {
    HeaderName::from_bytes(name.as_bytes()).map_err(|_| format!("Invalid Header name: {name}"))?;
    HeaderValue::from_str(value).map_err(|_| format!("Invalid Header value: {name}"))?;
    Ok(())
}
