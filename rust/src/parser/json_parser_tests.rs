use super::*;
use crate::models::selector::ParserConfig;
use serde_json::{Value, json};

fn config(selectors: Value) -> ParserConfig {
    serde_json::from_value(json!({"format":"json", "selectors": selectors})).unwrap()
}

#[test]
fn list_json_pagination_nested_components_and_extras() {
    let mut rules = config(json!({
        "item":{"selector":"items[*]","queryType":"jsonPath"},
        "title":{"selector":"name","queryType":"jsonPath","script":{"type":"javaScript",
            "source":"$setDisplay('显示'+$arg);return $var.get('prefix', 'extra')+$arg"}},
        "idCode":{"selector":"id","queryType":"jsonPath"},
        "rating":{"selector":"rating","queryType":"jsonPath"},
        "imageCount":{"selector":"count","queryType":"jsonPath"},
        "preview.url":{"selector":"image.url","queryType":"jsonPath"},
        "preview.width":{"selector":"image.width","queryType":"jsonPath"},
        "tag":{"selector":"tags[*]","queryType":"jsonPath"},
        "tag.text":{"selector":"name","queryType":"jsonPath"},
        "tag.category":{"selector":"category","queryType":"jsonPath"},
        "badge":{"selector":"badges[*]","queryType":"jsonPath"},
        "nextPage":{"selector":"next","queryType":"jsonPath"},
        "pageCount":{"selector":"pages","queryType":"jsonPath"}
    }));
    rules.extras = serde_json::from_value(json!([
        {"id":"prefix","lifetime":"global","selector":{"selector":"prefix","queryType":"jsonPath"}}
    ]))
    .unwrap();
    let result = list_parser(r#"{"prefix":"id:","next":"/2","pages":3,"items":[{"name":"A","id":12,"rating":4.5,"count":8,"image":{"url":"a.jpg","width":640},"tags":[{"name":"cat","category":"animal"}],"badges":["new"]},{"name":"B","id":13,"rating":3,"count":2,"image":{"url":"b.jpg","width":320},"tags":[],"badges":[]}]}"#, &rules).unwrap();
    assert!(result.errors.is_empty(), "{:?}", result.errors);
    assert_eq!(result.next_page.as_deref(), Some("/2"));
    assert_eq!(result.page_count, Some(3));
    assert_eq!(result.items.len(), 2);
    let item = &result.items[0];
    assert_eq!(item.title.as_ref().unwrap().raw(), "id:A");
    assert_eq!(item.title.as_ref().unwrap().display(), "显示A");
    assert_eq!(item.id_code.as_deref(), Some("12"));
    assert_eq!(item.star, Some(4.5));
    assert_eq!(item.image_count, Some(8));
    assert_eq!(item.preview_image.as_ref().unwrap().width, Some(640.0));
    assert_eq!(item.tags[0].text.as_ref().unwrap().raw(), "cat");
    assert_eq!(item.tags[0].category.as_ref().unwrap().raw(), "animal");
    assert_eq!(item.badges[0].text.as_ref().unwrap().raw(), "new");
    assert_eq!(result.items[1].title.as_ref().unwrap().raw(), "id:B");
    assert_eq!(result.envs[0].value.as_deref(), Some("id:"));
    assert!(result.environment.global.contains_key("extra:prefix"));
}

#[test]
fn gallery_json_metadata_previews_and_comment_scopes() {
    let result = gallery_parser(r#"{"title":"Gallery","pages":2,"cover":"cover.jpg","previews":[{"url":"1.jpg","target":"/1"},{"url":"2.jpg","target":"/2"}],"comments":[{"user":"Alice","body":"First","avatar":"a.jpg"},{"user":"Bob","body":"Second","avatar":"b.jpg"}]}"#, &config(json!({
        "title":{"selector":"title","queryType":"jsonPath"},
        "pageCount":{"selector":"pages","queryType":"jsonPath"},
        "cover.url":{"selector":"cover","queryType":"jsonPath"},
        "thumbnail":{"selector":"previews[*]","queryType":"jsonPath"},
        "thumbnail.url":{"selector":"url","queryType":"jsonPath"},
        "thumbnail.target":{"selector":"target","queryType":"jsonPath"},
        "comment":{"selector":"comments[*]","queryType":"jsonPath"},
        "comment.username":{"selector":"user","queryType":"jsonPath"},
        "comment.content":{"selector":"body","queryType":"jsonPath"},
        "comment.avatar.url":{"selector":"avatar","queryType":"jsonPath"}
    }))).unwrap();
    assert!(result.errors.is_empty(), "{:?}", result.errors);
    assert_eq!(result.title.unwrap().raw(), "Gallery");
    assert_eq!(result.page_count, Some(2));
    assert_eq!(
        result.cover_image.unwrap().url.as_deref(),
        Some("cover.jpg")
    );
    assert_eq!(result.previews.len(), 2);
    assert_eq!(result.previews[1].target.as_deref(), Some("/2"));
    assert_eq!(
        result.previews[1]
            .preview_image
            .as_ref()
            .unwrap()
            .url
            .as_deref(),
        Some("2.jpg")
    );
    assert_eq!(result.comments.len(), 2);
    assert_eq!(result.comments[0].username.as_ref().unwrap().raw(), "Alice");
    assert_eq!(result.comments[1].content.as_ref().unwrap().raw(), "Second");
    assert_eq!(
        result.comments[1].avatar.as_ref().unwrap().url.as_deref(),
        Some("b.jpg")
    );
}

