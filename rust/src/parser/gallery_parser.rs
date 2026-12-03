use crate::api::dictionary::Dictionary;
use crate::errors::ParseError;
use crate::models::runtime::{ParserFetchContext, ParserRuntimeContext};
use crate::models::{
    result::{GalleryParserResult, GalleryPreviewItem},
    selector::ParserConfig,
};

use super::{
    components::{comments, extras, image, tags},
    context::HtmlContext,
};

/// Parse gallery metadata and ordered preview/comment collections from one HTML document.
pub fn gallery_parser(
    html: &str,
    config: &ParserConfig,
) -> Result<GalleryParserResult, ParseError> {
    gallery_parser_with_runtime(html, config, ParserRuntimeContext::default())
}

pub fn gallery_parser_with_runtime(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
) -> Result<GalleryParserResult, ParseError> {
    gallery_parser_with_dictionary(html, config, runtime, None)
}

pub fn gallery_parser_with_dictionary(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
) -> Result<GalleryParserResult, ParseError> {
    gallery_parser_with_fetch(html, config, runtime, dictionary, None)
}

pub fn gallery_parser_with_fetch(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    fetch: Option<ParserFetchContext>,
) -> Result<GalleryParserResult, ParseError> {
    let mut context = HtmlContext::with_fetch(html, runtime, dictionary, fetch)?;
    let root = context.root;
    let mut result = GalleryParserResult {
        title: context.display_string(root, config.selectors.get("title"), "title"),
        subtitle: context.display_string(root, config.selectors.get("subtitle"), "subtitle"),
        language: context.display_string(root, config.selectors.get("language"), "language"),
        upload_time: context.display_string(root, config.selectors.get("uploadTime"), "uploadTime"),
        description: context.display_string(
            root,
            config.selectors.get("description"),
            "description",
        ),
        next_page: context.string(root, config.selectors.get("nextPage"), "nextPage"),
        is_success: context
            .string(root, config.selectors.get("success"), "success")
            .map(|_| true),
        fail_message: context.display_string(root, config.selectors.get("failure"), "failure"),
        ..GalleryParserResult::default()
    };
    result.star = context.double(root, config.selectors.get("rating"), "rating");
    result.image_count = context.integer(root, config.selectors.get("imageCount"), "imageCount");
    result.page_count = context.integer(root, config.selectors.get("pageCount"), "pageCount");
    result.count_per_page =
        context.integer(root, config.selectors.get("countPerPage"), "countPerPage");
    result.cover_image = image(&mut context, root, config, "", "cover");
    result.tags = tags(&mut context, root, config, "", "tag");
    result.badges = tags(&mut context, root, config, "", "badge");
    result.envs = extras(&mut context, root, config);

    let nodes = context.nodes(root, config.selectors.get("thumbnail"), "thumbnail");
    result.previews = context.map_parallel(nodes, |context, node, index| {
        let prefix = format!("previews[{index}]");
        GalleryPreviewItem {
            preview_image: image(context, node, config, &prefix, "thumbnail"),
            target: context.string(
                node,
                config.selectors.get("thumbnail.target"),
                &format!("{prefix}.target"),
            ),
        }
    });
    result.comments = comments(&mut context, root, config);
    context.log_timing();
    result.environment = context.environment;
    result.errors = context.errors;
    Ok(result)
}

#[cfg(test)]
#[path = "gallery_parser_tests.rs"]
mod tests;
