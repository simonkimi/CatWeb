use std::sync::Arc;

use mdictlib::{ChecksumPolicy, Limits, MdxFile, OpenOptions};
use xmloxide::{Document, NodeId, html5::parse_html5, tree::NodeKind};

use crate::errors::{PARSER_ERROR, ParseError};
use crate::frb_generated::RustOpaque;

/// An independently owned, file-backed dictionary. Share it between page parses.
#[derive(Clone)]
#[flutter_rust_bridge::frb(opaque)]
pub struct TranslationDictionary {
    file: Arc<MdxFile>,
}

pub fn open_translation_dictionary(
    path: String,
) -> Result<RustOpaque<crate::api::translation::TranslationDictionary>, ParseError> {
    let limits = Limits::new()
        .with_working_memory_bytes(128 * 1024 * 1024)
        .with_locator_bytes(64 * 1024 * 1024)
        .with_decompressed_block_bytes(16 * 1024 * 1024)
        .with_compressed_block_bytes(16 * 1024 * 1024)
        .with_materialized_record_bytes(1024 * 1024);
    let options = OpenOptions::new()
        .with_limits(limits)
        .with_checksum_policy(ChecksumPolicy::Verify);
    let file = MdxFile::open_with_options(path, &options)
        .map_err(|err| ParseError::new(PARSER_ERROR, format!("MDX: {err}")))?;
    Ok(RustOpaque::new(TranslationDictionary {
        file: Arc::new(file),
    }))
}

/// Number of physical entries declared by the MDX dictionary.
pub fn translation_dictionary_entry_count(
    dictionary: RustOpaque<crate::api::translation::TranslationDictionary>,
) -> u64 {
    dictionary.entry_count()
}

impl TranslationDictionary {
    /// Number of physical entries declared by the MDX dictionary.
    #[flutter_rust_bridge::frb(ignore)]
    pub fn entry_count(&self) -> u64 {
        self.file.len()
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn lookup(&self, key: &str) -> Result<Option<String>, String> {
        let Some(entry) = self.file.lookup(key).map_err(|err| err.to_string())? else {
            return Ok(None);
        };
        let text = entry.text().trim_end_matches('\0').trim();
        if text.starts_with("@@@LINK=") {
            return Ok(None);
        }
        let is_html = self
            .file
            .header()
            .format()
            .is_some_and(|format| format.eq_ignore_ascii_case("html"));
        plain_text(text, is_html).map(|text| (!text.trim().is_empty()).then_some(text))
    }
}

fn plain_text(text: &str, is_html: bool) -> Result<String, String> {
    // Escaping '<' preserves literal markup in dictionaries declaring plain text.
    // The HTML parser decodes entities once, including those from the EH writer.
    let source = if is_html {
        text.to_owned()
    } else {
        text.replace('<', "&lt;")
    };
    let doc = parse_html5(&format!("<body>{source}</body>")).map_err(|err| err.to_string())?;
    let mut output = String::new();
    if let Some(root) = doc.root_element() {
        collect_text(&doc, root, &mut output);
    }
    Ok(output.trim().to_owned())
}

fn collect_text(doc: &Document, root: NodeId, output: &mut String) {
    // An explicit stack also handles deeply nested imported HTML without recursion.
    let mut stack = vec![(root, false)];
    while let Some((node, closing)) = stack.pop() {
        match &doc.node(node).kind {
            NodeKind::Text { content } | NodeKind::CData { content } => output.push_str(content),
            NodeKind::Element { name, .. } => {
                if matches!(name.as_str(), "script" | "style" | "head" | "template") {
                    continue;
                }
                let block = matches!(
                    name.as_str(),
                    "br" | "p"
                        | "div"
                        | "li"
                        | "tr"
                        | "h1"
                        | "h2"
                        | "h3"
                        | "section"
                        | "blockquote"
                        | "hr"
                );
                if block && !output.is_empty() && !output.ends_with('\n') {
                    output.push('\n');
                }
                if !closing {
                    if block {
                        stack.push((node, true));
                    }
                    let children: Vec<_> = doc.children(node).collect();
                    stack.extend(children.into_iter().rev().map(|child| (child, false)));
                }
            }
            _ => {}
        }
    }
}
