use super::*;
use crate::models::selector::ParserConfig;
use serde_json::json;

fn rules(format: &str, selectors: serde_json::Value) -> ParserConfig {
    serde_json::from_value(json!({"format":format,"selectors":selectors})).unwrap()
}

#[test]
fn self_queries_work_for_fields_and_collections_in_every_format() {
    for (format, content) in [
        ("html", "<p>A</p>"),
        ("xml", "<Post>A</Post>"),
        ("json", "\"A\""),
    ] {
        let config = rules(
            format,
            json!({
                "item":{"queryType":"self"},
                "title":{"queryType":"self","selector":"ignored invalid expression [[["}
            }),
        );
        let parsed = list_parser(content, &config).unwrap();
        assert!(parsed.errors.is_empty(), "{format}: {:?}", parsed.errors);
        assert_eq!(parsed.items.len(), 1, "{format}");
        assert_eq!(
            parsed.items[0].title.as_ref().unwrap().raw(),
            "A",
            "{format}"
        );
        let autocomplete = autocomplete_parser(content, &config).unwrap();
        assert!(
            autocomplete.errors.is_empty(),
            "{format}: {:?}",
            autocomplete.errors
        );
        assert_eq!(autocomplete.items.len(), 1, "{format}");
        assert_eq!(
            autocomplete.items[0].title.as_deref(),
            Some("A"),
            "{format}"
        );
    }
}

#[test]
fn self_queries_keep_the_current_item_scope() {
    for (format, content, item) in [
        (
            "html",
            "<p>A</p><p>B</p>",
            json!({"queryType":"css","selector":"p"}),
        ),
        (
            "xml",
            "<Posts><Post>A</Post><Post>B</Post></Posts>",
            json!({"queryType":"xpath","selector":"./Post"}),
        ),
        (
            "json",
            "[\"A\",\"B\"]",
            json!({"queryType":"jsonPath","selector":"$[*]"}),
        ),
    ] {
        let parsed = list_parser(
            content,
            &rules(
                format,
                json!({
                    "item":item,"title":{"queryType":"self"}
                }),
            ),
        )
        .unwrap();
        assert!(parsed.errors.is_empty(), "{format}: {:?}", parsed.errors);
        let titles: Vec<_> = parsed
            .items
            .iter()
            .map(|item| item.title.as_ref().unwrap().raw())
            .collect();
        assert_eq!(titles, vec!["A", "B"], "{format}");
    }
}

#[test]
fn xml_preserves_case_structure_attributes_and_text() {
    let parsed = list_parser(
        r#"<?xml version="1.0"?><Posts><Post ID="42"><Title>Cat &amp; Dog</Title></Post><post ID="0"/></Posts>"#,
        &rules("xml", json!({
            "item":{"queryType":"xpath","selector":"/Posts/Post"},
            "idCode":{"queryType":"xpath","selector":"./@ID"},
            "title":{"queryType":"xpath","selector":"./Title"},
            "preview.url":{"queryType":"xpath","selector":".","function":"attribute","parameter":"ID"}
        })),
    ).unwrap();
    assert!(parsed.errors.is_empty(), "{:?}", parsed.errors);
    assert_eq!(parsed.items.len(), 1);
    assert_eq!(parsed.items[0].id_code.as_deref(), Some("42"));
    assert_eq!(parsed.items[0].title.as_ref().unwrap().raw(), "Cat & Dog");
    assert_eq!(
        parsed.items[0]
            .preview_image
            .as_ref()
            .unwrap()
            .url
            .as_deref(),
        Some("42")
    );
}

#[test]
fn malformed_documents_are_empty_and_do_not_run_scripts_or_change_format() {
    for (format, content) in [
        ("json", ""),
        ("json", "{broken"),
        ("json", "<html/>"),
        ("xml", "<Posts>"),
        ("xml", "[]"),
        ("html", " "),
    ] {
        let config = rules(
            format,
            json!({
                "item":{"queryType":if format == "json" {"jsonPath"} else {"xpath"},"selector":if format == "json" {"$[*]"} else {"//*"}},
                "nextPage":{"queryType":if format == "json" {"jsonPath"} else {"xpath"},"selector":if format == "json" {"$"} else {"."},"script":{"type":"javaScript","source":"$vars.set('leak',true,'global'); return 'next';"}}
            }),
        );
        let result = list_parser(content, &config).unwrap();
        assert!(result.items.is_empty());
        assert!(result.next_page.is_none());
        assert!(result.environment.global.is_empty());
        assert!(result.errors[0].message.starts_with("document:"));
    }
    // HTML does not auto-detect JSON, even if the payload starts with '['.
    let html = list_parser(
        "[1,2]",
        &rules(
            "html",
            json!({"item":{"queryType":"jsonPath","selector":"$[*]"}}),
        ),
    )
    .unwrap();
    assert!(html.items.is_empty());
    assert!(html.errors[0].message.starts_with("item:"));
}

#[test]
fn xml_rejects_css_and_jsonpath_without_losing_other_fields() {
    let parsed = gallery_parser(
        "<Post><Title>A</Title></Post>",
        &rules(
            "xml",
            json!({
                "title":{"queryType":"xpath","selector":"./Title"},
                "subtitle":{"queryType":"css","selector":"Title"},
                "description":{"queryType":"jsonPath","selector":"$.Title"}
            }),
        ),
    )
    .unwrap();
    assert_eq!(parsed.title.unwrap().raw(), "A");
    assert!(parsed.subtitle.is_none());
    assert!(parsed.description.is_none());
    assert_eq!(parsed.errors.len(), 2);
}
