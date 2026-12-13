use super::{
    page_script::{self, PageFetch},
    processor_tools::{self, MAX_BYTES},
    script::Host,
};
use crate::{
    api::dictionary::Dictionary,
    errors::{PARSER_ERROR, ParseError},
    models::runtime::{
        PageScriptOutput, ParserEnvironmentPatch, ParserFetchContext, ParserRuntimeContext,
        ProcessorRequest, ProcessorResponse, RequestProcessorOutput,
    },
};
use boa_engine::{
    Context, JsNativeError, JsResult, JsString, JsValue, NativeFunction, Source, js_string,
    object::{ObjectInitializer, builtins::JsPromise},
    property::Attribute,
};
use serde::{Deserialize, Serialize};
use std::{collections::HashMap, sync::Arc};
pub(super) type ProcessorCommit =
    Arc<dyn Fn(&ParserEnvironmentPatch) -> Result<(), String> + Send + Sync>;
#[derive(Clone, Default, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub(super) struct ProcessorConfig {
    pub enabled: bool,
    pub targets: Vec<String>,
    pub script: String,
}
impl ProcessorConfig {
    pub(super) fn applies(&self, target: &str) -> bool {
        self.enabled && !self.script.trim().is_empty() && self.targets.iter().any(|s| s == target)
    }
}
#[derive(Clone, Default, Deserialize)]
#[serde(default, rename_all = "camelCase")]
pub(super) struct NetworkConfig {
    pub headers: Vec<super::header_rules::DomainValueRule>,
    pub cookies: Vec<super::header_rules::DomainValueRule>,
    pub request_processor: ProcessorConfig,
    pub response_processor: ProcessorConfig,
    #[serde(skip)]
    pub commit: Option<ProcessorCommit>,
    #[serde(skip)]
    pub endpoint_id: Option<String>,
}
impl NetworkConfig {
    pub(super) fn fixed(
        &self,
        host: &str,
        ctx: &mut Context,
    ) -> Result<Vec<(String, String)>, String> {
        super::header_rules::fixed(&self.headers, host, ctx)
    }
    pub(super) fn fixed_cookies(
        &self,
        host: &str,
        ctx: &mut Context,
    ) -> Result<Vec<(String, String)>, String> {
        super::header_rules::fixed(&self.cookies, host, ctx)
    }
}
const BOOTSTRAP: &str = r#"
function __strict(value, seen = new Set()) {
  if (value === null || typeof value === 'string' || typeof value === 'boolean') return value;
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value !== 'object' || seen.has(value) || (!Array.isArray(value) && Object.getPrototypeOf(value) !== Object.prototype && Object.getPrototypeOf(value) !== null)) throw new TypeError('expected serializable JSON');
  seen.add(value);
  const output = Array.isArray(value) ? [] : Object.create(null);
  if (Array.isArray(value)) {
    for (let index = 0; index < value.length; index++) {
      if (!Object.hasOwn(value, index)) throw new TypeError('sparse arrays are not JSON values');
      output.push(__strict(value[index], seen));
    }
  } else {
    for (const key of Reflect.ownKeys(value)) {
      if (typeof key !== 'string') throw new TypeError('JSON keys must be strings');
      output[key] = __strict(value[key], seen);
    }
  }
  seen.delete(value);
  return output;
}
function __freeze(value) { if (value && typeof value === 'object' && !(value instanceof Uint8Array)) { Object.values(value).forEach(__freeze); Object.freeze(value); } return value; }
function __headers(headers) {
  Object.defineProperty(headers, 'get', {value(name) { return headers[String(name).toLowerCase()] ?? null; }, enumerable: false});
  return Object.freeze(headers);
}
"#;
fn err(stage: &str, e: impl ToString) -> ParseError {
    ParseError::new(PARSER_ERROR, format!("{stage}Processor: {}", e.to_string()))
}
fn js_err(e: impl ToString) -> boa_engine::JsError {
    JsNativeError::typ().with_message(e.to_string()).into()
}
fn configure(ctx: &mut Context) -> JsResult<()> {
    ctx.runtime_limits_mut().set_loop_iteration_limit(1_000_000);
    ctx.runtime_limits_mut().set_recursion_limit(128);
    processor_tools::install(ctx)?;
    ctx.eval(Source::from_bytes(BOOTSTRAP))?;
    Ok(())
}
fn json(value: &JsValue, ctx: &mut Context) -> JsResult<serde_json::Value> {
    let validate = ctx
        .global_object()
        .get(js_string!("__strict"), ctx)?
        .as_object()
        .unwrap();
    let normalized = validate.call(&JsValue::undefined(), std::slice::from_ref(value), ctx)?;
    normalized
        .to_json(ctx)?
        .ok_or_else(|| js_err("JSON value required"))
}
fn lower(headers: HashMap<String, String>) -> HashMap<String, String> {
    headers
        .into_iter()
        .map(|(k, v)| (k.to_ascii_lowercase(), v))
        .collect()
}
fn request_value(request: &ProcessorRequest, ctx: &mut Context) -> JsResult<JsValue> {
    let mut value = serde_json::to_value(request).map_err(js_err)?;
    value.as_object_mut().unwrap().remove("body");
    value.as_object_mut().unwrap().remove("contextJson");
    value["context"] = serde_json::from_str(if request.context_json.is_empty() {
        "{}"
    } else {
        &request.context_json
    })
    .map_err(js_err)?;
    value["cookies"] = serde_json::to_value(parse_cookies(
        request
            .headers
            .get("cookie")
            .map(String::as_str)
            .unwrap_or_default(),
    ))
    .map_err(js_err)?;
    let object = JsValue::from_json(&value, ctx)?.as_object().unwrap();
    let body = ObjectInitializer::new(ctx).build();
    body.set(
        js_string!("type"),
        JsString::from(request.body_type.as_str()),
        true,
        ctx,
    )?;
    let data = match request.body_type.as_str() {
        "json" => JsValue::from_json(&serde_json::from_slice(&request.body).map_err(js_err)?, ctx)?,
        "text" | "form" => {
            JsString::from(String::from_utf8(request.body.clone()).map_err(js_err)?).into()
        }
        "none" => JsValue::null(),
        _ => processor_tools::array(request.body.clone(), ctx)?,
    };
    body.set(js_string!("value"), data, true, ctx)?;
    object.set(js_string!("body"), body, true, ctx)?;
    ctx.register_global_property(js_string!("$request"), object.clone(), Attribute::empty())?;
    ctx.eval(Source::from_bytes(
        "__headers($request.headers); __freeze($request);",
    ))?;
    Ok(object.into())
}
#[derive(Serialize, Deserialize)]
struct CookiePair {
    name: String,
    value: String,
}
fn parse_cookies(raw: &str) -> Vec<CookiePair> {
    raw.split(';')
        .filter_map(|p| {
            p.trim().split_once('=').map(|(k, v)| CookiePair {
                name: k.into(),
                value: v.into(),
            })
        })
        .collect()
}
fn string(value: JsValue) -> JsResult<String> {
    value
        .as_string()
        .ok_or_else(|| js_err("expected string"))?
        .to_std_string()
        .map_err(js_err)
}
fn get(object: &boa_engine::JsObject, key: &str, ctx: &mut Context) -> JsResult<JsValue> {
    object.get(JsString::from(key), ctx)
}
fn check_headers(headers: &HashMap<String, String>) -> JsResult<()> {
    for (k, v) in headers {
        super::header_rules::validate_header(k, v).map_err(js_err)?;
    }
    Ok(())
}
fn apply_request_patch(
    request: &mut ProcessorRequest,
    patch: JsValue,
    ctx: &mut Context,
) -> JsResult<()> {
    if patch.is_null() {
        return Ok(());
    }
    let object = patch
        .as_object()
        .filter(|object| {
            !object.is_array()
                && !object.is_callable()
                && JsPromise::from_object(object.clone()).is_err()
        })
        .ok_or_else(|| js_err("return an object or null"))?;
    // Body defaults precede explicit Header/Cookie overrides, regardless of property order.
    let mut keys = object.own_property_keys(ctx)?;
    keys.sort_by_key(|key| match key.to_string().as_str() {
        "url" => 0,
        "method" => 1,
        "body" => 2,
        "headers" => 3,
        "cookies" => 4,
        "context" => 5,
        _ => 6,
    });
    for key in keys {
        let key = key.to_string();
        let value = get(&object, &key, ctx)?;
        match key.as_str() {
            "url" => request.url = string(value)?,
            "method" => request.method = string(value)?.to_ascii_uppercase(),
            "headers" => apply_header_patch(request, value, ctx)?,
            "cookies" => apply_cookie_patch(request, value, ctx)?,
            "body" => apply_body_patch(request, value, ctx)?,
            "context" => {
                let value = json(&value, ctx)?;
                if !value.is_object() {
                    return Err(js_err("context must be an object"));
                }
                request.context_json = value.to_string();
            }
            _ => return Err(js_err(format!("unknown request field {key}"))),
        }
    }
    Ok(())
}

