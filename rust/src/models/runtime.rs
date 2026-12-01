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
    pub global: HashMap<String, ParserScalar>,
    pub local: HashMap<String, ParserScalar>,
    pub overrides: HashMap<String, ParserScalar>,
}

/// Only successful field writes and extras are included; null means a stored null.
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserEnvironmentPatch {
    pub global: HashMap<String, ParserScalar>,
    pub local: HashMap<String, ParserScalar>,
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
