use std::{
    cell::RefCell,
    collections::BTreeMap,
    error::Error as StdError,
    io::{Error, Read},
    time::{Duration, Instant},
};

use boa_engine::{
    Context, JsNativeError, JsResult, JsString, JsValue, js_string, object::ObjectInitializer,
    property::Attribute,
};
use reqwest::{
    Method, Url,
    blocking::Client,
    header::{CONTENT_TYPE, HeaderMap, HeaderName, HeaderValue, SET_COOKIE},
    redirect,
};
use serde_json::Value;

use super::{
    network_processor::{self, NetworkConfig},
    script::Host,
};

use crate::models::runtime::{ParserCookie, ParserFetchContext};

const MAX_BODY: usize = 8 * 1024 * 1024;
const MAX_TIMEOUT: Duration = Duration::from_secs(30);
const MAX_INTERNAL_FETCHES: usize = 16;
const DENIED: &str = "catweb-fetch-denied";

pub(super) struct FetchState {
    pub(super) cookies: Vec<ParserCookie>,
    page_url: String,
    allowed_domain: String,
    pub(super) processor_internal: bool,
    pub(super) network: NetworkConfig,
    pub(super) internal_fetch_count: usize,
    started: Instant,
}

impl FetchState {
    pub(super) fn new(fetch: &ParserFetchContext) -> Self {
        Self {
            cookies: fetch.cookies.clone(),
            page_url: fetch.page_url.clone(),
            allowed_domain: fetch.allowed_domain.trim().to_ascii_lowercase(),
            processor_internal: false,
            network: NetworkConfig::default(),
            internal_fetch_count: 0,
            started: Instant::now(),
        }
    }
}

struct FetchConfig {
    method: Method,
    headers: Vec<(String, String)>,
    with_cookies: bool,
    cookies: Vec<(String, String)>,
    params: Vec<(String, String)>,
    body: Option<Vec<u8>>,
    json_body: bool,
    timeout: Duration,
    response_type: FetchResponseType,
    context_json: String,
}

