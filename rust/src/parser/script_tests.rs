use serde_json::json;

use super::{
    context::HtmlContext, gallery_parser_with_runtime, html_parser, list_parser_with_runtime,
    reader_parser_with_runtime,
};
use crate::models::{
    runtime::{ParserRuntimeContext, ParserScalar},
    selector::{ParserConfig, SelectorQueryType, SelectorRule, SelectorScript},
};

fn js(source: &str) -> SelectorRule {
    SelectorRule {
        query_type: SelectorQueryType::Xpath,
        selector: ".".into(),
        script: SelectorScript::JavaScript {
            source: source.into(),
        },
        ..Default::default()
    }
}

fn string(context: &mut HtmlContext, rule: &SelectorRule) -> Option<String> {
    context.string(context.root, Some(rule), "field")
}

#[test]
fn page_tools_are_not_installed_in_field_scripts() {
    let mut context = HtmlContext::new("<p>Text</p>").unwrap();
    assert_eq!(
        string(
            &mut context,
            &js("return [typeof $crypto, typeof $time, typeof $cookieStore].join('|');")
        ),
        Some("undefined|undefined|undefined".into())
    );
    assert!(context.errors.is_empty());
}

#[test]
fn nodes_keep_document_scope_and_support_traversal() {
    let config: ParserConfig = serde_json::from_value(json!({"selectors": {
        "item": {"selector": "li"},
        "title": {"selector": "a", "script": {"type": "javaScript", "source": r#"
            $setResult([ $css($root, 'h1')[0].text(), $scope.attr('id'), $self.attr('href'),
              $self.parent().attr('id'), $self.children()[0].text(),
              $scope.css('a')[0].html(), $scope.xpath('.//a/@href')[0],
              $xpath($scope, 'count(.//a)'), $xpath($scope, 'boolean(.//a)'),
              $xpath($scope, 'string(.//a)'), $self.attr('missing'),
              $css($scope, '.missing').length, $xpath($scope, '//h1')[0].text()
            ].join('|'))
        "#}}
    }}))
    .unwrap();
    let result = list_parser_with_runtime(
        "<h1>Page</h1><li id='one'><a href='/1'>A</a></li><li id='two'><a href='/2'>B</a></li>",
        &config,
        Default::default(),
    )
    .unwrap();
    assert!(result.errors.is_empty(), "{:?}", result.errors);
    assert_eq!(
        result.items[0].title.as_ref().map(|value| value.raw()),
        Some("Page|one|/1|one|A|<a href=\"/1\">A</a>|/1|1|true|A||0|Page")
    );
    assert_eq!(
        result.items[1].title.as_ref().map(|value| value.raw()),
        Some("Page|two|/2|two|B|<a href=\"/2\">B</a>|/2|1|true|B||0|Page")
    );
}

#[test]
fn xpath_selection_supplies_owner_text_node_or_null() {
    let mut context = HtmlContext::new("<a href='/target'>Text</a>").unwrap();
    for (selector, source, expected) in [
        (
            "//a/@href",
            "$setResult($self.attr('href') + ':' + $arg)",
            "/target:/target",
        ),
        (
            "//a/text()",
            "$setResult($self.parent().attr('href') + ':' + $self.text())",
            "/target:Text",
        ),
        (
            "string(//a)",
            "$setResult(String($self === null) + ':' + $arg)",
            "true:Text",
        ),
    ] {
        let mut rule = js(source);
        rule.query_type = SelectorQueryType::Xpath;
        rule.selector = selector.into();
        assert_eq!(string(&mut context, &rule).as_deref(), Some(expected));
    }
    assert!(context.errors.is_empty());
}

#[test]
fn invalid_query_arguments_and_selectors_are_field_errors() {
    let mut context = HtmlContext::new("<h1>Page</h1>").unwrap();
    for source in [
        "$css('h1')",
        "$css({}, 'h1')",
        "$css(null, 'h1')",
        "$xpath('//h1')",
        "$xpath($root)",
        "$css($root, '[[[')",
        "$xpath($root, '[')",
        "$root.css()",
        "$root.text.call({})",
    ] {
        assert_eq!(string(&mut context, &js(source)), None, "{source}");
    }
    assert_eq!(context.errors.len(), 9);
    assert!(
        context
            .errors
            .iter()
            .all(|error| error.message.starts_with("field:"))
    );
    assert_eq!(
        string(&mut context, &js("$setResult($css($root, 'h1')[0].text())")),
        Some("Page".into())
    );
}

#[test]
fn scoped_variables_preserve_precedence_and_scalar_types() {
    let mut runtime = ParserRuntimeContext::default();
    runtime
        .global
        .insert("js:key".into(), ParserScalar::String("global".into()));
    runtime
        .overrides
        .insert("key".into(), ParserScalar::String("input/page".into()));
    let mut context = HtmlContext::with_runtime("<p/>", runtime).unwrap();
    let rule = js(r#"
        $var.set('key', 'updated');
        $var.set('null', null); $var.set('bool', false); $var.set('int', 42);
        $var.set('float', 1.25); $var.set('text', '中文'); $var.set('negativeZero', -0);
        return [$var.get('key'), $var.get('key','default'),
         $var.has('null'), $var.has('missing'), typeof $var.get('missing')].join('|');
    "#);
    assert_eq!(
        string(&mut context, &rule).as_deref(),
        Some("updated|input/page|true|false|undefined")
    );
    let patch = &context.environment;
    assert_eq!(
        patch.global["js:key"],
        ParserScalar::String("updated".into())
    );
    for (key, expected) in [
        ("null", ParserScalar::Null),
        ("bool", ParserScalar::Boolean(false)),
        ("int", ParserScalar::Integer(42)),
        ("float", ParserScalar::Number(1.25)),
        ("text", ParserScalar::String("中文".into())),
    ] {
        assert_eq!(patch.local[&format!("js:{key}")], expected);
    }
    assert!(
        matches!(patch.local["js:negativezero"], ParserScalar::Number(n) if n.is_sign_negative())
    );
}

#[test]
fn non_finite_input_snapshots_are_rejected() {
    for value in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
        let mut runtime = ParserRuntimeContext::default();
        runtime
            .global
            .insert("invalid".into(), ParserScalar::Number(value));
        let error = HtmlContext::with_runtime("", runtime).err().unwrap();
        assert!(error.message.starts_with("runtime.global.invalid:"));
    }
}

#[test]
fn failing_fields_discard_only_their_writes_including_to_string_writes() {
    let mut context = HtmlContext::new("<p>Page</p>").unwrap();
    string(
        &mut context,
        &js("$var.set('keep', 'before', 'global'); $setResult('ok')"),
    );
    for source in [
        "$var.set('keep','bad','global'); $var.set('leak',1); throw 'boom'",
        "$var.set('leak',1); $setResult({ toString() { $var.set('keep','bad','global'); throw 'conversion'; } })",
        "$var.set('leak',1); $css(null, 'p')",
        "function (",
    ] {
        let mut rule = js(source);
        rule.default_value = "fallback".into();
        assert_eq!(string(&mut context, &rule).as_deref(), Some("fallback"));
    }
    assert_eq!(
        string(
            &mut context,
            &js("$var.set('after', true); $setResult($var.get('keep') + ':' + $var.has('leak'))")
        )
        .as_deref(),
        Some("before:false")
    );
    assert_eq!(context.environment.global.len(), 1);
    assert_eq!(context.environment.local.len(), 1);
    assert_eq!(
        context.environment.local["js:after"],
        ParserScalar::Boolean(true)
    );
    assert_eq!(context.errors.len(), 4);
}

#[test]
fn numeric_conversion_failure_rolls_back_even_with_numeric_default() {
    let mut context = HtmlContext::new("").unwrap();
    let mut rule = js("$var.set('leak',1); $setResult('not-a-number')");
    rule.default_value = "7".into();
    assert_eq!(context.integer(context.root, Some(&rule), "count"), Some(7));
    assert_eq!(
        context.double(context.root, Some(&rule), "score"),
        Some(7.0)
    );
    assert!(context.environment.local.is_empty());
    let good = js("$setResult({toString() { $var.set('converted',true); return '3.5'; }})");
    assert_eq!(
        context.double(context.root, Some(&good), "score"),
        Some(3.5)
    );
    assert_eq!(
        context.environment.local["js:converted"],
        ParserScalar::Boolean(true)
    );
}

#[test]
fn invalid_variable_values_and_scopes_can_be_caught_by_script() {
    let mut context = HtmlContext::new("").unwrap();
    for source in [
        "$var.set('x', {})",
        "$var.set('x', [])",
        "$var.set('x', undefined)",
        "$var.set('x', NaN)",
        "$var.set('x', Infinity)",
        "$var.set('x', 1n)",
        "$var.set('', 1)",
        "$var.get('x','wrong')",
        "$var.set('x',1,'merged')",
    ] {
        assert!(string(&mut context, &js(source)).is_none(), "{source}");
    }
    assert!(context.environment.local.is_empty());
    assert_eq!(
        string(
            &mut context,
            &js(
                "try { $css(null, 'p'); } catch(e) { $var.set('handled', true); } $setResult('ok')"
            )
        )
        .as_deref(),
        Some("ok")
    );
    assert_eq!(
        context.environment.local["js:handled"],
        ParserScalar::Boolean(true)
    );
}

#[test]
fn extras_keep_their_position_and_share_writes_with_later_fields() {
    let config: ParserConfig = serde_json::from_value(json!({
        "selectors": {
            "item": {"selector":"li"},
            "nextPage": {"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$var.set('token','before'); $setResult($var.has('extracted', 'extra') + ':' + $var.get('token'))"}},
            "title": {"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setResult($var.get('extracted', 'extra') + ':' + $var.get('token'))"}},
            "subtitle": {"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$var.set('token','after'); $setResult('ok')"}}
        },
        "extras": [
            {"id":"token","selector":{"selector":"#token"}},
            {"id":"extracted","selector":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setResult($var.get('token') + ':extra')"}}}
        ]
    })).unwrap();
    for _ in 0..2 {
        let result = list_parser_with_runtime(
            "<b id='token'>DOM</b><li>A</li>",
            &config,
            Default::default(),
        )
        .unwrap();
        assert_eq!(result.next_page.as_deref(), Some("false:before"));
        assert_eq!(
            result.items[0].title.as_ref().map(|value| value.raw()),
            Some("before:extra:before")
        );
        assert_eq!(
            result.environment.local["js:token"],
            ParserScalar::String("after".into())
        );
        assert_eq!(result.envs[0].value.as_deref(), Some("DOM"));
        assert!(result.errors.is_empty());
    }
}