#[test]
fn reader_json_variants_and_numeric_failure_roll_back_writes() {
    let result = reader_parser(r#"{"image":"small.jpg","large":"large.jpg","raw":"raw.jpg","width":1024,"score":5}"#, &config(json!({
        "image.url":{"selector":"image","queryType":"jsonPath"},
        "image.width":{"selector":"width","queryType":"jsonPath"},
        "largerImage.url":{"selector":"large","queryType":"jsonPath"},
        "rawImage.url":{"selector":"raw","queryType":"jsonPath"},
        "score":{"selector":"score","queryType":"jsonPath","defaultValue":"2.5","script":{
            "type":"javaScript","source":"$var.set('bad',true);$setDisplay('bad');return 'NaN'"}},
        "tag":{"queryType":"jsonPath","selector":"$"},
        "tag.text":{"queryType":"jsonPath","selector":"$","script":{"type":"javaScript","source":"return String($var.has('bad'))"}}
    }))).unwrap();
    assert_eq!(result.score, Some(2.5));
    assert_eq!(result.image.unwrap().width, Some(1024.0));
    assert_eq!(
        result.larger_image.unwrap().url.as_deref(),
        Some("large.jpg")
    );
    assert_eq!(result.raw_image.unwrap().url.as_deref(), Some("raw.jpg"));
    assert_eq!(result.tags[0].text.as_ref().unwrap().raw(), "false");
    assert!(!result.environment.local.contains_key("js:bad"));
    assert_eq!(result.errors.len(), 1);
    assert!(result.errors[0].message.starts_with("score:"));
    let result = list_parser(
        r#"[{"n":"bad"},{"n":7}]"#,
        &config(json!({
            "item":{"selector":"[*]","queryType":"jsonPath"},
            "imageCount":{"selector":"n","queryType":"jsonPath"}
        })),
    )
    .unwrap();
    assert_eq!(result.items[0].image_count, None);
    assert_eq!(result.items[1].image_count, Some(7));
    assert!(result.errors[0].message.starts_with("items[0].imageCount:"));
}

#[test]
fn generic_json_fields_share_transforms_and_local_diagnostics() {
    let result = html_parser(&super::document_context::test_documents(r#"{"name":"cat42","values":[1,2]}"#,&config(json!({}))), &config(json!({
        "name":{"selector":"name","queryType":"jsonPath","regex":"(cat)(42)","replace":"${2}-${1}"},
        "values":{"selector":"values","queryType":"jsonPath","function":"raw"},
        "bad":{"selector":"[[[","queryType":"jsonPath"},
        "attribute":{"selector":"name","queryType":"jsonPath","function":"attribute"},
        "css":{"selector":"name"},
        "fallback":{"selector":"missing","queryType":"jsonPath","defaultValue":"ok"}
    }))).unwrap();
    assert_eq!(
        result.values.get("name").map(String::as_str),
        Some("42-cat")
    );
    assert_eq!(
        result.values.get("values").map(String::as_str),
        Some("[1,2]")
    );
    assert_eq!(
        result.values.get("fallback").map(String::as_str),
        Some("ok")
    );
    assert_eq!(result.errors.len(), 3);
    for key in ["bad:", "attribute:", "css:"] {
        assert!(
            result
                .errors
                .iter()
                .any(|error| error.message.starts_with(key))
        );
    }
}

#[test]
fn every_parser_rejects_malformed_json_and_preserves_empty_collections() {
    let rules = config(json!({"item":{"selector":"items[*]","queryType":"jsonPath"}}));
    for errors in [
        list_parser(" {bad", &rules).unwrap().errors,
        gallery_parser(" {bad", &rules).unwrap().errors,
        reader_parser(" {bad", &rules).unwrap().errors,
        autocomplete_parser(" {bad", &rules).unwrap().errors,
        html_parser(
            &super::document_context::test_documents(" {bad", &rules),
            &rules,
        )
        .unwrap()
        .errors,
    ] {
        assert!(errors[0].message.contains("invalid JSON"));
    }
    assert!(list_parser("{}", &rules).unwrap().items.is_empty());
    assert!(gallery_parser("{}", &rules).unwrap().previews.is_empty());
    assert!(reader_parser("{}", &rules).unwrap().comments.is_empty());
    let bad = config(
        json!({"thumbnail":{"selector":"[[[","queryType":"jsonPath"},
        "comment":{"selector":"[[[","queryType":"jsonPath"}}),
    );
    let result = gallery_parser("{}", &bad).unwrap();
    assert_eq!(result.errors.len(), 2);
    assert!(result.errors[0].message.starts_with("thumbnail:"));
    assert!(result.errors[1].message.starts_with("comment:"));
}

#[test]
fn empty_collection_rules_do_not_create_phantom_json_items() {
    let rules = config(json!({
        "thumbnail": {}, "comment": {}, "tag": {}, "badge": {}
    }));
    let gallery = gallery_parser("{}", &rules).unwrap();
    assert!(gallery.previews.is_empty());
    assert!(gallery.comments.is_empty());
    assert!(gallery.tags.is_empty());
    assert!(gallery.badges.is_empty());
    assert!(gallery.errors.is_empty());
    let reader = reader_parser("{}", &rules).unwrap();
    assert!(reader.comments.is_empty());
    assert!(reader.tags.is_empty());
    assert!(reader.badges.is_empty());
    assert!(reader.errors.is_empty());
}
