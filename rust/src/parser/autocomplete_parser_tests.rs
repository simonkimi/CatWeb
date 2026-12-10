use super::*;
use crate::models::runtime::ParserScalar;
use serde_json::{Value, json};

fn config(selectors: Value) -> ParserConfig {
    serde_json::from_value(json!({"format":"html", "selectors": selectors})).unwrap()
}

fn json_config(mut selectors: Value) -> ParserConfig {
    for rule in selectors.as_object_mut().unwrap().values_mut() {
        if rule.get("queryType").and_then(Value::as_str) == Some("xpath") && rule["selector"] == "."
        {
            rule["queryType"] = json!("jsonPath");
            rule["selector"] = json!("$");
        } else if rule.get("queryType").is_none() && rule.get("selector").is_none() {
            rule["queryType"] = json!("jsonPath");
            rule["selector"] = json!("$");
        }
    }
    serde_json::from_value(json!({"format":"json", "selectors": selectors})).unwrap()
}

#[test]
fn html_css_and_relative_xpath_preserve_order_and_plain_strings() {
    let result = autocomplete_parser(
        "<ul><li data-value='a:'><b>A</b><i>one</i></li><li data-value='b:'><b>B</b></li></ul>",
        &config(json!({
            "item": {"selector": "li"},
            "title": {"selector": "b"},
            "subtitle": {"selector": ".//i/text()", "queryType": "xpath", "defaultValue": "none"},
            "complete": {"queryType": "xpath", "selector": ".", "function": "attribute", "parameter": "data-value"}
        })),
    )
    .unwrap();
    assert_eq!(result.items.len(), 2);
    assert_eq!(result.items[0].title.as_deref(), Some("A"));
    assert_eq!(result.items[0].subtitle.as_deref(), Some("one"));
    assert_eq!(result.items[1].subtitle.as_deref(), Some("none"));
    assert_eq!(result.items[1].complete.as_deref(), Some("b:"));
    assert!(result.errors.is_empty());
}

#[test]
fn item_is_required_self_is_explicit_and_empty_collections_succeed() {
    for selectors in [json!({}), json!({"item": {}})] {
        assert!(
            autocomplete_parser("<p>A</p>", &config(selectors))
                .unwrap_err()
                .message
                .starts_with("item:")
        );
    }
    let result = autocomplete_parser(
        "<p>A</p>",
        &config(json!({
            "item": {"queryType": "xpath", "selector": "."}, "title": {"selector": "p"}
        })),
    )
    .unwrap();
    assert_eq!(result.items[0].title.as_deref(), Some("A"));
    let result =
        autocomplete_parser("<p>A</p>", &config(json!({"item": {"selector": "li"}}))).unwrap();
    assert!(result.items.is_empty());
    assert!(result.errors.is_empty());
}

#[test]
fn json_go_style_paths_and_existing_object_scripts_work() {
    let result = autocomplete_parser(
        " \n{\"tags\":[{\"ns\":\"female\",\"tn\":\"cat\",\"mns\":\"女性\",\"mtn\":\"猫\"}]}",
        &json_config(json!({
            "item": {"selector": "tags.*", "queryType": "jsonPath"},
            "title": {"script": {"type": "javaScript", "source": "const item=JSON.parse($arg);$setResult(item.ns+':'+item.tn)"}},
            "subtitle": {"script": {"type": "javaScript", "source": "const item=JSON.parse($arg);$setResult(item.mns+':'+item.mtn)"}},
            "complete": {"selector": "tn", "queryType": "jsonPath"}
        })),
    ).unwrap();
    assert_eq!(result.items[0].title.as_deref(), Some("female:cat"));
    assert_eq!(result.items[0].subtitle.as_deref(), Some("女性:猫"));
    assert_eq!(result.items[0].complete.as_deref(), Some("cat"));
    assert!(result.errors.is_empty(), "{:?}", result.errors);
}

#[test]
fn json_arrays_scalars_filters_and_defaults() {
    let result = autocomplete_parser(
        "[\"cat\",42,true,null,[1,2]]",
        &json_config(
            json!({"item": {"selector": "$[*]", "queryType": "jsonPath"},
            "title": {"queryType": "xpath", "selector": "."}}),
        ),
    )
    .unwrap();
    assert_eq!(
        result
            .items
            .iter()
            .map(|item| item.title.as_deref().unwrap())
            .collect::<Vec<_>>(),
        ["cat", "42", "true", "null", "[1,2]"]
    );
    let result = autocomplete_parser(
        r#"{"tags":[{"name":"cat","enabled":true},{"name":"dog","enabled":false}]}"#,
        &json_config(json!({
            "item": {"selector": "$.tags[?@.enabled == true]", "queryType": "jsonPath"},
            "title": {"selector": "@.name", "queryType": "jsonPath"},
            "subtitle": {"selector": "missing", "queryType": "jsonPath", "defaultValue": "fallback"}
        })),
    )
    .unwrap();
    assert_eq!(result.items.len(), 1);
    assert_eq!(result.items[0].title.as_deref(), Some("cat"));
    assert_eq!(result.items[0].subtitle.as_deref(), Some("fallback"));
    assert!(result.errors.is_empty());
}

