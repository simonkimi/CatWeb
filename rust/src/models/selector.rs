use std::collections::HashMap;

use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum SelectorQueryType {
    #[serde(rename = "self")]
    This,
    #[default]
    Css,
    Xpath,
    JsonPath,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum SelectorFunctionType {
    #[default]
    Text,
    Attribute,
    Raw,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(tag = "type", rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub enum SelectorScript {
    #[default]
    Output,
    Replace {
        #[serde(default)]
        values: HashMap<String, String>,
    },
    JavaScript {
        #[serde(default)]
        source: String,
    },
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct SelectorRule {
    pub selector: String,
    pub query_type: SelectorQueryType,
    pub function: SelectorFunctionType,
    pub parameter: String,
    pub regex: String,
    pub replace: String,
    #[serde(default)]
    pub script: SelectorScript,
    pub default_value: String,
    pub enable_translate: bool,
    pub translate_key: Option<String>,
}

impl SelectorRule {
    /// An editor placeholder has no extraction or transformation configured.
    pub(crate) fn is_placeholder(&self) -> bool {
        self.selector.trim().is_empty()
            && matches!(
                self.query_type,
                SelectorQueryType::Css | SelectorQueryType::Xpath
            )
            && self.function == SelectorFunctionType::Text
            && self.parameter.is_empty()
            && self.regex.is_empty()
            && self.default_value.is_empty()
            && matches!(self.script, SelectorScript::Output)
            && !self.enable_translate
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ExtraSelectorRule {
    pub id: String,
    #[serde(default)]
    pub persistent: bool,
    #[serde(default)]
    pub selector: SelectorRule,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserConfig {
    pub selectors: HashMap<String, SelectorRule>,
    pub extras: Vec<ExtraSelectorRule>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[allow(dead_code)]
pub enum EndpointKind {
    List,
    Gallery,
    Reader,
    Autocomplete,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[allow(dead_code)]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserRule {
    id: String,
    name: String,
    kind: EndpointKind,
    config: ParserConfig,
}

impl ParserConfig {
    pub(crate) fn validate_translation(&self) -> Result<(), crate::errors::ParseError> {
        for (path, rule) in self.selectors.iter().filter(|(key, _)| {
            matches!(
                key.as_str(),
                "tag.text"
                    | "tag.category"
                    | "badge.text"
                    | "badge.category"
                    | "failure"
                    | "language"
            )
        }) {
            if let Some(key) = rule
                .translate_key
                .as_deref()
                .filter(|key| !key.trim().is_empty())
                && !key.contains("${0}")
            {
                return Err(crate::errors::ParseError::new(
                    crate::errors::PARSER_ERROR,
                    format!("{path}: translateKey must contain ${{0}}"),
                ));
            }
        }
        Ok(())
    }
}
