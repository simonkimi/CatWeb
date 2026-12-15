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

/// The owner of a named variable. Namespace and lifetime are independent.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub enum VariableLifetime {
    #[default]
    #[serde(rename = "default")]
    Context,
    Scope,
    Global,
}

/// Request-time snapshots. Overrides contain inputs followed by pagination values.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserRuntimeContext {
    pub mirrors: HashMap<String, String>,
    /// Parse an independent subtree instead of a complete HTML document.
    pub is_fragment: bool,
    pub dark: bool,
    /// JSON object from the selected parent fragment, separate from scalar variables.
    pub parent_json: String,
    /// Namespaced keys (js:key / extra:key), owned by the site session.
    pub scope: HashMap<String, ParserScalar>,
    pub global: HashMap<String, ParserScalar>,
    pub local: HashMap<String, ParserScalar>,
    pub overrides: HashMap<String, ParserScalar>,
}

/// Cookies and the page URL available to `$fetch` and `$cookieStore` for one parse.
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
    /// Expiration status when the site's persisted cookies were read.
    #[serde(default)]
    pub expired: bool,
}

/// Only successful field writes and extras are included; null means a stored null.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserEnvironmentPatch {
    pub scope: HashMap<String, ParserScalar>,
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

impl ParserScalar {
    pub(crate) fn json(&self) -> serde_json::Value {
        match self {
            Self::Null => serde_json::Value::Null,
            Self::Boolean(value) => (*value).into(),
            Self::Integer(value) => (*value).into(),
            Self::Number(value) => serde_json::json!(value),
            Self::String(value) => value.clone().into(),
        }
    }
}

impl ParserRuntimeContext {
    pub(crate) fn normalize(&mut self) {
        self.mirrors = self
            .mirrors
            .drain()
            .map(|(id, origin)| (id.to_ascii_lowercase(), origin))
            .collect();
        for values in [
            &mut self.global,
            &mut self.scope,
            &mut self.local,
            &mut self.overrides,
        ] {
            *values = values
                .drain()
                .map(|(key, value)| (key.to_lowercase(), value))
                .collect();
        }
    }

    pub(crate) fn lifetime(&self, key: &str) -> VariableLifetime {
        if self.local.contains_key(key) {
            VariableLifetime::Context
        } else if self.scope.contains_key(key) {
            VariableLifetime::Scope
        } else if self.global.contains_key(key) {
            VariableLifetime::Global
        } else {
            VariableLifetime::Context
        }
    }

    pub(crate) fn read(&self, key: &str) -> Option<&ParserScalar> {
        self.local
            .get(key)
            .or_else(|| self.scope.get(key))
            .or_else(|| self.global.get(key))
    }

    pub(crate) fn apply(&mut self, patch: &ParserEnvironmentPatch) {
        for key in patch.keys() {
            self.global.remove(key);
            self.scope.remove(key);
            self.local.remove(key);
        }
        self.global.extend(patch.global.clone());
        self.scope.extend(patch.scope.clone());
        self.local.extend(patch.local.clone());
    }
}

impl ParserEnvironmentPatch {
    pub(crate) fn keys(&self) -> impl Iterator<Item = &String> {
        self.global
            .keys()
            .chain(self.scope.keys())
            .chain(self.local.keys())
    }

    pub(crate) fn write(&mut self, key: String, value: ParserScalar, lifetime: VariableLifetime) {
        self.global.remove(&key);
        self.scope.remove(&key);
        self.local.remove(&key);
        match lifetime {
            VariableLifetime::Context => &mut self.local,
            VariableLifetime::Scope => &mut self.scope,
            VariableLifetime::Global => &mut self.global,
        }
        .insert(key, value);
    }

    pub(crate) fn extend(&mut self, patch: Self) {
        for (lifetime, values) in [
            (VariableLifetime::Global, patch.global),
            (VariableLifetime::Scope, patch.scope),
            (VariableLifetime::Context, patch.local),
        ] {
            for (key, value) in values {
                self.write(key, value, lifetime);
            }
        }
    }
}

/// A request-local wire snapshot shared by Dio and Rust fetch.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub struct ProcessorRequest {
    pub url: String,
    pub method: String,
    pub headers: HashMap<String, String>,
    pub body: Vec<u8>,
    pub body_type: String,
    pub target: String,
    pub endpoint_id: Option<String>,
    pub source: Option<String>,
    pub image_variant: Option<String>,
    /// JSON object supplied by the caller, never shared mutable state.
    pub context_json: String,
    pub attempt: u32,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub struct ProcessorResponse {
    pub url: String,
    pub status: u16,
    pub headers: HashMap<String, String>,
    pub body: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct RequestProcessorOutput {
    pub request: ProcessorRequest,
    pub environment: ParserEnvironmentPatch,
}
