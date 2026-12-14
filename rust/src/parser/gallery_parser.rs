use crate::api::dictionary::Dictionary;
use crate::errors::ParseError;
use crate::models::runtime::ParserRuntimeContext;
use crate::models::{
    result::{GalleryGroupItem, GalleryParserResult, GalleryPreviewItem},
    selector::ParserConfig,
};

use super::{
    components::{comments, extras, image, tags},
    document_context::{DocumentContext, with_document},
};

/// Parse gallery metadata and ordered preview/comment collections from one HTML or JSON document.
#[cfg(test)]
pub fn gallery_parser(
    html: &str,
    config: &ParserConfig,
) -> Result<GalleryParserResult, ParseError> {
    gallery_parser_with_runtime(html, config, ParserRuntimeContext::default())
}

#[cfg(test)]
pub fn gallery_parser_with_runtime(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
) -> Result<GalleryParserResult, ParseError> {
    gallery_parser_with_dictionary(
        &super::document_context::test_documents(html, config),
        config,
        runtime,
        None,
    )
}

pub fn gallery_parser_with_dictionary(
    html: &crate::models::selector::ParseDocuments,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
) -> Result<GalleryParserResult, ParseError> {
    with_document!(html, config, runtime, dictionary, |context| parse(
        context, config
    ))
}

fn parse<C: DocumentContext>(
    mut context: C,
    config: &ParserConfig,
) -> Result<GalleryParserResult, ParseError> {
    let root = context.root();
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
    result.star = context.double(root, config.selectors.get("rating"), "star");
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
            parent_data: context.fragment(
                node,
                config.selectors.get("thumbnail.parentData"),
                &format!("{prefix}.parentData"),
            ),
            preview_image: image(context, node, config, &prefix, "thumbnail"),
            target: context.string(
                node,
                config.selectors.get("thumbnail.target"),
                &format!("{prefix}.target"),
            ),
        }
    });
    context.publish("previews", serde_json::to_value(&result.previews).unwrap());

    let group_nodes = context.nodes(root, config.selectors.get("group"), "group");
    result.groups = context.map_parallel(group_nodes, |context, node, index| {
        let prefix = format!("groups[{index}]");
        GalleryGroupItem {
            parent_data: context.fragment(
                node,
                config.selectors.get("group.parentData"),
                &format!("{prefix}.parentData"),
            ),
            title: context.display_string(
                node,
                config.selectors.get("group.title"),
                &format!("{prefix}.title"),
            ),
            image_count: context.integer(
                node,
                config.selectors.get("group.imageCount"),
                &format!("{prefix}.imageCount"),
            ),
            preview_image: image(context, node, config, &prefix, "group"),
            target: context.string(
                node,
                config.selectors.get("group.target"),
                &format!("{prefix}.target"),
            ),
        }
    });
    context.publish("groups", serde_json::to_value(&result.groups).unwrap());
    result.comments = comments(&mut context, root, config);
    result = super::post_process::apply(&mut context, config, result)?;
    (result.errors, result.environment) = context.finish();
    Ok(result)
}

#[cfg(test)]
#[path = "gallery_parser_tests.rs"]
mod tests;
