use std::{
    io::{Read, Write},
    net::TcpListener,
    sync::mpsc,
    thread,
    time::Duration,
};

use super::run_page_script;
use crate::models::runtime::{ParserCookie, ParserFetchContext, ParserRuntimeContext};

fn run(fetch: ParserFetchContext, source: &str) -> Result<serde_json::Value, String> {
    run_page_script(source, ParserRuntimeContext::default(), None, fetch)
        .map(|output| serde_json::from_str(&output.json).unwrap())
        .map_err(|error| error.message)
}

struct Server {
    origin: String,
    requests: mpsc::Receiver<String>,
}

fn serve(response_for: impl Fn(&str) -> String + Send + 'static) -> Server {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let (sender, requests) = mpsc::channel();
    thread::spawn(move || {
        for _ in 0..8 {
            let Ok((mut stream, _)) = listener.accept() else {
                break;
            };
            stream.set_read_timeout(Some(Duration::from_secs(2))).ok();
            let request = read_request(&mut stream);
            let _ = sender.send(request.clone());
            let response = response_for(&request);
            let _ = stream.write_all(response.as_bytes());
        }
    });
    Server { origin, requests }
}

fn read_request(stream: &mut impl Read) -> String {
    let mut buf = Vec::new();
    let mut chunk = [0_u8; 1024];
    loop {
        match stream.read(&mut chunk) {
            Ok(0) | Err(_) => break,
            Ok(size) => {
                buf.extend_from_slice(&chunk[..size]);
                let Some(split) = buf.windows(4).position(|window| window == b"\r\n\r\n") else {
                    continue;
                };
                let header_end = split + 4;
                let headers = String::from_utf8_lossy(&buf[..header_end]);
                let length = headers
                    .lines()
                    .find_map(|line| {
                        let (name, value) = line.split_once(':')?;
                        name.eq_ignore_ascii_case("content-length")
                            .then(|| value.trim().parse::<usize>().ok())
                            .flatten()
                    })
                    .unwrap_or(0);
                while buf.len() < header_end + length {
                    match stream.read(&mut chunk) {
                        Ok(0) | Err(_) => break,
                        Ok(size) => buf.extend_from_slice(&chunk[..size]),
                    }
                }
                break;
            }
        }
    }
    String::from_utf8_lossy(&buf).into_owned()
}

fn text_response(body: &str, extra_headers: &str) -> String {
    format!(
        "HTTP/1.1 200 OK\r\nContent-Length: {}\r\nContent-Type: text/plain\r\nConnection: close\r\n{extra_headers}\r\n{body}",
        body.len()
    )
}

#[test]
fn safe_mode_blocks_other_domains_without_a_request() {
    let value = run(
        ParserFetchContext {
            page_url: "https://abc.e-hentai.org/g/1".into(),
            allowed_domain: "e-hentai.org".into(),
            cookies: Vec::new(),
        },
        r#"return { value: $fetch("https://e-hentai.org.cn/x") };"#,
    )
    .unwrap();
    assert!(value["value"].is_null());
}

