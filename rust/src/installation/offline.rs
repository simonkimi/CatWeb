//! An installation owns a serial collector and independently resumable manifests.
//! Only committed manifests are eligible for download. Nothing here owns UI state.
use super::media::{digest, err};
use super::*;
use crate::js_runtime::SiteRuntime;
use rusqlite::{Connection, params};
use std::{path::PathBuf, sync::mpsc, time::Duration};
use tokio::sync::{Notify, Semaphore};
type Result<T> = std::result::Result<T, String>;
type Bundle = Arc<(String, String)>;
struct State {
    db: Connection,
    bundle: Option<Bundle>,
    active: HashMap<String, CancellationToken>,
    collecting: bool,
    removed: bool,
}
pub(super) struct Manager {
    root: PathBuf,
    state: Mutex<State>,
    scan: Semaphore,
    change: Notify,
}
fn valid_file(page: &Value) -> bool {
    page["path"]
        .as_str()
        .and_then(|path| std::fs::read(path).ok())
        .is_some_and(|data| page["sha256"] == digest(data))
}
fn save(db: &Connection, task: &mut Value) -> Result<()> {
    task["revision"] = json!(task["revision"].as_u64().unwrap_or(0) + 1);
    db.execute(
        "INSERT OR REPLACE INTO tasks VALUES(?,?)",
        params![task["id"].as_str(), task.to_string()],
    )
    .map_err(err)?;
    Ok(())
}
fn get(db: &Connection, id: &str) -> Result<Value> {
    let data: String = db
        .query_row("SELECT data FROM tasks WHERE id=?", [id], |r| r.get(0))
        .map_err(err)?;
    serde_json::from_str(&data).map_err(err)
}
fn list(db: &Connection) -> Result<Vec<Value>> {
    db.prepare("SELECT data FROM tasks ORDER BY rowid")
        .map_err(err)?
        .query_map([], |r| r.get::<_, String>(0))
        .map_err(err)?
        .map(|r| serde_json::from_str(&r.map_err(err)?).map_err(err))
        .collect()
}
fn summary(mut t: Value) -> Value {
    t.as_object_mut().unwrap().remove("pages");
    t
}
fn count(t: &mut Value) {
    let pages = t["pages"].as_array().unwrap();
    let total = pages.len();
    let complete = pages.iter().filter(|p| p["path"].is_string()).count();
    let size = pages
        .iter()
        .filter_map(|p| p["bytes"].as_u64())
        .sum::<u64>();
    t["total"] = json!(total);
    t["completed"] = json!(complete);
    t["bytes"] = json!(size);
}
impl Manager {
    pub(super) fn new(root: PathBuf) -> Result<Self> {
        std::fs::create_dir_all(&root).map_err(err)?;
        let db = Connection::open(root.join("tasks.sqlite")).map_err(err)?;
        db.execute_batch(
            "CREATE TABLE IF NOT EXISTS tasks(id TEXT PRIMARY KEY,data TEXT NOT NULL)",
        )
        .map_err(err)?;
        for mut t in list(&db)? {
            let dir = root.join(t["id"].as_str().ok_or("task id")?).join("images");
            if let Ok(files) = std::fs::read_dir(dir) {
                for f in files.flatten() {
                    if f.path().extension().is_some_and(|s| s == "part") {
                        let _ = std::fs::remove_file(f.path());
                    }
                }
            }
            match t["status"].as_str() {
                Some("queued" | "collecting") => {
                    t["status"] = json!("failed");
                    t["error"] = json!("collection interrupted; resubmit");
                }
                Some("downloading") => t["status"] = json!("paused"),
                _ => {}
            }
            for p in t["pages"].as_array_mut().ok_or("manifest")? {
                if p["path"].is_string() && !valid_file(p) {
                    *p = json!({"image":p["image"]});
                }
            }
            count(&mut t);
            if t["status"] == "complete" && t["completed"] != t["total"] {
                t["status"] = json!("paused")
            }
            save(&db, &mut t)?;
        }
        Ok(Self {
            root,
            state: Mutex::new(State {
                db,
                bundle: None,
                active: HashMap::new(),
                collecting: false,
                removed: false,
            }),
            scan: Semaphore::new(1),
            change: Notify::new(),
        })
    }
    fn commit(&self, t: &mut Value) -> Result<()> {
        save(&self.state.lock().unwrap().db, t)?;
        self.change.notify_waiters();
        Ok(())
    }
}

