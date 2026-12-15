use serde_json::{Value, json};

use crate::{
    models::{
        runtime::{ParserRuntimeContext, ParserScalar},
        selector::ParserConfig,
    },
    parser::{list_parser_with_runtime, run_page_script},
};

fn config(selectors: Value) -> ParserConfig {
    serde_json::from_value(json!({"format":"html", "selectors":selectors})).unwrap()
}

#[test]
fn namespaces_auto_empty_values_and_script_write_boundary() {
    let mut runtime = ParserRuntimeContext {
        parent_json: r#"{"Title":"parent","meta":{"token":"secret"}}"#.into(),
        ..Default::default()
    };
    runtime
        .overrides
        .insert("TITLE".into(), ParserScalar::String("page".into()));
    runtime
        .global
        .insert("extra:title".into(), ParserScalar::String("extra".into()));
    runtime
        .scope
        .insert("js:title".into(), ParserScalar::String("script".into()));
    let result = run_page_script(
        r#"
        const hits = [];
        hits.push($var.get('TITLE', 'auto'));
        $var.set('title', ''); hits.push($var.get('title', 'auto'));
        hits.push($var.has('title'));
        $var.set('title', null); hits.push($var.has('title'));
        $var.set('title', false); hits.push($var.get('title','auto'));
        $var.set('title', 0); hits.push($var.get('title','auto'));
        let rejected = 0;
        for (const key of ['parent:title', 'extra:title', 'auto:title', 'default:title']) {
            try { $var.set(key, 'bad'); } catch (error) { rejected++; }
        }
        try { $var.set('title', 'bad', 'parent'); } catch(error) { rejected++; }
        return { hits, rejected, page:$var.get('title','default'),
          extra:$var.get('title','extra'), parent:$var.get('meta.TOKEN','parent') };
    "#,
        runtime,
        None,
        Default::default(),
    )
    .unwrap();
    let decoded: Value = serde_json::from_str(&result.json).unwrap();
    assert_eq!(
        decoded,
        json!({"hits":["script","extra",true,true,false,0], "rejected":5,
        "page":"page", "extra":"extra", "parent":"secret"})
    );
    assert_eq!(
        result.environment.scope["js:title"],
        ParserScalar::Integer(0)
    );
    assert!(result.environment.global.is_empty());
    assert!(result.environment.local.is_empty());
}

#[test]
fn omitted_lifetime_preserves_owner_and_explicit_migration_has_one_target() {
    let mut runtime = ParserRuntimeContext::default();
    runtime
        .global
        .insert("js:token".into(), ParserScalar::String("old".into()));
    let result = run_page_script(
        r#"
        $var.set('token', 'updated');
        $var.set('new', true);
        return { token:$var.get('token') };
    "#,
        runtime.clone(),
        None,
        Default::default(),
    )
    .unwrap();
    assert_eq!(
        result.environment.global["js:token"],
        ParserScalar::String("updated".into())
    );
    assert_eq!(
        result.environment.local["js:new"],
        ParserScalar::Boolean(true)
    );
    let migrated = run_page_script(
        r#"
        $var.set('token', 'session', 'scope');
        $var.set('token', 'context', 'default');
        $var.set('token', 'latest');
        return {};
    "#,
        runtime,
        None,
        Default::default(),
    )
    .unwrap()
    .environment;
    assert_eq!(
        migrated.local["js:token"],
        ParserScalar::String("latest".into())
    );
    assert!(migrated.global.is_empty());
    assert!(migrated.scope.is_empty());
}

#[test]
fn item_result_ids_never_replace_the_page_id_or_leak_to_siblings() {
    let rules = config(json!({
        "item":{"selector":"li"},
        "title":{"queryType":"self","script":{"type":"javaScript","source":
            "return $var.get('idCode','default');"}},
        "idCode":{"selector":"@id","queryType":"xpath"},
        "paper":{"queryType":"self","script":{"type":"javaScript","source":
            "return $var.get('idCode','default') + ':' + $var.get('title','default');"}}
    }));
    let mut runtime = ParserRuntimeContext::default();
    runtime
        .overrides
        .insert("idcode".into(), ParserScalar::String("G".into()));
    let result =
        list_parser_with_runtime("<li id='A'/><li id='B'/><li/>", &rules, runtime).unwrap();
    assert!(
        result
            .errors
            .iter()
            .all(|error| error.message.starts_with("items[2].idCode:"))
    );
    assert_eq!(result.items[0].paper.as_ref().unwrap().raw(), "A:G");
    assert_eq!(result.items[1].paper.as_ref().unwrap().raw(), "B:G");
    assert_eq!(result.items[2].paper.as_ref().unwrap().raw(), "null:G");
    assert!(result.environment.local.is_empty());
}