fn apply_header_patch(
    request: &mut ProcessorRequest,
    v: JsValue,
    ctx: &mut Context,
) -> JsResult<()> {
    let obj = json(&v, ctx)?;
    let map = obj
        .as_object()
        .ok_or_else(|| js_err("headers must be an object"))?;
    for (k, v) in map {
        let key = k.to_ascii_lowercase();
        if matches!(
            key.as_str(),
            "host" | "content-length" | "transfer-encoding" | "connection"
        ) {
            return Err(js_err("transport header is read-only"));
        }
        if v.is_null() {
            request.headers.remove(&key);
        } else {
            request.headers.insert(
                key,
                v.as_str()
                    .ok_or_else(|| js_err("header values must be strings or null"))?
                    .into(),
            );
        }
    }
    Ok(())
}

fn apply_cookie_patch(
    request: &mut ProcessorRequest,
    v: JsValue,
    ctx: &mut Context,
) -> JsResult<()> {
    let cookies: Vec<CookiePair> = serde_json::from_value(json(&v, ctx)?)
        .map_err(|_| js_err("cookies must be [{name, value}]"))?;
    for pair in &cookies {
        if pair.name.is_empty()
            || pair
                .name
                .bytes()
                .any(|b| !b.is_ascii_alphanumeric() && !b"!#$%&'*+-.^_`|~".contains(&b))
            || pair
                .value
                .bytes()
                .any(|b| b <= 0x20 || b >= 0x7f || b == b';' || b == b',')
        {
            return Err(js_err("invalid cookie name/value; encode value explicitly"));
        }
    }
    request.headers.remove("cookie");
    if !cookies.is_empty() {
        request.headers.insert(
            "cookie".into(),
            cookies
                .into_iter()
                .map(|c| format!("{}={}", c.name, c.value))
                .collect::<Vec<_>>()
                .join("; "),
        );
    }
    Ok(())
}