pub(super) fn invoke(
    state: &RefCell<FetchState>,
    args: &[JsValue],
    context: &mut Context,
) -> JsResult<JsValue> {
    let raw_url = string_arg(args, 0)?;
    let mut config = parse_config(args.get(1), context)?;
    let (url, network, processor_internal, fetch) = {
        let state = state.borrow();
        let url = request_url(&state, &raw_url, &config).map_err(type_error_owned)?;
        if !host_allowed(&url, &state.allowed_domain) {
            return Ok(JsValue::null());
        }
        (
            url,
            state.network.clone(),
            state.processor_internal,
            ParserFetchContext {
                page_url: state.page_url.clone(),
                allowed_domain: state.allowed_domain.clone(),
                cookies: state.cookies.clone(),
            },
        )
    };
    if processor_internal {
        config.with_cookies = false;
        let elapsed = state.borrow().started.elapsed();
        if elapsed >= MAX_TIMEOUT {
            return Err(type_error(
                "requestProcessor: internal fetch time budget exceeded",
            ));
        }
        config.timeout = config.timeout.min(MAX_TIMEOUT - elapsed);
        let mut state = state.borrow_mut();
        state.internal_fetch_count += 1;
        if state.internal_fetch_count > MAX_INTERNAL_FETCHES {
            return Err(type_error(
                "requestProcessor: internal fetch limit exceeded (16)",
            ));
        }
    } else {
        config
            .headers
            .retain(|(name, _)| !name.eq_ignore_ascii_case("cookie"));
        config.headers.extend(
            network
                .fixed(url.host_str().unwrap_or(""), context)
                .map_err(type_error_owned)?,
        );
        config.cookies.extend(
            network
                .fixed_cookies(url.host_str().unwrap_or(""), context)
                .map_err(type_error_owned)?,
        );
    }
    let Some(mut prepared) = ({
        let state = state.borrow();
        prepare(&state, &raw_url, &config).map_err(type_error_owned)?
    }) else {
        return Ok(JsValue::null());
    };
    let mut request = crate::models::runtime::ProcessorRequest {
        url: prepared.url.to_string(),
        method: prepared.method.to_string(),
        headers: prepared
            .headers
            .iter()
            .filter_map(|(k, v)| v.to_str().ok().map(|v| (k.to_string(), v.to_string())))
            .collect(),
        body: prepared.body.clone().unwrap_or_default(),
        body_type: if prepared.body.is_none() {
            "none"
        } else if config.json_body {
            "json"
        } else {
            "text"
        }
        .into(),
        target: "fetch".into(),
        endpoint_id: network.endpoint_id.clone(),
        source: None,
        context_json: config.context_json.clone(),
        attempt: 1,
        ..Default::default()
    };
    if !processor_internal && network.request_processor.applies("fetch") {
        let host = context.get_data::<Host>().unwrap();
        let mut runtime = host.variables.borrow().runtime.clone();
        runtime.apply(&host.variables.borrow().patch);
        let dictionary = host.dictionary.clone();
        let output = network_processor::run_request_processor(
            &network.request_processor.script,
            request,
            runtime,
            dictionary,
            fetch,
        )
        .map_err(|e| type_error_owned(e.message))?;
        request = output.request;
        prepared.url = Url::parse(&request.url).map_err(|_| type_error("invalid processed URL"))?;
        prepared.method = Method::from_bytes(request.method.as_bytes())
            .map_err(|_| type_error("invalid processed method"))?;
        prepared.headers = HeaderMap::new();
        for (k, v) in &request.headers {
            prepared.headers.insert(
                HeaderName::from_bytes(k.as_bytes())
                    .map_err(|_| type_error("invalid header name"))?,
                HeaderValue::from_str(v).map_err(|_| type_error("invalid header value"))?,
            );
        }
        prepared.body = if request.body_type == "none" {
            None
        } else {
            Some(request.body.clone())
        };
        if let Some(commit) = &network.commit {
            commit(&output.environment).map_err(type_error_owned)?;
        }
        let mut vars = context.get_data::<Host>().unwrap().variables.borrow_mut();
        vars.runtime.apply(&output.environment);
        for key in output.environment.keys() {
            vars.patch.global.remove(key);
            vars.patch.scope.remove(key);
            vars.patch.local.remove(key);
        }
    }
    let mut outcome = match execute(&prepared) {
        Ok(Some(outcome)) => outcome,
        Ok(None) => return Ok(JsValue::null()),
        Err(e) if e.contains(DENIED) => return Ok(JsValue::null()),
        Err(e) => return Err(type_error_owned(e)),
    };
    state
        .borrow_mut()
        .store_cookies(&outcome.set_cookies, &outcome.final_url);
    if !processor_internal
        && (200..300).contains(&outcome.status)
        && network.response_processor.applies("fetch")
    {
        let response = network_processor::run_response_processor(
            &network.response_processor.script,
            request,
            crate::models::runtime::ProcessorResponse {
                url: outcome.final_url.to_string(),
                status: outcome.status,
                headers: outcome.headers.into_iter().collect(),
                body: outcome.body,
            },
        )
        .map_err(|e| type_error_owned(e.message))?;
        if response.body.len() > MAX_BODY {
            return Err(type_error("responseProcessor: fetch output exceeds 8 MiB"));
        }
        outcome.headers = response.headers.into_iter().collect();
        outcome.body = response.body;
    }
    response_value(context, &outcome, config.response_type)
}

struct Prepared {
    client: Client,
    method: Method,
    url: Url,
    headers: HeaderMap,
    body: Option<Vec<u8>>,
    timeout: Duration,
    allowed_domain: String,
}

struct Outcome {
    status: u16,
    headers: Vec<(String, String)>,
    body: Vec<u8>,
    set_cookies: Vec<String>,
    final_url: Url,
}

