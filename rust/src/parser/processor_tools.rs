use super::script::type_error;
use aes::{
    Aes128, Aes192, Aes256,
    cipher::{BlockDecrypt, BlockEncrypt, KeyInit, generic_array::GenericArray},
};
use base64::{Engine, engine::general_purpose::STANDARD};
use boa_engine::{
    Context, JsResult, JsString, JsValue, NativeFunction, js_string,
    object::{ObjectInitializer, builtins::JsUint8Array},
    property::Attribute,
};

pub(super) const MAX_BYTES: usize = 64 * 1024 * 1024;

pub(super) fn bytes(value: &JsValue, ctx: &mut Context) -> JsResult<Vec<u8>> {
    let object = value
        .as_object()
        .ok_or_else(|| type_error("expected Uint8Array"))?;
    let array = JsUint8Array::from_object(object.clone())?;
    if array.length(ctx)? > MAX_BYTES {
        return Err(type_error("byte limit exceeded (64 MiB)"));
    }
    array.to_vec(ctx)
}

pub(super) fn array(data: Vec<u8>, ctx: &mut Context) -> JsResult<JsValue> {
    if data.len() > MAX_BYTES {
        return Err(type_error("byte limit exceeded (64 MiB)"));
    }
    Ok(JsUint8Array::from_iter(data, ctx)?.into())
}
fn text(args: &[JsValue]) -> JsResult<String> {
    args.first()
        .and_then(JsValue::as_string)
        .ok_or_else(|| type_error("expected string"))?
        .to_std_string()
        .map_err(|_| type_error("invalid string"))
}
pub(super) fn install(ctx: &mut Context) -> JsResult<()> {
    let tools = ObjectInitializer::new(ctx)
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| array(text(a)?.into_bytes(), c)),
            js_string!("utf8Encode"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| {
                let data = bytes(a.first().unwrap_or(&JsValue::undefined()), c)?;
                Ok(JsString::from(
                    String::from_utf8(data).map_err(|_| type_error("invalid UTF-8"))?,
                )
                .into())
            }),
            js_string!("utf8Decode"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| {
                array(
                    STANDARD
                        .decode(text(a)?)
                        .map_err(|_| type_error("invalid Base64"))?,
                    c,
                )
            }),
            js_string!("base64Decode"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| {
                Ok(JsString::from(
                    STANDARD.encode(bytes(a.first().unwrap_or(&JsValue::undefined()), c)?),
                )
                .into())
            }),
            js_string!("base64Encode"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| {
                array(
                    hex::decode(text(a)?).map_err(|_| type_error("invalid hex"))?,
                    c,
                )
            }),
            js_string!("hexDecode"),
            1,
        )
        .function(
            NativeFunction::from_fn_ptr(|_, a, c| {
                Ok(JsString::from(hex::encode(bytes(
                    a.first().unwrap_or(&JsValue::undefined()),
                    c,
                )?))
                .into())
            }),
            js_string!("hexEncode"),
            1,
        )
        .build();
    ctx.register_global_property(js_string!("$bytes"), tools, Attribute::empty())?;
    let crypto = ctx
        .global_object()
        .get(js_string!("$crypto"), ctx)?
        .as_object()
        .unwrap();
    let decrypt = boa_engine::object::FunctionObjectBuilder::new(
        ctx.realm(),
        NativeFunction::from_fn_ptr(|_, a, c| aes(a, c, false)),
    )
    .build();
    crypto.set(js_string!("aesDecrypt"), decrypt, true, ctx)?;
    let encrypt = boa_engine::object::FunctionObjectBuilder::new(
        ctx.realm(),
        NativeFunction::from_fn_ptr(|_, a, c| aes(a, c, true)),
    )
    .build();
    crypto.set(js_string!("aesEncrypt"), encrypt, true, ctx)?;
    Ok(())
}
fn aes(args: &[JsValue], ctx: &mut Context, encrypt: bool) -> JsResult<JsValue> {
    let mut data = bytes(args.first().unwrap_or(&JsValue::undefined()), ctx)?;
    let options = args
        .get(1)
        .and_then(JsValue::as_object)
        .ok_or_else(|| type_error("AES options required"))?;
    let key_value = options.get(js_string!("key"), ctx)?;
    let key = bytes(&key_value, ctx)?;
    let mode = options
        .get(js_string!("mode"), ctx)?
        .as_string()
        .map(|s| s.to_std_string_escaped())
        .unwrap_or_default();
    let padding = options
        .get(js_string!("padding"), ctx)?
        .as_string()
        .map(|s| s.to_std_string_escaped())
        .unwrap_or_default();
    if !matches!(padding.as_str(), "pkcs7" | "none") {
        return Err(type_error("AES padding must be pkcs7 or none"));
    }
    let iv_value = options.get(js_string!("iv"), ctx)?;
    let mut previous = [0u8; 16];
    match mode.as_str() {
        "cbc" => {
            let iv = bytes(&iv_value, ctx)?;
            if iv.len() != 16 {
                return Err(type_error("CBC IV must be 16 bytes"));
            }
            previous.copy_from_slice(&iv);
        }
        "ecb" if iv_value.is_undefined() => {}
        "ecb" => return Err(type_error("ECB does not accept IV")),
        _ => return Err(type_error("AES mode must be ecb or cbc")),
    }
    if encrypt && padding == "pkcs7" {
        let n = 16 - data.len() % 16;
        data.extend(std::iter::repeat_n(n as u8, n));
    }
    if data.len() % 16 != 0 || (!encrypt && padding == "pkcs7" && data.is_empty()) {
        return Err(type_error("invalid AES ciphertext/block length"));
    }
    macro_rules! transform {
        ($cipher:ty) => {{
            let cipher =
                <$cipher>::new_from_slice(&key).map_err(|_| type_error("invalid AES key"))?;
            for chunk in data.chunks_exact_mut(16) {
                let original: [u8; 16] = chunk.try_into().unwrap();
                if encrypt && mode == "cbc" {
                    for i in 0..16 {
                        chunk[i] ^= previous[i];
                    }
                }
                let block = GenericArray::from_mut_slice(chunk);
                if encrypt {
                    cipher.encrypt_block(block);
                } else {
                    cipher.decrypt_block(block);
                }
                if mode == "cbc" {
                    if encrypt {
                        previous.copy_from_slice(chunk);
                    } else {
                        for i in 0..16 {
                            chunk[i] ^= previous[i];
                        }
                        previous = original;
                    }
                }
            }
        }};
    }
    match key.len() {
        16 => transform!(Aes128),
        24 => transform!(Aes192),
        32 => transform!(Aes256),
        _ => return Err(type_error("AES key must be 16, 24 or 32 bytes")),
    }
    if !encrypt && padding == "pkcs7" {
        let n = *data.last().unwrap() as usize;
        if n == 0 || n > 16 || !data[data.len() - n..].iter().all(|b| *b as usize == n) {
            return Err(type_error("invalid PKCS7 padding"));
        }
        data.truncate(data.len() - n);
    }
    array(data, ctx)
}
