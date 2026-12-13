use serde::{Serialize, de::DeserializeOwned};

use super::document_context::DocumentContext;
use crate::{
    errors::{PARSER_ERROR, ParseError},
    models::{result::EnvResult, runtime::ParserScalar, selector::ParserConfig},
};

pub(super) fn error(message: impl std::fmt::Display) -> ParseError {
    ParseError::new(PARSER_ERROR, format!("postProcessScript: {message}"))
}

/// Business results are replaceable; diagnostics and environment patches belong
/// to the host. Nothing is applied until the entire returned model is valid.
pub(super) fn apply<C: DocumentContext, T: Serialize + DeserializeOwned>(
    context: &mut C,
    config: &ParserConfig,
    result: T,
) -> Result<T, ParseError> {
    if config.post_process_script.trim().is_empty() {
        return Ok(result);
    }
    let mut original = serde_json::to_value(&result).map_err(error)?;
    let original = original
        .as_object_mut()
        .expect("parser result is an object");
    let errors = original.remove("errors").unwrap();
    let environment = original.remove("environment").unwrap();
    let extras: Vec<EnvResult> = serde_json::from_value(original["envs"].clone()).map_err(error)?;
    let (mut value, mut patch) = context.evaluate_result(
        &config.post_process_script,
        &serde_json::Value::Object(original.clone()),
    )?;
    let returned = value
        .as_object_mut()
        .ok_or_else(|| error("must return an object"))?;
    // Restore host fields even if the script attempts to supply them.
    returned.insert("errors".into(), errors);
    returned.insert("environment".into(), environment);
    let next_extras: Vec<EnvResult> = serde_json::from_value(
        returned
            .get("envs")
            .cloned()
            .ok_or_else(|| error("envs is required"))?,
    )
    .map_err(error)?;
    if extras.len() != next_extras.len()
        || extras
            .iter()
            .zip(&next_extras)
            .any(|(before, after)| before.id != after.id || before.lifetime != after.lifetime)
    {
        return Err(error(
            "envs must retain their original IDs, order and lifetimes",
        ));
    }
    let result = serde_json::from_value(value).map_err(error)?;
    for (before, after) in extras.iter().zip(next_extras) {
        if before.value != after.value {
            patch.write(
                format!("extra:{}", after.id.to_lowercase()),
                after
                    .value
                    .map(ParserScalar::String)
                    .unwrap_or(ParserScalar::Null),
                after.lifetime,
            );
        }
    }
    context.apply_environment(patch);
    Ok(result)
}

#[cfg(test)]
#[path = "post_process_tests.rs"]
mod tests;