fn request_url(state: &FetchState, raw_url: &str, config: &FetchConfig) -> Result<Url, String> {
    let mut url = resolve_url(&state.page_url, raw_url)?;
    if !config.params.is_empty() {
        let mut pairs = url.query_pairs_mut();
        for (name, value) in &config.params {
            pairs.append_pair(name, value);
        }
    }
    Ok(url)
}

fn prepare(
    state: &FetchState,
    raw_url: &str,
    config: &FetchConfig,
) -> Result<Option<Prepared>, String> {
    let url = request_url(state, raw_url, config)?;
    if !host_allowed(&url, &state.allowed_domain) {
        return Ok(None);
    }
    let headers = request_headers(state, &url, config)?;
    install_crypto_provider();
    let client = Client::builder()
        .redirect(redirect_policy(state.allowed_domain.clone()))
        .timeout(MAX_TIMEOUT)
        .build()
        .map_err(|error| error.to_string())?;
    Ok(Some(Prepared {
        client,
        method: config.method.clone(),
        url,
        headers,
        body: config.body.clone(),
        timeout: config.timeout,
        allowed_domain: state.allowed_domain.clone(),
    }))
}

fn execute(prepared: &Prepared) -> Result<Option<Outcome>, String> {
    let mut request = prepared
        .client
        .request(prepared.method.clone(), prepared.url.clone())
        .timeout(prepared.timeout)
        .headers(prepared.headers.clone());
    if let Some(body) = &prepared.body {
        request = request.body(body.clone());
    }
    let response = match request.send() {
        Ok(response) => response,
        Err(error) => {
            if error_contains(&error, DENIED) {
                return Ok(None);
            }
            return Err(error.to_string());
        }
    };
    let final_url = response.url().clone();
    if !host_allowed(&final_url, &prepared.allowed_domain) {
        return Ok(None);
    }
    let set_cookies = response
        .headers()
        .get_all(SET_COOKIE)
        .iter()
        .filter_map(|value| value.to_str().ok().map(str::to_owned))
        .collect::<Vec<_>>();
    let headers = grouped_headers(response.headers());
    let status = response.status().as_u16();
    let body = read_body(response)?;
    Ok(Some(Outcome {
        status,
        headers,
        body,
        set_cookies,
        final_url,
    }))
}

fn install_crypto_provider() {
    static INSTALL: std::sync::Once = std::sync::Once::new();
    INSTALL.call_once(|| {
        let _ = rustls::crypto::ring::default_provider().install_default();
    });
}

fn error_contains(error: &impl StdError, marker: &str) -> bool {
    if error.to_string().contains(marker) {
        return true;
    }
    let mut source = error.source();
    while let Some(current) = source {
        if current.to_string().contains(marker) {
            return true;
        }
        source = current.source();
    }
    false
}

fn redirect_policy(allowed_domain: String) -> redirect::Policy {
    redirect::Policy::custom(move |attempt| {
        if attempt.previous().len() >= 10 {
            return attempt.error(Error::other("too many redirects"));
        }
        if !host_allowed(attempt.url(), &allowed_domain) {
            return attempt.error(Error::other(DENIED));
        }
        attempt.follow()
    })
}

fn request_headers(
    state: &FetchState,
    url: &Url,
    config: &FetchConfig,
) -> Result<HeaderMap, String> {
    let mut headers = HeaderMap::new();
    for (name, value) in &config.headers {
        if name.eq_ignore_ascii_case("cookie") {
            continue;
        }
        let header_name = HeaderName::try_from(name.as_str())
            .map_err(|_| format!("invalid header name: {name}"))?;
        let header_value = HeaderValue::try_from(value.as_str())
            .map_err(|_| format!("invalid header value: {name}"))?;
        headers.insert(header_name, header_value);
    }
    if config.json_body
        && !headers
            .keys()
            .any(|name| name.as_str().eq_ignore_ascii_case("content-type"))
    {
        headers.insert(CONTENT_TYPE, HeaderValue::from_static("application/json"));
    }
    let cookie = cookie_header(state, url, config);
    if !cookie.is_empty() {
        let value =
            HeaderValue::try_from(cookie).map_err(|_| "invalid cookie header".to_owned())?;
        headers.insert(reqwest::header::COOKIE, value);
    }
    Ok(headers)
}

