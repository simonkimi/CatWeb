use super::*;
fn session(dir: &tempfile::TempDir, id: u128, grant: bool) -> Arc<Session> {
    Session::open(
        uuid::Uuid::from_u128(id).to_string(),
        dir.path().to_str().unwrap().into(),
        vec!["example.com".into(), "*.example.com".into()],
        grant,
    )
    .unwrap()
}

#[test]
fn url_host_only() {
    for (h, allow, deny) in [
        (
            "example.com",
            "https://EXAMPLE.com.:8443/",
            "https://a.example.com",
        ),
        (
            "*.example.com",
            "http://a.b.example.com",
            "http://badexample.com",
        ),
        (
            "*.example.com",
            "https://b.example.com",
            "http://example.com",
        ),
        (
            "例子.测试",
            "https://xn--fsqu00a.xn--0zwm56d",
            "https://example.com",
        ),
        ("localhost", "http://localhost:8080", "http://127.0.0.1"),
        ("192.168.1.20", "http://192.168.1.20", "http://192.168.1.21"),
        ("[::1]", "http://[::1]:8000/", "http://127.0.0.1"),
        ("*", "http://127.0.0.1", "ftp://example.com"),
        ("*", "http://198.18.1.2", "file:///tmp/a"),
        ("*", "http://10.0.0.1", "http://user:pass@example.com"),
    ] {
        let policy = Policy::new(vec![h.into()]).unwrap();
        assert!(policy.check(allow).is_ok(), "{allow}");
        assert!(policy.check(deny).is_err(), "{deny}");
    }
    assert!(
        Policy::new(vec![])
            .unwrap()
            .check("https://example.com")
            .is_err()
    );
}
#[test]
fn protected_cookies_and_installation_partition() {
    let dir = tempfile::tempdir().unwrap();
    let s = session(&dir, 1, true);
    let u = Url::parse("https://a.example.com/p/file").unwrap();
    let store = s.store.lock().unwrap();
    for line in [
        "a=1; Path=/; Secure; HttpOnly",
        "b=2; Domain=example.com; Path=/p",
        "c=3; Max-Age=10",
        "d=4; Expires=Thu, 01 Jan 1970 00:00:00 GMT",
    ] {
        store.save(&u, line, false).unwrap();
    }
    assert_eq!(store.matching(&u, false).unwrap().len(), 3);
    assert_eq!(store.matching(&u, true).unwrap().len(), 2);
    assert_eq!(
        store
            .matching(&Url::parse("https://b.example.com/p").unwrap(), false)
            .unwrap()
            .len(),
        1
    );
    assert!(
        store
            .matching(&Url::parse("http://a.example.com/pp").unwrap(), false)
            .unwrap()
            .is_empty()
    );
    for line in ["a=x; Path=/", "a=; Max-Age=0; Path=/", "b=4; HttpOnly"] {
        assert!(store.save(&u, line, true).is_err())
    }
    for line in ["z=x; Domain=com", "z=x; Domain=unauthorized.invalid"] {
        assert!(store.save(&u, line, false).is_err())
    }
    store.save(&u, "c=4; Max-Age=0", false).unwrap();
    drop(store);
    drop(s);
    let s = session(&dir, 1, false);
    assert_eq!(
        s.store.lock().unwrap().matching(&u, false).unwrap().len(),
        2
    );
    assert!(s.local(&json!({"op":"cookies","url":u.as_str()})).is_err());
    assert!(
        session(&dir, 2, true)
            .store
            .lock()
            .unwrap()
            .matching(&u, false)
            .unwrap()
            .is_empty()
    );
}
#[test]
fn route_guards() {
    let dir = tempfile::tempdir().unwrap();
    let s = session(&dir, 1, false);
    let mut q = json!({"url":"https://example.com/","method":"POST","body":"x","headers":{"Authorization":"sample"}});
    for k in ["Host", "cookie", "SET-COOKIE", "Cookie2"] {
        q["headers"][k] = json!("x");
        assert!(Route::new(&s, &q).is_err());
        q["headers"].as_object_mut().unwrap().remove(k);
    }
    for status in [301, 302, 303, 307, 308] {
        let mut r = Route::new(&s, &q).unwrap();
        assert!(
            r.advance(&s, status, Some("https://a.example.com/"), &[])
                .unwrap()
        );
        assert!(!r.headers.contains_key("authorization"));
        assert_eq!(r.body.is_some(), status > 303);
        assert!(
            r.advance(&s, 302, Some("https://example.com"), &[])
                .is_err()
        );
        assert!(
            r.advance(&s, 302, Some("https://other.invalid"), &[])
                .is_err()
        );
    }
    let mut r = Route::new(&s, &q).unwrap();
    for i in 0..10 {
        assert!(r.advance(&s, 302, Some(&format!("/{i}")), &[]).unwrap());
    }
    assert!(r.advance(&s, 302, Some("/last"), &[]).is_err());
}
#[test]
fn mirror_rotation() {
    let dir = tempfile::tempdir().unwrap();
    let s = session(&dir, 1, false);
    let q = json!({"url":{"mirrors":["https://a.example.com","https://b.example.com"],"path":"/media"}});
    for status in [401, 403, 404, 429, 500] {
        let mut r = Route::new(&s, &q).unwrap();
        assert!(!r.advance(&s, status, None, &[]).unwrap());
    }
    for status in [0, 502, 503, 504] {
        let mut r = Route::new(&s, &q).unwrap();
        assert!(r.advance(&s, status, None, &[]).unwrap());
        assert_eq!(r.url.host_str(), Some("b.example.com"));
        assert!(!r.advance(&s, status, None, &[]).unwrap());
    }
    let mut r = Route::new(&s, &q).unwrap();
    r.advance(&s, 503, None, &[]).unwrap();
    r.advance(&s, 200, None, &[]).unwrap();
    assert_eq!(
        Route::new(&s, &q).unwrap().url.host_str(),
        Some("b.example.com")
    );
}
#[test]
fn persistent_storage() {
    let dir = tempfile::tempdir().unwrap();
    for i in [1, 2] {
        session(&dir, i, true)
            .local(&json!({"op":"set","key":"name","value":i}))
            .unwrap();
    }
    let s = session(&dir, 1, true);
    s.local(&json!({"op":"clear"})).unwrap();
    assert_eq!(s.local(&json!({"op":"keys"})).unwrap(), json!([]));
    assert_eq!(
        session(&dir, 2, true)
            .local(&json!({"op":"get","key":"name"}))
            .unwrap(),
        json!({"value":2})
    );
}

