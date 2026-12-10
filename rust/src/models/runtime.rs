use std::collections::HashMap;

use serde::{Deserialize, Serialize};

/// Scalar values supported by request variables and environment patches.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(tag = "type", content = "value", rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub enum ParserScalar {
    Null,
    Boolean(bool),
    Integer(i64),
    Number(f64),
    String(String),
}

/// Carried only in the parser snapshot, then removed before scripts can read variables.
pub(crate) const PARSER_DARK_KEY: &str = "\u{1}dark";

/// Request-time snapshots. Overrides contain inputs followed by pagination values.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserRuntimeContext {
    /// Parse an independent subtree instead of a complete HTML document.
    pub is_fragment: bool,
    pub global: HashMap<String, ParserScalar>,
    pub local: HashMap<String, ParserScalar>,
    pub overrides: HashMap<String, ParserScalar>,
}

/// Cookies and the page URL available to `$fetch` for one parse.
///
/// `allowed_domain` is a newline-separated list of exact hosts. A request is
/// allowed only when its host is one of them. An empty value does not restrict
/// the request host.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserFetchContext {
    pub page_url: String,
    pub allowed_domain: String,
    pub cookies: Vec<ParserCookie>,
}

/// One cookie from the site jar. `$fetch` does not write these back.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserCookie {
    pub name: String,
    pub value: String,
    pub domain: String,
    pub path: String,
    pub secure: bool,
    pub host_only: bool,
}

/// Only successful field writes and extras are included; null means a stored null.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserEnvironmentPatch {
    pub global: HashMap<String, ParserScalar>,
    pub local: HashMap<String, ParserScalar>,
}

/// JSON returned by a page script, plus variables the script asked to store.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct PageScriptOutput {
    pub json: String,
    pub environment: ParserEnvironmentPatch,
}

impl ParserRuntimeContext {
    pub(crate) fn take_dark(&mut self) -> bool {
        match self.global.remove(PARSER_DARK_KEY) {
            Some(ParserScalar::Boolean(value)) => value,
            _ => false,
        }
    }

    pub(crate) fn apply(&mut self, patch: &ParserEnvironmentPatch) {
        self.global.extend(patch.global.clone());
        self.local.extend(patch.local.clone());
    }
}

impl ParserEnvironmentPatch {
    pub(crate) fn extend(&mut self, patch: Self) {
        self.global.extend(patch.global);
        self.local.extend(patch.local);
    }
}
