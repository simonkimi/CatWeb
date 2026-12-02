use serde::{Deserialize, Serialize};

/// A displayable string field's raw output and its optional display-only value.
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
#[flutter_rust_bridge::frb(dart_metadata = ("freezed"))]
pub struct StringResult {
    pub raw_value: String,
    pub display_value: Option<String>,
}

#[flutter_rust_bridge::frb(ignore)]
impl StringResult {
    pub fn new(raw_value: impl Into<String>) -> Self {
        Self {
            raw_value: raw_value.into(),
            display_value: None,
        }
    }

    pub fn raw(&self) -> &str {
        &self.raw_value
    }

    pub fn display(&self) -> &str {
        self.display_value
            .as_deref()
            .filter(|value| !value.trim().is_empty())
            .unwrap_or(self.raw())
    }

    pub fn to_bool(&self) -> Result<bool, String> {
        match self.raw() {
            "true" | "1" => Ok(true),
            "false" | "0" => Ok(false),
            value => Err(format!("cannot convert {value:?} to boolean")),
        }
    }

    pub fn to_i64(&self) -> Result<i64, String> {
        self.raw()
            .parse::<i64>()
            .map_err(|err| format!("cannot convert {:?} to integer: {err}", self.raw()))
    }

    pub fn to_f64(&self) -> Result<f64, String> {
        match self.raw().parse::<f64>() {
            Ok(number) if number.is_finite() => Ok(number),
            _ => Err(format!(
                "cannot convert {:?} to a finite number",
                self.raw()
            )),
        }
    }
}

impl From<String> for StringResult {
    fn from(value: String) -> Self {
        Self::new(value)
    }
}

impl From<&str> for StringResult {
    fn from(value: &str) -> Self {
        Self::new(value)
    }
}
