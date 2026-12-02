use serde_json::json;

use super::{context::HtmlContext, list_parser_with_dictionary};
use crate::{
    api::translation::{TranslationDictionary, open_translation_dictionary},
    errors::CONVERTER_ERROR,
    models::{
        runtime::ParserRuntimeContext,
        selector::{ParserConfig, SelectorQueryType, SelectorRule, SelectorScript},
        string_result::StringResult,
    },
};

fn dictionary(bytes: &[u8]) -> (tempfile::TempDir, TranslationDictionary) {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("test.mdx");
    std::fs::write(&path, bytes).unwrap();
    let dictionary = open_translation_dictionary(path.to_str().unwrap().into()).unwrap();
    (dir, (*dictionary).clone())
}

fn fixture() -> (tempfile::TempDir, TranslationDictionary) {
    dictionary(include_bytes!("../../../test/fixtures/mdx/one.mdx"))
}

fn rule(source: &str) -> SelectorRule {
    SelectorRule {
        query_type: SelectorQueryType::This,
        enable_translate: true,
        script: SelectorScript::JavaScript {
            source: source.into(),
        },
        ..Default::default()
    }
}

#[test]
fn accessors_and_conversions_never_use_translations() {
    let value = StringResult {
        raw_value: "42".into(),
        translate: Some("forty two".into()),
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
            translate: Some(" \n".into()),
            ..value.clone()
        }
        .display(),
        "42"
    );
    assert_eq!(
        serde_json::to_value(&value).unwrap(),
        json!({"rawValue":"42","translate":"forty two"})
    );
    assert!(serde_json::from_value::<StringResult>(json!("42")).is_err());
}

#[test]
fn real_mdx_blocks_html_entities_and_independent_handles() {
    let (_dir, first) = fixture();
    let (_other_dir, other) = dictionary(include_bytes!("../../../test/fixtures/mdx/two.mdx"));
    let clone = first.clone();
    assert_eq!(first.entry_count(), 311);
    assert_eq!(other.entry_count(), 2);
    drop(first);
    assert_eq!(clone.lookup("english").unwrap().as_deref(), Some("英语"));
    assert_eq!(
        other.lookup("english").unwrap().as_deref(),
        Some("另一份译文")
    );
    assert_eq!(clone.lookup("a&b").unwrap().as_deref(), Some("A & B <C>"));
    assert_eq!(
        clone.lookup("html").unwrap().as_deref(),
        Some("A & B\nSecond\nLine")
    );
    for key in ["absent", "empty", "redirect"] {
        assert_eq!(clone.lookup(key).unwrap(), None);
    }
    for key in ["filler:0000", "filler:0150", "filler:0299"] {
        assert!(clone.lookup(key).unwrap().unwrap().starts_with("sample"));
    }
}

#[test]
fn script_translation_priority_disable_and_output_semantics() {
    let (_dir, dictionary) = fixture();
    let mut ctx =
        HtmlContext::with_dictionary("english", Default::default(), Some(dictionary)).unwrap();
    let root = ctx.root;
    for (source, expected) in [
        ("$setResult($arg)", "英语"),
        ("$setTranslate('manual')", "manual"),
        ("$setTranslate($translate('group:group'))", "社团"),
        ("$setTranslate('first'); $setTranslate('last')", "last"),
        ("$setTranslate('first'); $setTranslate(null)", "英语"),
        ("$setTranslate('  ')", "英语"),
    ] {
        let value = ctx
            .translated_string(root, Some(&rule(source)), "field")
            .unwrap();
        assert_eq!(value.raw(), "english");
        assert_eq!(value.display(), expected);
    }
    let value = ctx
        .translated_string(
            root,
            Some(&rule("$setTranslate('manual'); $setResult('changed')")),
            "field",
        )
        .unwrap();
    assert_eq!(value.raw(), "changed");
    assert_eq!(value.display(), "manual");
    let mut disabled = rule("$setTranslate('manual')");
    disabled.enable_translate = false;
    let value = ctx
        .translated_string(root, Some(&disabled), "field")
        .unwrap();
    assert_eq!(value.raw(), "english");
    assert_eq!(value.translate, None);
    disabled.script = SelectorScript::JavaScript {
        source: "$setResult($translate('group:group'))".into(),
    };
    assert_eq!(
        ctx.translated_string(root, Some(&disabled), "field")
            .unwrap()
            .raw(),
        "社团"
    );
    assert!(ctx.errors.is_empty(), "{:?}", ctx.errors);
}

#[test]
fn templates_defaults_numeric_validation_and_transactions() {
    let (_dir, dictionary) = fixture();
    let config: ParserConfig = serde_json::from_value(json!({"selectors": {
        "item":{"queryType":"self"},
        "language":{"queryType":"self","enableTranslate":true,"translateKey":"repeat:${0}:${0}"},
        "rating":{"queryType":"self","enableTranslate":true,"defaultValue":"7","script":{"type":"javaScript","source":"$vars.set('leak', 1); $setTranslate('discard'); $setResult('bad')"}},
        "imageCount":{"queryType":"self","script":{"type":"javaScript","source":"$vars.set('keep', 1); $setResult('42')"}},
        "success":{"queryType":"self","script":{"type":"javaScript","source":"$setResult('false')"}}
    }})).unwrap();
    let result = list_parser_with_dictionary(
        "english",
        &config,
        ParserRuntimeContext::default(),
        Some(dictionary),
    )
    .unwrap();
    let item = &result.items[0];
    assert_eq!(item.language.as_ref().unwrap().display(), "重复");
    assert_eq!(item.star, Some(7.0));
    assert_eq!(item.image_count, Some(42));
    assert_eq!(result.is_success, Some(true));
    assert!(!result.environment.local.contains_key("leak"));
    assert!(result.environment.local.contains_key("keep"));
    assert_eq!(result.errors.len(), 1);
    assert_eq!(result.errors[0].code, CONVERTER_ERROR);
}

