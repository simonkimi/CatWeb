use serde_json::json;

use crate::{
    models::{
        runtime::{ParserRuntimeContext, ParserScalar},
        selector::ParserConfig,
    },
    parser::{
        autocomplete_parser, gallery_parser, list_parser, list_parser_with_runtime, reader_parser,
    },
};

fn config(source: &str) -> ParserConfig {
    serde_json::from_value(json!({
        "format": "html",
        "selectors": {
            "item": {"selector": "article"},
            "title": {"selector": "h1"},
            "parentData": {"queryType": "self"},
            "nextPage": {"selector": "#next"}
        },
        "extras": [{"id": "token", "lifetime": "scope", "selector": {"selector": "#token"}}],
        "postProcessScript": source
    }))
    .unwrap()
}

const HTML: &str = "<h1>page</h1><div id='token'>secret</div><div id='next'>old</div><article><h1>A</h1></article><article><h1>B</h1></article>";

#[test]
fn list_receives_complete_results_and_dom_then_replaces_data_and_variables() {
    let mut config = config(
        r#"
        if ($arg.items.length !== 2 || $arg.envs[0].value !== 'secret') throw Error('incomplete');
        if ($var.get('token', 'extra') !== 'secret') throw Error('missing extra');
        if ($var.get('items', 'default').length !== 2) throw Error('missing items');
        if ($var.get('title', 'default') !== 'input') throw Error('leaked item title');
        if ($var.get('count') !== 2) throw Error('item scripts not complete');
        $arg.items = $arg.items.filter(item => item.title.rawValue === 'B');
        $arg.items[0].title = {rawValue: $css($root, 'h1')[0].text(), displayValue: 'display'};
        $arg.nextPage = 'new'; $arg.totalCount = 1;
        $arg.envs[0].value = 'adjusted';
        $var.set('calls', ($var.get('calls') || 0) + 1, 'global');
        return $arg;
    "#,
    );
    config.selectors.get_mut("title").unwrap().script = serde_json::from_value(json!({
        "type": "javaScript", "source": "$var.set('count', ($var.get('count') || 0) + 1); return $arg;"
    })).unwrap();
    let mut runtime = ParserRuntimeContext::default();
    runtime
        .overrides
        .insert("title".into(), ParserScalar::String("input".into()));
    let result = list_parser_with_runtime(HTML, &config, runtime).unwrap();
    assert_eq!(result.items.len(), 1);
    let title = result.items[0].title.as_ref().unwrap();
    assert_eq!(title.raw(), "page");
    assert_eq!(title.display(), "display");
    assert!(result.items[0].parent_data.is_some());
    assert_eq!(result.next_page.as_deref(), Some("new"));
    assert_eq!(result.total_count, Some(1));
    assert_eq!(
        result.environment.scope["extra:token"],
        ParserScalar::String("adjusted".into())
    );
    assert_eq!(
        result.environment.global["js:calls"],
        ParserScalar::Integer(1)
    );
    assert_eq!(result.envs[0].value.as_deref(), Some("adjusted"));
}

#[test]
fn all_page_kinds_run_after_collections_and_use_return_value() {
    let source = r#"
        if ($arg.envs[0].value !== 'secret') throw Error('missing extra');
        $arg.title = {rawValue:'changed', displayValue:null};
        $arg.image = {url:'changed.jpg'};
        $arg.items = [{title:'suggestion', subtitle:null, complete:'chosen'}];
        $arg.envs[0].value = null;
        $var.set('ran', true);
        return $arg;
    "#;
    let gallery = gallery_parser(HTML, &config(source)).unwrap();
    assert_eq!(gallery.title.unwrap().raw(), "changed");
    assert_eq!(gallery.environment.scope["extra:token"], ParserScalar::Null);
    let reader = reader_parser(HTML, &config(source)).unwrap();
    assert_eq!(reader.image.unwrap().url.as_deref(), Some("changed.jpg"));
    assert_eq!(
        reader.environment.local["js:ran"],
        ParserScalar::Boolean(true)
    );
    let autocomplete = autocomplete_parser(HTML, &config(source)).unwrap();
    assert_eq!(autocomplete.items[0].complete.as_deref(), Some("chosen"));
}

