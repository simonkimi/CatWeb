use crate::api::dictionary::Dictionary;
use crate::errors::ParseError;
use crate::models::runtime::ParserRuntimeContext;
use crate::models::{result::ImageReaderResult, selector::ParserConfig};

use super::{
    components::{comments, extras, image, tags},
    document_context::{DocumentContext, with_document},
};

/// Extract one reader page; optional field failures remain in the result diagnostics.
#[cfg(test)]
pub fn reader_parser(html: &str, config: &ParserConfig) -> Result<ImageReaderResult, ParseError> {
    reader_parser_with_runtime(html, config, ParserRuntimeContext::default())
}

#[cfg(test)]
pub fn reader_parser_with_runtime(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
) -> Result<ImageReaderResult, ParseError> {
    reader_parser_with_dictionary(
        &super::document_context::test_documents(html, config),
        config,
        runtime,
        None,
    )
}

pub fn reader_parser_with_dictionary(
    html: &crate::models::selector::ParseDocuments,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
) -> Result<ImageReaderResult, ParseError> {
    with_document!(html, config, runtime, dictionary, |context| parse(
        context, config
    ))
}

fn parse<C: DocumentContext>(
    mut context: C,
    config: &ParserConfig,
) -> Result<ImageReaderResult, ParseError> {
    let root = context.root();
    let mut result = ImageReaderResult {
        upload_time: context.display_string(root, config.selectors.get("uploadTime"), "uploadTime"),
        source: context.display_string(root, config.selectors.get("source"), "source"),
        rating: context.display_string(root, config.selectors.get("rating"), "rating"),
        is_success: context
            .string(root, config.selectors.get("success"), "success")
            .map(|_| true),
        fail_message: context.display_string(root, config.selectors.get("failure"), "failure"),
        ..ImageReaderResult::default()
    };
    result.score = context.double(root, config.selectors.get("score"), "score");
    result.image = image(&mut context, root, config, "", "image");
    result.larger_image = image(&mut context, root, config, "", "largerImage");
    result.raw_image = image(&mut context, root, config, "", "rawImage");
    result.tags = tags(&mut context, root, config, "", "tag");
    result.badges = tags(&mut context, root, config, "", "badge");
    result.comments = comments(&mut context, root, config);
    result.envs = extras(&mut context, root, config);
    result = super::post_process::apply(&mut context, config, result)?;
    (result.errors, result.environment) = context.finish();
    Ok(result)
}

#[cfg(test)]
#[path = "reader_parser_tests.rs"]
mod tests;