#[test]
fn invalid_templates_and_scripts_do_not_leak_translations_or_writes() {
    let config: ParserConfig = serde_json::from_value(json!({"selectors":{
        "item":{"queryType":"self"}, "language":{"translateKey":"missing-placeholder"}
    }}))
    .unwrap();
    assert!(
        list_parser_with_dictionary("", &config, Default::default(), None)
            .unwrap_err()
            .message
            .contains("translateKey")
    );
    let mut ctx = HtmlContext::new("english").unwrap();
    let root = ctx.root;
    for source in [
        "$vars.set('leak', 1); $setTranslate(42)",
        "$vars.set('leak', 1); $setTranslate('bad'); throw 'fail'",
        "$setTranslate('bad'); $setResult({toString(){throw 'fail'}})",
    ] {
        let mut selector = rule(source);
        selector.default_value = "fallback".into();
        let value = ctx
            .translated_string(root, Some(&selector), "field")
            .unwrap();
        assert_eq!(value.raw(), "fallback");
        assert_eq!(value.translate, None);
    }
    assert!(ctx.environment.local.is_empty());
    assert_eq!(ctx.errors.len(), 3);
    assert_eq!(
        ctx.translated_string(
            root,
            Some(&rule(
                "$setResult($translate('absent') === null ? $arg : 'bad')"
            )),
            "field"
        )
        .unwrap()
        .raw(),
        "english"
    );
}

#[test]
fn corrupt_dictionary_is_an_error() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("bad.mdx");
    std::fs::write(&path, b"not an MDX").unwrap();
    assert!(open_translation_dictionary(path.to_str().unwrap().into()).is_err());
}

#[test]
fn default_strings_are_translated_after_missing_values_or_script_failure() {
    let (_dir, dictionary) = fixture();
    let mut ctx =
        HtmlContext::with_dictionary("original", Default::default(), Some(dictionary)).unwrap();
    for mut selector in [
        SelectorRule {
            selector: ".missing".into(),
            enable_translate: true,
            ..Default::default()
        },
        rule("$vars.set('leak', 1); $setTranslate('discard'); throw 'failure'"),
    ] {
        selector.default_value = "english".into();
        let value = ctx
            .translated_string(ctx.root, Some(&selector), "language")
            .unwrap();
        assert_eq!(value.raw(), "english");
        assert_eq!(value.display(), "英语");
    }
    assert!(ctx.environment.local.is_empty());
    assert_eq!(ctx.errors.len(), 1);
}

#[test]
fn ordinary_fields_remain_primitives_and_never_query_the_dictionary() {
    let (dir, dictionary) = fixture();
    std::fs::OpenOptions::new()
        .write(true)
        .open(dir.path().join("test.mdx"))
        .unwrap()
        .set_len(32)
        .unwrap();
    let config: ParserConfig = serde_json::from_value(json!({
        "selectors": {
            "item": {"queryType":"self"},
            "title": {"queryType":"self", "enableTranslate":true, "translateKey":"ignored", "script":{"type":"javaScript","source":"$setTranslate('ignored'); $setResult($arg)"}},
            "idCode": {"queryType":"self", "enableTranslate":true, "script":{"type":"javaScript","source":"$setTranslate('wrong'); $setResult('/target')"}},
            "imageCount": {"queryType":"self", "enableTranslate":true, "script":{"type":"javaScript","source":"$setTranslate('wrong'); $setResult('42')"}},
            "rating": {"queryType":"self", "enableTranslate":true, "script":{"type":"javaScript","source":"$setTranslate('wrong'); $setResult('4.5')"}}
        },
        "extras": [{"id":"token", "selector":{"queryType":"self", "enableTranslate":true, "translateKey":"ignored"}}]
    })).unwrap();
    let result =
        list_parser_with_dictionary("english", &config, Default::default(), Some(dictionary))
            .unwrap();
    assert_eq!(result.items[0].title.as_deref(), Some("english"));
    assert_eq!(result.items[0].id_code.as_deref(), Some("/target"));
    assert_eq!(result.items[0].image_count, Some(42));
    assert_eq!(result.items[0].star, Some(4.5));
    assert_eq!(result.envs[0].value.as_deref(), Some("english"));
    assert!(result.errors.is_empty(), "{:?}", result.errors);
}

#[test]
fn lazy_read_failure_retains_raw_output_and_successful_writes() {
    let (dir, dictionary) = fixture();
    // Opening reads metadata, so a later truncation fails during lazy lookup.
    std::fs::OpenOptions::new()
        .write(true)
        .open(dir.path().join("test.mdx"))
        .unwrap()
        .set_len(32)
        .unwrap();
    let mut ctx =
        HtmlContext::with_dictionary("english", Default::default(), Some(dictionary)).unwrap();
    let selector =
        rule("$vars.set('keep', 'raw'); $setTranslate($translate($arg)); $setResult($arg)");
    let value = ctx
        .translated_string(ctx.root, Some(&selector), "field")
        .unwrap();
    assert_eq!(value.raw(), "english");
    assert_eq!(value.translate, None);
    assert!(ctx.environment.local.contains_key("keep"));
    assert!(!ctx.errors.is_empty());
    assert!(
        ctx.errors
            .iter()
            .all(|error| error.message.starts_with("field: translation lookup:"))
    );
}