impl Session {
    pub(crate) fn bind_bundle(&self, sdk: &str, site: &str) -> Result<()> {
        let mut state = self.offline.state.lock().unwrap();
        if state
            .bundle
            .as_ref()
            .is_some_and(|old| old.0 == sdk && old.1 == site)
        {
            return Ok(());
        }
        if state.collecting {
            return Err("collection in progress".into());
        }
        let sources = site
            .lines()
            .find_map(|line| line.strip_prefix("// transforms "))
            .unwrap_or("{}");
        *self.transforms.lock().unwrap() = serde_json::from_str(sources).map_err(err)?;
        *self.transform_worker.lock().unwrap() = Arc::default();
        state.bundle = Some(Arc::new((sdk.to_owned(), site.to_owned())));
        Ok(())
    }
    pub(super) async fn offline_command(self: Arc<Self>, q: Value) -> Result<Value> {
        let id = q["id"].as_str().unwrap_or("");
        let op = q["op"].as_str().ok_or("operation")?;
        if op == "bind" {
            self.bind_bundle(
                q["sdk"].as_str().ok_or("sdk")?,
                q["site"].as_str().ok_or("site")?,
            )?;
            return Ok(Value::Null);
        }
        if op == "watch" {
            loop {
                let changed = self.offline.change.notified();
                let t = get(&self.offline.state.lock().unwrap().db, id)?;
                if q["revision"] != t["revision"] {
                    return Ok(summary(t));
                }
                if tokio::time::timeout(Duration::from_secs(10), changed)
                    .await
                    .is_err()
                {
                    return Ok(summary(t));
                }
            }
        }
        let mut state = self.offline.state.lock().unwrap();
        match op {
            "list" => Ok(Value::Array(
                list(&state.db)?.into_iter().map(summary).collect(),
            )),
            "status" => Ok(summary(get(&state.db, id)?)),
            "page" => {
                let t = get(&state.db, id)?;
                let p = &t["pages"][q["index"].as_u64().ok_or("index")? as usize];
                if !valid_file(p) {
                    return Err("offline file missing".into());
                }
                Ok(
                    json!({"path":p["path"],"sha256":p["sha256"],"quality":p["image"]["quality"],"width":p["width"],"height":p["height"]}),
                )
            }
            "removeInstallation" => {
                state.removed = true;
                for token in state.active.values() {
                    token.cancel()
                }
                Ok(Value::Null)
            }
            "pause" | "cancel" => {
                let t = get(&state.db, id)?;
                if op == "pause" && t["status"] != "downloading" {
                    return Err("not downloading".into());
                }
                state.active.get(id).ok_or("task inactive")?.cancel();
                Ok(Value::Null)
            }
            "delete" => {
                if state.active.contains_key(id) {
                    return Err("cancel task before deleting".into());
                }
                let t = get(&state.db, id)?;
                let dir = self.offline.root.join(t["id"].as_str().ok_or("task id")?);
                if dir.exists() {
                    std::fs::remove_dir_all(dir).map_err(err)?;
                }
                state
                    .db
                    .execute("DELETE FROM tasks WHERE id=?", [id])
                    .map_err(err)?;
                self.offline.change.notify_waiters();
                Ok(Value::Null)
            }
            "submit" | "resume" => {
                if state.removed {
                    return Err("installation removed".into());
                }
                let mut t = if op == "submit" {
                    let source = &q["source"];
                    if !source["readerId"].is_string()
                        || !source["params"].is_object()
                        || !source["query"].is_object()
                    {
                        return Err("invalid reader source".into());
                    }
                    let id = tempfile::Builder::new()
                        .prefix("task-")
                        .tempdir_in(&self.offline.root)
                        .map_err(err)?
                        .keep()
                        .file_name()
                        .unwrap()
                        .to_string_lossy()
                        .into_owned();
                    json!({"id":id,"status":"queued","source":source,"pages":[],"total":0,"completed":0,"bytes":0})
                } else {
                    let mut t = get(&state.db, id)?;
                    if state.active.contains_key(id) || t["status"] != "paused" {
                        return Err("not paused".into());
                    }
                    t["status"] = json!("downloading");
                    t
                };
                let id = t["id"].as_str().unwrap().to_owned();
                let stop = CancellationToken::new();
                save(&state.db, &mut t)?;
                state.active.insert(id.clone(), stop.clone());
                let s = self.clone();
                IO.spawn(async move {
                    let result = s.execute_task(&mut t, &stop).await;
                    let mut state = s.offline.state.lock().unwrap();
                    state.active.remove(t["id"].as_str().unwrap());
                    t["status"] = match result {
                        Ok(()) => json!("complete"),
                        Err(_) if stop.is_cancelled() && t["status"] == "downloading" => {
                            json!("paused")
                        }
                        Err(e) => {
                            t["error"] = json!(e);
                            json!("failed")
                        }
                    };
                    if let Err(e) = save(&state.db, &mut t) {
                        eprintln!("offline commit: {e}");
                    }
                    s.offline.change.notify_waiters();
                });
                Ok(json!(id))
            }
            _ => Err("unknown image command".into()),
        }
    }
    async fn execute_task(self: &Arc<Self>, t: &mut Value, stop: &CancellationToken) -> Result<()> {
        if t["status"] == "queued" {
            let guard = tokio::select! {_=stop.cancelled()=>return Err("cancelled".into()),guard=self.offline.scan.acquire()=>guard.map_err(err)?};
            let bundle = {
                let mut state = self.offline.state.lock().unwrap();
                let b = state.bundle.clone().ok_or("rule unavailable")?;
                state.collecting = true;
                b
            };
            t["status"] = json!("collecting");
            let scanned = async {
                self.offline.commit(t)?;
                let s = self.clone();
                let source = t["source"].clone();
                let cancel = stop.child_token();
                let (tx, rx) = tokio::sync::oneshot::channel();
                std::thread::Builder::new()
                    .name("catweb-collector".into())
                    .stack_size(16 << 20)
                    .spawn(move || {
                        let result = s.collect(bundle, source, &cancel);
                        cancel.cancel();
                        let _ = tx.send(result);
                    })
                    .map_err(err)?;
                rx.await.map_err(err)?
            }
            .await;
            self.offline.state.lock().unwrap().collecting = false;
            drop(guard);
            let (pages, hooks) = scanned?;
            if pages.is_empty() {
                return Err("empty manifest".into());
            }
            t["pages"] = json!(pages);
            t["hooks"] = json!(hooks);
            count(t);
            t["status"] = json!("downloading");
            self.offline.commit(t)?;
        }
        let dir = self
            .offline
            .root
            .join(t["id"].as_str().unwrap())
            .join("images");
        tokio::fs::create_dir_all(&dir).await.map_err(err)?;
        // A fresh collection may renew signed URLs. Reuse only exact descriptors
        // at the same position. The previous task remains independently deletable.
        let prior = {
            let state = self.offline.state.lock().unwrap();
            list(&state.db)?.into_iter().rev().find(|other| {
                other["status"] == "failed"
                    && other["source"] == t["source"]
                    && other["completed"].as_u64().unwrap_or(0) > 0
            })
        };
        for i in 0..t["pages"].as_array().unwrap().len() {
            if stop.is_cancelled() {
                return Err("cancelled".into());
            }
            let page = &t["pages"][i];
            if page["path"].is_string() {
                continue;
            }
            let image = page["image"].clone();
            if let Some(old) = prior.as_ref().map(|prev| &prev["pages"][i])
                && old["image"] == image
                && let Some(path) = old["path"].as_str()
                && let Some(ext) = std::path::Path::new(path)
                    .extension()
                    .and_then(|e| e.to_str())
            {
                let tmp = tempfile::Builder::new()
                    .suffix(".part")
                    .tempfile_in(&dir)
                    .map_err(err)?;
                if tokio::fs::copy(path, tmp.path()).await.is_ok()
                    && old["sha256"] == digest(tokio::fs::read(tmp.path()).await.map_err(err)?)
                {
                    let dest = dir.join(format!("{i:06}.{ext}"));
                    tmp.persist(&dest).map_err(err)?;
                    t["pages"][i] = old.clone();
                    t["pages"][i]["path"] = json!(dest);
                    count(t);
                    self.offline.commit(t)?;
                    continue;
                }
            }
            let lease = self.acquire(image.clone(), 3, false)?;
            let result = async {
                let data = tokio::select! {
                    _ = stop.cancelled() => return Err("cancelled".to_owned()),
                    data = self.wait_image(lease) => data?,
                };
                let path = std::path::Path::new(data["path"].as_str().ok_or("missing image")?);
                let ext = path.extension().and_then(|s| s.to_str()).ok_or("format")?;
                let dest = dir.join(format!("{i:06}.{ext}"));
                let tmp = tempfile::Builder::new()
                    .suffix(".part")
                    .tempfile_in(&dir)
                    .map_err(err)?;
                tokio::fs::copy(path, tmp.path()).await.map_err(err)?;
                if stop.is_cancelled() {
                    return Err("cancelled".into());
                }
                tmp.persist(&dest).map_err(err)?;
                Ok(json!({
                    "image":image,"path":dest,"bytes":data["bytes"],
                    "sha256":data["sha256"],"width":data["width"],"height":data["height"]
                }))
            }
            .await;
            self.release_image(lease);
            t["pages"][i] = result.map_err(|e| format!("image {i}: {e}"))?;
            count(t);
            self.offline.commit(t)?;
        }
        Ok(())
    }
    // This worker alone owns Boa. Tokio delivers owned replies, including binary bodies.
    fn collect(
        self: &Arc<Self>,
        bundle: Bundle,
        source: Value,
        stop: &CancellationToken,
    ) -> Result<(Vec<Value>, Vec<Value>)> {
        let mut host = SiteRuntime::new(
            bundle.0.clone(),
            bundle.1.clone(),
            HashMap::new(),
            Arc::default(),
        );
        let (tx, rx) = mpsc::channel();
        let mut cmd = json!({"type":"start","installed":true,"actionId":1});
        let mut pages = vec![];
        let mut hooks = vec![];
        let mut defaults = json!({});
        let mut start = None;
        let result = (|| loop {
            if stop.is_cancelled() {
                return Err("collection cancelled".into());
            }
            let mut done = false;
            for raw in host.dispatch(cmd) {
                let mut e: Value = serde_json::from_slice(&raw).map_err(err)?;
                match e["type"].as_str() {
                    Some("runtimeReady") => {
                        let mut c = source.clone();
                        c["runtimeId"] = e["runtimeId"].clone();
                        c["type"] = json!("collect");
                        c["actionId"] = json!(2);
                        start = Some(c);
                    }
                    Some("imageDefaults") => defaults = e["headers"].take(),
                    Some("offlineHook") => hooks.push(e["name"].take()),
                    Some("offlineItem") => {
                        let mut image = e["image"].take();
                        let mut headers = defaults.clone();
                        if let Some(extra) = image["headers"].as_object() {
                            for (k, v) in extra {
                                headers[k.to_ascii_lowercase()] = v.clone();
                            }
                        }
                        image["headers"] = headers;
                        Route::new(self, &image)?;
                        pages.push(json!({"image":image}));
                    }
                    Some("manifestReady") => done = true,
                    Some("diagnostic" | "offlineError") => {
                        return Err(e["message"].as_str().unwrap_or("collection failed").into());
                    }
                    Some("hostTask") => {
                        let task = e["task"].as_u64().ok_or("task id")?;
                        let upload = host.take_upload(task);
                        let request = e["request"].take();
                        let sender = tx.clone();
                        let s = self.clone();
                        let token = stop.child_token();
                        IO.spawn(async move {
                            let data = match s.run(request, token, upload).await {
                                Ok((result, bytes)) => {
                                    e["result"] = result;
                                    bytes
                                }
                                Err(message) => {
                                    e["error"] = json!(message);
                                    None
                                }
                            };
                            e["type"] = json!("hostResult");
                            let _ = sender.send((e, data));
                        });
                    }
                    _ => {}
                }
            }
            if done {
                return Ok((pages, hooks));
            }
            if let Some(next) = start.take() {
                cmd = next;
                continue;
            }
            let mut idle = 0;
            loop {
                if stop.is_cancelled() {
                    return Err("cancelled".into());
                }
                match rx.recv_timeout(Duration::from_millis(100)) {
                    Ok((reply, data)) => {
                        host.download(data);
                        cmd = reply;
                        break;
                    }
                    Err(_) if idle > 600 => return Err("collector stalled".into()),
                    Err(_) => idle += 1,
                }
            }
        })();
        host.shutdown();
        result
    }
}
