use std::collections::HashMap;

use serde_json::Value;

use crate::models::runtime::ParserRuntimeContext;

/// Values produced during this parse. Paths retain collection identity so siblings
/// never become each other's fallback, even when collection execution is parallel.
#[derive(Clone, Default)]
pub(super) struct ResultValues {
    pub path: String,
    values: HashMap<String, Value>,
}

impl ResultValues {
    pub fn publish(&mut self, path: &str, value: Value) {
        if path == "success" {
            self.values.insert(
                "isSuccess".to_owned(),
                if value.is_null() {
                    Value::Null
                } else {
                    Value::Bool(true)
                },
            );
        }
        if path == "failure" {
            self.values.insert("failMessage".to_owned(), value.clone());
        }
        if !path.starts_with("extras[") {
            self.values.insert(path.to_owned(), value);
        }
    }

    fn read(&self, name: &str) -> Option<Value> {
        let mut prefix = self.path.as_str();
        while let Some(end) = prefix.rfind(']') {
            prefix = &prefix[..=end];
            if let Some(value) = self.at(&format!("{prefix}.{name}")) {
                return Some(value);
            }
            prefix = &prefix[..prefix.rfind('[').unwrap()];
        }
        self.at(name)
    }

    fn at(&self, path: &str) -> Option<Value> {
        if let Some((_, value)) = self
            .values
            .iter()
            .find(|(key, _)| key.to_lowercase() == path)
        {
            return Some(value.clone());
        }
        // A previously completed object can also be addressed by a dotted path.
        for (key, value) in &self.values {
            if let Some(rest) = path.strip_prefix(&format!("{}.", key.to_lowercase()))
                && let Some(value) = object_path(value, rest)
            {
                return Some(value.clone());
            }
        }
        // Read structured fields such as image, preserving the scalar leaf types.
        let prefix = format!("{path}.");
        let fields: serde_json::Map<String, Value> = self
            .values
            .iter()
            .filter_map(|(key, value)| {
                key.to_lowercase()
                    .strip_prefix(&prefix)
                    .map(|suffix| (key[key.len() - suffix.len()..].to_owned(), value.clone()))
            })
            .collect();
        (!fields.is_empty()).then_some(Value::Object(fields))
    }
}

pub(super) fn has_value(value: &Value) -> bool {
    !value.is_null() && !matches!(value, Value::String(text) if text.is_empty())
}

pub(super) fn parent_value(parent: &str, path: &str) -> Option<Value> {
    let mut value: Value = serde_json::from_str(parent).ok()?;
    if !value.is_object() {
        return None;
    }
    for part in path.split('.') {
        let object = value.as_object()?;
        value = object
            .iter()
            .find(|(key, _)| key.to_lowercase() == part)?
            .1
            .clone();
    }
    Some(value)
}

pub(super) fn read_variable(
    runtime: &ParserRuntimeContext,
    results: &ResultValues,
    name: &str,
    namespace: &str,
) -> Option<Value> {
    match namespace {
        "default" => results
            .read(name)
            .or_else(|| runtime.overrides.get(name).map(|value| value.json())),
        "js" | "extra" => runtime
            .read(&format!("{namespace}:{name}"))
            .map(|value| value.json()),
        "parent" => parent_value(&runtime.parent_json, name),
        "auto" => ["js", "extra", "default", "parent"]
            .into_iter()
            .filter_map(|namespace| read_variable(runtime, results, name, namespace))
            .find(has_value),
        _ => None,
    }
}

fn object_path<'a>(mut value: &'a Value, path: &str) -> Option<&'a Value> {
    for part in path.split('.') {
        value = value
            .as_object()?
            .iter()
            .find(|(key, _)| key.to_lowercase() == part)?
            .1;
    }
    Some(value)
}

/// Rule reads use the raw text, while the business result retains display text.
pub(super) fn raw_result(value: Value) -> Value {
    match value {
        Value::Object(mut values) if values.contains_key("rawValue") => {
            values.remove("rawValue").unwrap()
        }
        Value::Object(values) => Value::Object(
            values
                .into_iter()
                .map(|(key, value)| (key, raw_result(value)))
                .collect(),
        ),
        Value::Array(values) => Value::Array(values.into_iter().map(raw_result).collect()),
        value => value,
    }
}
