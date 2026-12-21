//! Fixture and installed site runtimes. The JS context lives exclusively on its worker.
use crate::{
    errors::{PARSER_ERROR, ParseError},
    frb_generated::{RustOpaque, StreamSink},
    js_runtime::{Control, SiteRuntime},
};
use std::{
    sync::{Arc, Mutex, mpsc},
    thread::{self, JoinHandle},
};

use crate::installation::{IO, Session};
use serde_json::{Value, json};
use tokio_util::sync::CancellationToken;

#[flutter_rust_bridge::frb(opaque)]
pub struct InstallationSession(Mutex<Option<Arc<Session>>>);
fn session(handle: &InstallationSession) -> Result<Arc<Session>, ParseError> {
    handle
        .0
        .lock()
        .map_err(error)?
        .clone()
        .ok_or_else(|| error("installation closed"))
}
pub fn open_installation(
    uuid: String,
    directory: String,
    connect: Vec<String>,
    cookies: bool,
) -> Result<RustOpaque<InstallationSession>, ParseError> {
    let s = Session::open(uuid, directory, connect, cookies).map_err(error)?;
    Ok(RustOpaque::new(InstallationSession(Mutex::new(Some(s)))))
}
pub fn release_installation(
    installation: RustOpaque<InstallationSession>,
) -> Result<(), ParseError> {
    installation.0.lock().map_err(error)?.take();
    Ok(())
}
pub fn installation_stats(
    installation: RustOpaque<InstallationSession>,
) -> Result<String, ParseError> {
    Ok(session(&installation)?.stats().to_string())
}
pub fn bind_dictionary(
    installation: RustOpaque<InstallationSession>,
    name: String,
    path: Option<String>,
    table: String,
) -> Result<(), ParseError> {
    session(&installation)?
        .bind(name, path, table)
        .map_err(error)
}
/// Native UI only. Script storage has a separate namespace.
pub fn installation_preferences(
    installation: RustOpaque<InstallationSession>,
    display: bool,
    value: Option<String>,
) -> Result<String, ParseError> {
    session(&installation)?
        .preferences(if display { "display" } else { "settings" }, value)
        .map_err(error)
}
pub fn installation_login(
    installation: RustOpaque<InstallationSession>,
    url: String,
    names: Vec<String>,
) -> Result<bool, ParseError> {
    session(&installation)?.login(&url, &names).map_err(error)
}
/// Commands on native image leases and offline tasks. Image contents never enter JSON.
pub async fn image_command(
    installation: RustOpaque<InstallationSession>,
    request: String,
) -> Result<String, ParseError> {
    let s = session(&installation)?;
    let q = serde_json::from_str(&request).map_err(error)?;
    IO.spawn(s.media(q))
        .await
        .map_err(error)?
        .map(|v| v.to_string())
        .map_err(error)
}
pub async fn thumbnail_bytes(
    installation: RustOpaque<InstallationSession>,
    lease: u64,
) -> Result<Vec<u8>, ParseError> {
    let s = session(&installation)?;
    IO.spawn(async move {
        let v = s.wait_image(lease).await?;
        tokio::fs::read(v["path"].as_str().ok_or("file unavailable")?)
            .await
            .map_err(|e| e.to_string())
    })
    .await
    .map_err(error)?
    .map_err(error)
}
pub fn create_installed_runtime(
    installation: RustOpaque<InstallationSession>,
    sdk: String,
    site: String,
) -> Result<RustOpaque<JsRuntime>, ParseError> {
    let s = session(&installation)?;
    s.bind_bundle(&sdk, &site).map_err(error)?;
    worker(sdk, site, "{}".into(), Some(s))
}
enum Message {
    Delivery(Value, Option<Vec<u8>>),
    Listen(StreamSink<Vec<u8>>),
    Command(serde_json::Value),
    Close,
}

#[flutter_rust_bridge::frb(opaque)]
pub struct JsRuntime {
    control: Arc<Control>,
    tx: mpsc::Sender<Message>,
    thread: Mutex<Option<JoinHandle<()>>>,
}
fn error(e: impl ToString) -> ParseError {
    ParseError::new(PARSER_ERROR, e.to_string())
}