#[test]
fn invalid_json_and_collection_queries_are_diagnosed() {
    let rules = json_config(json!({"item": {"selector": "tags.*", "queryType": "jsonPath"}}));
    assert!(
        autocomplete_parser(" {bad", &rules).unwrap().errors[0]
            .message
            .contains("invalid JSON")
    );
    for (content, query_type) in [("{}", "jsonPath"), ("<p/>", "css")] {
        let result = autocomplete_parser(
            content,
            &serde_json::from_value(json!({"format": if query_type == "jsonPath" { "json" } else { "html" }, "selectors": {"item": {"selector": "[[[", "queryType": query_type}}})).unwrap(),
        )
        .unwrap();
        assert!(result.items.is_empty());
        assert!(result.errors[0].message.starts_with("item:"));
    }
    assert!(autocomplete_parser("{}", &rules).unwrap().errors.is_empty());
}

#[test]
fn json_fields_share_transforms_but_keep_failures_local() {
    let result = autocomplete_parser(
        r#"[{"name":"cat42"}]"#,
        &json_config(json!({
            "item": {"selector": "[*]", "queryType": "jsonPath"},
            "title": {"selector": "name", "queryType": "jsonPath", "regex": "(cat)(42)",
                "replace": "${2}-${1}", "script": {"type": "replace", "values": {"42-cat":"ok"}}},
            "subtitle": {"selector": "[[[", "queryType": "jsonPath", "defaultValue": "unused"},
            "complete": {"selector": "name", "queryType": "jsonPath"}
        })),
    )
    .unwrap();
    assert_eq!(result.items[0].title.as_deref(), Some("ok"));
    assert_eq!(result.items[0].subtitle, None);
    assert_eq!(result.items[0].complete.as_deref(), Some("cat42"));
    assert_eq!(result.errors.len(), 1);
    assert!(result.errors[0].message.starts_with("items[0].subtitle:"));
}

#[test]
fn html_and_json_share_runtime_extras_and_rollback() {
    for (content, item) in [
        ("[1,2]", json!({"selector":"$[*]","queryType":"jsonPath"})),
        ("<p>1</p><p>2</p>", json!({"selector":"p"})),
    ] {
        let mut rules = (if content.starts_with('[') {
            json_config
        } else {
            config
        })(json!({
            "item": item,
            "success": {"queryType": "xpath", "selector": "."},
            "title": {"queryType": "xpath", "selector": ".", "script": {"type":"javaScript", "source":
                "$vars.set('n', Number($vars.get('n'))+1);return $vars.get('prefix')+$vars.get('n')"}},
            "subtitle": {"queryType":"xpath","selector":".", "defaultValue":"fallback", "script":{"type":"javaScript","source":
                "$vars.set('bad', true, 'global');throw Error('rollback')"}},
            "complete": {"queryType":"xpath","selector":".", "script":{"type":"javaScript","source":
                "return String($vars.has('bad'))"}}
        }));
        rules.extras = serde_json::from_value(json!([
            {"id":"prefix", "persistent":true, "selector":{"queryType":"xpath","selector":".","script":{
                "type":"javaScript","source":"return 'tag:'"}}}
        ]))
        .unwrap();
        if rules.format == crate::models::selector::DocumentFormat::Json {
            rules.extras[0].selector.query_type =
                crate::models::selector::SelectorQueryType::JsonPath;
            rules.extras[0].selector.selector = "$".into();
        }
        let mut runtime = ParserRuntimeContext::default();
        runtime.local.insert("n".into(), ParserScalar::Integer(0));
        let result = autocomplete_parser_with_runtime(content, &rules, runtime).unwrap();
        assert_eq!(result.is_success, Some(true));
        assert_eq!(result.items[0].title.as_deref(), Some("tag:1"));
        assert_eq!(result.items[1].title.as_deref(), Some("tag:2"));
        assert_eq!(result.items[0].subtitle.as_deref(), Some("fallback"));
        assert_eq!(result.items[0].complete.as_deref(), Some("false"));
        assert!(!result.environment.global.contains_key("bad"));
        assert_eq!(result.envs[0].value.as_deref(), Some("tag:"));
        assert_eq!(result.errors.len(), 2);
    }
}

#[test]
fn json_has_no_dom_and_failure_can_keep_display_value() {
    let result = autocomplete_parser("{}", &json_config(json!({
        "item": {"queryType":"xpath","selector":"."},
        "title": {"queryType":"xpath","selector":".", "script":{"type":"javaScript","source":
            "return String($root===null && $scope===null && $self===null && !$isDark() && $dict.search('x','y').length===0)"}},
        "failure": {"queryType":"xpath","selector":".", "script":{"type":"javaScript","source":
            "$setDisplay('显示错误'); return 'failure'"}}
    }))).unwrap();
    assert_eq!(result.items[0].title.as_deref(), Some("true"));
    let failure = result.fail_message.unwrap();
    assert_eq!(failure.raw_value, "failure");
    assert_eq!(failure.display_value.as_deref(), Some("显示错误"));
    assert!(result.errors.is_empty());
}