#[test]
fn script_collections_run_in_document_order_for_html_xml_and_json() {
    for (format, body, item) in [
        ("html", "<p>A</p><p>B</p><p>C</p>", json!({"selector":"p"})),
        (
            "xml",
            "<r><p>A</p><p>B</p><p>C</p></r>",
            json!({"selector":"/r/p","queryType":"xpath"}),
        ),
        (
            "json",
            r#"["A","B","C"]"#,
            json!({"selector":"$[*]","queryType":"jsonPath"}),
        ),
    ] {
        let rules: ParserConfig = serde_json::from_value(json!({"format":format,"selectors":{
            "item":item,
            "title":{"queryType":"self","script":{"type":"javaScript","source":
                "$var.set('n', ($var.get('n') ?? 0) + 1); return $arg + $var.get('n');"}}
        }}))
        .unwrap();
        let result = list_parser_with_runtime(body, &rules, Default::default()).unwrap();
        assert!(result.errors.is_empty(), "{:?}", result.errors);
        assert_eq!(
            result
                .items
                .iter()
                .map(|item| item.title.as_ref().unwrap().raw())
                .collect::<Vec<_>>(),
            vec!["A1", "B2", "C3"]
        );
        assert_eq!(result.environment.local["js:n"], ParserScalar::Integer(3));
    }
}

#[test]
fn fields_can_read_typed_raw_results_and_structured_images() {
    let rules = config(json!({
        "item":{"selector":"li"},
        "title":{"queryType":"self","script":{"type":"javaScript","source":"$setDisplay('译名'); return 'raw';"}},
        "subtitle":{"queryType":"self","script":{"type":"javaScript","source":"return $var.get('title','default');"}},
        "rating":{"queryType":"xpath","selector":"3"},
        "preview.url":{"queryType":"xpath","selector":"'image.jpg'","script":{"type":"javaScript","source":
            "return $arg + ':' + typeof $var.get('star','default');"}},
        "tag":{"selector":"b"},
        "tag.text":{"queryType":"self","script":{"type":"javaScript","source":
            "return $var.get('previewImage','default').url;"}}
    }));
    let result =
        list_parser_with_runtime("<li><b>tag</b></li>", &rules, Default::default()).unwrap();
    assert!(result.errors.is_empty(), "{:?}", result.errors);
    let item = &result.items[0];
    assert_eq!(item.title.as_ref().unwrap().display(), "译名");
    assert_eq!(item.subtitle.as_ref().unwrap().raw(), "raw");
    assert_eq!(
        item.tags[0].text.as_ref().unwrap().raw(),
        "image.jpg:number"
    );
}

#[test]
fn gallery_comment_scripts_read_completed_preview_results() {
    let rules: ParserConfig = serde_json::from_value(json!({"format":"html", "selectors":{
        "thumbnail":{"selector":"a"},
        "thumbnail.url":{"selector":"@href","queryType":"xpath"},
        "thumbnail.target":{"selector":"@id","queryType":"xpath"},
        "comment":{"selector":"p"},
        "comment.content":{"queryType":"self","script":{"type":"javaScript","source":
            "return $var.get('previews','default')[0].target;"}}
    }}))
    .unwrap();
    let result = crate::parser::gallery_parser_with_runtime(
        "<a id='B' href='b.jpg'/><p>comment</p>",
        &rules,
        Default::default(),
    )
    .unwrap();
    assert!(result.errors.is_empty(), "{:?}", result.errors);
    assert_eq!(result.comments[0].content.as_ref().unwrap().raw(), "B");
}

#[test]
fn mirror_snapshot_is_read_only_and_shared_by_field_result_and_page_scripts() {
    let runtime = ParserRuntimeContext {
        mirrors: [("Api".into(), "https://a.test".into())].into(),
        ..Default::default()
    };
    let mut rules = config(json!({
        "item":{"selector":"li"},
        "title":{"queryType":"self","script":{"type":"javaScript","source":
          "return $mirror.get('API');"}}
    }));
    rules.post_process_script="if ($mirror.get('api') !== $arg.items[0].title.rawValue) throw Error('mirror'); return $arg;".into();
    let list = list_parser_with_runtime("<li>x</li>", &rules, runtime.clone()).unwrap();
    assert!(list.errors.is_empty(), "{:?}", list.errors);
    assert_eq!(
        list.items[0].title.as_ref().unwrap().raw(),
        "https://a.test"
    );
    let page = run_page_script(
        "return {origin:$mirror.get('api'),frozen:Object.isFrozen($mirror)};",
        runtime.clone(),
        None,
        Default::default(),
    )
    .unwrap();
    assert_eq!(
        serde_json::from_str::<Value>(&page.json).unwrap(),
        json!({"origin":"https://a.test","frozen":true})
    );
    assert!(
        run_page_script(
            "return {url:$mirror.get('missing')};",
            runtime,
            None,
            Default::default()
        )
        .unwrap_err()
        .message
        .contains("missing")
    );
}
