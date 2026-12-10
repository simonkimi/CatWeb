use super::*;
use crate::models::selector::ParserConfig;
use serde_json::json;

fn rules(format: &str, selectors: serde_json::Value) -> ParserConfig {
    serde_json::from_value(json!({"format":format,"selectors":selectors})).unwrap()
}

#[test]
fn json_parent_fragments_keep_types_and_only_the_selected_value() {
    let values = json!([{"id":42}, [1, false], "text", 7, true, null]);
    let parsed = list_parser(
        &json!({"secret":"outside", "items":values}).to_string(),
        &rules(
            "json",
            json!({
                "item":{"queryType":"jsonPath","selector":"$.items[*]"},
                "parentData":{"queryType":"self"}
            }),
        ),
    )
    .unwrap();
    assert!(parsed.errors.is_empty(), "{:?}", parsed.errors);
    for (item, expected) in parsed.items.iter().zip(values.as_array().unwrap()) {
        let fragment = item.parent_data.as_ref().unwrap();
        assert_eq!(
            fragment.format,
            crate::models::selector::DocumentFormat::Json
        );
        assert_eq!(
            serde_json::from_str::<serde_json::Value>(&fragment.content).unwrap(),
            *expected
        );
    }
    assert_eq!(parsed.items.len(), 6);
}

#[test]
fn html_parent_table_fragment_is_an_independent_document() {
    let parsed = list_parser(
        "<h1>private parent</h1><table><tr><td>A &amp; B</td></tr><tr><td>C</td></tr></table>",
        &rules(
            "html",
            json!({
                "item":{"queryType":"css","selector":"tr"},
                "parentData":{"queryType":"self"}
            }),
        ),
    )
    .unwrap();
    assert!(parsed.errors.is_empty(), "{:?}", parsed.errors);
    assert_eq!(parsed.items.len(), 2);
    for (item, expected) in parsed.items.iter().zip(["A & B", "C"]) {
        let fragment = item.parent_data.as_ref().unwrap();
        let child = gallery_parser_with_runtime(
            &fragment.content,
            &rules(
                "html",
                json!({
                    "title":{"queryType":"xpath","selector":"/tr/td"},
                    "subtitle":{"queryType":"xpath","selector":"//h1"}
                }),
            ),
            crate::models::runtime::ParserRuntimeContext {
                is_fragment: true,
                ..Default::default()
            },
        )
        .unwrap();
        assert_eq!(child.title.unwrap().raw(), expected);
        assert!(child.subtitle.is_none());
    }
}

#[test]
fn xml_parent_fragments_preserve_inherited_and_shadowed_namespaces() {
    let parsed = list_parser(
        r#"<Posts xmlns:p="urn:outer" xmlns:q="urn:q"><Post xmlns:p="urn:inner"><p:Title>A</p:Title><q:Value>B</q:Value></Post></Posts>"#,
        &rules("xml", json!({
            "item":{"queryType":"xpath","selector":"/Posts/Post"},
            "parentData":{"queryType":"self"}
        })),
    ).unwrap();
    let fragment = parsed.items[0].parent_data.as_ref().unwrap();
    let doc = xmloxide::parser::parse_str(&fragment.content).unwrap();
    let root = doc.root_element().unwrap();
    let namespaces: Vec<_> = doc
        .attributes(root)
        .iter()
        .map(|a| a.value.as_str())
        .collect();
    assert!(namespaces.contains(&"urn:inner"));
    assert!(namespaces.contains(&"urn:q"));
    assert!(!namespaces.contains(&"urn:outer"));
    assert_eq!(
        doc.children(root)
            .filter(|node| doc.node_name(*node).is_some())
            .count(),
        2
    );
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