fn apply_body_patch(
    request: &mut ProcessorRequest,
    value: JsValue,
    ctx: &mut Context,
) -> JsResult<()> {
    let body = value
        .as_object()
        .ok_or_else(|| js_err("body must be {type, value}"))?;
    let kind = string(get(&body, "type", ctx)?)?;
    let value = get(&body, "value", ctx)?;
    request.body = match kind.as_str() {
        "none" => vec![],
        "bytes" => processor_tools::bytes(&value, ctx)?,
        "text" => string(value)?.into_bytes(),
        "json" => serde_json::to_vec(&json(&value, ctx)?).map_err(js_err)?,
        "form" => encode_form_body(&value, ctx)?,
        _ => return Err(js_err("invalid body type")),
    };
    request.body_type = kind.clone();
    request.headers.remove("content-length");
    request.headers.remove("content-encoding");
    let content_type = match kind.as_str() {
        "json" => Some("application/json; charset=utf-8"),
        "form" => Some("application/x-www-form-urlencoded"),
        "text" => Some("text/plain; charset=utf-8"),
        "bytes" => Some("application/octet-stream"),
        _ => None,
    };
    if let Some(content_type) = content_type {
        request
            .headers
            .insert("content-type".into(), content_type.into());
    } else {
        request.headers.remove("content-type");
    }
    Ok(())
}

fn encode_form_body(value: &JsValue, ctx: &mut Context) -> JsResult<Vec<u8>> {
    let fields = json(value, ctx)?;
    let fields = fields
        .as_object()
        .ok_or_else(|| js_err("form value must be an object"))?;
    let mut encoded = reqwest::Url::parse("https://local.invalid").unwrap();
    for (name, value) in fields {
        if value.is_object() || value.is_array() || value.is_null() {
            return Err(js_err("form values must be scalar"));
        }
        let value = value
            .as_str()
            .map(str::to_owned)
            .unwrap_or_else(|| value.to_string());
        encoded.query_pairs_mut().append_pair(name, &value);
    }
    Ok(encoded.query().unwrap_or_default().as_bytes().to_vec())
}

