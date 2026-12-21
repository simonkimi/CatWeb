mod network;
mod route;
mod store;
use reqwest::Url;
use route::{Policy, Route};
use serde_json::{Value, json};
use std::{
    collections::HashMap,
    sync::{
        Arc, LazyLock, Mutex,
        atomic::{AtomicU64, Ordering},
    },
};
use store::Store;
use tokio_util::sync::CancellationToken;
pub(crate) static IO: LazyLock<tokio::runtime::Runtime> = LazyLock::new(|| {
    tokio::runtime::Builder::new_multi_thread()
        .worker_threads(4)
        .enable_all()
        .build()
        .unwrap()
});
pub(crate) struct Session {
    policy: Policy,
    cookies: bool,
    store: Mutex<Store>,
    client: reqwest::Client,
    preferred: Mutex<HashMap<String, usize>>,
    images: Mutex<HashMap<u64, Route>>,
    serial: AtomicU64,
    cache: Mutex<network::Cache>,
}
impl Session {
    pub(crate) fn open(
        id: String,
        dir: String,
        hosts: Vec<String>,
        cookies: bool,
    ) -> Result<Arc<Self>, String> {
        let id = uuid::Uuid::parse_str(&id).map_err(|_| "invalid installation UUID")?;
        let policy = Policy::new(hosts)?;
        let _ = rustls::crypto::ring::default_provider().install_default();
        let client = reqwest::Client::builder()
            .redirect(reqwest::redirect::Policy::none())
            .retry(reqwest::retry::never())
            .build()
            .map_err(|e| e.to_string())?;
        std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
        let db = Store::open(&std::path::Path::new(&dir).join(format!("{id}.sqlite")))?;
        Ok(Arc::new(Self {
            policy,
            cookies,
            store: Mutex::new(db),
            client,
            preferred: Mutex::default(),
            images: Mutex::default(),
            serial: AtomicU64::new(1),
            cache: Mutex::default(),
        }))
    }
    pub(crate) fn bind(
        &self,
        name: String,
        path: Option<String>,
        table: String,
    ) -> Result<(), String> {
        self.store.lock().unwrap().bind(&name, path, table)
    }
    pub(crate) fn preferences(&self, key: &str, value: Option<String>) -> Result<String, String> {
        self.store
            .lock()
            .map_err(|_| "store closed")?
            .preferences(key, value)
    }
    pub(crate) fn login(&self, url: &str, names: &[String]) -> Result<bool, String> {
        let pairs = self
            .store
            .lock()
            .unwrap()
            .matching(&self.policy.check(url)?, false)?;
        Ok(names.iter().all(|n| pairs.iter().any(|(k, _)| k == n)))
    }
    fn local(&self, q: &Value) -> Result<Value, String> {
        let mut store = self.store.lock().unwrap();
        if q["op"] != "cookies" {
            return store.call(q);
        }
        if !self.cookies {
            return Err("cookies grant required".into());
        }
        let u = self.policy.check(q["url"].as_str().ok_or("url")?)?;
        if let Some(line) = q["line"].as_str() {
            store.save(&u, line, true)?;
            return Ok(Value::Null);
        }
        Ok(json!(store.matching(&u, true)?))
    }
    pub(crate) fn image(&self, q: Value) -> Result<Value, String> {
        let mut images = self.images.lock().unwrap();
        let (id, route) = if let Some(id) = q["task"].as_u64() {
            let mut route = images.remove(&id).ok_or("invalid image task")?;
            if q["cancel"] == true {
                return Ok(Value::Null);
            }
            let cookies =
                serde_json::from_value::<Vec<String>>(q["cookies"].clone()).unwrap_or_default();
            if !route.advance(
                self,
                q["status"].as_u64().ok_or("status")? as u16,
                q["location"].as_str(),
                &cookies,
            )? {
                return Ok(Value::Null);
            }
            (id, route)
        } else {
            (
                self.serial.fetch_add(1, Ordering::Relaxed),
                Route::new(self, &q)?,
            )
        };
        let result = json!({"task":id,"url":route.url.as_str(),"headers":route.prepare(self)?});
        images.insert(id, route);
        Ok(result)
    }
    pub(crate) fn stats(&self) -> Value {
        let images = self.images.lock().unwrap().len();
        self.cache.lock().unwrap().stats(images)
    }
    pub(crate) async fn run(
        self: Arc<Self>,
        q: Value,
        token: CancellationToken,
        upload: Option<Vec<u8>>,
    ) -> Result<(Value, Option<Vec<u8>>), String> {
        if q["op"] == "http" {
            self.fetch(q, token, upload).await
        } else {
            tokio::task::spawn_blocking(move || {
                if token.is_cancelled() {
                    return Err("cancelled".into());
                }
                self.local(&q).map(|v| (v, None))
            })
            .await
            .map_err(|_| "storage worker stopped")?
        }
    }
}

#[cfg(test)]
mod tests;