#[test]
fn tls_and_expiry() {
    use rustls::pki_types::{CertificateDer, PrivateKeyDer, pem::PemObject};
    use std::io::{Read, Write};
    let dir = tempfile::tempdir().unwrap();
    let cert = dir.path().join("cert.pem");
    let key = dir.path().join("key.pem");
    let generated = std::process::Command::new("openssl")
        .args([
            "req",
            "-x509",
            "-newkey",
            "rsa:2048",
            "-nodes",
            "-days",
            "1",
            "-subj",
            "/CN=localhost",
            "-addext",
            "subjectAltName=IP:127.0.0.1",
            "-addext",
            "basicConstraints=critical,CA:FALSE",
            "-keyout",
        ])
        .arg(&key)
        .arg("-out")
        .arg(&cert)
        .output()
        .unwrap();
    assert!(
        generated.status.success(),
        "{}",
        String::from_utf8_lossy(&generated.stderr)
    );
    let listener = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let url = format!("https://{}/", listener.local_addr().unwrap());
    let mut s = Session::open(
        uuid::Uuid::nil().to_string(),
        dir.path().to_string_lossy().into_owned(),
        vec!["127.0.0.1".into()],
        false,
    )
    .unwrap();
    let config = Arc::new(
        rustls::ServerConfig::builder()
            .with_no_client_auth()
            .with_single_cert(
                vec![CertificateDer::from_pem_file(&cert).unwrap()],
                PrivateKeyDer::from_pem_file(key).unwrap(),
            )
            .unwrap(),
    );
    let thread = std::thread::spawn(move || {
        for i in 0..3 {
            let (socket, _) = listener.accept().unwrap();
            socket
                .set_read_timeout(Some(std::time::Duration::from_secs(5)))
                .unwrap();
            let connection = rustls::ServerConnection::new(config.clone()).unwrap();
            let mut stream = rustls::StreamOwned::new(connection, socket);
            let mut buf = [0; 4096];
            let result = stream.read(&mut buf);
            if i == 0 {
                assert!(result.is_err() || result.unwrap() == 0);
                continue;
            }
            assert!(result.unwrap() > 0);
            write!(
                stream,
                "HTTP/1.1 200 OK\r\nConnection: close\r\nContent-Length: 1\r\n\r\n{i}"
            )
            .unwrap();
            stream.flush().unwrap();
        }
    });
    let get = |session: Arc<Session>| {
        IO.block_on(session.run(
            json!({"op":"http","url":url,"cache":10,"timeout":5000}),
            CancellationToken::new(),
            None,
        ))
    };
    assert!(get(s.clone()).unwrap_err().contains("TLS"));
    let trusted = reqwest::Certificate::from_pem(&std::fs::read(cert).unwrap()).unwrap();
    Arc::get_mut(&mut s).unwrap().client = reqwest::Client::builder()
        .tls_certs_only([trusted])
        .redirect(reqwest::redirect::Policy::none())
        .build()
        .unwrap();
    assert_eq!(get(s.clone()).unwrap().0["body"], "1");
    assert_eq!(get(s.clone()).unwrap().0["state"], "hit");
    s.cache
        .lock()
        .unwrap()
        .advance(std::time::Duration::from_secs(11));
    assert_eq!(get(s.clone()).unwrap().0["body"], "2");
    thread.join().unwrap();
}

#[test]
fn restart_process() {
    const CHILD: &str = "CATWEB_PHASE4_REOPEN_DIR";
    if let Ok(path) = std::env::var(CHILD) {
        let reopened = Session::open(
            uuid::Uuid::from_u128(7).to_string(),
            path,
            vec!["example.com".into()],
            false,
        )
        .unwrap();
        assert_eq!(
            reopened.local(&json!({"op":"get","key":"value"})).unwrap(),
            json!({"value":[1,null]})
        );
        assert!(
            reopened
                .login("https://example.com/", &["sample".into()])
                .unwrap()
        );
        return;
    }
    let dir = tempfile::tempdir().unwrap();
    let original = session(&dir, 7, true);
    original
        .local(&json!({"op":"set","key":"value","value":[1,null]}))
        .unwrap();
    original
        .store
        .lock()
        .unwrap()
        .save(
            &Url::parse("https://example.com/").unwrap(),
            "sample=fixture; HttpOnly; Max-Age=3600",
            false,
        )
        .unwrap();
    drop(original);
    let output = std::process::Command::new(std::env::current_exe().unwrap())
        .args(["--exact", "installation::tests::restart_process"])
        .env(CHILD, dir.path())
        .output()
        .unwrap();
    assert!(
        output.status.success() && String::from_utf8_lossy(&output.stdout).contains("1 passed")
    );
}
