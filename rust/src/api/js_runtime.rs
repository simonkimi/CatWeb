//! Local fixture prototype. The JS context lives exclusively on its worker.
use crate::{
    errors::{PARSER_ERROR, ParseError},
    frb_generated::{RustOpaque, StreamSink},
    js_runtime::{Control, SiteRuntime},
};
use std::{
    sync::{Arc, Mutex, mpsc},
    thread::{self, JoinHandle},
};

enum Message {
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
    let routes = serde_json::from_str(&fixtures).map_err(error)?;
    let (tx, rx) = mpsc::channel();
    let control = Arc::new(Control::default());
    let signal = control.clone();
    let spawn = std::time::Instant::now();
    let thread = thread::Builder::new()
        .name("catweb-prototype".into())
        .stack_size(16 * 1024 * 1024)
        .spawn(move || {
            let worker_us = spawn.elapsed().as_micros();
            let mut sink = None;
            let mut held = Vec::new();
            let mut measuring = false;
            let mut host = SiteRuntime::new(sdk, site, routes, signal.clone());
            for msg in rx {
                if signal.closing() { break; }
                let cmd = match msg {
                    Message::Listen(stream) => {
                        let ready = serde_json::json!({"type":"listening","workerUs":worker_us});
                        if stream.add(ready.to_string().into_bytes()).is_err() {break;}
                        sink = Some(stream);
                        continue;
                    }
                    Message::Close => break,
                    Message::Command(cmd) => cmd,
                };
                let Some(stream) = &sink else { continue };
                if cmd["type"] == "start" { measuring = cmd["measure"] == true; }
                let action = cmd["actionId"].clone();
                let defer = measuring && cmd["holdBatch"] == true;
                let events = if measuring && cmd["type"] == "flushHeld" {
                    std::mem::take(&mut held)
                } else {
                    host.dispatch(cmd)
                };
                for event in events {
                    if defer && event.starts_with(br#"{"type":"updateBatch""#) {
                        held.push(event);
                        continue;
                    }
                    let trace = crate::js_runtime::sent_trace(&event, &action);
                    if stream.add(event).is_err() { return; }
                    if let Some(trace) = trace && stream.add(trace).is_err() {return;}
                }
                if measuring {
                    let done = serde_json::json!({"type":"actionDone","actionId":action,"held":held.len()});
                    if stream.add(done.to_string().into_bytes()).is_err() { break; }
                }
            }
            let closed = host.shutdown();
            if let Some(stream) = sink {
                let _ = stream.add(closed.to_string().into_bytes());
            }
        })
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
