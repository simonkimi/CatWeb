use crate::errors::ParseError;
use crate::frb_generated::RustOpaque;
use crate::models::runtime::{PageScriptOutput, ParserFetchContext, ParserRuntimeContext};
use crate::models::{
    result::{AutoCompleteResult, GalleryParserResult, ImageReaderResult, ListParserResult},
    selector::ParserConfig,
};
use flutter_rust_bridge::DartFnFuture;

struct TraceGuard;

impl Drop for TraceGuard {
    fn drop(&mut self) {
        crate::parser::set_trace(None);
    }
}

fn trace(label: &'static str) -> TraceGuard {
    crate::parser::set_trace(Some(label));
    TraceGuard
}

/// Parse an HTML, XML or JSON list. FRB runs this task off the Dart UI thread.
pub fn parse_list(
    html: String,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<ListParserResult, ParseError> {
    let _trace = trace("list");
    crate::parser::list_parser_with_dictionary(
        &html,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Parse an HTML, XML or JSON image reader, including all quality variants and metadata.
pub fn parse_reader(
    html: String,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<ImageReaderResult, ParseError> {
    let _trace = trace("reader");
    crate::parser::reader_parser_with_dictionary(
        &html,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Parse an HTML, XML or JSON gallery, including metadata, previews and comments.
pub fn parse_gallery(
    html: String,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<GalleryParserResult, ParseError> {
    let _trace = trace("gallery");
    crate::parser::gallery_parser_with_dictionary(
        &html,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Run a page script. The return value is the page JSON.
pub fn run_page_script(
    source: String,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
    fetch: Option<ParserFetchContext>,
) -> Result<PageScriptOutput, ParseError> {
    crate::parser::run_page_script(
        &source,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
        fetch.unwrap_or_default(),
    )
}

/// Parse HTML, XML or JSON autocomplete suggestions using the current selector schema.
pub fn parse_auto_complete(
    html: String,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<AutoCompleteResult, ParseError> {
    let _trace = trace("autocomplete");
    crate::parser::autocomplete_parser_with_dictionary(
        &html,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Compute incremental headers using the same host tools as page scripts.
pub fn run_header_script(
    source: String,
    url: String,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
    fetch: Option<ParserFetchContext>,
) -> Result<crate::models::runtime::HeaderScriptOutput, ParseError> {
    crate::parser::run_header_script(
        &source,
        &url,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|d| (**d).clone()),
        fetch.unwrap_or_default(),
    )
}

/// Page scripts can commit successful Header writes before sending each fetch.
pub fn run_page_script_with_headers(
    source: String,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
    fetch: Option<ParserFetchContext>,
    headers_json: String,
    header_script: String,
    on_header_commit: impl Fn(crate::models::runtime::ParserEnvironmentPatch) -> DartFnFuture<String>
    + Send
    + Sync
    + 'static,
) -> Result<PageScriptOutput, ParseError> {
    crate::parser::run_page_script_with_headers(
        &source,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|d| (**d).clone()),
        fetch.unwrap_or_default(),
        &headers_json,
        &header_script,
        std::sync::Arc::new(move |patch| {
            let error = flutter_rust_bridge::for_generated::futures::executor::block_on(
                on_header_commit(patch.clone()),
            );
            if error.is_empty() { Ok(()) } else { Err(error) }
        }),
    )
}
