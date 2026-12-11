use std::collections::HashMap;

use super::{header_script::HeaderConfig, run_header_script};
use crate::models::runtime::{ParserFetchContext, ParserRuntimeContext, ParserScalar};

fn run(
    source: &str,
) -> Result<crate::models::runtime::HeaderScriptOutput, crate::errors::ParseError> {
    run_header_script(
        source,
        "https://example.com/item?q=a%20b",
        ParserRuntimeContext {
            dark: true,
            global: HashMap::from([("js:token".into(), ParserScalar::String("secret".into()))]),
            overrides: HashMap::from([("idcode".into(), ParserScalar::String("42".into()))]),
            parent_json: r#"{"meta":{"id":7}}"#.into(),
            ..Default::default()
        },
        None,
        ParserFetchContext::default(),
    )
}

#[test]
fn header_scripts_share_page_tools_and_variable_lifetimes() {
    let output = run(r#"
        const doc = $parseHtml('<p class="token">abc</p>');
        const token = $css(doc, '.token')[0].text();
        $var.set('token', 'new');
        $var.set('local', 'here');
        $var.set('session', 42, 'scope');
        return {
            'X-Hash': $crypto.md5(token),
            'X-Time': $time.format(0, '%Y-%m-%dT%H:%M:%S%:z', '+08:00'),
            'X-Url': $url,
            'X-Token': $var.get('token'),
            'X-Input': $var.get('idCode', 'default'),
            'X-Parent': String($var.get('meta.id', 'parent')),
            'X-Dark': String($isDark()),
            'X-Cookies': String($cookieStore.get().length),
            'X-Dict': String($dict.search('rows', 'test').length),
            'X-Xpath': $xpath(doc, '//p')[0].text(),
            'X-Empty': ''
        };
    "#)
    .unwrap();
    assert_eq!(output.headers["x-hash"], "900150983cd24fb0d6963f7d28e17f72");
    assert_eq!(output.headers["x-time"], "1970-01-01T08:00:00+08:00");
    assert_eq!(output.headers["x-url"], "https://example.com/item?q=a%20b");
    assert_eq!(output.headers["x-input"], "42");
    assert_eq!(output.headers["x-parent"], "7");
    assert_eq!(output.headers["x-dark"], "true");
    assert_eq!(output.headers["x-cookies"], "0");
    assert_eq!(output.headers["x-dict"], "0");
    assert_eq!(output.headers["x-xpath"], "abc");
    assert_eq!(output.headers["x-empty"], "");
    assert_eq!(
        output.environment.global["js:token"],
        ParserScalar::String("new".into())
    );
    assert!(output.environment.local.contains_key("js:local"));
    assert!(output.environment.scope.contains_key("js:session"));
}

#[test]
fn empty_results_keep_successful_variable_writes() {
    for result in ["undefined", "null", "''", "'   '", "{}"] {
        let output = run(&format!("$var.set('token', 'fresh'); return {result};")).unwrap();
        assert!(output.headers.is_empty());
        assert!(output.environment.global.contains_key("js:token"));
    }
    assert!(run("").unwrap().headers.is_empty());
}

#[test]
fn invalid_results_and_getters_fail_without_exposing_partial_writes() {
    for source in [
        "return Promise.resolve({});",
        "return false;",
        "return [];",
        "return 'X-Test=bad';",
        "return 7;",
        "return {'X-Value': 42};",
        "return {'X-Value': null};",
        "return {'Bad Name': 'value'};",
        "return {'X-Value': 'bad\\r\\nInjected: yes'};",
        "return {get 'X-Value'() {throw Error('getter failed')}};",
        "throw Error('script failed');",
        "return {",
    ] {
        assert!(
            run(&format!("$var.set('token', 'discard'); {source}")).is_err(),
            "{source}"
        );
    }
    assert_eq!(
        run("return {'X-Token':'first','x-token':'last'};")
            .unwrap()
            .headers["x-token"],
        "last"
    );
    assert_eq!(
        run("return {'X-Token': $var.get('token')};")
            .unwrap()
            .headers["x-token"],
        "secret"
    );
}

#[test]
fn fixed_rules_match_domains_with_the_existing_ecmascript_semantics() {
    let rules = serde_json::json!([
        {"mode":"all", "value":"All=yes"},
        {"mode":"exact", "pattern":".EXAMPLE.COM.", "value":"Exact=yes"},
        {"mode":"suffix", "pattern":"example.com", "value":"Suffix=yes"},
        {"mode":"keyword", "pattern":"EXAMPLE", "value":"Keyword=yes"},
        {"mode":"regex", "pattern":"^(?=example)example\\.com$", "value":"Regex=yes"},
        {"pattern":"*", "value":"Legacy=yes"},
        {"mode":"regex", "pattern":"[", "value":"Invalid=no"},
        {"mode":"exact", "pattern":"elsewhere.com", "value":"Other=no"}
    ]);
    let config = HeaderConfig {
        rules: serde_json::from_value(rules).unwrap(),
        ..Default::default()
    };
    let headers = config
        .fixed("example.com", &mut boa_engine::Context::default())
        .unwrap();
    assert_eq!(headers.len(), 6);
    let subdomain = config
        .fixed("sub.example.com", &mut boa_engine::Context::default())
        .unwrap();
    assert_eq!(subdomain.len(), 4);
}
