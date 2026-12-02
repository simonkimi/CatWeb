use std::collections::HashMap;
use std::sync::Arc;

use serde::Deserialize;

use crate::errors::{PARSER_ERROR, ParseError};
use crate::frb_generated::RustOpaque;

/// An independently owned JSON dictionary. Share it between page parses.
#[derive(Clone)]
#[flutter_rust_bridge::frb(opaque)]
pub struct TranslationDictionary {
    entries: Arc<HashMap<String, String>>,
}

#[derive(Deserialize)]
struct DictionaryFile {
    version: u64,
    entries: HashMap<String, String>,
}

pub fn open_translation_dictionary(
    path: String,
) -> Result<RustOpaque<crate::api::translation::TranslationDictionary>, ParseError> {
    let text = std::fs::read_to_string(&path)
        .map_err(|err| ParseError::new(PARSER_ERROR, format!("JSON: {err}")))?;
    let file: DictionaryFile = serde_json::from_str(&text)
        .map_err(|err| ParseError::new(PARSER_ERROR, format!("JSON: {err}")))?;
    if file.version != 1 {
        return Err(ParseError::new(
            PARSER_ERROR,
            format!("JSON: unsupported version {}", file.version),
        ));
    }
    let entries = file
        .entries
        .into_iter()
        .filter(|(_, value)| !value.trim().is_empty())
        .collect();
    Ok(RustOpaque::new(TranslationDictionary {
        entries: Arc::new(entries),
    }))
}

/// Number of entries stored in the JSON dictionary.
pub fn translation_dictionary_entry_count(
    dictionary: RustOpaque<crate::api::translation::TranslationDictionary>,
) -> u64 {
    dictionary.entry_count()
}

impl TranslationDictionary {
    /// Number of entries stored in the JSON dictionary.
    #[flutter_rust_bridge::frb(ignore)]
    pub fn entry_count(&self) -> u64 {
        self.entries.len() as u64
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn lookup(&self, key: &str) -> Result<Option<String>, String> {
        Ok(self.entries.get(key).cloned())
    }
}