pub fn run_request_processor(
    source: &str,
    mut request: ProcessorRequest,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    mut fetch: ParserFetchContext,
) -> Result<RequestProcessorOutput, ParseError> {
    let result = (|| -> Result<_, boa_engine::JsError> {
        if request.body.len() > MAX_BYTES {
            return Err(js_err("request exceeds 64 MiB"));
        }
        request.headers = lower(request.headers);
        fetch.page_url = request.url.clone();
        let mut ctx = page_script::create_context(runtime, dictionary, &fetch)
            .map_err(|e| js_err(e.message))?;
        ctx.get_data::<PageFetch>()
            .unwrap()
            .state
            .borrow_mut()
            .processor_internal = true;
        configure(&mut ctx)?;
        request_value(&request, &mut ctx)?;
        if !source.trim().is_empty() {
            let patch = page_script::call(&mut ctx, source)?;
            apply_request_patch(&mut request, patch, &mut ctx)?;
        }
        let url = reqwest::Url::parse(&request.url)
            .map_err(|_| js_err("invalid absolute request URL"))?;
        if !matches!(url.scheme(), "https" | "http")
            || url.host_str().is_none()
            || !url.username().is_empty()
            || url.password().is_some()
        {
            return Err(js_err("URL must be HTTP(S) without credentials"));
        }
        if !super::fetch::host_allowed(&url, &fetch.allowed_domain) {
            return Err(js_err("request URL blocked by safe mode"));
        }
        if !matches!(
            request.method.as_str(),
            "GET" | "POST" | "PUT" | "DELETE" | "PATCH" | "HEAD" | "OPTIONS"
        ) {
            return Err(js_err("unsupported HTTP method"));
        }
        if request.body.len() > MAX_BYTES {
            return Err(js_err("request output exceeds 64 MiB"));
        }
        check_headers(&request.headers)?;
        let environment = ctx
            .get_data::<Host>()
            .unwrap()
            .variables
            .borrow()
            .patch
            .clone();
        Ok(RequestProcessorOutput {
            request,
            environment,
        })
    })();
    result.map_err(|e| err("request", e))
}
struct ResponseBody(ProcessorResponse);
fn decode_text(response: &ProcessorResponse) -> Result<String, String> {
    let content_type = response
        .headers
        .get("content-type")
        .map(String::as_str)
        .unwrap_or_default();
    let charset = content_type
        .split(';')
        .skip(1)
        .find_map(|p| {
            p.trim()
                .split_once('=')
                .filter(|(k, _)| k.eq_ignore_ascii_case("charset"))
                .map(|(_, v)| v.trim().trim_matches('"'))
        })
        .unwrap_or("utf-8");
    let encoding = encoding_rs::Encoding::for_label(charset.as_bytes())
        .ok_or("unsupported response charset")?;
    encoding
        .decode_without_bom_handling_and_without_replacement(&response.body)
        .map(|s| s.into_owned())
        .ok_or("invalid response text encoding".into())
}
pub fn run_response_processor(
    source: &str,
    mut request: ProcessorRequest,
    mut response: ProcessorResponse,
) -> Result<ProcessorResponse, ParseError> {
    if source.trim().is_empty() {
        return Ok(response);
    }
    let result = (|| -> JsResult<ProcessorResponse> {
        if response.body.len() > MAX_BYTES {
            return Err(js_err("response exceeds 64 MiB"));
        }
        request.headers = lower(request.headers);
        response.headers = lower(response.headers);
        let mut ctx = Context::default();
        super::page_tools::install(&mut ctx)?;
        configure(&mut ctx)?;
        request_value(&request, &mut ctx)?;
        ctx.insert_data(ResponseBody(response.clone()));
        let object = ObjectInitializer::new(&mut ctx)
            .property(
                js_string!("url"),
                JsString::from(response.url.as_str()),
                Attribute::empty(),
            )
            .property(
                js_string!("status"),
                u32::from(response.status),
                Attribute::empty(),
            )
            .function(
                NativeFunction::from_fn_ptr(response_bytes),
                js_string!("bytes"),
                0,
            )
            .function(
                NativeFunction::from_fn_ptr(response_text),
                js_string!("text"),
                0,
            )
            .function(
                NativeFunction::from_fn_ptr(response_json),
                js_string!("json"),
                0,
            )
            .build();
        let headers = JsValue::from_json(
            &serde_json::to_value(&response.headers).map_err(js_err)?,
            &mut ctx,
        )?;
        object.set(js_string!("headers"), headers, true, &mut ctx)?;
        ctx.register_global_property(js_string!("$response"), object, Attribute::empty())?;
        ctx.eval(Source::from_bytes("delete globalThis.$cookieStore; __headers($response.headers); Object.freeze($response);"))?;
        let wrapped = format!("(function(){{\n{source}\n}})()");
        let value = ctx.eval(Source::from_bytes(wrapped.as_bytes()))?;
        if value.is_null() {
            return Ok(response);
        }
        let object = value
            .as_object()
            .filter(|object| {
                !object.is_array()
                    && !object.is_callable()
                    && JsPromise::from_object(object.clone()).is_err()
            })
            .ok_or_else(|| js_err("return {kind, value, contentType?} or null"))?;
        for key in object.own_property_keys(&mut ctx)? {
            if !matches!(key.to_string().as_str(), "kind" | "value" | "contentType") {
                return Err(js_err("unknown response output field"));
            }
        }
        let kind = string(get(&object, "kind", &mut ctx)?)?;
        let value = get(&object, "value", &mut ctx)?;
        response.body = match kind.as_str() {
            "json" => serde_json::to_vec(&json(&value, &mut ctx)?).map_err(js_err)?,
            "text" => string(value)?.into_bytes(),
            "bytes" => processor_tools::bytes(&value, &mut ctx)?,
            _ => return Err(js_err("response kind must be json, text or bytes")),
        };
        if response.body.len() > MAX_BYTES {
            return Err(js_err("response output exceeds 64 MiB"));
        }
        for header in ["content-length", "content-encoding", "etag", "content-md5"] {
            response.headers.remove(header);
        }
        let mime = get(&object, "contentType", &mut ctx)?;
        if kind == "json" {
            response.headers.insert(
                "content-type".into(),
                "application/json; charset=utf-8".into(),
            );
        } else if !mime.is_undefined() {
            let mime = string(mime)?;
            super::header_rules::validate_header("content-type", &mime).map_err(js_err)?;
            response.headers.insert("content-type".into(), mime);
        } else if kind == "text" {
            response
                .headers
                .insert("content-type".into(), "text/plain; charset=utf-8".into());
        }
        Ok(response)
    })();
    result.map_err(|error| err("response", error))
}