#[test]
fn fetch_sends_cookies_headers_params_and_json() {
    let server = serve(|request| {
        if request.starts_with("POST /item") {
            text_response("posted", "")
        } else {
            text_response("nope", "")
        }
    });
    let source = format!(
        r#"
        const res = $fetch("{}/item", {{
          method: "post",
          headers: {{ "X-Token": "abc", "Cookie": "ignored=1" }},
          withCookies: true,
          cookies: {{ extra: "1" }},
          params: {{ page: 2, ok: true }},
          data: {{ q: "cat" }},
          responseType: "text"
        }});
        return {{ status: res.status, data: res.data, type: res.headers["content-type"] }};
        "#,
        server.origin
    );
    let value = run(
        ParserFetchContext {
            page_url: format!("{}/page", server.origin),
            allowed_domain: "127.0.0.1".into(),
            cookies: vec![ParserCookie {
                name: "session".into(),
                value: "site".into(),
                domain: "127.0.0.1".into(),
                path: "/".into(),
                secure: false,
                host_only: true,
                expired: false,
            }],
        },
        &source,
    )
    .unwrap();
    assert_eq!(value["status"].as_f64(), Some(200.0));
    assert_eq!(value["data"], "posted");
    assert_eq!(value["type"], "text/plain");
    let request = server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap();
    assert!(request.starts_with("POST /item?"), "{request}");
    assert!(request.contains("page=2"), "{request}");
    assert!(request.contains("ok=true"), "{request}");
    assert!(
        request.to_ascii_lowercase().contains("x-token: abc"),
        "{request}"
    );
    assert!(request.contains("session=site"), "{request}");
    assert!(request.contains("extra=1"), "{request}");
    assert!(!request.contains("ignored=1"), "{request}");
    assert!(request.contains(r#"{"q":"cat"}"#), "{request}");
    assert!(
        request
            .to_ascii_lowercase()
            .contains("content-type: application/json"),
        "{request}"
    );
}

#[test]
fn with_cookies_false_skips_saved_cookies_and_set_cookie_stays_local() {
    let server = serve(|request| {
        if request.starts_with("GET /first") {
            text_response("one", "Set-Cookie: fresh=1; Path=/\r\n")
        } else {
            text_response("two", "")
        }
    });
    let source = r#"
        const first = $fetch("/first", { withCookies: false, cookies: { only: "now" } });
        const second = $fetch("/second");
        return { value: first.data + "|" + second.data };
        "#;
    let value = run(
        ParserFetchContext {
            page_url: format!("{}/page", server.origin),
            allowed_domain: String::new(),
            cookies: vec![ParserCookie {
                name: "saved".into(),
                value: "yes".into(),
                domain: "127.0.0.1".into(),
                path: "/".into(),
                secure: false,
                host_only: true,
                expired: false,
            }],
        },
        source,
    )
    .unwrap();
    assert_eq!(value["value"], "one|two");
    let first = server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap();
    let second = server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap();
    assert!(first.contains("only=now"), "{first}");
    assert!(!first.contains("saved=yes"), "{first}");
    assert!(second.contains("fresh=1"), "{second}");
    assert!(second.contains("saved=yes"), "{second}");
    assert!(!second.contains("only=now"), "{second}");
}

#[test]
fn cookie_store_reads_expired_records_without_sending_them_and_sees_fetch_updates() {
    let server = serve(|_| text_response("ok", "Set-Cookie: fresh=new; Path=/\r\n"));
    let value = run(
        ParserFetchContext {
            page_url: format!("{}/page", server.origin),
            allowed_domain: "127.0.0.1".into(),
            cookies: vec![ParserCookie {
                name: "old".into(),
                value: "expired".into(),
                domain: "127.0.0.1".into(),
                path: "/".into(),
                secure: false,
                host_only: true,
                expired: true,
            }],
        },
        r#"
            const before = $cookieStore.get();
            $fetch('/first');
            const after = $cookieStore.get();
            $fetch('/second');
            return {before, after};
        "#,
    )
    .unwrap();
    assert_eq!(value["before"].as_array().unwrap().len(), 1);
    assert_eq!(value["before"][0]["expired"], true);
    assert_eq!(value["after"].as_array().unwrap().len(), 2);
    assert_eq!(value["after"][1]["name"], "fresh");
    assert_eq!(value["after"][1]["expired"], false);
    for index in 0..2 {
        let request = server
            .requests
            .recv_timeout(Duration::from_secs(5))
            .unwrap();
        assert!(!request.contains("old=expired"), "{request}");
        if index == 1 {
            assert!(request.contains("fresh=new"), "{request}");
        }
    }
}

#[test]
fn redirect_outside_the_safe_domain_returns_null() {
    let server = serve(|_| {
        "HTTP/1.1 302 Found\r\nLocation: http://evil.test/out\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
            .to_owned()
    });
    let source = format!(r#"return {{ value: $fetch("{}/jump") }};"#, server.origin);
    let value = run(
        ParserFetchContext {
            page_url: format!("{}/page", server.origin),
            allowed_domain: "127.0.0.1".into(),
            cookies: Vec::new(),
        },
        &source,
    )
    .unwrap();
    assert!(value["value"].is_null());
}

#[test]
fn parse_html_can_be_queried() {
    let value = run(
        ParserFetchContext::default(),
        r#"
        const doc = $parseHtml("<ul><li class='item'><a href='/a'>Cat</a></li></ul>");
        const item = $css(doc, "li.item")[0];
        return { title: item.text(), href: item.css("a")[0].attr("href") };
        "#,
    )
    .unwrap();
    assert_eq!(value["title"], "Cat");
    assert_eq!(value["href"], "/a");
}

#[test]
fn headers_merge_and_internal_fetch_is_manual_without_recursion() {
    use std::sync::{Arc, Mutex};
    let server = serve(|request| {
        if request.starts_with("GET /token") {
            text_response("fresh", "")
        } else {
            text_response("outer", "")
        }
    });
    let commits = Arc::new(Mutex::new(Vec::new()));
    let captured = commits.clone();
    let output = super::run_page_script_with_processors(
        r#"
        $var.set('pending', 'page', 'scope');
        $var.set('token', 'page-stale', 'scope');
        const response = $fetch('/outer', {params: {q:'a b'}, headers: {'X-Keep':'request','X-Token':'request'}});
        return {data: response.data, token: $var.get('token'), local: $var.get('local')};
        "#,
        ParserRuntimeContext::default(), None,
        ParserFetchContext {
            page_url: format!("{}/page", server.origin), allowed_domain: "127.0.0.1".into(),
            cookies: vec![ParserCookie {name:"saved".into(),value:"secret".into(),domain:"127.0.0.1".into(),path:"/".into(),secure:false,host_only:true,expired:false}],
        },
        &serde_json::json!({"headers":[{"mode":"all","value":"X-Fixed=fixed"},{"mode":"all","value":"x-token=fixed"}],"requestProcessor":{"enabled":true,"targets":["fetch"],"script":r#"
        const token = $fetch('/token', {headers: {'X-Manual':'yes','Cookie':'explicit=1'}}).data;
        $var.set('token', token, 'global');
        $var.set('local', 'context');
        return {headers:{'X-Token':token,'X-Url':$request.url,'X-Pending':$var.get('pending')}};
        "#}}).to_string(),
        "test".into(),
        Arc::new(move |patch| { captured.lock().unwrap().push(patch.clone()); Ok(()) }),
    ).unwrap();
    let value: serde_json::Value = serde_json::from_str(&output.json).unwrap();
    assert_eq!(value["data"], "outer");
    assert_eq!(value["token"], "fresh");
    assert_eq!(value["local"], "context");
    let inner = server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap()
        .to_ascii_lowercase();
    let outer = server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap()
        .to_ascii_lowercase();
    assert!(inner.starts_with("get /token"), "{inner}");
    assert!(inner.contains("x-manual: yes"), "{inner}");
    assert!(inner.contains("explicit=1"), "{inner}");
    assert!(
        !inner.contains("x-fixed:")
            && !inner.contains("x-token:")
            && !inner.contains("saved=secret"),
        "{inner}"
    );
    assert!(
        outer.contains("x-fixed: fixed")
            && outer.contains("x-keep: request")
            && outer.contains("x-token: fresh"),
        "{outer}"
    );
    assert!(
        !outer.contains("x-token: fixed") && !outer.contains("x-token: request"),
        "{outer}"
    );
    assert!(
        outer.contains("/outer?q=a+b") && outer.contains("saved=secret"),
        "{outer}"
    );
    assert!(outer.contains("x-pending: page"));
    assert_eq!(commits.lock().unwrap().len(), 1);
    assert!(commits.lock().unwrap()[0].global.contains_key("js:token"));
    assert!(commits.lock().unwrap()[0].local.contains_key("js:local"));
    assert!(!output.environment.global.contains_key("js:token"));
    assert!(output.environment.scope.contains_key("js:pending"));
    assert!(!output.environment.scope.contains_key("js:token"));
}

#[test]
fn request_commit_survives_outer_script_failure_and_commit_errors_stop_fetch() {
    use std::sync::{Arc, Mutex};
    let server = serve(|_| text_response("ok", ""));
    let commits = Arc::new(Mutex::new(Vec::new()));
    let captured = commits.clone();
    let result = super::run_page_script_with_processors(
        "$fetch('/outer'); throw Error('page failed');",
        ParserRuntimeContext::default(),
        None,
        ParserFetchContext {
            page_url: server.origin.clone(),
            ..Default::default()
        },
        &serde_json::json!({"requestProcessor":{"enabled":true,"targets":["fetch"],"script":"$var.set('token', 'fresh', 'global'); return {};"}}).to_string(),
        "test".into(),
        Arc::new(move |patch| {
            captured.lock().unwrap().push(patch.clone());
            Ok(())
        }),
    );
    assert!(result.unwrap_err().message.contains("page failed"));
    assert_eq!(commits.lock().unwrap().len(), 1);
    server
        .requests
        .recv_timeout(Duration::from_secs(5))
        .unwrap();
    let result = super::run_page_script_with_processors(
        "$fetch('/never'); return {};",
        ParserRuntimeContext::default(),
        None,
        ParserFetchContext {
            page_url: server.origin,
            ..Default::default()
        },
        &serde_json::json!({"requestProcessor":{"enabled":true,"targets":["fetch"],"script":"$var.set('token', 'fresh', 'global'); return {};"}}).to_string(),
        "test".into(),
        Arc::new(|_| Err("persistence failed".into())),
    );
    assert!(result.unwrap_err().message.contains("persistence failed"));
    assert!(
        server
            .requests
            .recv_timeout(Duration::from_millis(100))
            .is_err()
    );
}

#[test]
fn fetch_bytes_preserves_non_utf8_response_data() {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let origin = format!("http://{}", listener.local_addr().unwrap());
    let server = thread::spawn(move || {
        let (mut stream, _) = listener.accept().unwrap();
        stream
            .set_read_timeout(Some(Duration::from_secs(2)))
            .unwrap();
        let _ = read_request(&mut stream);
        stream.write_all(b"HTTP/1.1 200 OK\r\nContent-Length: 4\r\nContent-Type: application/octet-stream\r\nConnection: close\r\n\r\n").unwrap();
        stream.write_all(&[0, 255, 1, 137]).unwrap();
    });
    let value = run(
        ParserFetchContext { page_url: origin, ..Default::default() },
        "const response = $fetch('/bytes', {responseType: 'bytes'}); return {bytes: Array.from(response.data)};",
    ).unwrap();
    assert_eq!(value["bytes"], serde_json::json!([0, 255, 1, 137]));
    server.join().unwrap();
}
