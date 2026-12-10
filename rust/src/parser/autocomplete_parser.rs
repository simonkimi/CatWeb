use super::document_context::{DocumentContext, with_document};
use crate::{
    api::dictionary::Dictionary,
    errors::{PARSER_ERROR, ParseError},
    models::{
        result::{AutoCompleteResult, AutoCompleteResultItem},
        runtime::ParserRuntimeContext,
        selector::ParserConfig,
    },
};

pub fn autocomplete_parser(
    content: &str,
    config: &ParserConfig,
) -> Result<AutoCompleteResult, ParseError> {
    autocomplete_parser_with_runtime(content, config, ParserRuntimeContext::default())
}

pub fn autocomplete_parser_with_runtime(
    content: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
) -> Result<AutoCompleteResult, ParseError> {
    autocomplete_parser_with_dictionary(content, config, runtime, None)
}

pub fn autocomplete_parser_with_dictionary(
    content: &str,
    config: &ParserConfig,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
) -> Result<AutoCompleteResult, ParseError> {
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
    with_document!(content, config, runtime, dictionary, |context| parse(
        context, config
    ))
}

fn parse<C: DocumentContext>(
    mut context: C,
    config: &ParserConfig,
) -> Result<AutoCompleteResult, ParseError> {
    let root = context.root();
    let mut result = AutoCompleteResult {
        is_success: context
            .string(root, config.selectors.get("success"), "success")
            .map(|_| true),
        fail_message: context.display_string(root, config.selectors.get("failure"), "failure"),
        ..Default::default()
    };
    result.envs = super::components::extras(&mut context, root, config);
    let nodes = context.nodes(root, config.selectors.get("item"), "item");
    // Suggestions run in order so successful variable writes reach the next item.
    for (index, node) in nodes.into_iter().enumerate() {
        let mut field = |key: &str| {
            context.string(
                node,
                config.selectors.get(key),
                &format!("items[{index}].{key}"),
            )
        };
        result.items.push(AutoCompleteResultItem {
            title: field("title"),
            subtitle: field("subtitle"),
            complete: field("complete"),
        });
    }
    (result.errors, result.environment) = context.finish();
    Ok(result)
}

#[cfg(test)]
#[path = "autocomplete_parser_tests.rs"]
mod tests;
