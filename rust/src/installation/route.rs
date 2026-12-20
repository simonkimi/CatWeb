// Both transports advance exactly one authorized hop at a time.
use super::*;
use std::collections::{BTreeMap, HashSet};
pub(super) type Headers = BTreeMap<String, String>;
fn normalize(host: &str) -> Result<String, String> {
    if host.is_empty()
        || host.contains(['/', ':', '@', '?', '#', '\\', '*']) && !host.starts_with('[')
    {
        return Err("invalid connect host".into());
    }
    let u = Url::parse(&format!("http://{host}/")).map_err(|_| "invalid connect")?;
    if u.path() != "/"
        || u.port().is_some()
        || u.query().is_some()
        || u.fragment().is_some()
        || !u.username().is_empty()
    {
        return Err("invalid connect".into());
    }
    Ok(u.host_str()
        .ok_or("missing host")?
        .trim_end_matches('.')
        .into())
}
pub(super) struct Policy(Vec<String>);
impl Policy {
    pub(super) fn new(hosts: Vec<String>) -> Result<Self, String> {
        let mut patterns = Vec::new();
        for h in hosts {
            patterns.push(if h == "*" {
                h
            } else if let Some(s) = h.strip_prefix("*.") {
                format!(".{}", normalize(s)?)
            } else {
                normalize(&h)?
            });
        }
        Ok(Self(patterns))
    }
    pub(super) fn check(&self, raw: &str) -> Result<Url, String> {
        let mut url = Url::parse(raw).map_err(|_| "invalid URL")?;
        if !matches!(url.scheme(), "http" | "https")
            || !url.username().is_empty()
            || url.password().is_some()
        {
            return Err("expected HTTP(S) without credentials".into());
        }
        let host = url
            .host_str()
            .ok_or("missing host")?
            .trim_end_matches('.')
            .to_owned();
        if host.is_empty()
            || !self.0.iter().any(|p| {
                p == "*"
                    || p == &host
                    || (p.starts_with('.') && host.len() > p.len() && host.ends_with(p))
            })
        {
            return Err(format!("connect denied: {host}"));
        }
        url.set_host(Some(&host)).map_err(|_| "invalid host")?;
        url.set_fragment(None);
        Ok(url)
    }
}
pub(super) struct Route {
    pub url: Url,
    pub method: String,
    pub headers: Headers,
    pub body: Option<Vec<u8>>,
    group: Option<String>,
    candidates: Vec<(usize, Url)>,
    index: usize,
    visited: HashSet<String>,
    hops: usize,
    initial: (String, Headers, Option<Vec<u8>>),
}
impl Route {
    pub fn new(s: &Session, q: &Value) -> Result<Self, String> {
        let mut headers = Headers::new();
        if let Some(entries) = q["headers"].as_object() {
            for (k, v) in entries {
                let k = k.to_ascii_lowercase();
                let v = v.as_str().ok_or("invalid header")?;
                if matches!(
                    k.as_str(),
                    "host"
                        | "cookie"
                        | "cookie2"
                        | "set-cookie"
                        | "set-cookie2"
                        | "content-length"
                        | "transfer-encoding"
                        | "proxy-authorization"
                        | "connection"
                ) || reqwest::header::HeaderName::from_bytes(k.as_bytes()).is_err()
                    || reqwest::header::HeaderValue::from_str(v).is_err()
                {
                    return Err("forbidden header".into());
                }
                headers.insert(k, v.to_owned());
            }
        }
        let mut candidates = vec![];
        let mut group = None;
        if let Some(bases) = q["url"]["mirrors"].as_array() {
            let path = q["url"]["path"].as_str().ok_or("mirror path")?;
            if !path.starts_with('/') || path.starts_with("//") || path.contains('\\') {
                return Err("expected relative mirror path".into());
            }
            let key = q["url"]["mirrors"].to_string();
            for (i, b) in bases.iter().enumerate() {
                let base = s.policy.check(b.as_str().ok_or("mirror")?)?;
                let url = base.join(path).map_err(|_| "invalid mirror path")?;
                if candidates.iter().any(|(_, u)| u == &url) {
                    return Err("duplicate mirror".into());
                }
                candidates.push((i, url));
            }
            if candidates.is_empty() {
                return Err("empty mirror".into());
            }
            let start = s.preferred.lock().unwrap().get(&key).copied().unwrap_or(0);
            candidates.rotate_left(start);
            group = Some(key);
        } else {
            candidates.push((0, s.policy.check(q["url"].as_str().ok_or("url")?)?));
        }
        let url = candidates[0].1.clone();
        let method = q["method"].as_str().unwrap_or("GET").to_ascii_uppercase();
        if !matches!(
            method.as_str(),
            "GET" | "HEAD" | "POST" | "PUT" | "DELETE" | "PATCH" | "OPTIONS"
        ) {
            return Err("invalid method".into());
        }
        let body = match q.get("body") {
            Some(Value::String(v)) => Some(v.as_bytes().to_vec()),
            Some(v) => {
                Some(serde_json::from_value::<Vec<u8>>(v.clone()).map_err(|_| "invalid bytes")?)
            }
            None => None,
        };
        Ok(Self {
            visited: HashSet::from([url.to_string()]),
            initial: (method.clone(), headers.clone(), body.clone()),
            url,
            method,
            headers,
            body,
            group,
            candidates,
            index: 0,
            hops: 0,
        })
    }
    pub fn with_upload(mut self, bytes: Option<Vec<u8>>) -> Self {
        if bytes.is_some() {
            self.initial.2 = bytes.clone();
            self.body = bytes;
        }
        self
    }
    pub fn prepare(&self, s: &Session) -> Result<Headers, String> {
        s.policy.check(self.url.as_str())?;
        let mut headers = self.headers.clone();
        let pairs = s.store.lock().unwrap().matching(&self.url, false)?;
        if !pairs.is_empty() {
            headers.insert(
                "cookie".into(),
                pairs
                    .into_iter()
                    .map(|(k, v)| format!("{k}={v}"))
                    .collect::<Vec<_>>()
                    .join("; "),
            );
        }
        Ok(headers)
    }
    pub fn advance(
        &mut self,
        s: &Session,
        status: u16,
        location: Option<&str>,
        cookies: &[String],
    ) -> Result<bool, String> {
        for cookie in cookies {
            let _ = s.store.lock().unwrap().save(&self.url, cookie, false);
        }
        if matches!(status, 301 | 302 | 303 | 307 | 308) {
            let target = self
                .url
                .join(location.ok_or("missing Location")?)
                .map_err(|_| "invalid redirect")?;
            let next = s.policy.check(target.as_str())?;
            if self.hops >= 10 || !self.visited.insert(next.to_string()) {
                return Err("redirect loop or limit".into());
            }
            self.hops += 1;
            if next.origin() != self.url.origin() {
                self.headers.retain(|k, _| {
                    matches!(
                        k.as_str(),
                        "accept" | "accept-language" | "user-agent" | "content-type"
                    )
                });
            }
            if (status == 303 && self.method != "HEAD")
                || (matches!(status, 301 | 302) && self.method == "POST")
            {
                self.method = "GET".into();
                self.body = None;
                self.headers.remove("content-type");
            }
            self.url = next;
            return Ok(true);
        }
        if matches!(status, 0 | 502..=504) && self.index + 1 < self.candidates.len() {
            self.index += 1;
            self.url = self.candidates[self.index].1.clone();
            self.visited = HashSet::from([self.url.to_string()]);
            (self.method, self.headers, self.body) = self.initial.clone();
            return Ok(true);
        }
        if (200..300).contains(&status)
            && let Some(group) = &self.group
        {
            s.preferred
                .lock()
                .unwrap()
                .insert(group.clone(), self.candidates[self.index].0);
        }
        Ok(false)
    }
}
