mod media;
mod network;
mod offline;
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
    images: Mutex<media::Repository>,
    root: std::path::PathBuf,
    offline: offline::Manager,
    transforms: Mutex<HashMap<String, String>>,
    transform_worker: Mutex<Arc<crate::parser::image_transform::TransformRuntime>>,
    cpu: Arc<tokio::sync::Semaphore>,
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
            root: std::path::Path::new(&dir).join(id.to_string()),
            offline: offline::Manager::new(
                std::path::Path::new(&dir)
                    .join("js-offline")
                    .join(id.to_string()),
            )?,
            transforms: Mutex::default(),
            transform_worker: Default::default(),
            cpu: Arc::new(tokio::sync::Semaphore::new(2)),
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
    pub(crate) fn stats(&self) -> Value {
        let images = self.images.lock().unwrap().running();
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