fn cookie_header(state: &FetchState, url: &Url, config: &FetchConfig) -> String {
    let mut pairs: BTreeMap<String, String> = BTreeMap::new();
    if config.with_cookies {
        let host = url.host_str().unwrap_or("").to_ascii_lowercase();
        let https = url.scheme() == "https";
        let path = url.path();
        for cookie in &state.cookies {
            if !cookie_matches(cookie, &host, path, https) {
                continue;
            }
            pairs.insert(cookie.name.clone(), cookie.value.clone());
        }
    }
    for (_, header) in config
        .headers
        .iter()
        .filter(|(name, _)| name.eq_ignore_ascii_case("cookie"))
    {
        for part in header.split(';') {
            if let Some((name, value)) = part.split_once('=') {
                pairs.insert(name.trim().to_owned(), value.trim().to_owned());
            }
        }
    }
    for (name, value) in &config.cookies {
        pairs.insert(name.clone(), value.clone());
    }
    pairs
        .into_iter()
        .map(|(name, value)| format!("{name}={value}"))
        .collect::<Vec<_>>()
        .join("; ")
}

fn cookie_matches(cookie: &ParserCookie, host: &str, path: &str, https: bool) -> bool {
    if cookie.expired || (cookie.secure && !https) {
        return false;
    }
    if !domain_matches(host, &cookie.domain, cookie.host_only) {
        return false;
    }
    path_matches(path, &cookie.path)
}

fn domain_matches(host: &str, domain: &str, host_only: bool) -> bool {
    let host = host.trim_end_matches('.').to_ascii_lowercase();
    let domain = domain
        .trim_start_matches('.')
        .trim_end_matches('.')
        .to_ascii_lowercase();
    if domain.is_empty() {
        return false;
    }
    if host_only {
        host == domain
    } else {
        host == domain || host.ends_with(&format!(".{domain}"))
    }
}

fn path_matches(request_path: &str, cookie_path: &str) -> bool {
    let cookie_path = if cookie_path.is_empty() {
        "/"
    } else {
        cookie_path
    };
    if request_path == cookie_path {
        return true;
    }
    if request_path.starts_with(cookie_path)
        && (cookie_path.ends_with('/') || request_path[cookie_path.len()..].starts_with('/'))
    {
        return true;
    }
    false
}

impl FetchState {
    fn store_cookies(&mut self, set_cookies: &[String], url: &Url) {
        for raw in set_cookies {
            apply_set_cookie(&mut self.cookies, raw, url);
        }
    }
}

fn apply_set_cookie(cookies: &mut Vec<ParserCookie>, raw: &str, url: &Url) {
    let Some((name, value, attributes)) = split_set_cookie(raw) else {
        return;
    };
    if !cookie_token(&name) || value.contains(['\r', '\n']) {
        return;
    }
    let host = url
        .host_str()
        .unwrap_or("")
        .trim_end_matches('.')
        .to_ascii_lowercase();
    if host.is_empty() {
        return;
    }
    let mut domain = host.clone();
    let mut host_only = true;
    let mut path = default_cookie_path(url.path());
    let mut secure = false;
    let mut remove = false;
    for attribute in attributes {
        let (key, attr_value) = attribute
            .split_once('=')
            .map(|(key, value)| (key.trim(), value.trim()))
            .unwrap_or((attribute.trim(), ""));
        match key.to_ascii_lowercase().as_str() {
            "domain" => {
                let attr_domain = attr_value
                    .trim_start_matches('.')
                    .trim_end_matches('.')
                    .to_ascii_lowercase();
                if attr_domain.is_empty() || !domain_matches(&host, &attr_domain, false) {
                    return;
                }
                domain = attr_domain;
                host_only = false;
            }
            "path" if attr_value.starts_with('/') => path = attr_value.to_owned(),
            "secure" => secure = true,
            "max-age" if attr_value.parse::<i64>().ok().is_none_or(|age| age <= 0) => {
                remove = true;
            }
            _ => {}
        }
    }
    cookies.retain(|cookie| {
        !(cookie.name == name
            && cookie.domain.eq_ignore_ascii_case(&domain)
            && cookie.path == path
            && cookie.host_only == host_only)
    });
    if !remove {
        cookies.push(ParserCookie {
            name,
            value,
            domain,
            path,
            secure,
            host_only,
            expired: false,
        });
    }
}

