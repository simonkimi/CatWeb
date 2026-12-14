use super::document_context::DocumentContext;
use crate::models::{
    result::{CommentResult, EnvResult, ImageResult, TagResult},
    selector::{ParserConfig, SelectorQueryType, SelectorRule},
};

fn field_path(prefix: &str, key: &str) -> String {
    if prefix.is_empty() {
        key.to_string()
    } else {
        format!("{prefix}.{key}")
    }
}

pub(super) fn extras<C: DocumentContext>(
    context: &mut C,
    root: C::Node,
    config: &ParserConfig,
) -> Vec<EnvResult> {
    config
        .extras
        .iter()
        .enumerate()
        .map(|(index, extra)| {
            let value = context.string(
                root,
                Some(&extra.selector),
                &format!("extras[{index}].{}", extra.id),
            );
            // A missing local source must not resurrect a previous page's extra.
            if value.is_none()
                && extra.selector.source.is_some()
                && extra.lifetime == crate::models::runtime::VariableLifetime::Context
            {
                let mut patch = crate::models::runtime::ParserEnvironmentPatch::default();
                patch.write(
                    format!("extra:{}", extra.id.to_lowercase()),
                    crate::models::runtime::ParserScalar::Null,
                    extra.lifetime,
                );
                context.apply_environment(patch);
            } else {
                context.record_extra(&extra.id, extra.lifetime, &value);
            }
            EnvResult {
                id: extra.id.clone(),
                lifetime: extra.lifetime,
                value,
            }
        })
        .collect()
}

pub(super) fn image<C: DocumentContext>(
    context: &mut C,
    node: C::Node,
    config: &ParserConfig,
    prefix: &str,
    key: &str,
) -> Option<ImageResult> {
    let keys = [
        "url",
        "cacheKey",
        "width",
        "height",
        "x",
        "y",
        "processingContext",
    ]
    .map(|field| format!("{key}.{field}"));
    if !keys.iter().any(|key| {
        config
            .selectors
            .get(key)
            .is_some_and(|rule| !rule.is_placeholder())
    }) {
        return None;
    }
    let processing_context = context.string(
        node,
        config.selectors.get(&keys[6]),
        &field_path(prefix, &keys[6]),
    );
    let processing_context = processing_context
        .map(|raw| {
            serde_json::from_str::<serde_json::Value>(&raw).and_then(|v| {
                if v.is_object() {
                    Ok(v.to_string())
                } else {
                    Err(serde::de::Error::custom(
                        "processingContext must be a JSON object",
                    ))
                }
            })
        })
        .transpose();
    // Invalid metadata must not become a usable image with missing decryption inputs.
    let processing_context = match processing_context {
        Ok(value) => value,
        Err(error) => {
            context.record_error(crate::errors::ParseError::new(
                crate::errors::PARSER_ERROR,
                format!("{}: {error}", field_path(prefix, &keys[6])),
            ));
            return None;
        }
    };
    let result = ImageResult {
        transformer_id: config.image_transforms.get(key).cloned(),
        processing_context,
        url: context.string(
            node,
            config.selectors.get(&keys[0]),
            &field_path(prefix, &keys[0]),
        ),
        cache_key: context.string(
            node,
            config.selectors.get(&keys[1]),
            &field_path(prefix, &keys[1]),
        ),
        width: context.double(
            node,
            config.selectors.get(&keys[2]),
            &field_path(prefix, &keys[2]),
        ),
        height: context.double(
            node,
            config.selectors.get(&keys[3]),
            &field_path(prefix, &keys[3]),
        ),
        x: context.double(
            node,
            config.selectors.get(&keys[4]),
            &field_path(prefix, &keys[4]),
        ),
        y: context.double(
            node,
            config.selectors.get(&keys[5]),
            &field_path(prefix, &keys[5]),
        ),
    };
    let result_key = match key {
        "preview" | "thumbnail" => "previewImage",
        "cover" => "coverImage",
        "comment.avatar" => "avatar",
        key => key,
    };
    context.publish(
        &field_path(prefix, result_key),
        serde_json::to_value(&result).unwrap(),
    );
    Some(result)
}

pub(super) fn tags<C: DocumentContext>(
    context: &mut C,
    node: C::Node,
    config: &ParserConfig,
    prefix: &str,
    key: &str,
) -> Vec<TagResult> {
    let text_key = format!("{key}.text");
    let color_key = format!("{key}.color");
    let category_key = format!("{key}.category");
    let self_text = SelectorRule {
        query_type: SelectorQueryType::This,
        ..SelectorRule::default()
    };
    let text_rule = config
        .selectors
        .get(&text_key)
        .filter(|rule| !rule.is_placeholder())
        .unwrap_or(&self_text);
    let nodes = context.nodes(node, config.selectors.get(key), &field_path(prefix, key));
    let values = context.map_parallel(nodes, |context, tag, index| {
        let prefix = field_path(prefix, &format!("{key}[{index}]"));
        TagResult {
            text: context.display_string(tag, Some(text_rule), &format!("{prefix}.text")),
            color: context.string(
                tag,
                config.selectors.get(&color_key),
                &format!("{prefix}.color"),
            ),
            category: context.display_string(
                tag,
                config.selectors.get(&category_key),
                &format!("{prefix}.category"),
            ),
        }
    });
    let result_key = if key == "tag" { "tags" } else { "badges" };
    context.publish(
        &field_path(prefix, result_key),
        serde_json::to_value(&values).unwrap(),
    );
    values
}

pub(super) fn comments<C: DocumentContext>(
    context: &mut C,
    root: C::Node,
    config: &ParserConfig,
) -> Vec<CommentResult> {
    let nodes = context.nodes(root, config.selectors.get("comment"), "comment");
    let values = context.map_parallel(nodes, |context, node, index| {
        let prefix = format!("comments[{index}]");
        CommentResult {
            username: context.display_string(
                node,
                config.selectors.get("comment.username"),
                &format!("{prefix}.username"),
            ),
            content: context.display_string(
                node,
                config.selectors.get("comment.content"),
                &format!("{prefix}.content"),
            ),
            time: context.display_string(
                node,
                config.selectors.get("comment.time"),
                &format!("{prefix}.time"),
            ),
            score: context.display_string(
                node,
                config.selectors.get("comment.score"),
                &format!("{prefix}.score"),
            ),
            avatar: image(context, node, config, &prefix, "comment.avatar"),
        }
    });
    context.publish("comments", serde_json::to_value(&values).unwrap());
    values
}
