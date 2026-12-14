use super::{
    context::HtmlContext, gallery_parser_with_dictionary, list_parser_with_dictionary,
    reader_parser_with_dictionary,
};
use crate::{
    api::dictionary::{Dictionary, import_dictionary, open_dictionary},
    models::{
        selector::{ParserConfig, SelectorQueryType, SelectorRule, SelectorScript},
        string_result::StringResult,
    },
};
use serde_json::json;

fn dictionary(value: serde_json::Value) -> (tempfile::TempDir, Dictionary) {
    let dir = tempfile::tempdir().unwrap();
    let json_path = dir.path().join("test.json");
    let sqlite_path = dir.path().join("dictionary.sqlite");
    std::fs::write(&json_path, value.to_string()).unwrap();
    import_dictionary(
        json_path.to_str().unwrap().into(),
        sqlite_path.to_str().unwrap().into(),
    )
    .unwrap();
    let dictionary = open_dictionary(sqlite_path.to_str().unwrap().into()).unwrap();
    (dir, (*dictionary).clone())
}

fn fixture() -> (tempfile::TempDir, Dictionary) {
    dictionary(
        json!({"version":1, "rows":{"Female:Big Breasts":"巨乳", "female:big eyes":"巨眼", "BIG":"Huge", " blank ":" ", " ":"ignored"}, "reclass":{"Doujinshi":"同人志"}}),
    )
}
fn rule(source: &str) -> SelectorRule {
    SelectorRule {
        query_type: SelectorQueryType::Xpath,
        selector: ".".into(),
        script: SelectorScript::JavaScript {
            source: source.into(),
        },
        ..Default::default()
    }
}
fn eval(ctx: &mut HtmlContext, source: &str) -> StringResult {
    ctx.display_string(ctx.root, Some(&rule(source)), "field")
        .unwrap()
}

#[test]
fn imports_dynamic_tables_zero_tables_and_shared_read_only_handles() {
    let (dir, dictionary) = fixture();
    assert_eq!(dictionary.entry_count(), 5);
    let clone = dictionary.clone();
    drop(dictionary);
    std::fs::remove_file(dir.path().join("test.json")).unwrap();
    assert_eq!(
        clone
            .search("reclass", "doujinshi", "key", "exact", 20)
            .unwrap()[0]
            .raw,
        "Doujinshi"
    );
    let connection = rusqlite::Connection::open_with_flags(
        dir.path().join("dictionary.sqlite"),
        rusqlite::OpenFlags::SQLITE_OPEN_READ_ONLY,
    )
    .unwrap();
    assert!(connection.execute("DELETE FROM rows", []).is_err());
    let (_dir, empty) = self::dictionary(json!({"version":1}));
    assert_eq!(empty.entry_count(), 0);
    let (_dir, empty) = self::dictionary(json!({"version":1, "anything":{}}));
    assert_eq!(
        empty
            .search("anything", "x", "any", "prefix", 20)
            .unwrap()
            .len(),
        0
    );
}

#[test]
fn empty_values_are_stored_while_blank_keys_are_skipped() {
    let (_dir, dictionary) = dictionary(json!({"version":1,"rows":{
        "empty":"", "whitespace":" \n\t", "":"ignored", " \n\t":"ignored"
    }}));
    assert_eq!(dictionary.entry_count(), 2);
    for (key, expected) in [("empty", ""), ("whitespace", " \n\t")] {
        let hits = dictionary.search("rows", key, "key", "exact", 20).unwrap();
        assert_eq!(hits.len(), 1);
        assert_eq!(hits[0].raw, key);
        assert_eq!(hits[0].display, expected);
    }
    assert!(
        dictionary
            .search("rows", "ignored", "value", "exact", 20)
            .unwrap()
            .is_empty()
    );
    let mut ctx = HtmlContext::with_dictionary(
        crate::models::selector::DocumentFormat::Html,
        "raw",
        Default::default(),
        Some(dictionary),
    )
    .unwrap();
    assert_eq!(
        eval(
            &mut ctx,
            "$setResult(JSON.stringify($dict.search('rows','empty',{field:'key',mode:'exact'})))"
        )
        .raw(),
        r#"[{"raw":"empty","display":""}]"#
    );
    assert!(ctx.errors.is_empty());
}

