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
    pub source: Option<String>,
    pub selector: String,
    pub query_type: SelectorQueryType,
    pub function: SelectorFunctionType,
    pub parameter: String,
    pub regex: String,
    pub replace: String,
    #[serde(default)]
    pub script: SelectorScript,
    pub default_value: String,
}

impl ParserConfig {
    pub(crate) fn has_scripts(&self) -> bool {
        self.selectors
            .values()
            .chain(self.extras.iter().map(|extra| &extra.selector))
            .any(|rule| matches!(rule.script, SelectorScript::JavaScript { .. }))
    }
}

impl SelectorRule {
    /// An editor placeholder has no extraction or transformation configured.
    pub(crate) fn is_placeholder(&self) -> bool {
        self.query_type != SelectorQueryType::This
            && self.selector.trim().is_empty()
            && self.function == SelectorFunctionType::Text
            && self.parameter.is_empty()
            && self.regex.is_empty()
            && self.default_value.is_empty()
            && matches!(self.script, SelectorScript::Output)
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ExtraSelectorRule {
    pub id: String,
    #[serde(default)]
    pub lifetime: super::runtime::VariableLifetime,
    #[serde(default)]
    pub selector: SelectorRule,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ParserConfig {
    pub format: DocumentFormat,
    pub image_transforms: HashMap<String, String>,
    pub selectors: HashMap<String, SelectorRule>,
    pub extras: Vec<ExtraSelectorRule>,
    pub post_process_script: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub enum DocumentFormat {
    #[default]
    Html,
    Xml,
    Json,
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

/// An independent serialized node; no parent document or native handle is retained.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct DocumentFragment {
    pub format: DocumentFormat,
    pub content: String,
}

#[derive(Debug, Clone)]
pub struct ParseDocuments {
    pub main: DocumentFragment,
    pub additional: HashMap<String, NamedDocument>,
}

#[derive(Debug, Clone)]
pub struct NamedDocument {
    pub format: DocumentFormat,
    pub is_required: bool,
    pub content: Option<String>,
    pub error: Option<String>,
}