fn split_set_cookie(raw: &str) -> Option<(String, String, Vec<String>)> {
    let mut parts = raw
        .split(';')
        .map(str::trim)
        .filter(|part| !part.is_empty());
    let pair = parts.next()?;
    let (name, value) = pair.split_once('=')?;
    let name = name.trim();
    if name.is_empty() {
        return None;
    }
    Some((
        name.to_owned(),
        value.trim().to_owned(),
        parts.map(str::to_owned).collect(),
    ))
}

fn default_cookie_path(path: &str) -> String {
    match path.rfind('/') {
        Some(index) if index > 0 => path[..index].to_owned(),
        _ => "/".to_owned(),
    }
}

fn cookie_token(value: &str) -> bool {
    !value.is_empty()
        && value.bytes().all(|byte| {
            byte.is_ascii_alphanumeric()
                || matches!(
                    byte,
                    b'!' | b'#'
                        | b'$'
                        | b'%'
                        | b'&'
                        | b'\''
                        | b'*'
                        | b'+'
                        | b'-'
                        | b'.'
                        | b'^'
                        | b'_'
                        | b'`'
                        | b'|'
                        | b'~'
                )
        })
}

fn resolve_url(page_url: &str, raw_url: &str) -> Result<Url, String> {
    let raw_url = raw_url.trim();
    if raw_url.is_empty() {
        return Err("URL must not be empty".to_owned());
    }
    let url = if let Ok(url) = Url::parse(raw_url) {
        url
    } else if page_url.trim().is_empty() {
        return Err("relative URL requires a page URL".to_owned());
    } else {
        let base = Url::parse(page_url.trim()).map_err(|_| "page URL is invalid".to_owned())?;
        base.join(raw_url)
            .map_err(|_| "URL is invalid".to_owned())?
    };
    if url.scheme() != "http" && url.scheme() != "https" {
        return Err("URL scheme must be http or https".to_owned());
    }
    if url.host_str().is_none() {
        return Err("URL must include a host".to_owned());
    }
    Ok(url)
}

pub(super) fn host_allowed(url: &Url, allowed_domain: &str) -> bool {
    let allowed = allowed_hosts(allowed_domain);
    if allowed.is_empty() {
        return true;
    }
    let Some(host) = url.host_str() else {
        return false;
    };
    let host = normalize_host(host);
    allowed.iter().any(|item| item == &host)
}

fn allowed_hosts(allowed_domain: &str) -> Vec<String> {
    allowed_domain
        .split('\n')
        .map(normalize_host)
        .filter(|host| !host.is_empty())
        .collect()
}

fn normalize_host(host: &str) -> String {
    host.trim().trim_end_matches('.').to_ascii_lowercase()
}

fn grouped_headers(headers: &HeaderMap) -> Vec<(String, String)> {
    let mut grouped: BTreeMap<String, Vec<String>> = BTreeMap::new();
    for (name, value) in headers {
        let Ok(value) = value.to_str() else {
            continue;
        };
        grouped
            .entry(name.as_str().to_ascii_lowercase())
            .or_default()
            .push(value.to_owned());
    }
    grouped
        .into_iter()
        .map(|(name, values)| (name, values.join(",")))
        .collect()
}

fn read_body(mut response: reqwest::blocking::Response) -> Result<Vec<u8>, String> {
    let mut body = Vec::new();
    let mut chunk = [0_u8; 8192];
    loop {
        let read = response
            .read(&mut chunk)
            .map_err(|error| error.to_string())?;
        if read == 0 {
            break;
        }
        if body.len().saturating_add(read) > MAX_BODY {
            return Err("response body exceeds 8 MiB".to_owned());
        }
        body.extend_from_slice(&chunk[..read]);
    }
    Ok(body)
}

