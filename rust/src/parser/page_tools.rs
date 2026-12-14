use boa_engine::{
    Context, JsResult, JsString, JsValue, NativeFunction, js_string, object::ObjectInitializer,
    property::Attribute,
};
use chrono::{
    DateTime, FixedOffset, Local, Utc,
    format::{Item, StrftimeItems},
};
use md5::{Digest, Md5};
use sha1::Sha1;
use sha2::{Sha224, Sha256, Sha384, Sha512};

use crate::models::runtime::ParserCookie;

use super::{page_script::PageFetch, script::type_error};

/// Utilities are shared by page scripts and network processors, not field engines.
pub(super) fn install_crypto(context: &mut Context) -> JsResult<()> {
    let crypto = ObjectInitializer::new(context)
        .function(NativeFunction::from_fn_ptr(md5), js_string!("md5"), 1)
        .function(NativeFunction::from_fn_ptr(sha), js_string!("sha"), 1)
        .build();
    context.register_global_property(js_string!("$crypto"), crypto, Attribute::all())?;
    Ok(())
}

pub(super) fn install(context: &mut Context) -> JsResult<()> {
    install_crypto(context)?;
    let time = ObjectInitializer::new(context)
        .function(
            NativeFunction::from_fn_ptr(timestamp),
            js_string!("timestamp"),
            0,
        )
        .function(
            NativeFunction::from_fn_ptr(format_time),
            js_string!("format"),
            1,
        )
        .build();
    context.register_global_property(js_string!("$time"), time, Attribute::all())?;
    let cookies = ObjectInitializer::new(context)
        .function(
            NativeFunction::from_fn_ptr(get_cookies),
            js_string!("get"),
            0,
        )
        .build();
    context.register_global_property(js_string!("$cookieStore"), cookies, Attribute::all())?;
    Ok(())
}

fn arity(args: &[JsValue], min: usize, max: usize) -> JsResult<()> {
    if !(min..=max).contains(&args.len()) {
        return Err(type_error("invalid number of arguments"));
    }
    Ok(())
}

fn string(value: &JsValue) -> JsResult<String> {
    value
        .as_string()
        .ok_or_else(|| type_error("expected a string argument"))?
        .to_std_string()
        .map_err(|_| type_error("string must contain valid Unicode"))
}

fn optional_string(args: &[JsValue], index: usize, default: &str) -> JsResult<String> {
    args.get(index)
        .filter(|value| !value.is_undefined())
        .map(string)
        .unwrap_or_else(|| Ok(default.to_owned()))
}

fn md5(_: &JsValue, args: &[JsValue], _: &mut Context) -> JsResult<JsValue> {
    arity(args, 1, 1)?;
    Ok(JsString::from(hex::encode(Md5::digest(string(&args[0])?.as_bytes()))).into())
}

fn sha(_: &JsValue, args: &[JsValue], _: &mut Context) -> JsResult<JsValue> {
    arity(args, 1, 2)?;
    let text = string(&args[0])?;
    let digest = match optional_string(args, 1, "sha256")?.as_str() {
        "sha1" => hex::encode(Sha1::digest(text.as_bytes())),
        "sha224" => hex::encode(Sha224::digest(text.as_bytes())),
        "sha256" => hex::encode(Sha256::digest(text.as_bytes())),
        "sha384" => hex::encode(Sha384::digest(text.as_bytes())),
        "sha512" => hex::encode(Sha512::digest(text.as_bytes())),
        _ => {
            return Err(type_error(
                "algorithm must be sha1, sha224, sha256, sha384, or sha512",
            ));
        }
    };
    Ok(JsString::from(digest).into())
}

fn timestamp(_: &JsValue, args: &[JsValue], _: &mut Context) -> JsResult<JsValue> {
    arity(args, 0, 0)?;
    Ok((Utc::now().timestamp_millis() as f64).into())
}

fn format_time(_: &JsValue, args: &[JsValue], _: &mut Context) -> JsResult<JsValue> {
    arity(args, 1, 3)?;
    let millis = args[0]
        .as_number()
        .filter(|value| {
            value.is_finite() && value.fract() == 0.0 && value.abs() <= 9_007_199_254_740_991.0
        })
        .ok_or_else(|| type_error("timestamp must be an integer number of milliseconds"))?;
    let date = DateTime::from_timestamp_millis(millis as i64)
        .ok_or_else(|| type_error("timestamp is out of range"))?;
    let pattern = optional_string(args, 1, "%Y-%m-%d %H:%M:%S")?;
    let timezone = optional_string(args, 2, "local")?;
    let items = StrftimeItems::new(&pattern).collect::<Vec<_>>();
    if items.iter().any(|item| matches!(item, Item::Error)) {
        return Err(type_error("invalid time format"));
    }
    let mut output = String::new();
    let result = match timezone.as_str() {
        "local" => date
            .with_timezone(&Local)
            .format_with_items(items.iter())
            .write_to(&mut output),
        "UTC" => date.format_with_items(items.iter()).write_to(&mut output),
        _ => date
            .with_timezone(&fixed_offset(&timezone)?)
            .format_with_items(items.iter())
            .write_to(&mut output),
    };
    result.map_err(|_| type_error("invalid time format"))?;
    Ok(JsString::from(output).into())
}

