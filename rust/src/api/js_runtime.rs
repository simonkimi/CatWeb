//! Local fixture prototype. The JS context lives exclusively on its worker.
use crate::{
    errors::{PARSER_ERROR, ParseError},
    frb_generated::{RustOpaque, StreamSink},
};
use std::{
    sync::{Mutex, mpsc},
    thread::{self, JoinHandle},
};

enum Message {
    Listen(StreamSink<Vec<u8>>),
    Command(String),
    Close,
}

#[flutter_rust_bridge::frb(opaque)]
pub struct JsRuntime {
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
    let thread = thread::Builder::new()
        .name("catweb-prototype".into())
        .stack_size(16 * 1024 * 1024)
        .spawn(move || {
            let mut sink = None;
            let mut host = crate::js_runtime::Host::new(sdk, site, routes);
            for msg in rx {
                match msg {
                    Message::Listen(stream) => {
                        let _ = stream.add(br#"{"type":"listening"}"#.to_vec());
                        sink = Some(stream);
                        continue;
                    }
                    Message::Close => break,
                    Message::Command(command) => {
                        let Some(stream) = &sink else { continue };
                        for event in host.dispatch(&command) {
                            let trace = crate::js_runtime::sent_trace(&event);
                            if stream.add(event).is_err() {
                                return;
                            }
                            if let Some(trace) = trace {
                                let _ = stream.add(trace);
                            }
                        }
                    }
                }
            }
            host.dispatch(r#"{"type":"shutdown"}"#);
            if let Some(stream) = sink {
                let _ = stream.add(br#"{"type":"runtimeClosed"}"#.to_vec());
            }
        })
        .map_err(error)?;
    Ok(RustOpaque::new(JsRuntime {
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
    runtime.tx.send(Message::Command(command)).map_err(error)
}
pub fn close_js_runtime(runtime: RustOpaque<JsRuntime>) -> Result<(), ParseError> {
    if let Some(thread) = runtime.thread.lock().map_err(error)?.take() {
        let _ = runtime.tx.send(Message::Close);
        thread
            .join()
            .map_err(|_| error("JS worker stopped unexpectedly"))?;
    }
    Ok(())
}
