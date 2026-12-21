use super::*;
use route::Headers;
use std::time::{Duration, Instant};
use tokio::sync::watch;

struct Response {
    url: String,
    status: u16,
    headers: Headers,
    body: Vec<u8>,
    attempts: Vec<Value>,
    read: u64,
}
type Outcome = Result<Arc<Response>, String>;
struct Flight {
    read: u64,
    waiters: usize,
    stop: CancellationToken,
    rx: watch::Receiver<Option<Outcome>>,
}
#[derive(Default)]
pub(super) struct Cache {
    entries: HashMap<String, (Instant, Arc<Response>)>,
    flights: HashMap<u64, Flight>,
    latest: HashMap<String, u64>,
}
impl Cache {
    #[cfg(test)]
    pub(super) fn advance(&mut self, elapsed: Duration) {
        for (deadline, _) in self.entries.values_mut() {
            *deadline -= elapsed;
        }
    }
    pub(super) fn stats(&self, images: usize) -> Value {
        json!({"images":images,"cache":self.entries.len(),"requests":self.flights.len(),"waiters":self.flights.values().map(|f|f.waiters).sum::<usize>()})
    }
    fn finish(&mut self, key: &Option<String>, read: u64, ttl: Duration, outcome: &Outcome) {
        self.flights.remove(&read);
        if let Some(key) = key
            && self.latest.get(key) == Some(&read)
        {
            self.latest.remove(key);
            if let Ok(raw) = outcome
                && (200..300).contains(&raw.status)
            {
                self.entries
                    .insert(key.clone(), (Instant::now() + ttl, raw.clone()));
            }
        }
    }
}
impl Session {
    pub(super) async fn fetch(
        self: Arc<Self>,
        q: Value,
        token: CancellationToken,
        upload: Option<Vec<u8>>,
    ) -> Result<(Value, Option<Vec<u8>>), String> {
        let route = Route::new(&self, &q)?.with_upload(upload);
        let ttl =
            Duration::from_secs_f64(q["cache"].as_f64().unwrap_or_default().clamp(0., 31536000.));
        let key = if ttl.is_zero() {
            None
        } else if let Some(k) = q["cacheKey"].as_str() {
            Some(format!("explicit:{k}"))
        } else if route.method == "GET" {
            Some(route.url.to_string())
        } else {
            None
        };
        let format = q["format"].as_str().unwrap_or("auto").to_owned();
        let timeout =
            Duration::from_millis(q["timeout"].as_u64().unwrap_or(30000).clamp(1, 300000));
        let (mut rx, read, state) = {
            let mut cache = self.cache.lock().unwrap();
            cache
                .entries
                .retain(|_, (until, _)| *until > Instant::now());
            let existing = key.as_ref().filter(|_| q["refresh"] != true);
            if let Some((_, response)) = existing.and_then(|k| cache.entries.get(k)).cloned() {
                drop(cache);
                return response.decode(&format, "hit");
            }
            if let Some(id) = existing.and_then(|k| cache.latest.get(k)).copied()
                && let Some(f) = cache.flights.get_mut(&id)
            {
                f.waiters += 1;
                (f.rx.clone(), f.read, "joined")
            } else {
                let read = self.serial.fetch_add(1, Ordering::Relaxed);
                let stop = CancellationToken::new();
                let (tx, rx) = watch::channel(None);
                cache.flights.insert(
                    read,
                    Flight {
                        read,
                        waiters: 1,
                        stop: stop.clone(),
                        rx: rx.clone(),
                    },
                );
                if let Some(k) = &key {
                    cache.latest.insert(k.clone(), read);
                }
                let session = self.clone();
                let k = key.clone();
                IO.spawn(async move {
                    let result = tokio::select! {
                        biased;
                        _ = stop.cancelled() => Err("cancelled".into()),
                        result = session.transfer(route, timeout, read) => result,
                    };
                    session.cache.lock().unwrap().finish(&k, read, ttl, &result);
                    let _ = tx.send(Some(result));
                });
                (rx, read, "network")
            }
        };
        tokio::select! {
            biased;
            _ = token.cancelled() => {
                let mut cache = self.cache.lock().unwrap();
                if let Some(f) = cache.flights.get_mut(&read) {
                    f.waiters -= 1;
                    if f.waiters == 0 {
                        f.stop.cancel();
                        cache.finish(&key, read, ttl, &Err("cancelled".into()));
                    }
                }
                Err("cancelled".into())
            }
            done = rx.changed() => {
                done.map_err(|_| "request worker exited")?;
                let result = rx.borrow().clone().ok_or("missing response")??;
                result.decode(&format, state)
            }
        }
    }
    pub(super) async fn next_response(
        &self,
        route: &mut Route,
        timeout: Duration,
        attempts: &mut Vec<Value>,
        reason: &mut &'static str,
    ) -> Result<reqwest::Response, String> {
        loop {
            let mut req = self
                .client
                .request(
                    route.method.parse().map_err(|_| "method")?,
                    route.url.clone(),
                )
                .timeout(timeout);
            for (k, v) in route.prepare(self)? {
                req = req.header(k, v)
            }
            if let Some(b) = &route.body {
                req = req.body(b.clone())
            }
            let response = match req.send().await {
                Ok(r) => r,
                Err(e) => {
                    let mut cause = std::error::Error::source(&e);
                    let mut tls = false;
                    while let Some(err) = cause {
                        tls |= err.is::<rustls::Error>()
                            || err.to_string().to_ascii_lowercase().contains("certificate")
                            || err.to_string().contains("TLS");
                        cause = err.source();
                    }
                    if tls {
                        return Err("TLS validation failed".into());
                    }
                    attempts.push(json!({"url":route.url.as_str(),"status":0,"reason":reason}));
                    if (e.is_connect() || e.is_timeout()) && route.advance(self, 0, None, &[])? {
                        *reason = "mirror";
                        continue;
                    }
                    return Err(if e.is_timeout() {
                        "timeout"
                    } else {
                        "transport failed"
                    }
                    .into());
                }
            };
            let status = response.status().as_u16();
            let headers = response.headers();
            let cookies = headers
                .get_all("set-cookie")
                .iter()
                .filter_map(|v| v.to_str().ok().map(String::from))
                .collect::<Vec<_>>();
            attempts.push(json!({"url":route.url.as_str(),"status":status,"reason":reason}));
            if route.advance(
                self,
                status,
                headers.get("location").and_then(|v| v.to_str().ok()),
                &cookies,
            )? {
                *reason = if status >= 500 { "mirror" } else { "redirect" };
                continue;
            }
            return Ok(response);
        }
    }
    async fn transfer(&self, mut route: Route, timeout: Duration, read: u64) -> Outcome {
        let mut attempts = vec![];
        let mut reason = "initial";
        loop {
            let response = self
                .next_response(&mut route, timeout, &mut attempts, &mut reason)
                .await?;
            let status = response.status().as_u16();
            let headers = response.headers();
            let headers = headers
                .iter()
                .filter(|(k, _)| {
                    !matches!(
                        k.as_str(),
                        "set-cookie"
                            | "set-cookie2"
                            | "cookie"
                            | "cookie2"
                            | "authorization"
                            | "proxy-authorization"
                    )
                })
                .filter_map(|(k, v)| Some((k.to_string(), v.to_str().ok()?.to_owned())))
                .collect();
            let body = match response.bytes().await {
                Ok(v) => v.to_vec(),
                Err(e) if e.is_timeout() && route.advance(self, 0, None, &[])? => {
                    reason = "mirror";
                    continue;
                }
                Err(_) => return Err("response read failed".into()),
            };
            return Ok(Arc::new(Response {
                url: route.url.to_string(),
                status,
                headers,
                body,
                attempts,
                read,
            }));
        }
    }
}
impl Response {
    fn decode(&self, format: &str, state: &str) -> Result<(Value, Option<Vec<u8>>), String> {
        let mut result = json!({"status":self.status,"url":self.url,"headers":self.headers,"readId":self.read,"state":state});
        if state == "network" {
            result["attempts"] = json!(self.attempts);
        }
        let mime = self
            .headers
            .get("content-type")
            .map(|m| m.to_ascii_lowercase())
            .unwrap_or_default();
        let auto = format == "auto";
        let format = if format != "auto" {
            format
        } else if mime.contains("json") {
            "json"
        } else if mime.contains("html") {
            "html"
        } else if mime.contains("xml") {
            "xml"
        } else if mime.contains("octet-stream") || mime.starts_with("image/") {
            "bytes"
        } else {
            "text"
        };
        if !(200..300).contains(&self.status) {
            // Keep status and Retry-After even if an error page has invalid encoding.
            result["format"] = json!("text");
            Ok((result, None))
        } else if format == "bytes" {
            result["format"] = json!("bytes");
            Ok((result, Some(self.body.clone())))
        } else {
            let encoding = mime
                .split(';')
                .skip(1)
                .find_map(|v| v.trim().strip_prefix("charset="))
                .and_then(|label| {
                    encoding_rs::Encoding::for_label(label.trim_matches('"').as_bytes())
                })
                .unwrap_or(encoding_rs::UTF_8);
            let (body, _, bad) = encoding.decode(&self.body);
            if bad {
                return Err(format!("decode {format} failed"));
            }
            let leading = body.trim_start();
            let format = if auto && format == "text" && mime.is_empty() {
                if leading.starts_with("<?xml") {
                    "xml"
                } else if leading.starts_with('<') {
                    "html"
                } else if leading.starts_with(['{', '[']) {
                    "json"
                } else {
                    "text"
                }
            } else {
                format
            };
            result["format"] = json!(format);
            result["body"] = json!(body);
            Ok((result, None))
        }
    }
}