fn fixed_offset(value: &str) -> JsResult<FixedOffset> {
    let bytes = value.as_bytes();
    if bytes.len() != 6
        || !matches!(bytes[0], b'+' | b'-')
        || bytes[3] != b':'
        || ![bytes[1], bytes[2], bytes[4], bytes[5]]
            .iter()
            .all(u8::is_ascii_digit)
    {
        return Err(type_error(
            "timezone must be local, UTC, or a +HH:MM/-HH:MM offset",
        ));
    }
    let hours = i32::from(bytes[1] - b'0') * 10 + i32::from(bytes[2] - b'0');
    let minutes = i32::from(bytes[4] - b'0') * 10 + i32::from(bytes[5] - b'0');
    if hours > 23 || minutes > 59 {
        return Err(type_error("timezone offset is out of range"));
    }
    let sign = if bytes[0] == b'-' { -1 } else { 1 };
    FixedOffset::east_opt(sign * (hours * 3600 + minutes * 60))
        .ok_or_else(|| type_error("timezone offset is out of range"))
}

#[derive(Default)]
struct CookieFilter {
    name: Option<String>,
    domain: Option<String>,
    path: Option<String>,
    secure: Option<bool>,
    host_only: Option<bool>,
    expired: Option<bool>,
}

impl CookieFilter {
    fn parse(value: Option<&JsValue>, context: &mut Context) -> JsResult<Self> {
        let mut filter = Self::default();
        let Some(value) = value.filter(|value| !value.is_undefined()) else {
            return Ok(filter);
        };
        let object = value
            .as_object()
            .filter(|object| !object.is_array() && !object.is_callable())
            .ok_or_else(|| type_error("cookie filter must be an object"))?;
        for key in object.own_property_keys(context)? {
            let name = key.to_string();
            if !matches!(
                name.as_str(),
                "name" | "domain" | "path" | "secure" | "hostOnly" | "expired"
            ) {
                return Err(type_error("unknown cookie filter field"));
            }
            let value = object.get(key, context)?;
            if value.is_undefined() {
                continue;
            }
            match name.as_str() {
                "name" => filter.name = Some(string(&value)?),
                "domain" => filter.domain = Some(string(&value)?),
                "path" => filter.path = Some(string(&value)?),
                _ => {
                    let value = value
                        .as_boolean()
                        .ok_or_else(|| type_error("cookie filter flag must be a boolean"))?;
                    match name.as_str() {
                        "secure" => filter.secure = Some(value),
                        "hostOnly" => filter.host_only = Some(value),
                        "expired" => filter.expired = Some(value),
                        _ => unreachable!(),
                    }
                }
            }
        }
        Ok(filter)
    }

    fn matches(&self, cookie: &ParserCookie) -> bool {
        self.name.as_ref().is_none_or(|value| cookie.name == *value)
            && self
                .domain
                .as_ref()
                .is_none_or(|value| cookie.domain.eq_ignore_ascii_case(value))
            && self.path.as_ref().is_none_or(|value| cookie.path == *value)
            && self.secure.is_none_or(|value| cookie.secure == value)
            && self.host_only.is_none_or(|value| cookie.host_only == value)
            && self.expired.is_none_or(|value| cookie.expired == value)
    }
}

fn get_cookies(_: &JsValue, args: &[JsValue], context: &mut Context) -> JsResult<JsValue> {
    arity(args, 0, 1)?;
    // Getters may execute JS (including $fetch), so evaluate them before borrowing the jar.
    let filter = CookieFilter::parse(args.first(), context)?;
    let cookies = context
        .get_data::<PageFetch>()
        .expect("page fetch installed")
        .state
        .borrow()
        .cookies
        .iter()
        .filter(|cookie| filter.matches(cookie))
        .cloned()
        .collect::<Vec<_>>();
    let json = serde_json::to_value(cookies).map_err(|_| type_error("cannot serialize cookies"))?;
    // Return detached records: editing them cannot change the request jar.
    JsValue::from_json(&json, context)
}