#[test]
fn valid_table_names_do_not_collide_with_index_names_or_schema_filters() {
    let (_dir, dictionary) = dictionary(
        json!({"version":1, "rows":{"x":"y"}, "idx_rows_key_norm":{"x":"z"}, "sqliteX":{"x":"yes"}}),
    );
    assert_eq!(dictionary.entry_count(), 3);
    assert_eq!(
        dictionary
            .search("sqliteX", "x", "key", "exact", 20)
            .unwrap()[0]
            .display,
        "yes"
    );
    assert_eq!(
        dictionary
            .search("idx_rows_key_norm", "x", "key", "exact", 20)
            .unwrap()[0]
            .display,
        "z"
    );
}

#[test]
fn search_modes_fields_normalization_order_and_literal_wildcards() {
    let (_dir, dictionary) = fixture();
    for mode in ["exact", "prefix", "contains"] {
        let hits = dictionary.search("rows", " BIG ", "key", mode, 20).unwrap();
        assert_eq!(hits[0].raw, "BIG");
        assert_eq!(hits[0].display, "Huge");
        assert_eq!(hits.len(), if mode == "contains" { 3 } else { 1 });
    }
    assert_eq!(
        dictionary
            .search("rows", "巨", "value", "prefix", 20)
            .unwrap()
            .len(),
        2
    );
    assert_eq!(
        dictionary
            .search("rows", "huge", "value", "exact", 20)
            .unwrap()[0]
            .raw,
        "BIG"
    );
    assert_eq!(
        dictionary
            .search("rows", "眼", "any", "contains", 20)
            .unwrap()[0]
            .display,
        "巨眼"
    );
    let (_dir, dictionary) = self::dictionary(
        json!({"version":1,"select":{"a%b":"a%b", "a_b":"underscore", "a:b":"colon", "a：b":"wide", "a  b":"spaces", "a b":"space", "\u{10ffff}x":"max"}}),
    );
    assert_eq!(
        dictionary
            .search("select", "a%", "any", "prefix", 20)
            .unwrap()
            .len(),
        1
    );
    assert_eq!(
        dictionary
            .search("select", "a_", "key", "prefix", 20)
            .unwrap()
            .len(),
        1
    );
    assert_eq!(
        dictionary
            .search("select", "a:b", "key", "exact", 20)
            .unwrap()
            .len(),
        1
    );
    assert_eq!(
        dictionary
            .search("select", "a b", "key", "exact", 20)
            .unwrap()
            .len(),
        1
    );
    assert_eq!(
        dictionary
            .search("select", "\u{10ffff}", "key", "prefix", 20)
            .unwrap()
            .len(),
        1
    );
    assert!(
        dictionary
            .search("select", "  ", "any", "contains", 20)
            .unwrap()
            .is_empty()
    );
}

#[test]
fn any_sorts_by_matching_norm_length_then_original_key() {
    let (_dir, dictionary) = dictionary(
        json!({"version":1,"rows":{"ab-long":"x", "ab":"ab", "AB":"unrelated", "z":"ab-mid"}}),
    );
    let hits = dictionary
        .search("rows", "ab", "any", "prefix", 20)
        .unwrap();
    assert_eq!(
        hits.iter().map(|hit| hit.raw.as_str()).collect::<Vec<_>>(),
        ["AB", "ab", "z", "ab-long"]
    );
}

#[test]
fn import_rejects_invalid_data_and_preserves_existing_target() {
    let (dir, dictionary) = fixture();
    for data in [
        "not json",
        r#"{"version":"1"}"#,
        r#"{"version":2}"#,
        r#"{}"#,
        r#"[]"#,
        r#"{"version":1,"bad-name":{}}"#,
        r#"{"version":1,"x;DROP TABLE rows":{}}"#,
        r#"{"version":1,"rows":[]}"#,
        r#"{"version":1,"rows":{"key":1}}"#,
        r#"{"version":1,"rows":{" ":null}}"#,
    ] {
        let path = dir.path().join("bad.json");
        std::fs::write(&path, data).unwrap();
        assert!(
            import_dictionary(
                path.to_str().unwrap().into(),
                dir.path()
                    .join("dictionary.sqlite")
                    .to_str()
                    .unwrap()
                    .into()
            )
            .is_err(),
            "{data}"
        );
        assert_eq!(
            open_dictionary(
                dir.path()
                    .join("dictionary.sqlite")
                    .to_str()
                    .unwrap()
                    .into()
            )
            .unwrap()
            .entry_count(),
            5
        );
    }
    assert_eq!(dictionary.entry_count(), 5);
    assert!(open_dictionary(dir.path().join("test.json").to_str().unwrap().into()).is_err());
    assert_eq!(std::fs::read_dir(dir.path()).unwrap().count(), 3);
}