#[derive(Clone, Copy)]
enum FetchResponseType {
    Text,
    Json,
    Bytes,
}

fn response_value(
    context: &mut Context,
    outcome: &Outcome,
    response_type: FetchResponseType,
) -> JsResult<JsValue> {
    let data = match response_type {
        FetchResponseType::Json => {
            let json = serde_json::from_slice::<Value>(&outcome.body)
                .map_err(|error| type_error_owned(format!("invalid JSON: {error}")))?;
            JsValue::from_json(&json, context)?
        }
        FetchResponseType::Text => JsString::from(
            String::from_utf8(outcome.body.clone())
                .map_err(|_| type_error("invalid UTF-8 response"))?,
        )
        .into(),
        FetchResponseType::Bytes => super::processor_tools::array(outcome.body.clone(), context)?,
    };
    let headers = {
        let mut headers = ObjectInitializer::new(context);
        for (name, value) in &outcome.headers {
            headers.property(
                JsString::from(name.as_str()),
                JsString::from(value.as_str()),
                Attribute::all(),
            );
        }
        headers.build()
    };
    Ok(ObjectInitializer::new(context)
        .property(js_string!("data"), data, Attribute::all())
        .property(
            js_string!("status"),
            f64::from(outcome.status),
            Attribute::all(),
        )
        .property(js_string!("headers"), headers, Attribute::all())
        .build()
        .into())
}

fn parse_config(value: Option<&JsValue>, context: &mut Context) -> JsResult<FetchConfig> {
    let Some(value) = value.filter(|value| !value.is_undefined() && !value.is_null()) else {
        return Ok(FetchConfig::default_config());
    };
    let json = value
        .to_json(context)?
        .ok_or_else(|| type_error("config must be an object"))?;
    let Value::Object(fields) = json else {
        return Err(type_error("config must be an object"));
    };
    for key in fields.keys() {
        if !matches!(
            key.as_str(),
            "method"
                | "headers"
                | "withCookies"
                | "cookies"
                | "params"
                | "data"
                | "timeout"
                | "responseType"
                | "context"
        ) {
            return Err(type_error_owned(format!("unknown config field: {key}")));
        }
    }
    let method = match fields.get("method") {
        None | Some(Value::Null) => Method::GET,
        Some(Value::String(method)) => {
            Method::from_bytes(method.trim().to_ascii_uppercase().as_bytes())
                .map_err(|_| type_error("method must be an HTTP method"))?
        }
        Some(_) => return Err(type_error("method must be a string")),
    };
    let headers = string_map(fields.get("headers"), "headers")?;
    let with_cookies = match fields.get("withCookies") {
        None | Some(Value::Null) => true,
        Some(Value::Bool(value)) => *value,
        Some(_) => return Err(type_error("withCookies must be a boolean")),
    };
    let cookies = string_map(fields.get("cookies"), "cookies")?;
    let params = param_map(fields.get("params"))?;
    let (body, json_body) = request_body(fields.get("data"))?;
    let timeout = match fields.get("timeout") {
        None | Some(Value::Null) => MAX_TIMEOUT,
        Some(Value::Number(number)) => {
            let millis = number
                .as_f64()
                .filter(|value| value.is_finite())
                .ok_or_else(|| type_error("timeout must be a finite number"))?;
            if millis < 1.0 {
                return Err(type_error("timeout must be at least 1 millisecond"));
            }
            Duration::from_millis(millis.min(MAX_TIMEOUT.as_millis() as f64) as u64)
        }
        Some(_) => return Err(type_error("timeout must be a number")),
    };
    let response_type = match fields.get("responseType") {
        None | Some(Value::Null) => FetchResponseType::Text,
        Some(Value::String(value)) if value == "text" => FetchResponseType::Text,
        Some(Value::String(value)) if value == "json" => FetchResponseType::Json,
        Some(Value::String(value)) if value == "bytes" => FetchResponseType::Bytes,
        Some(_) => return Err(type_error("responseType must be text, json or bytes")),
    };
    Ok(FetchConfig {
        method,
        headers,
        with_cookies,
        cookies,
        params,
        body,
        json_body,
        timeout,
        response_type,
        context_json: match fields.get("context") {
            None => "{}".into(),
            Some(v) if v.is_object() => v.to_string(),
            _ => return Err(type_error("context must be an object")),
        },
    })
}

