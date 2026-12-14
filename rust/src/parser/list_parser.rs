use crate::api::dictionary::Dictionary;
use crate::errors::{PARSER_ERROR, ParseError};
use crate::models::runtime::ParserRuntimeContext;
use crate::models::{
    result::{ListParserResult, ListParserResultItem},
    selector::ParserConfig,
};

use super::{
    components::{extras, image, tags},
    document_context::{DocumentContext, with_document},
};

/// Parse an HTML or JSON list using the selector keys from the current site schema.
#[cfg(test)]
pub fn list_parser(html: &str, config: &ParserConfig) -> Result<ListParserResult, ParseError> {
    list_parser_with_runtime(html, config, ParserRuntimeContext::default())
}

#[cfg(test)]
pub fn list_parser_with_runtime(
    html: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
) -> Result<ListParserResult, ParseError> {
    list_parser_with_dictionary(
        &super::document_context::test_documents(html, config),
        config,
        runtime,
        None,
    )
}

pub fn list_parser_with_dictionary(
    html: &crate::models::selector::ParseDocuments,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
) -> Result<ListParserResult, ParseError> {
    let item = config
        .selectors
        .get("item")
        .ok_or_else(|| ParseError::new(PARSER_ERROR, "item: a node query is required"))?;
    if item.selector.trim().is_empty()
        && item.query_type != crate::models::selector::SelectorQueryType::This
    {
        return Err(ParseError::new(
            PARSER_ERROR,
            "item: a node query is required; use self, XPath . or JSONPath $ for a single item",
        ));
    }

    with_document!(html, config, runtime, dictionary, |context| parse(
        context, config
    ))
}

fn parse<C: DocumentContext>(
    mut context: C,
    config: &ParserConfig,
) -> Result<ListParserResult, ParseError> {
    let root = context.root();
    let mut result = ListParserResult {
        next_page: context.string(root, config.selectors.get("nextPage"), "nextPage"),
        page_count: context.integer(root, config.selectors.get("pageCount"), "pageCount"),
        total_count: context.integer(root, config.selectors.get("totalCount"), "totalCount"),
        count_per_page: context.integer(root, config.selectors.get("countPerPage"), "countPerPage"),
        is_success: context
            .string(root, config.selectors.get("success"), "success")
            .map(|_| true),
        fail_message: context.display_string(root, config.selectors.get("failure"), "failure"),
        ..ListParserResult::default()
    };
    result.envs = extras(&mut context, root, config);

    let nodes = context.nodes(root, config.selectors.get("item"), "item");
    result.items = context.map_parallel(nodes, |context, node, index| {
        let prefix = format!("items[{index}]");
        let mut item = ListParserResultItem {
            parent_data: context.fragment(
                node,
                config.selectors.get("parentData"),
                &format!("{prefix}.parentData"),
            ),
            title: context.display_string(
                node,
                config.selectors.get("title"),
                &format!("{prefix}.title"),
            ),
            subtitle: context.display_string(
                node,
                config.selectors.get("subtitle"),
                &format!("{prefix}.subtitle"),
            ),
            upload_time: context.display_string(
                node,
                config.selectors.get("uploadTime"),
                &format!("{prefix}.uploadTime"),
            ),
            language: context.display_string(
                node,
                config.selectors.get("language"),
                &format!("{prefix}.language"),
            ),
            id_code: context.string(
                node,
                config.selectors.get("idCode"),
                &format!("{prefix}.idCode"),
            ),
            paper: context.display_string(
                node,
                config.selectors.get("paper"),
                &format!("{prefix}.paper"),
            ),
            ..ListParserResultItem::default()
        };
        item.star = context.double(
            node,
            config.selectors.get("rating"),
            &format!("{prefix}.star"),
        );
        item.image_count = context.integer(
            node,
            config.selectors.get("imageCount"),
            &format!("{prefix}.imageCount"),
        );
        item.preview_image = image(context, node, config, &prefix, "preview");
        item.tags = tags(context, node, config, &prefix, "tag");
        item.badges = tags(context, node, config, &prefix, "badge");
        item
    });
    context.publish("items", serde_json::to_value(&result.items).unwrap());
    result = super::post_process::apply(&mut context, config, result)?;
    (result.errors, result.environment) = context.finish();
    Ok(result)
}

#[cfg(test)]
#[path = "list_parser_tests.rs"]
mod tests;