#[test]
fn script_search_defaults_limits_and_duplicate_union() {
    let rows = (0..70)
        .map(|n| (format!("key{n:02}"), json!(format!("key{n:02}"))))
        .collect::<serde_json::Map<_, _>>();
    let (_dir, dictionary) = dictionary(json!({"version":1,"custom":rows}));
    let mut ctx = HtmlContext::with_dictionary(
        crate::models::selector::DocumentFormat::Html,
        "raw",
        Default::default(),
        Some(dictionary),
    )
    .unwrap();
    for (options, expected) in [
        ("", 20),
        (", {}", 20),
        (", {limit:0}", 20),
        (", {limit:-2}", 20),
        (", {limit:1000}", 50),
        (", {limit:3}", 3),
        (", {limit:1.5}", 1),
    ] {
        assert_eq!(
            eval(
                &mut ctx,
                &format!(
                    "$setResult($dict.search('custom',' KEY ', {opts}).length)",
                    opts = if options.is_empty() {
                        "undefined"
                    } else {
                        options.trim_start_matches(", ")
                    }
                )
            )
            .raw(),
            expected.to_string()
        );
    }
    assert_eq!(
        eval(
            &mut ctx,
            "$setResult(JSON.stringify($dict.search('custom', 'key00', {mode:'exact'})))"
        )
        .raw(),
        r#"[{"raw":"key00","display":"key00"}]"#
    );
    assert!(ctx.errors.is_empty(), "{:?}", ctx.errors);
}

#[test]
fn missing_dictionary_always_returns_empty_and_loaded_dictionary_validates_arguments() {
    let mut ctx = HtmlContext::new("raw").unwrap();
    assert_eq!(
        eval(&mut ctx, "$setResult($dict.search('absent','x').length)").raw(),
        "0"
    );
    assert_eq!(
        eval(&mut ctx, "$setResult($dict.search(null,42,null).length)").raw(),
        "0"
    );
    let (_dir, dictionary) = fixture();
    let mut ctx = HtmlContext::with_dictionary(
        crate::models::selector::DocumentFormat::Html,
        "raw",
        Default::default(),
        Some(dictionary),
    )
    .unwrap();
    for source in [
        "$dict.search('absent','x')",
        "$dict.search('rows;DROP','x')",
        "$dict.search('rows','x',{field:'bad'})",
        "$dict.search('rows','x',{mode:'bad'})",
        "$dict.search('rows',42)",
        "$dict.search('rows','x',null)",
        "$dict.search('rows','x',{limit:'2'})",
        "$dict.search('rows','x',{limit:NaN})",
        "$dict.search('rows','x',{field:42})",
        "$translate('x')",
        "$setTranslate('x')",
    ] {
        assert!(
            ctx.display_string(ctx.root, Some(&rule(source)), "field")
                .is_none(),
            "{source}"
        );
    }
    assert_eq!(ctx.errors.len(), 11);
}

#[test]
fn display_values_keep_raw_clear_and_last_write_wins() {
    let (_dir, dictionary) = fixture();
    let mut ctx = HtmlContext::with_dictionary(
        crate::models::selector::DocumentFormat::Html,
        "raw",
        Default::default(),
        Some(dictionary),
    )
    .unwrap();
    for (source, display) in [
        ("$setDisplay('manual')", "manual"),
        (
            "$setDisplay($dict.search('rows','huge',{field:'value',mode:'exact'})[0].display)",
            "Huge",
        ),
        ("$setDisplay('first'); $setDisplay('last')", "last"),
        ("$setDisplay('first'); $setDisplay(null)", "raw"),
        ("$setDisplay('first'); $setDisplay(undefined)", "raw"),
        ("$setDisplay('first'); $setDisplay('  ')", "raw"),
    ] {
        let value = eval(&mut ctx, source);
        assert_eq!(value.raw(), "raw");
        assert_eq!(value.display(), display);
        if display == "raw" {
            assert!(value.display_value.is_none());
        }
    }
    let value = eval(&mut ctx, "$setDisplay('display'); $setResult('changed')");
    assert_eq!(value.raw(), "changed");
    assert_eq!(value.display(), "display");
    assert!(ctx.errors.is_empty(), "{:?}", ctx.errors);
}

