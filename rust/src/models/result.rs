use serde::{Deserialize, Serialize};

use super::runtime::ParserEnvironmentPatch;
use super::selector::DocumentFragment;
use super::string_result::StringResult;
use crate::errors::ParseError;

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ImageResult {
    pub url: Option<String>,
    pub transformer_id: Option<String>,
    pub cache_key: Option<String>,
    #[serde(
        default,
        serialize_with = "serialize_processing_context",
        deserialize_with = "deserialize_processing_context"
    )]
    pub processing_context: Option<String>,
    pub width: Option<f64>,
    pub height: Option<f64>,
    pub x: Option<f64>,
    pub y: Option<f64>,
}

#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct TagResult {
    pub text: Option<StringResult>,
    pub color: Option<String>,
    pub category: Option<StringResult>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct EnvResult {
    pub id: String,
    pub lifetime: super::runtime::VariableLifetime,
    pub value: Option<String>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ListParserResultItem {
    pub parent_data: Option<DocumentFragment>,
    pub title: Option<StringResult>,
    pub subtitle: Option<StringResult>,
    pub upload_time: Option<StringResult>,
    pub star: Option<f64>,
    pub image_count: Option<i64>,
    pub preview_image: Option<ImageResult>,
    pub badges: Vec<TagResult>,
    pub tags: Vec<TagResult>,
    pub language: Option<StringResult>,
    pub id_code: Option<String>,
    pub paper: Option<StringResult>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ListParserResult {
    pub items: Vec<ListParserResultItem>,
    pub next_page: Option<String>,
    pub is_success: Option<bool>,
    pub fail_message: Option<StringResult>,
    pub envs: Vec<EnvResult>,
    #[serde(default)]
    pub environment: ParserEnvironmentPatch,
    pub errors: Vec<ParseError>,
    pub page_count: Option<i64>,
    pub total_count: Option<i64>,
    pub count_per_page: Option<i64>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct CommentResult {
    pub username: Option<StringResult>,
    pub content: Option<StringResult>,
    pub time: Option<StringResult>,
    pub score: Option<StringResult>,
    pub avatar: Option<ImageResult>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct GalleryPreviewItem {
    pub parent_data: Option<DocumentFragment>,
    pub preview_image: Option<ImageResult>,
    pub target: Option<String>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct GalleryGroupItem {
    pub parent_data: Option<DocumentFragment>,
    pub title: Option<StringResult>,
    pub image_count: Option<i64>,
    pub preview_image: Option<ImageResult>,
    pub target: Option<String>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct ImageReaderResult {
    pub image: Option<ImageResult>,
    pub larger_image: Option<ImageResult>,
    pub raw_image: Option<ImageResult>,
    pub upload_time: Option<StringResult>,
    pub source: Option<StringResult>,
    pub rating: Option<StringResult>,
    pub score: Option<f64>,
    pub badges: Vec<TagResult>,
    pub tags: Vec<TagResult>,
    pub comments: Vec<CommentResult>,
    pub is_success: Option<bool>,
    pub fail_message: Option<StringResult>,
    pub envs: Vec<EnvResult>,
    #[serde(default)]
    pub environment: ParserEnvironmentPatch,
    pub errors: Vec<ParseError>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct GalleryParserResult {
    pub title: Option<StringResult>,
    pub subtitle: Option<StringResult>,
    pub language: Option<StringResult>,
    pub upload_time: Option<StringResult>,
    pub description: Option<StringResult>,
    pub star: Option<f64>,
    pub image_count: Option<i64>,
    pub page_count: Option<i64>,
    pub count_per_page: Option<i64>,
    pub cover_image: Option<ImageResult>,
    pub previews: Vec<GalleryPreviewItem>,
    #[serde(default)]
    pub groups: Vec<GalleryGroupItem>,
    pub tags: Vec<TagResult>,
    pub badges: Vec<TagResult>,
    pub comments: Vec<CommentResult>,
    pub next_page: Option<String>,
    pub is_success: Option<bool>,
    pub fail_message: Option<StringResult>,
    pub envs: Vec<EnvResult>,
    #[serde(default)]
    pub environment: ParserEnvironmentPatch,
    pub errors: Vec<ParseError>,
}

#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct AutoCompleteResultItem {
    pub title: Option<String>,
    pub subtitle: Option<String>,
    pub complete: Option<String>,
}

#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct AutoCompleteResult {
    pub items: Vec<AutoCompleteResultItem>,
    pub is_success: Option<bool>,
    pub fail_message: Option<StringResult>,
    pub envs: Vec<EnvResult>,
    #[serde(default)]
    pub environment: ParserEnvironmentPatch,
    pub errors: Vec<ParseError>,
}

fn serialize_processing_context<S: serde::Serializer>(
    value: &Option<String>,
    serializer: S,
) -> Result<S::Ok, S::Error> {
    use serde::Serialize;
    let json = value
        .as_ref()
        .map(|v| serde_json::from_str::<serde_json::Value>(v).map_err(serde::ser::Error::custom))
        .transpose()?;
    json.serialize(serializer)
}
fn deserialize_processing_context<'de, D: serde::Deserializer<'de>>(
    deserializer: D,
) -> Result<Option<String>, D::Error> {
    let value = Option::<serde_json::Value>::deserialize(deserializer)?;
    value
        .map(|v| {
            if v.is_object() {
                Ok(v.to_string())
            } else {
                Err(serde::de::Error::custom(
                    "processingContext must be an object",
                ))
            }
        })
        .transpose()
}
