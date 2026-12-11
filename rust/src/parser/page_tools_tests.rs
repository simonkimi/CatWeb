use serde_json::{Value, json};

use super::run_page_script;
use crate::models::runtime::{ParserCookie, ParserFetchContext, ParserRuntimeContext};

fn run(source: &str, cookies: Vec<ParserCookie>) -> Result<Value, String> {
    run_page_script(
        source,
        ParserRuntimeContext::default(),
        None,
        ParserFetchContext {
            page_url: "https://example.com/page".into(),
            allowed_domain: "example.com".into(),
            cookies,
        },
    )
    .map(|output| serde_json::from_str(&output.json).unwrap())
    .map_err(|error| error.message)
}

#[test]
fn hashes_match_utf8_reference_vectors() {
    let result = run(
        r#"
        return {
            md5: $crypto.md5('abc'),
            empty: $crypto.md5(''),
            unicode: $crypto.md5('中文🐱'),
            unicodeSha: $crypto.sha('中文🐱'),
            emptySha: $crypto.sha(''),
            defaultSha: $crypto.sha('abc'),
            undefinedSha: $crypto.sha('abc', undefined),
            sha: ['sha1','sha224','sha256','sha384','sha512'].map(a => $crypto.sha('abc', a))
        };
    "#,
        vec![],
    )
    .unwrap();
    assert_eq!(result["md5"], "900150983cd24fb0d6963f7d28e17f72");
    assert_eq!(result["empty"], "d41d8cd98f00b204e9800998ecf8427e");
    assert_eq!(result["unicode"], "fd08476de803bb7e09436cd5250f6da7");
    assert_eq!(
        result["unicodeSha"],
        "4faff5f5a3eead0ae2a04580fca5e072bb38ade1621a0ba991512673ec701b57"
    );
    assert_eq!(
        result["emptySha"],
        "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    );
    assert_eq!(result["defaultSha"], result["sha"][2]);
    assert_eq!(result["undefinedSha"], result["sha"][2]);
    assert_eq!(
        result["sha"],
        json!([
            "a9993e364706816aba3e25717850c26c9cd0d89d",
            "23097d223405d8228642a477bda255b32aadbce4bda0b3f7e36c9da7",
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
            "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed8086072ba1e7cc2358baeca134c825a7",
            "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f"
        ])
    );
}

#[test]
fn timestamp_returns_integer_milliseconds_and_js_can_convert_to_seconds() {
    let before = chrono::Utc::now().timestamp_millis();
    let result = run(
        r#"
        const ms = $time.timestamp();
        return {ms, seconds: Math.floor(ms / 1000), integer: Number.isInteger(ms)};
    "#,
        vec![],
    )
    .unwrap();
    let after = chrono::Utc::now().timestamp_millis();
    let ms = result["ms"].as_f64().unwrap() as i64;
    assert!((before..=after).contains(&ms));
    assert_eq!(result["integer"], true);
    assert_eq!(result["seconds"].as_f64(), Some((ms / 1000) as f64));
}

#[test]
fn formatting_supports_utc_offsets_negative_dates_and_milliseconds() {
    let result = run(
        r#"
        return {
            utc: $time.format(0, undefined, 'UTC'),
            east: $time.format(0, '%Y-%m-%d %H:%M:%S %:z', '+08:00'),
            west: $time.format(0, '%Y-%m-%d %H:%M:%S %:z', '-05:30'),
            millis: $time.format(123, '%S%.3f', 'UTC'),
            negative: $time.format(-1, '%Y-%m-%d %H:%M:%S%.3f', 'UTC'),
            leap: $time.format(1709164800000, '%Y-%m-%d', 'UTC'),
            literal: $time.format(0, '中文 %%', 'UTC'),
            empty: $time.format(0, '', 'UTC'),
            local: $time.format(0),
            defaults: $time.format(0, undefined, undefined)
        };
    "#,
        vec![],
    )
    .unwrap();
    assert_eq!(result["utc"], "1970-01-01 00:00:00");
    assert_eq!(result["east"], "1970-01-01 08:00:00 +08:00");
    assert_eq!(result["west"], "1969-12-31 18:30:00 -05:30");
    assert_eq!(result["millis"], "00.123");
    assert_eq!(result["negative"], "1969-12-31 23:59:59.999");
    assert_eq!(result["leap"], "2024-02-29");
    assert_eq!(result["literal"], "中文 %");
    assert_eq!(result["empty"], "");
    assert_eq!(result["local"], result["defaults"]);
    assert_eq!(result["local"].as_str().unwrap().len(), 19);
}

fn cookies() -> Vec<ParserCookie> {
    vec![
        ParserCookie {
            name: "session".into(),
            value: "old".into(),
            domain: "example.com".into(),
            path: "/".into(),
            secure: false,
            host_only: true,
            expired: true,
        },
        ParserCookie {
            name: "session".into(),
            value: "active".into(),
            domain: "example.com".into(),
            path: "/account".into(),
            secure: true,
            host_only: false,
            expired: false,
        },
        ParserCookie {
            name: "other".into(),
            value: "elsewhere".into(),
            domain: "other.test".into(),
            path: "/private".into(),
            secure: false,
            host_only: true,
            expired: false,
        },
    ]
}

#[test]
fn cookie_store_returns_all_without_implicit_request_filters() {
    let result = run(
        r#"
        return {
            all: $cookieStore.get(),
            emptyFilter: $cookieStore.get({}),
            undefinedFilter: $cookieStore.get(undefined)
        };
    "#,
        cookies(),
    )
    .unwrap();
    assert_eq!(result["all"], serde_json::to_value(cookies()).unwrap());
    assert_eq!(result["all"], result["emptyFilter"]);
    assert_eq!(result["all"], result["undefinedFilter"]);
    assert!(result["all"][0]["expired"].as_bool().unwrap());
    assert_eq!(
        run("return { cookies: $cookieStore.get() };", vec![]).unwrap()["cookies"],
        json!([])
    );
}

#[test]
fn cookie_filters_are_exact_combined_and_respect_false() {
    let result = run(r#"
        return {
            named: $cookieStore.get({name:'session'}),
            domain: $cookieStore.get({domain:'EXAMPLE.COM'}),
            exactDomain: $cookieStore.get({domain:'com'}),
            exactPath: $cookieStore.get({path:'/account/child'}),
            combination: $cookieStore.get({name:'session', expired:false, secure:true, hostOnly:false, path:'/account'}),
            insecure: $cookieStore.get({secure:false}),
            hostOnly: $cookieStore.get({hostOnly:true}),
            expired: $cookieStore.get({expired:true}),
            caseSensitive: $cookieStore.get({name:'Session'}),
            undefinedField: $cookieStore.get({expired:undefined})
        };
    "#, cookies()).unwrap();
    assert_eq!(result["named"].as_array().unwrap().len(), 2);
    assert_eq!(result["domain"], result["named"]);
    assert_eq!(result["combination"], json!([cookies()[1]]));
    assert_eq!(result["insecure"].as_array().unwrap().len(), 2);
    assert_eq!(result["hostOnly"], result["insecure"]);
    assert_eq!(result["expired"], json!([cookies()[0]]));
    for name in ["exactDomain", "exactPath", "caseSensitive"] {
        assert_eq!(result[name], json!([]));
    }
    assert_eq!(result["undefinedField"], json!(cookies()));
}

#[test]
fn cookie_getters_can_reenter_and_returned_records_are_detached() {
    let result = run(r#"
        const first = $cookieStore.get();
        first[0].value = 'modified';
        first.pop();
        return { cookies: $cookieStore.get({get name() { $cookieStore.get(); return 'session'; }}) };
    "#, cookies()).unwrap();
    assert_eq!(result["cookies"], json!([cookies()[0], cookies()[1]]));
}

#[test]
fn invalid_utility_arguments_raise_catchable_js_errors() {
    for expression in [
        "$crypto.md5()",
        "$crypto.md5(null)",
        "$crypto.md5(1)",
        "$crypto.md5('\\uD800')",
        "$crypto.sha('abc', 'SHA256')",
        "$crypto.sha('abc', 'sha3')",
        "$crypto.sha('abc', null)",
        "$time.timestamp('s')",
        "$time.format()",
        "$time.format('0')",
        "$time.format(null)",
        "$time.format(NaN)",
        "$time.format(Infinity)",
        "$time.format(0.5)",
        "$time.format(Number.MAX_SAFE_INTEGER)",
        "$time.format(0, '%Q')",
        "$time.format(0, '%')",
        "$time.format(0, '%#z')",
        "$time.format(0, null)",
        "$time.format(0, '', null)",
        "$time.format(0, '', 'Asia/Shanghai')",
        "$time.format(0, '', '+24:00')",
        "$time.format(0, '', '+00:60')",
        "$time.format(0, '', '+8:00')",
        "$time.format(0, '', 'x')",
        "$cookieStore.get(null)",
        "$cookieStore.get([])",
        "$cookieStore.get('session')",
        "$cookieStore.get({url:'https://example.com'})",
        "$cookieStore.get({name:1})",
        "$cookieStore.get({secure:0})",
        "$cookieStore.get({expired:null})",
        "$cookieStore.get({hostOnly:'false'})",
        "$cookieStore.get({name:() => 'session'})",
        "$cookieStore.get({[Symbol('name')]:'session'})",
    ] {
        let source = format!(
            "try {{ {expression}; return {{caught:false}}; }} catch (e) {{ return {{caught:e.name}}; }}"
        );
        let result = run(&source, cookies()).unwrap();
        assert_eq!(result["caught"], "TypeError", "{expression}");
    }
}

#[test]
fn older_cookie_json_defaults_to_unexpired() {
    let cookie: ParserCookie = serde_json::from_value(json!({
        "name":"session", "value":"active", "domain":"example.com", "path":"/", "secure":false, "hostOnly":true
    })).unwrap();
    assert!(!cookie.expired);
}
