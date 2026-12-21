//! Installation-local image flights. A lease pins its exact file generation.
use super::*;
use rusqlite::{Connection, OptionalExtension, params};
use sha2::{Digest, Sha256};
use std::{
    path::{Path, PathBuf},
    time::{Duration, SystemTime, UNIX_EPOCH},
};
use tokio::{io::AsyncWriteExt, sync::watch};
type Result<T> = std::result::Result<T, String>;
pub(super) fn err(e: impl ToString) -> String {
    e.to_string()
}
pub(super) fn digest(bytes: impl AsRef<[u8]>) -> String {
    hex::encode(Sha256::digest(bytes))
}
fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_secs() as i64
}
struct Flight {
    key: String,
    request: Value,
    consumers: HashMap<u64, u64>,
    running: bool,
    stop: CancellationToken,
    tx: watch::Sender<Option<Result<Value>>>,
    bytes: Arc<AtomicU64>,
}
impl Flight {
    fn priority(&self) -> u64 {
        self.consumers.values().copied().min().unwrap_or(3)
    }
}
#[derive(Default)]
pub(super) struct Repository {
    flights: HashMap<u64, Flight>,
    latest: HashMap<String, u64>,
    leases: HashMap<u64, (u64, CancellationToken)>,
    retired: Vec<PathBuf>,
}
impl Repository {
    pub(super) fn running(&self) -> usize {
        self.flights
            .values()
            .filter(|f| f.tx.borrow().is_none())
            .count()
    }
    fn sweep(&mut self) {
        self.retired.retain(|p| {
            if self
                .flights
                .values()
                .any(|f| matches!(&*f.tx.borrow(),Some(Ok(v)) if v["path"].as_str()==p.to_str()))
            {
                return true;
            }
            let _ = std::fs::remove_file(p);
            false
        });
    }
}
fn index(root: &Path) -> Result<Connection> {
    std::fs::create_dir_all(root).map_err(err)?;
    let db = Connection::open(root.join("index.sqlite")).map_err(err)?;
    db.execute_batch("CREATE TABLE IF NOT EXISTS files(key TEXT PRIMARY KEY,created INTEGER NOT NULL,data TEXT NOT NULL)").map_err(err)?;
    Ok(db)
}
fn cached(db: &Connection, key: &str) -> Result<Option<Value>> {
    let s: Option<String> = db
        .query_row("SELECT data FROM files WHERE key=?", [key], |r| r.get(0))
        .optional()
        .map_err(err)?;
    s.map(|s| serde_json::from_str(&s).map_err(err)).transpose()
}
impl Session {
    pub(crate) async fn media(self: Arc<Self>, q: Value) -> Result<Value> {
        let id = q["lease"].as_u64().unwrap_or_default();
        match q["op"].as_str() {
            Some("acquire") => Ok(json!(self.acquire(
                q["image"].clone(),
                q["priority"].as_u64().unwrap_or(1),
                q["refresh"] == true
            )?)),
            Some("wait") => self.wait_image(id).await,
            Some("release") => {
                self.release_image(id);
                Ok(Value::Null)
            }
            Some("priority") => {
                let mut repo = self.images.lock().unwrap();
                let flight = repo.leases.get(&id).ok_or("expired lease")?.0;
                repo.flights
                    .get_mut(&flight)
                    .unwrap()
                    .consumers
                    .insert(id, q["priority"].as_u64().ok_or("priority")?);
                drop(repo);
                self.schedule();
                Ok(Value::Null)
            }
            Some("stats" | "clear") => {
                let mut r = self.images.lock().unwrap();
                let db = index(&self.root.join("images"))?;
                let rows = db
                    .prepare("SELECT data FROM files")
                    .map_err(err)?
                    .query_map([], |s| s.get::<_, String>(0))
                    .map_err(err)?
                    .collect::<std::result::Result<Vec<_>, _>>()
                    .map_err(err)?;
                let mut bytes = 0;
                for row in &rows {
                    let data: Value = serde_json::from_str(row).map_err(err)?;
                    bytes += data["bytes"].as_u64().unwrap_or(0);
                    if q["op"] == "clear" {
                        r.retired.push(data["path"].as_str().ok_or("path")?.into());
                    }
                }
                if q["op"] == "clear" {
                    db.execute("DELETE FROM files", []).map_err(err)?;
                    r.sweep();
                }
                Ok(
                    json!({"files":rows.len(),"bytes":bytes,"leases":r.leases.len(),"pending":r.running(),"downloads":r.flights.iter().map(|(id,f)|json!({"id":id,"bytes":f.bytes.load(Ordering::Relaxed),"priority":f.priority(),"running":f.running})).collect::<Vec<_>>()}),
                )
            }
            _ => self.offline_command(q).await,
        }
    }
    pub(super) fn acquire(self: &Arc<Self>, q: Value, priority: u64, refresh: bool) -> Result<u64> {
        Route::new(self, &q)?;
        let key = digest(
            json!([
                q.get("cacheKey")
                    .filter(|v| !v.is_null())
                    .unwrap_or(&q["url"]),
                q["quality"],
                q["transform"]
            ])
            .to_string(),
        );
        let id = self.serial.fetch_add(1, Ordering::Relaxed);
        let mut r = self.images.lock().unwrap();
        let fid = if refresh {
            None
        } else {
            r.latest.get(&key).copied()
        }
        .unwrap_or(id);
        if fid == id {
            let (tx, _) = watch::channel(None);
            r.latest.insert(key.clone(), fid);
            let mut request = q;
            request["refresh"] = json!(refresh);
            r.flights.insert(
                fid,
                Flight {
                    key,
                    request,
                    consumers: HashMap::new(),
                    tx,
                    stop: CancellationToken::new(),
                    running: false,
                    bytes: Arc::default(),
                },
            );
        }
        r.flights
            .get_mut(&fid)
            .unwrap()
            .consumers
            .insert(id, priority);
        r.leases.insert(id, (fid, CancellationToken::new()));
        drop(r);
        self.schedule();
        Ok(id)
    }
    pub(super) fn release_image(self: &Arc<Self>, id: u64) {
        let mut r = self.images.lock().unwrap();
        let Some((fid, cancel)) = r.leases.remove(&id) else {
            return;
        };
        cancel.cancel();
        let f = r.flights.get_mut(&fid).unwrap();
        f.consumers.remove(&id);
        if f.consumers.is_empty() {
            f.stop.cancel();
            let key = f.key.clone();
            if r.latest.get(&key) == Some(&fid) {
                r.latest.remove(&key);
            }
            r.flights.remove(&fid);
            r.sweep();
        }
        drop(r);
        self.schedule()
    }
    pub(crate) async fn wait_image(&self, id: u64) -> Result<Value> {
        let (mut rx, fid, cancel) = {
            let r = self.images.lock().unwrap();
            let (fid, cancel) = r.leases.get(&id).ok_or("expired lease")?.clone();
            (r.flights[&fid].tx.subscribe(), fid, cancel)
        };
        let mut v = tokio::select! {
            _ = cancel.cancelled() => return Err("cancelled".into()),
            result = rx.wait_for(Option::is_some) => result.map_err(|_| "cancelled")?.clone().unwrap()?,
        };
        v["flight"] = json!(fid);
        Ok(v)
    }
    fn schedule(self: &Arc<Self>) {
        let mut r = self.images.lock().unwrap();
        loop {
            let busy = |f: &&Flight| f.running && f.tx.borrow().is_none();
            if r.flights.values().filter(busy).count() >= 6 {
                break;
            }
            let full = r
                .flights
                .values()
                .filter(busy)
                .filter(|f| f.priority() >= 3)
                .count()
                >= 3;
            let Some((&id, f)) = r
                .flights
                .iter_mut()
                .filter(|(_, f)| !f.running && (!full || f.priority() < 3))
                .min_by_key(|(id, f)| (f.priority(), **id))
            else {
                break;
            };
            f.running = true;
            let (q, key, stop, bytes) = (
                f.request.clone(),
                f.key.clone(),
                f.stop.clone(),
                f.bytes.clone(),
            );
            let s = self.clone();
            IO.spawn(async move {
                let result = tokio::select! {
                    biased;
                    _ = stop.cancelled() => Err("cancelled".into()),
                    v = s.download_image(id, &key, q, bytes) => v,
                };
                {
                    let mut r = s.images.lock().unwrap();
                    if let Some(f) = r.flights.get(&id)
                        && result.is_err()
                    {
                        f.tx.send_replace(Some(result));
                    }
                    if r.latest.get(&key) == Some(&id) {
                        r.latest.remove(&key);
                    }
                }
                s.schedule()
            });
        }
    }
    async fn download_image(
        &self,
        id: u64,
        key: &str,
        q: Value,
        progress: Arc<AtomicU64>,
    ) -> Result<Value> {
        let root = self.root.join("images");
        if q["refresh"] != true {
            let candidate = {
                let db = index(&root)?;
                cached(&db, key)?.filter(|_| {
                    db.query_row("SELECT created FROM files WHERE key=?", [key], |r| {
                        r.get::<_, i64>(0)
                    })
                    .is_ok_and(|t| now() < t + 14 * 86400)
                })
            };
            if let Some(mut v) = candidate {
                let path = v["path"].as_str().ok_or("path")?.to_owned();
                // Hash outside the repository lock, then pin only if still indexed.
                let expected = v["sha256"].clone();
                let valid = tokio::task::spawn_blocking(move || {
                    std::fs::read(path).is_ok_and(|data| expected == digest(data))
                })
                .await
                .map_err(err)?;
                if valid {
                    let r = self.images.lock().unwrap();
                    if cached(&index(&root)?, key)?.as_ref() == Some(&v) {
                        v["source"] = json!("disk");
                        v["attempts"] = json!([]);
                        let f = r.flights.get(&id).ok_or("cancelled")?;
                        f.tx.send_replace(Some(Ok(v.clone())));
                        return Ok(v);
                    }
                }
            }
        }
        tokio::fs::create_dir_all(&root).await.map_err(err)?;
        let tmp = tempfile::Builder::new()
            .suffix(".part")
            .tempfile_in(&root)
            .map_err(err)?;
        let mut file = tokio::fs::File::from_std(tmp.reopen().map_err(err)?);
        let mut route = Route::new(self, &q)?;
        let mut attempts = vec![];
        let mut reason = "initial";
        let mut res = self
            .next_response(
                &mut route,
                Duration::from_secs(30),
                &mut attempts,
                &mut reason,
            )
            .await?;
        if !res.status().is_success() {
            return Err(format!("image HTTP {}", res.status()));
        }
        while let Some(chunk) = res.chunk().await.map_err(|_| "image stream failed")? {
            if progress.fetch_add(chunk.len() as u64, Ordering::Relaxed) + chunk.len() as u64
                > 64 << 20
            {
                return Err("image exceeds 64 MiB".into());
            }
            file.write_all(&chunk).await.map_err(err)?;
        }
        file.flush().await.map_err(err)?;
        drop(file);
        let src = if let Some(name) = q["transform"]["id"].as_str() {
            Some(
                self.transforms
                    .lock()
                    .unwrap()
                    .get(name)
                    .cloned()
                    .ok_or("missing transformer")?,
            )
        } else {
            None
        };
        let url = route.url.to_string();
        let worker = self.transform_worker.lock().unwrap().clone();
        let permit = self.cpu.clone().acquire_owned().await.map_err(err)?;
        let (tmp, mut v, ext) = tokio::task::spawn_blocking(move || -> Result<_> {
            // Dropping the async waiter cannot cancel an already running decode.
            let _permit = permit;
            let raw = std::fs::read(tmp.path()).map_err(err)?;
            let format = image::guess_format(&raw).map_err(|_| "invalid image")?;
            let mut reader = image::ImageReader::with_format(std::io::Cursor::new(&raw), format);
            let mut limits = image::Limits::default();
            limits.max_alloc = Some(64 << 20);
            reader.limits(limits);
            let decoded = reader.decode().map_err(|_| "corrupt or oversized image")?;
            let (w, h) = (decoded.width(), decoded.height());
            drop(decoded);
            let transformed = match src {
                Some(source) => crate::parser::image_transform::restore(
                    &worker,
                    &source,
                    &raw,
                    &url,
                    q["quality"].as_str().unwrap_or("image"),
                    &q["transform"]["context"].to_string(),
                )
                .map_err(err)?,
                None => None,
            };
            if let Some(bytes) = &transformed {
                std::fs::write(tmp.path(), bytes).map_err(err)?;
            }
            let data = transformed.as_ref().unwrap_or(&raw);
            let metadata = json!({
                "width":w,"height":h,"bytes":data.len(),"sha256":digest(data),
                "transformed":transformed.is_some(),"source":"reqwest"
            });
            Ok((tmp, metadata, format.extensions_str()[0]))
        })
        .await
        .map_err(err)??;
        let path = root.join(format!(
            "{key}-{}.{ext}",
            tmp.path().file_stem().unwrap().to_string_lossy()
        ));
        let mut r = self.images.lock().unwrap();
        if !r.flights.contains_key(&id) {
            return Err("cancelled".into());
        }
        v["path"] = json!(path);
        let db = index(&root)?;
        let old = cached(&db, key)?;
        tmp.persist(&path).map_err(err)?;
        if r.latest.get(key) == Some(&id) && r.flights[&id].priority() < 3 {
            db.execute(
                "INSERT OR REPLACE INTO files VALUES(?,?,?)",
                params![key, now(), v.to_string()],
            )
            .map_err(err)?;
            if let Some(old) = old {
                r.retired.push(old["path"].as_str().unwrap().into());
            }
        } else {
            r.retired.push(path)
        }
        v["attempts"] = json!(attempts);
        r.flights[&id].tx.send_replace(Some(Ok(v.clone())));
        r.sweep();
        Ok(v)
    }
}