#[test]
fn display_and_variable_writes_roll_back_on_all_failure_stages() {
    let mut ctx = HtmlContext::new("raw").unwrap();
    for source in [
        "$var.set('leak',1); $setDisplay('bad'); throw 'fail'",
        "$var.set('leak',1); $setDisplay('bad'); $setResult({toString(){throw 'fail'}})",
        "$var.set('leak',1); $setDisplay('bad'); return {toString(){throw 'fail'}}",
        "$var.set('leak',1); $setDisplay(42)",
    ] {
        let mut rule = rule(source);
        rule.default_value = "fallback".into();
        let value = ctx.display_string(ctx.root, Some(&rule), "field").unwrap();
        assert_eq!(value.raw(), "fallback");
        assert_eq!(value.display_value, None);
    }
    let mut rule = rule("$var.set('leak',1); $setDisplay('bad'); $setResult('invalid')");
    rule.default_value = "7".into();
    assert_eq!(ctx.integer(ctx.root, Some(&rule), "number"), Some(7));
    assert!(ctx.environment.local.is_empty());
    assert_eq!(ctx.errors.len(), 5);
    assert_eq!(eval(&mut ctx, "$setResult($arg)").display_value, None);
}

#[test]
fn visible_fields_keep_display_and_machine_fields_discard_it() {
    let config: ParserConfig = serde_json::from_value(json!({"selectors":{
        "item":{"queryType":"xpath","selector":"."},
        "title":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setDisplay('Title')"}},
        "idCode":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setDisplay('wrong'); $setResult('/target')"}},
        "image.url":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setDisplay('wrong'); $setResult('/image')"}},
        "rating":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setDisplay('Rating'); $setResult('4.5')"}},
        "comment":{"queryType":"xpath","selector":"."},
        "comment.content":{"queryType":"xpath","selector":".","script":{"type":"javaScript","source":"$setDisplay('Comment')"}}
    }})).unwrap();
    let list = list_parser_with_dictionary(
        &super::document_context::test_documents("raw", &config),
        &config,
        Default::default(),
        None,
    )
    .unwrap();
    assert_eq!(list.items[0].title.as_ref().unwrap().display(), "Title");
    assert_eq!(list.items[0].id_code.as_deref(), Some("/target"));
    assert_eq!(list.items[0].star, Some(4.5));
    let gallery = gallery_parser_with_dictionary(
        &super::document_context::test_documents("raw", &config),
        &config,
        Default::default(),
        None,
    )
    .unwrap();
    assert_eq!(gallery.title.as_ref().unwrap().display(), "Title");
    assert_eq!(
        gallery.comments[0].content.as_ref().unwrap().display(),
        "Comment"
    );
    let reader = reader_parser_with_dictionary(
        &super::document_context::test_documents("raw", &config),
        &config,
        Default::default(),
        None,
    )
    .unwrap();
    assert_eq!(reader.image.unwrap().url.as_deref(), Some("/image"));
    assert_eq!(reader.rating.as_ref().unwrap().display(), "Rating");
    assert!(list.errors.is_empty() && gallery.errors.is_empty() && reader.errors.is_empty());
}
#[test]
fn accessors_and_conversions_never_use_display_values() {
    let value = StringResult {
        raw_value: "42".into(),
        display_value: Some("forty two".into()),
    };
    assert_eq!(value.raw(), "42");
    assert_eq!(value.display(), "forty two");
    assert_eq!(value.to_i64(), Ok(42));
    assert_eq!(value.to_f64(), Ok(42.0));
    for (raw, expected) in [("true", true), ("1", true), ("false", false), ("0", false)] {
        assert_eq!(StringResult::new(raw).to_bool(), Ok(expected));
    }
    for raw in ["True", " true", "", "yes"] {
        assert!(StringResult::new(raw).to_bool().is_err());
    }
    for raw in [" 1", "1 ", "1.0", "9223372036854775808"] {
        assert!(StringResult::new(raw).to_i64().is_err());
    }
    for raw in ["NaN", "Infinity", "-inf", " 1", "1e999"] {
        assert!(StringResult::new(raw).to_f64().is_err());
    }
    assert_eq!(
        StringResult::new("-9223372036854775808").to_i64(),
        Ok(i64::MIN)
    );
    assert_eq!(
        StringResult {
            display_value: Some(" \n".into()),
            ..value.clone()
        }
        .display(),
        "42"
    );
    assert_eq!(
        serde_json::to_value(&value).unwrap(),
        json!({"rawValue":"42","displayValue":"forty two"})
    );
    assert!(serde_json::from_value::<StringResult>(json!("42")).is_err());
}