pub fn create_js_runtime(
    sdk: String,
    site: String,
    fixtures: String,
) -> Result<RustOpaque<JsRuntime>, ParseError> {
    worker(sdk, site, fixtures, None)
}
fn worker(
    sdk: String,
    site: String,
    fixtures: String,
    installation: Option<Arc<Session>>,
) -> Result<RustOpaque<JsRuntime>, ParseError> {
    let routes = serde_json::from_str(&fixtures).map_err(error)?;
    let (tx, rx) = mpsc::channel();
    let control = Arc::new(Control::default());
    let signal = control.clone();
    let spawn = std::time::Instant::now();
    let replies = tx.clone();
    let run = move || {
        let worker_us = spawn.elapsed().as_micros();
        let mut sink: Option<StreamSink<Vec<u8>>> = None;
        let mut held = Vec::new();
        let mut measuring = false;
        let mut host = SiteRuntime::new(sdk, site, routes, signal.clone());
        let mut tasks = std::collections::HashMap::<(String, u64), CancellationToken>::new();
        'worker: for msg in rx {
            if signal.closing() {
                break;
            }
            let delivery = matches!(&msg, Message::Delivery(..));
            let mut cmd = match msg {
                Message::Delivery(c, bytes) => {
                    let key = task_key(&c);
                    if tasks.remove(&key).is_none() {
                        if let Some(stream) = &sink {
                            let _ = stream.add(
                                json!({"type":"asyncDiscarded","runtimeId":key.0,"task":key.1})
                                    .to_string()
                                    .into_bytes(),
                            );
                        }
                        continue;
                    }
                    host.download(bytes);
                    c
                }
                Message::Listen(stream) => {
                    let ready = serde_json::json!({"type":"listening","workerUs":worker_us});
                    if stream.add(ready.to_string().into_bytes()).is_err() {
                        break;
                    }
                    sink = Some(stream);
                    continue;
                }
                Message::Close => break,
                Message::Command(cmd) => cmd,
            };
            let Some(stream) = &sink else { continue };
            if cmd["type"] == "start" {
                measuring = cmd["measure"] == true;
            }
            if matches!(cmd["type"].as_str(), Some("start" | "reset")) {
                cmd["installed"] = json!(installation.is_some());
            }
            let action = cmd["actionId"].clone();
            let defer = measuring && cmd["holdBatch"] == true;
            let marker = if delivery { "asyncDone" } else { "actionDone" };
            let task = cmd["task"].clone();
            let generation = cmd["runtimeId"].clone();
            let outcome = if cmd.get("error").is_some()
                || cmd["result"]["status"].as_u64().unwrap_or(200) >= 400
            {
                "failed"
            } else {
                "success"
            };
            let events = if measuring && cmd["type"] == "flushHeld" {
                std::mem::take(&mut held)
            } else {
                host.dispatch(cmd)
            };
            for event in events {
                if event.starts_with(br#"{"type":"hostTask""#)
                    || event.starts_with(br#"{"type":"hostCancel""#)
                {
                    let Ok(mut work) = serde_json::from_slice::<Value>(&event) else {
                        continue;
                    };
                    let key = task_key(&work);
                    if work["type"] == "hostCancel" {
                        if let Some(token) = tasks.remove(&key) {
                            token.cancel();
                        }
                        let _=stream.add(json!({"type":"asyncDone","runtimeId":key.0,"task":key.1,"actionId":action,"outcome":"cancelled"}).to_string().into_bytes());
                        continue;
                    }
                    let token = CancellationToken::new();
                    tasks.insert(key.clone(), token.clone());
                    let q = work["request"].take();
                    let upload = host.take_upload(key.1);
                    let start = json!({
                        "type":"asyncStart","runtimeId":key.0,"task":key.1,"actionId":action,
                        "instanceId":work["instanceId"],"operationId":work["operationId"],
                        "requestId":q["requestId"],"op":q["op"]
                    });
                    if stream.add(start.to_string().into_bytes()).is_err() {
                        break 'worker;
                    }
                    let reply = replies.clone();
                    let session = installation.clone();
                    IO.spawn(async move {
                        let result = match session {
                            Some(s) => s.run(q, token, upload).await,
                            None => Err("installation required".to_owned()),
                        };
                        work["type"] = json!("hostResult");
                        let bytes = match result {
                            Ok((value, data)) => {
                                work["result"] = value;
                                data
                            }
                            Err(message) => {
                                work["error"] = json!(message);
                                None
                            }
                        };
                        let _ = reply.send(Message::Delivery(work, bytes));
                    });
                    continue;
                }
                if event.starts_with(br#"{"type":"runtimeReady""#)
                    || event.starts_with(br#"{"actionId":"#)
                        && serde_json::from_slice::<Value>(&event).is_ok_and(|e| e["fatal"] == true)
                {
                    for ((id, task), token) in tasks.drain() {
                        token.cancel();
                        let event = json!({"type":"asyncDone","outcome":"cancelled","runtimeId":id,"task":task,"actionId":action});
                        let _ = stream.add(event.to_string().into_bytes());
                    }
                }
                if defer && event.starts_with(br#"{"type":"updateBatch""#) {
                    held.push(event);
                    continue;
                }
                let trace = crate::js_runtime::sent_trace(&event, &action);
                if stream.add(event).is_err() {
                    break 'worker;
                }
                if let Some(trace) = trace
                    && stream.add(trace).is_err()
                {
                    break 'worker;
                }
            }
            if measuring || delivery {
                let done = json!({"type":marker,"runtimeId":generation,"actionId":action,"held":held.len(),"task":task,"outcome":outcome});
                if stream.add(done.to_string().into_bytes()).is_err() {
                    break;
                }
            }
        }
        for (_, token) in tasks.drain() {
            token.cancel();
        }
        let closed = host.shutdown();
        if let Some(stream) = sink {
            let _ = stream.add(closed.to_string().into_bytes());
        }
    };
    let thread = thread::Builder::new()
        .name("catweb-site".into())
        .stack_size(16 * 1024 * 1024)
        .spawn(run)
        .map_err(error)?;

    Ok(RustOpaque::new(JsRuntime {
        control,
        tx,
        thread: Mutex::new(Some(thread)),
    }))
}
pub fn subscribe_js_runtime(
    runtime: RustOpaque<JsRuntime>,
    sink: StreamSink<Vec<u8>>,
) -> Result<(), ParseError> {
    runtime.tx.send(Message::Listen(sink)).map_err(error)
}
pub fn dispatch_js_runtime(
    runtime: RustOpaque<JsRuntime>,
    command: String,
) -> Result<(), ParseError> {
    if runtime.control.closing() {
        return Err(error("runtime closed"));
    }
    let cmd: serde_json::Value = serde_json::from_str(&command).map_err(error)?;
    if cmd["type"] == "hostResult" {
        return Err(error("reserved runtime command"));
    }
    if !cmd["type"].is_string() {
        return Err(error("missing command type"));
    }
    if cmd["type"] == "reset"
        && let Some(generation) = cmd["runtimeId"].as_str().and_then(|id| id.parse().ok())
    {
        runtime.control.interrupt(generation);
    }
    runtime.tx.send(Message::Command(cmd)).map_err(error)
}
pub fn close_js_runtime(runtime: RustOpaque<JsRuntime>) -> Result<(), ParseError> {
    runtime.control.close();
    if let Some(thread) = runtime.thread.lock().map_err(error)?.take() {
        let _ = runtime.tx.send(Message::Close);
        thread
            .join()
            .map_err(|_| error("JS worker stopped unexpectedly"))?;
    }
    Ok(())
}

fn task_key(c: &Value) -> (String, u64) {
    (
        c["runtimeId"].as_str().unwrap_or_default().to_owned(),
        c["task"].as_u64().unwrap_or_default(),
    )
}
impl Drop for JsRuntime {
    fn drop(&mut self) {
        self.control.close();
        let _ = self.tx.send(Message::Close);
    }
}