#[test]
fn all_parsers_return_successful_patches_and_default_contexts_stay_isolated() {
    let mut config = ParserConfig::default();
    config.selectors.insert(
        "title".into(),
        js("globalThis.hidden = 1; $var.set('value', 3, 'global'); $setResult('title')"),
    );
    config.selectors.insert(
        "subtitle".into(),
        js("$setResult(typeof hidden + ':' + $var.get('value'))"),
    );
    let gallery = gallery_parser_with_runtime("<p/>", &config, Default::default()).unwrap();
    assert_eq!(
        gallery.subtitle.as_ref().map(|value| value.raw()),
        Some("number:3")
    );
    assert_eq!(
        gallery.environment.global["js:value"],
        ParserScalar::Integer(3)
    );
    config.selectors.insert(
        "source".into(),
        js("$var.set('value', 4, 'global'); $setResult('source')"),
    );
    let reader = reader_parser_with_runtime("<p/>", &config, Default::default()).unwrap();
    assert_eq!(
        reader.environment.global["js:value"],
        ParserScalar::Integer(4)
    );
    let mut fresh = HtmlContext::new("").unwrap();
    assert_eq!(
        string(
            &mut fresh,
            &js("$setResult(typeof hidden + ':' + $var.has('value'))")
        )
        .as_deref(),
        Some("undefined:false")
    );
}