impl FetchConfig {
    fn default_config() -> Self {
        Self {
            method: Method::GET,
            headers: Vec::new(),
            with_cookies: true,
            cookies: Vec::new(),
            params: Vec::new(),
            body: None,
            json_body: false,
            timeout: MAX_TIMEOUT,
            response_type: FetchResponseType::Text,
            context_json: "{}".into(),
        }
    }
}

fn string_map(value: Option<&Value>, field: &str) -> JsResult<Vec<(String, String)>> {
    let Some(value) = value.filter(|value| !value.is_null()) else {
        return Ok(Vec::new());
    };
    let Value::Object(entries) = value else {
        return Err(type_error_owned(format!("{field} must be an object")));
    };
    let mut pairs = Vec::with_capacity(entries.len());
    for (key, value) in entries {
        let Value::String(value) = value else {
            return Err(type_error_owned(format!("{field} values must be strings")));
        };
        if !cookie_token(key) && field == "cookies" {
            return Err(type_error("cookie name is invalid"));
        }
        if field == "cookies" && value.chars().any(|ch| matches!(ch, ';' | '\r' | '\n')) {
            return Err(type_error("cookie value is invalid"));
        }
        pairs.push((key.clone(), value.clone()));
    }
    Ok(pairs)
}

fn param_map(value: Option<&Value>) -> JsResult<Vec<(String, String)>> {
    let Some(value) = value.filter(|value| !value.is_null()) else {
        return Ok(Vec::new());
    };
    let Value::Object(entries) = value else {
        return Err(type_error("params must be an object"));
    };
    let mut pairs = Vec::with_capacity(entries.len());
    for (key, value) in entries {
        let text = match value {
            Value::String(value) => value.clone(),
            Value::Bool(value) => value.to_string(),
            Value::Number(value) => {
                if let Some(integer) = value.as_i64() {
                    integer.to_string()
                } else if let Some(number) = value.as_f64().filter(|number| number.is_finite()) {
                    number.to_string()
                } else {
                    return Err(type_error("params values must be finite"));
                }
            }
            _ => {
                return Err(type_error(
                    "params values must be string, number, or boolean",
                ));
            }
        };
        pairs.push((key.clone(), text));
    }
    Ok(pairs)
}

fn request_body(value: Option<&Value>) -> JsResult<(Option<Vec<u8>>, bool)> {
    match value {
        None | Some(Value::Null) => Ok((None, false)),
        Some(Value::String(value)) => Ok((Some(value.as_bytes().to_vec()), false)),
        Some(value @ (Value::Object(_) | Value::Array(_))) => {
            let body =
                serde_json::to_vec(value).map_err(|error| type_error_owned(error.to_string()))?;
            Ok((Some(body), true))
        }
        Some(_) => Err(type_error("data must be a string, object, or array")),
    }
}

fn type_error(message: &'static str) -> boa_engine::JsError {
    JsNativeError::typ().with_message(message).into()
}

fn type_error_owned(message: String) -> boa_engine::JsError {
    JsNativeError::typ().with_message(message).into()
}

