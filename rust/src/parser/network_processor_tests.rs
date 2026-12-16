use super::{run_request_processor, run_response_processor};
use crate::models::runtime::*;
fn request() -> ProcessorRequest {
    ProcessorRequest {
        url: "https://example.com/api".into(),
        method: "GET".into(),
        body_type: "none".into(),
        target: "document".into(),
        context_json: "{}".into(),
        attempt: 1,
        ..Default::default()
    }
}
fn run(source: &str) -> Result<RequestProcessorOutput, crate::errors::ParseError> {
    run_request_processor(
        source,
        request(),
        ParserRuntimeContext::default(),
        None,
        ParserFetchContext::default(),
    )
}
fn response(body: Vec<u8>) -> ProcessorResponse {
    ProcessorResponse {
        url: "https://example.com/final".into(),
        status: 200,
        headers: std::collections::HashMap::from([
            (
                "content-type".into(),
                "application/json; charset=utf-8".into(),
            ),
            ("content-length".into(), "999".into()),
            ("content-encoding".into(), "gzip".into()),
        ]),
        body,
    }
}
#[test]
fn complete_request_transform_and_cross_phase_context() {
    let output=run(r#"$var.set('token','saved','global'); return {url:'https://example.com/post?q=1',method:'post',headers:{'X-Sign':$crypto.md5('abc')},cookies:[{name:'session',value:encodeURIComponent('中 文')}],body:{type:'json',value:{name:'cat'}},context:{iv:'abc'}};"#).unwrap();
    assert_eq!(output.request.method, "POST");
    assert_eq!(output.request.body, b"{\"name\":\"cat\"}");
    assert!(output.environment.global.contains_key("js:token"));
    assert!(output.request.headers["cookie"].contains("%E4%B8%AD"));
    let out=run_response_processor("return {kind:'json',value:{token:$request.headers.get('x-SIGN'),iv:$request.context.iv,data:$response.json().data}};",output.request,response(br#"{"data":"ok"}"#.to_vec())).unwrap();
    assert!(String::from_utf8(out.body).unwrap().contains("abc"));
    assert!(!out.headers.contains_key("content-length"));
    assert!(!out.headers.contains_key("content-encoding"));
}
#[test]
fn transparent_binary_and_typedarray_subviews() {
    let original = response(vec![0, 255, 1, 0, 9]);
    assert_eq!(
        run_response_processor("return null;", request(), original.clone()).unwrap(),
        original
    );
    let out=run_response_processor("const b=$response.bytes(); b[0]=42; return {kind:'bytes',value:b.subarray(1,4),contentType:'image/png'};",request(),original).unwrap();
    assert_eq!(out.body, vec![255, 1, 0]);
    assert_eq!(out.headers["content-type"], "image/png");
}
#[test]
fn strict_output_validation_and_runtime_budget() {
    for script in ["", "return null;", "return {};"] {
        assert!(run(script).is_ok(), "{script}");
    }
    for script in [
        "return;",
        "return Promise.resolve({});",
        "return [];",
        "return {headers:{X:4}};",
        "return {headers:{'content-length':'1'}};",
        "return {headers:{'transfer-encoding':'chunked'}};",
        "return {headers:{connection:'close'}};",
        "return {headers:{'X-Test':'bad\\r\\n'}};",
        "return {cookies:[{name:'a',value:'x;y'}]};",
        "return {method:'CONNECT'};",
        "return {url:'file:///tmp/x'};",
        "return {body:{type:'json',value:{x:NaN}}};",
        "return {body:{type:'json',value:{x:undefined}}};",
        "while(true) {}",
    ] {
        assert!(run(script).is_err(), "{script}");
    }
    for script in [
        "return;",
        "return {kind:'bytes',value:[1,2]};",
        "return {kind:'json',value:NaN};",
        "return {kind:'json',value:{f(){}}};",
        "const a={};a.a=a;return {kind:'json',value:a};",
        "return {kind:'text',value:'ok',status:200};",
        "return {kind:'text',value:$response.text()};",
    ] {
        assert!(
            run_response_processor(script, request(), response(vec![255])).is_err(),
            "{script}"
        );
    }
}
#[test]
fn aes_vectors_and_encoding_roundtrip() {
    let script = r#"
 const key=$bytes.hexDecode('000102030405060708090a0b0c0d0e0f');
 const plain=$crypto.aesDecrypt($bytes.hexDecode('69c4e0d86a7b0430d8cdb78070b4c55a'),{key,mode:'ecb',padding:'none'});
 const cbc=$crypto.aesDecrypt($bytes.hexDecode('f58c4c04d6e5f1ba779eabfb5f7bfbd6'),{key:$bytes.hexDecode('603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4'),mode:'cbc',padding:'none',iv:$bytes.hexDecode('000102030405060708090a0b0c0d0e0f')});
 const input=$bytes.utf8Encode('猫\u0000cat');
 const options={key:new Uint8Array(24),mode:'cbc',padding:'pkcs7',iv:new Uint8Array(16)};
 const restored=$crypto.aesDecrypt($crypto.aesEncrypt(input,options),options);
 return {headers:{'X-Ecb':$bytes.hexEncode(plain),'X-Cbc':$bytes.hexEncode(cbc),'X-Utf8':$bytes.base64Encode(restored),'X-Hex':$bytes.hexEncode($bytes.base64Decode($bytes.base64Encode(input)))}};
 "#;
    let out = run(script).unwrap();
    assert_eq!(
        out.request.headers["x-ecb"],
        "00112233445566778899aabbccddeeff"
    );
    assert_eq!(
        out.request.headers["x-cbc"],
        "6bc1bee22e409f96e93d7e117393172a"
    );
    assert_eq!(out.request.headers["x-hex"], hex::encode("猫\0cat"));
    for options in [
        "{key:new Uint8Array(15),mode:'ecb',padding:'none'}",
        "{key:new Uint8Array(16),mode:'cbc',padding:'none',iv:new Uint8Array(15)}",
        "{key:new Uint8Array(16),mode:'ecb',padding:'none',iv:new Uint8Array(16)}",
        "{key:new Uint8Array(16),mode:'ecb',padding:'pkcs7'}",
    ] {
        assert!(
            run(&format!(
                "$crypto.aesDecrypt(new Uint8Array(16),{options}); return null;"
            ))
            .is_err()
        );
    }
    for code in [
        "$bytes.utf8Decode(new Uint8Array([255]))",
        "$bytes.hexDecode('gh')",
        "$bytes.base64Decode('?!')",
    ] {
        assert!(run(&format!("{code};return null;")).is_err());
    }
}
#[test]
fn request_headers_are_immutable_and_safety_is_rechecked() {
    let out = run("$request.headers.fake='x'; return null;").unwrap();
    assert!(!out.request.headers.contains_key("fake"));
    let host = run("return {headers:{Host:'other.example'}};").unwrap();
    assert_eq!(host.request.headers["host"], "other.example");
    let err = run_request_processor(
        "return {url:'https://other.test/x'};",
        request(),
        ParserRuntimeContext::default(),
        None,
        ParserFetchContext {
            allowed_domain: "example.com".into(),
            ..Default::default()
        },
    )
    .unwrap_err();
    assert!(err.message.contains("safe mode"));
}
#[test]
fn image_context_roundtrips_as_object_and_invalid_context_reports_path() {
    let config: crate::models::selector::ParserConfig = serde_json::from_value(serde_json::json!({
        "format":"json", "selectors":{
            "image.url":{"queryType":"jsonPath","selector":"$.url"},
            "image.processingContext":{"queryType":"jsonPath","selector":"$.context"}
        }
    }))
    .unwrap();
    let result = super::reader_parser(
        r#"{"url":"https://example.com/image","context":{"keyId":"chapter-key"}}"#,
        &config,
    )
    .unwrap();
    let encoded = serde_json::to_value(&result).unwrap();
    assert_eq!(
        encoded["image"]["processingContext"]["keyId"],
        "chapter-key"
    );
    let decoded: crate::models::result::ImageResult =
        serde_json::from_value(encoded["image"].clone()).unwrap();
    assert_eq!(
        decoded.processing_context,
        Some("{\"keyId\":\"chapter-key\"}".into())
    );
    let invalid = super::reader_parser(
        r#"{"url":"https://example.com/image","context":[10]}"#,
        &config,
    )
    .unwrap();
    assert!(invalid.image.is_none());
    assert!(
        invalid
            .errors
            .iter()
            .any(|e| e.message.contains("image.processingContext"))
    );
}
#[test]
fn non_utf8_response_charset_is_strict_and_json_outputs_reject_sparse_values() {
    let mut input = response(vec![0xe9]);
    input.headers.insert(
        "content-type".into(),
        "text/plain; charset=windows-1252".into(),
    );
    let out = run_response_processor(
        "return {kind:'text',value:$response.text()};",
        request(),
        input,
    )
    .unwrap();
    assert_eq!(out.body, "é".as_bytes());
    assert!(run("return {body:{type:'form',value:{q:'猫 文',page:2}},headers:{'Content-Type':'custom/type'}};").unwrap().request.headers["content-type"]=="custom/type");
}

#[test]
fn json_getters_are_read_once_and_sparse_arrays_are_rejected() {
    let result = run_response_processor(
        "let calls=0;return {kind:'json',value:{get count(){return ++calls;}}};",
        request(),
        response(vec![]),
    )
    .unwrap();
    assert_eq!(result.body, br#"{"count":1}"#);
    assert!(
        run_response_processor(
            "return {kind:'json',value:new Array(1)};",
            request(),
            response(vec![])
        )
        .is_err()
    );
}

#[test]
fn encrypted_image_file_bytes_are_preserved_after_decryption() {
    use base64::Engine as _;
    let png=base64::engine::general_purpose::STANDARD.decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=").unwrap();
    let mut image_request = request();
    image_request.target = "image".into();
    image_request.context_json =
        r#"{"key":"0123456789abcdef","iv":"000102030405060708090a0b0c0d0e0f"}"#.into();
    let encrypted = run_response_processor(
        r#"
      return {kind:'bytes',value:$crypto.aesEncrypt($response.bytes(),{
        key:$bytes.utf8Encode($request.context.key),
        mode:'cbc',padding:'pkcs7',iv:$bytes.hexDecode($request.context.iv)
      }),contentType:'application/octet-stream'};
    "#,
        image_request.clone(),
        response(png.clone()),
    )
    .unwrap();
    assert_ne!(encrypted.body, png);
    let output = run_response_processor(
        r#"
      if(typeof $image !== 'undefined') throw Error('unexpected image tools');
      return {kind:'bytes',value:$crypto.aesDecrypt($response.bytes(),{
        key:$bytes.utf8Encode($request.context.key),
        mode:'cbc',padding:'pkcs7',iv:$bytes.hexDecode($request.context.iv)
      }),contentType:'image/png'};
    "#,
        image_request,
        encrypted,
    )
    .unwrap();
    assert_eq!(output.body, png);
    assert_eq!(output.headers["content-type"], "image/png");
    run("if(typeof $image !== 'undefined') throw Error('unexpected image tools'); return null;")
        .unwrap();
}
