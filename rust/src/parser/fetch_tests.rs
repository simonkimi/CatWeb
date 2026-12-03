use std::{
    io::{Read, Write},
    net::TcpListener,
    sync::mpsc,
    thread,
    time::Duration,
};

use super::{context::HtmlContext, list_parser_with_fetch};
use crate::models::{
    runtime::{ParserCookie, ParserFetchContext, ParserRuntimeContext},
    selector::{ParserConfig, SelectorQueryType, SelectorRule, SelectorScript},
};

fn js(source: &str) -> SelectorRule {
    SelectorRule {
        query_type: SelectorQueryType::This,
        script: SelectorScript::JavaScript {
            source: source.into(),
        },
        ..Default::default()
    }
}

fn run(fetch: ParserFetchContext, source: &str) -> (Option<String>, Vec<String>) {
    let mut context = HtmlContext::with_fetch(
        "<p></p>",
        ParserRuntimeContext::default(),
        None,
        Some(fetch),
    )
    .unwrap();
    let value = context.string(context.root, Some(&js(source)), "field");
    let errors = context
        .errors
        .iter()
        .map(|error| error.message.clone())
        .collect();
    (value, errors)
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
    let (value, errors) = run(
        ParserFetchContext {
            page_url: "https://abc.e-hentai.org/g/1".into(),
            allowed_domain: "e-hentai.org".into(),
            cookies: Vec::new(),
        },
        r#"$setResult(String($fetch("https://e-hentai.org.cn/x")))"#,
    );
    assert!(errors.is_empty(), "{errors:?}");
    assert_eq!(value.as_deref(), Some("null"));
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
        $setResult([res.status, res.data, res.headers["content-type"]].join("|"));
        "#,
        server.origin
    );
    let (value, errors) = run(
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
            }],
        },
        &source,
    );
    assert!(errors.is_empty(), "{errors:?}");
    assert_eq!(value.as_deref(), Some("200|posted|text/plain"));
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
        $setResult(first.data + "|" + second.data);
        "#;
    let (value, errors) = run(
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
            }],
        },
        source,
    );
    assert!(errors.is_empty(), "{errors:?}");
    assert_eq!(value.as_deref(), Some("one|two"));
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
fn redirect_outside_the_safe_domain_returns_null() {
    let server = serve(|_| {
        "HTTP/1.1 302 Found\r\nLocation: http://evil.test/out\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
            .to_owned()
    });
    let source = format!(r#"$setResult(String($fetch("{}/jump")))"#, server.origin);
    let (value, errors) = run(
        ParserFetchContext {
            page_url: format!("{}/page", server.origin),
            allowed_domain: "127.0.0.1".into(),
            cookies: Vec::new(),
        },
        &source,
    );
    assert!(errors.is_empty(), "{errors:?}");
    assert_eq!(value.as_deref(), Some("null"));
}

#[test]
fn fetch_context_is_not_part_of_the_parse_result() {
    let result = list_parser_with_fetch(
        "<p></p>",
        &ParserConfig::default(),
        ParserRuntimeContext::default(),
        None,
        Some(ParserFetchContext {
            page_url: "https://e-hentai.org/".into(),
            allowed_domain: "e-hentai.org".into(),
            cookies: vec![ParserCookie {
                name: "secret".into(),
                value: "token".into(),
                domain: "e-hentai.org".into(),
                path: "/".into(),
                secure: true,
                host_only: false,
            }],
        }),
    );
    let error = result.expect_err("a list still requires an item query");
    assert!(!error.message.contains("secret"), "{}", error.message);
    assert!(!error.message.contains("token"), "{}", error.message);
}
