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
    documents: crate::models::selector::ParseDocuments,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<ListParserResult, ParseError> {
    let _trace = trace("list");
    crate::parser::list_parser_with_dictionary(
        &documents,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Parse an HTML, XML or JSON image reader, including all quality variants and metadata.
pub fn parse_reader(
    documents: crate::models::selector::ParseDocuments,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<ImageReaderResult, ParseError> {
    let _trace = trace("reader");
    crate::parser::reader_parser_with_dictionary(
        &documents,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Parse an HTML, XML or JSON gallery, including metadata, previews and comments.
pub fn parse_gallery(
    documents: crate::models::selector::ParseDocuments,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<GalleryParserResult, ParseError> {
    let _trace = trace("gallery");
    crate::parser::gallery_parser_with_dictionary(
        &documents,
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
    documents: crate::models::selector::ParseDocuments,
    config: ParserConfig,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
) -> Result<AutoCompleteResult, ParseError> {
    let _trace = trace("autocomplete");
    crate::parser::autocomplete_parser_with_dictionary(
        &documents,
        &config,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|dictionary| (**dictionary).clone()),
    )
}

/// Transform a request before it reaches the transport.
pub fn run_request_processor(
    source: String,
    request: crate::models::runtime::ProcessorRequest,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
    fetch: Option<ParserFetchContext>,
) -> Result<crate::models::runtime::RequestProcessorOutput, ParseError> {
    crate::parser::run_request_processor(
        &source,
        request,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|d| (**d).clone()),
        fetch.unwrap_or_default(),
    )
}
/// Transform response bytes before document or image decoding.
pub fn run_response_processor(
    source: String,
    request: crate::models::runtime::ProcessorRequest,
    response: crate::models::runtime::ProcessorResponse,
) -> Result<crate::models::runtime::ProcessorResponse, ParseError> {
    crate::parser::run_response_processor(&source, request, response)
}
/// Page fetches use the same processors and commit successful request variables.
pub fn run_page_script_with_processors(
    source: String,
    runtime: Option<ParserRuntimeContext>,
    dictionary: Option<RustOpaque<crate::api::dictionary::Dictionary>>,
    fetch: Option<ParserFetchContext>,
    options_json: String,
    endpoint_id: String,
    on_request_commit: impl Fn(crate::models::runtime::ParserEnvironmentPatch) -> DartFnFuture<String>
    + Send
    + Sync
    + 'static,
) -> Result<PageScriptOutput, ParseError> {
    crate::parser::run_page_script_with_processors(
        &source,
        runtime.unwrap_or_default(),
        dictionary.as_ref().map(|d| (**d).clone()),
        fetch.unwrap_or_default(),
        &options_json,
        endpoint_id,
        std::sync::Arc::new(move |patch| {
            let error = flutter_rust_bridge::for_generated::futures::executor::block_on(
                on_request_commit(patch.clone()),
            );
            if error.is_empty() { Ok(()) } else { Err(error) }
        }),
    )
}

/// Returns lossless PNG bytes, or None to keep the original encoded image.
pub fn run_image_transformer(
    source: String,
    bytes: Vec<u8>,
    url: String,
    variant: String,
    context_json: String,
) -> Result<Option<Vec<u8>>, ParseError> {
    crate::parser::image_transform::run(&source, &bytes, &url, &variant, &context_json).map_err(
        |e| {
            ParseError::new(
                crate::errors::CONVERTER_ERROR,
                format!("imageTransformer: {e}"),
            )
        },
    )
}
