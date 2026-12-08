use super::{context::HtmlContext, json_context::JsonContext};
use crate::{
    api::dictionary::Dictionary,
    errors::{PARSER_ERROR, ParseError},
    models::{
        result::{AutoCompleteResult, AutoCompleteResultItem, EnvResult},
        runtime::ParserRuntimeContext,
        selector::{ParserConfig, SelectorQueryType},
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
    if item.selector.trim().is_empty() && item.query_type != SelectorQueryType::This {
        return Err(ParseError::new(
            PARSER_ERROR,
            "item: a node query is required; use self for a single item",
        ));
    }
    let content = content.trim_start();
    if content.starts_with(['{', '[']) {
        let root = serde_json::from_str(content)
            .map_err(|error| ParseError::new(PARSER_ERROR, format!("invalid JSON: {error}")))?;
        let mut context = JsonContext::new(runtime, dictionary)?;
        let mut result = AutoCompleteResult {
            is_success: context
                .field(&root, config.selectors.get("success"), "success", false)
                .map(|_| true),
            fail_message: context.field(&root, config.selectors.get("failure"), "failure", true),
            ..Default::default()
        };
        for (index, extra) in config.extras.iter().enumerate() {
            let value = context
                .field(
                    &root,
                    Some(&extra.selector),
                    &format!("extras[{index}].{}", extra.id),
                    false,
                )
                .map(|value| value.raw_value);
            context.record_extra(&extra.id, extra.persistent, &value);
            result.envs.push(EnvResult {
                id: extra.id.clone(),
                global: extra.persistent,
                value,
            });
        }
        let nodes = context.nodes(&root, item, "item");
        for (index, node) in nodes.into_iter().enumerate() {
            let mut field = |key: &str| {
                context
                    .field(
                        node,
                        config.selectors.get(key),
                        &format!("items[{index}].{key}"),
                        false,
                    )
                    .map(|value| value.raw_value)
            };
            result.items.push(AutoCompleteResultItem {
                title: field("title"),
                subtitle: field("subtitle"),
                complete: field("complete"),
            });
        }
        result.environment = context.environment;
        result.errors = context.errors;
        Ok(result)
    } else {
        let mut context = HtmlContext::with_dictionary(content, runtime, dictionary)?;
        let root = context.root;
        let mut result = AutoCompleteResult {
            is_success: context
                .string(root, config.selectors.get("success"), "success")
                .map(|_| true),
            fail_message: context.display_string(root, config.selectors.get("failure"), "failure"),
            ..Default::default()
        };
        result.envs = super::components::extras(&mut context, root, config);
        let nodes = context.nodes(root, Some(item), "item");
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
        context.log_timing();
        result.environment = context.environment;
        result.errors = context.errors;
        Ok(result)
    }
}

#[cfg(test)]
#[path = "autocomplete_parser_tests.rs"]
mod tests;