#[test]
fn is_dark_comes_from_the_parse_snapshot() {
    let mut light = HtmlContext::new("<p></p>").unwrap();
    assert_eq!(
        string(
            &mut light,
            &js("$setResult($isDark() + ':' + $var.has('\\u0001dark'))")
        )
        .as_deref(),
        Some("false:false")
    );

    let runtime = ParserRuntimeContext {
        dark: true,
        ..Default::default()
    };
    let mut dark = HtmlContext::with_runtime("<p></p>", runtime).unwrap();
    assert_eq!(
        string(
            &mut dark,
            &js("$setResult(($isDark() ? 'dark' : 'light') + ':' + $var.has('\\u0001dark'))")
        )
        .as_deref(),
        Some("dark:false")
    );
}

#[test]
fn generic_parser_runs_fields_in_key_order_and_misses_do_not_execute_scripts() {
    let mut config = ParserConfig::default();
    config
        .selectors
        .insert("z".into(), js("$setResult($var.get('ordered'))"));
    config.selectors.insert(
        "a".into(),
        js("$var.set('ordered','yes'); $setResult('first')"),
    );
    assert_eq!(
        html_parser(
            &super::document_context::test_documents("<p/>", &config),
            &config
        )
        .unwrap()
        .values["z"],
        "yes"
    );
    let mut context = HtmlContext::new("").unwrap();
    let mut rule = js("$var.set('miss',true); $setResult('bad')");
    rule.query_type = SelectorQueryType::Css;
    rule.selector = ".missing".into();
    assert_eq!(string(&mut context, &rule), None);
    assert!(context.environment.local.is_empty());
}

#[test]
fn const_bindings_are_per_call_and_the_last_result_wins() {
    let mut context = HtmlContext::new("").unwrap();
    let rule = js("const label = 'same'; $setResult(label)");
    assert_eq!(string(&mut context, &rule).as_deref(), Some("same"));
    assert_eq!(string(&mut context, &rule).as_deref(), Some("same"));
    assert_eq!(
        string(
            &mut context,
            &js("const label = 'other'; $setResult('first'); $setResult(label)")
        )
        .as_deref(),
        Some("other")
    );
}