fn string_arg(args: &[JsValue], index: usize) -> JsResult<String> {
    args.get(index)
        .and_then(JsValue::as_string)
        .map(|value| value.to_std_string_escaped())
        .ok_or_else(|| type_error("expected a string argument"))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn url(value: &str) -> Url {
        Url::parse(value).unwrap()
    }

    #[test]
    fn safe_domain_allows_only_listed_hosts() {
        let allowed = "e-hentai.org\napi.e-hentai.org";
        for host in [
            "https://e-hentai.org/a",
            "https://api.e-hentai.org/api",
            "https://API.E-HENTAI.ORG/",
        ] {
            assert!(host_allowed(&url(host), allowed), "{host}");
        }
        for host in [
            "https://forums.e-hentai.org/",
            "https://e-hentai.org.cn/",
            "https://not-e-hentai.org/",
            "https://e-hentai.org.evil.com/",
            "http://1.2.3.4/",
        ] {
            assert!(!host_allowed(&url(host), allowed), "{host}");
        }
        assert!(!host_allowed(
            &url("https://cdn.example.co.uk/"),
            "blog.example.co.uk"
        ));
        assert!(host_allowed(&url("http://127.0.0.1/a"), "127.0.0.1"));
        assert!(!host_allowed(&url("http://127.0.0.2/"), "127.0.0.1"));
        assert!(host_allowed(&url("https://anywhere.test/"), ""));
    }

    #[test]
    fn stored_cookies_match_host_path_and_security() {
        let cookies = vec![
            ParserCookie {
                name: "session".into(),
                value: "site".into(),
                domain: "e-hentai.org".into(),
                path: "/".into(),
                secure: true,
                host_only: false,
                expired: false,
            },
            ParserCookie {
                name: "local".into(),
                value: "host".into(),
                domain: "api.e-hentai.org".into(),
                path: "/account".into(),
                secure: false,
                host_only: true,
                expired: false,
            },
        ];
        let state = FetchState {
            processor_internal: false,
            network: NetworkConfig::default(),
            internal_fetch_count: 0,
            started: Instant::now(),
            cookies,
            page_url: String::new(),
            allowed_domain: String::new(),
        };
        let config = FetchConfig::default_config();
        let https = cookie_header(&state, &url("https://api.e-hentai.org/account/1"), &config);
        assert!(https.contains("session=site"), "{https}");
        assert!(https.contains("local=host"), "{https}");
        let http = cookie_header(&state, &url("http://api.e-hentai.org/account/1"), &config);
        assert!(!http.contains("session="), "{http}");
        assert!(http.contains("local=host"), "{http}");
        let other_path = cookie_header(&state, &url("https://api.e-hentai.org/other"), &config);
        assert!(!other_path.contains("local="), "{other_path}");
        let other_host = cookie_header(&state, &url("https://files.e-hentai.org/account"), &config);
        assert!(!other_host.contains("local="), "{other_host}");
        let mut without = FetchConfig::default_config();
        without.with_cookies = false;
        without.cookies.push(("extra".into(), "1".into()));
        let header = cookie_header(&state, &url("https://api.e-hentai.org/account"), &without);
        assert_eq!(header, "extra=1");
    }

    #[test]
    fn set_cookie_updates_only_the_memory_jar() {
        let mut cookies = Vec::new();
        apply_set_cookie(
            &mut cookies,
            "session=abc; Path=/; Secure",
            &url("https://e-hentai.org/g/1"),
        );
        apply_set_cookie(
            &mut cookies,
            "gone=1; Max-Age=0; Path=/",
            &url("https://e-hentai.org/"),
        );
        assert_eq!(cookies.len(), 1);
        assert_eq!(cookies[0].name, "session");
        assert!(cookies[0].secure);
        assert!(cookies[0].host_only);
        apply_set_cookie(
            &mut cookies,
            "shared=1; Domain=e-hentai.org; Path=/",
            &url("https://api.e-hentai.org/"),
        );
        assert!(
            cookies
                .iter()
                .any(|cookie| cookie.name == "shared" && !cookie.host_only)
        );
        apply_set_cookie(
            &mut cookies,
            "foreign=1; Domain=evil.test; Path=/",
            &url("https://e-hentai.org/"),
        );
        assert!(cookies.iter().all(|cookie| cookie.name != "foreign"));
    }
}