#[test]
fn json_root_retains_original_types_and_xml_root_supports_xpath() {
    let mut rules: ParserConfig = serde_json::from_value(json!({
        "format": "json", "selectors": {"item": {"queryType":"jsonPath", "selector":"$[*]"}},
        "postProcessScript": "$arg.items = []; $arg.totalCount = $root[0].count; return $arg;"
    }))
    .unwrap();
    let result = list_parser(r#"[{"count":3}]"#, &rules).unwrap();
    assert!(result.items.is_empty());
    assert_eq!(result.total_count, Some(3));
    rules = serde_json::from_value(json!({
        "format": "xml", "selectors": {},
        "postProcessScript": "$arg.title = {rawValue: $xpath($root, '//Title')[0].text()}; return $arg;"
    })).unwrap();
    assert_eq!(
        gallery_parser("<Root><Title>XML</Title></Root>", &rules)
            .unwrap()
            .title
            .unwrap()
            .raw(),
        "XML"
    );
}

#[test]
fn invalid_scripts_and_results_fail_the_entire_parse() {
    for source in [
        "return (",
        "throw Error('broken')",
        "$arg.items = []",
        "return null",
        "return []",
        "return 'text'",
        "return 1",
        "return {}",
        "$arg.items = 'bad'; return $arg;",
        "$arg.items[0].title = 'bad'; return $arg;",
        "$arg.totalCount = 1.5; return $arg;",
        "$arg.totalCount = Infinity; return $arg;",
        "$arg.totalCount = NaN; return $arg;",
        "$arg.items[0].star = 1n; return $arg;",
        "$arg.items = [$arg]; return $arg;",
        "$arg.items = [undefined]; return $arg;",
        "$arg.items[0].title = () => 'x'; return $arg;",
        "$arg.envs[0].id = 'other'; return $arg;",
        "$arg.envs[0].lifetime = 'global'; return $arg;",
        "$arg.envs[0].value = 42; return $arg;",
        "$arg.envs = []; return $arg;",
        "Object.defineProperty($arg, 'items', {get() { throw Error('getter'); }}); return $arg;",
    ] {
        let source = format!("$var.set('bad', true, 'global'); {source}");
        let error = list_parser(HTML, &config(&source)).unwrap_err();
        assert!(
            error.message.starts_with("postProcessScript:"),
            "{source}: {error}"
        );
    }
}

#[test]
fn getters_run_once_and_host_fields_cannot_forge_environment_or_erase_errors() {
    let mut rules = config(
        r#"
        let calls = 0;
        Object.defineProperty($arg, 'nextPage', {get() {
            $var.set('getters', ++calls); return 'next';
        }});
        $arg.errors = []; $arg.environment = {global: {'js:forged': 'x'}};
        return $arg;
    "#,
    );
    rules.selectors.get_mut("nextPage").unwrap().selector = "#absent".into();
    let result = list_parser(HTML, &rules).unwrap();
    assert_eq!(result.next_page.as_deref(), Some("next"));
    assert_eq!(
        result.environment.local["js:getters"],
        ParserScalar::Integer(1)
    );
    assert!(!result.environment.global.contains_key("js:forged"));
    assert!(
        result
            .errors
            .iter()
            .any(|error| error.message.starts_with("nextPage:"))
    );
}

#[test]
fn no_script_preserves_results_and_empty_documents_keep_existing_behavior() {
    let legacy: ParserConfig = serde_json::from_str(r#"{"format":"html"}"#).unwrap();
    assert!(legacy.post_process_script.is_empty());
    let baseline = list_parser(HTML, &config("")).unwrap();
    assert_eq!(baseline, list_parser(HTML, &config("  \n")).unwrap());
    assert_eq!(
        baseline,
        list_parser(HTML, &config("return $arg;")).unwrap()
    );
    let empty = list_parser("", &config("throw Error('not run')")).unwrap();
    assert!(empty.errors[0].message.starts_with("document:"));
}