fn response_bytes(_: &JsValue, _: &[JsValue], ctx: &mut Context) -> JsResult<JsValue> {
    let body = ctx.get_data::<ResponseBody>().unwrap().0.body.clone();
    processor_tools::array(body, ctx)
}
fn response_text(_: &JsValue, _: &[JsValue], ctx: &mut Context) -> JsResult<JsValue> {
    Ok(
        JsString::from(decode_text(&ctx.get_data::<ResponseBody>().unwrap().0).map_err(js_err)?)
            .into(),
    )
}
fn response_json(_: &JsValue, _: &[JsValue], ctx: &mut Context) -> JsResult<JsValue> {
    let text = decode_text(&ctx.get_data::<ResponseBody>().unwrap().0).map_err(js_err)?;
    JsValue::from_json(&serde_json::from_str(&text).map_err(js_err)?, ctx)
}

pub fn run_page_script_with_processors(
    source: &str,
    runtime: ParserRuntimeContext,
    dictionary: Option<Dictionary>,
    fetch: ParserFetchContext,
    options_json: &str,
    endpoint_id: String,
    commit: ProcessorCommit,
) -> Result<PageScriptOutput, ParseError> {
    let mut config: NetworkConfig =
        serde_json::from_str(options_json).map_err(|e| err("request", e))?;
    config.commit = Some(commit);
    config.endpoint_id = Some(endpoint_id);
    let mut ctx = page_script::create_context(runtime, dictionary, &fetch)?;
    ctx.get_data::<PageFetch>()
        .unwrap()
        .state
        .borrow_mut()
        .network = config;
    page_script::finish_page(&mut ctx, source)
}
