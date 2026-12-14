//! Rules describe rectangles only. Neither compressed data nor pixels enter Boa.
use super::{page_tools, processor_tools::MAX_BYTES};
use boa_engine::{Context, JsValue, Source, js_string, property::Attribute};
use image::{
    ImageDecoder, ImageEncoder, ImageFormat, Limits,
    codecs::{
        jpeg::JpegDecoder,
        png::{CompressionType, FilterType, PngDecoder, PngEncoder},
        webp::WebPDecoder,
    },
};
use std::io::{Cursor, Write};

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
const MAX_BLOCKS: u32 = 4096;

struct Block {
    sx: u32,
    sy: u32,
    width: u32,
    height: u32,
    dx: u32,
    dy: u32,
}

fn plan(source: &str, info: serde_json::Value, w: u32, h: u32) -> Result<Vec<Block>> {
    let mut ctx = Context::default();
    ctx.runtime_limits_mut().set_loop_iteration_limit(1_000_000);
    ctx.runtime_limits_mut().set_recursion_limit(128);
    page_tools::install_crypto(&mut ctx)?;
    let image = JsValue::from_json(&info, &mut ctx)?;
    ctx.register_global_property(js_string!("$image"), image, Attribute::empty())?;
    let body = format!(
        r#"
        (function freeze(obj) {{
            if (obj && typeof obj === 'object') {{
                Object.values(obj).forEach(freeze);
                Object.freeze(obj);
            }}
        }})($image);
        (function(){{"use strict";
        {source}
        }})()
    "#
    );
    let result = ctx.eval(Source::from_bytes(&body))?;
    if result.is_null() {
        return Ok(vec![]);
    }
    let list = result
        .as_object()
        .filter(|v| v.is_array())
        .ok_or("expected a rectangle array or null")?;
    let count = list
        .get(js_string!("length"), &mut ctx)?
        .as_number()
        .ok_or("invalid length")? as u32;
    if count > MAX_BLOCKS {
        return Err("too many rectangles".into());
    }
    let mut blocks = Vec::with_capacity(count as usize);
    let mut budget = u64::from(w) * u64::from(h) * 4;
    for i in 0..count {
        let obj = list
            .get(i, &mut ctx)?
            .as_object()
            .ok_or("expected a rectangle")?;
        let mut field = |key: &'static str| -> Result<u32> {
            let value = obj.get(js_string!(key), &mut ctx)?;
            let n = value
                .as_number()
                .filter(|v| *v >= 0. && *v <= u32::MAX as f64 && v.fract() == 0.)
                .ok_or_else(|| format!("block[{i}].{key} must be a nonnegative integer"))?;
            Ok(n as u32)
        };
        let b = Block {
            sx: field("sx")?,
            sy: field("sy")?,
            width: field("width")?,
            height: field("height")?,
            dx: field("dx")?,
            dy: field("dy")?,
        };
        if b.width == 0
            || b.height == 0
            || b.width > w
            || b.height > h
            || b.sx.max(b.dx) > w - b.width
            || b.sy.max(b.dy) > h - b.height
        {
            return Err(format!("block[{i}] out of bounds").into());
        }
        budget = budget
            .checked_sub(u64::from(b.width) * u64::from(b.height))
            .ok_or("copy area exceeds four images")?;
        blocks.push(b);
    }
    Ok(blocks)
}

struct Output(Vec<u8>);
impl Write for Output {
    fn write(&mut self, buf: &[u8]) -> std::io::Result<usize> {
        if buf.len() > MAX_BYTES - self.0.len() {
            return Err(std::io::Error::other("PNG exceeds 64 MiB"));
        }
        self.0.write(buf)
    }
    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}

pub(crate) fn run(
    source: &str,
    bytes: &[u8],
    url: &str,
    variant: &str,
    context_json: &str,
) -> Result<Option<Vec<u8>>> {
    if bytes.len() > MAX_BYTES {
        return Err("image exceeds 64 MiB".into());
    }
    let input = Cursor::new(bytes);
    let mut limits = Limits::default();
    limits.max_alloc = Some(MAX_BYTES as u64);
    limits.max_image_width = Some(65535);
    limits.max_image_height = Some(65535);
    let (format, mut decoder): (_, Box<dyn ImageDecoder + '_>) = match image::guess_format(bytes)? {
        ImageFormat::Gif => return Ok(None),
        ImageFormat::Jpeg => ("jpeg", Box::new(JpegDecoder::new(input)?)),
        ImageFormat::Png => {
            let png = PngDecoder::with_limits(input, limits.clone())?;
            if png.is_apng()? {
                return Ok(None);
            }
            ("png", Box::new(png))
        }
        ImageFormat::WebP => {
            let webp = WebPDecoder::new(input)?;
            if webp.has_animation() {
                return Ok(None);
            }
            ("webp", Box::new(webp))
        }
        _ => return Err("unsupported static image format".into()),
    };
    decoder.set_limits(limits)?;
    let (width, height) = decoder.dimensions();
    let color = decoder.color_type();
    let len = decoder.total_bytes();
    if len == 0 || len > MAX_BYTES as u64 {
        return Err("decoded image outside 1 byte..64 MiB".into());
    }
    let context: serde_json::Map<String, serde_json::Value> = serde_json::from_str(context_json)?;
    let blocks = plan(
        source,
        serde_json::json!({ "width":width, "height":height,"format":format, "url":url, "variant":variant, "context":context }),
        width,
        height,
    )?;
    if blocks.is_empty() {
        return Ok(None);
    }
    let mut pixels = vec![0; len as usize];
    decoder.read_image(&mut pixels)?;
    let mut out = pixels.clone();
    let stride = color.bytes_per_pixel() as usize;
    let offset = |x: u32, y: u32| (y as usize * width as usize + x as usize) * stride;
    for b in blocks {
        let n = b.width as usize * stride;
        for row in 0..b.height {
            let s = offset(b.sx, b.sy + row);
            let d = offset(b.dx, b.dy + row);
            out[d..d + n].copy_from_slice(&pixels[s..s + n]);
        }
    }
    drop(pixels);
    let mut png = Output(Vec::new());
    PngEncoder::new_with_quality(&mut png, CompressionType::Fast, FilterType::Adaptive)
        .write_image(&out, width, height, color.into())?;
    Ok(Some(png.0))
}

#[cfg(test)]
mod tests {
    use super::*;
    use image::{DynamicImage, Rgba, RgbaImage};

    fn fixture(format: ImageFormat) -> Vec<u8> {
        let image = DynamicImage::ImageRgba8(RgbaImage::from_fn(8, 8, |x, y| {
            Rgba([x as u8, y as u8, 255, (x * 8 + y) as u8])
        }));
        let mut output = Cursor::new(Vec::new());
        image.write_to(&mut output, format).unwrap();
        output.into_inner()
    }

    #[test]
    fn grid_reads_the_original_pixels_and_preserves_alpha() {
        for format in [ImageFormat::Png, ImageFormat::WebP, ImageFormat::Jpeg] {
            let input = fixture(format);
            let src = image::load_from_memory(&input).unwrap().to_rgba8();
            let script = r#"
              if ($image.width !== 8 || $image.height !== 8 ||
                  $image.variant !== 'reader' || $image.url !== 'source' ||
                  !Object.isFrozen($image.context.nested) ||
                  typeof $fetch !== 'undefined' || typeof $var !== 'undefined' ||
                  typeof $cookieStore !== 'undefined' ||
                  $crypto.md5('a') !== '0cc175b9c0f1b6a831c399e269772661') throw Error('environment');
              return Array.from({length:16}, (_,i) => ({
                sx:i%4*2, sy:Math.floor(i/4)*2, width:2,height:2,
                dx:6-i%4*2,dy:6-Math.floor(i/4)*2
              }));
            "#;
            let result = run(script, &input, "source", "reader", r#"{"nested":{}}"#)
                .unwrap()
                .unwrap();
            assert_eq!(image::guess_format(&result).unwrap(), ImageFormat::Png);
            let dst = image::load_from_memory(&result).unwrap().to_rgba8();
            for (x, y, pixel) in dst.enumerate_pixels() {
                assert_eq!(pixel, src.get_pixel(x ^ 6, y ^ 6));
            }
        }
    }

    #[test]
    fn partial_moves_preserve_uncovered_pixels_and_last_write_wins() {
        let input = fixture(ImageFormat::Png);
        let png = run(
            "return [1,2].map(sx => ({sx,sy:0,width:1,height:1,dx:0,dy:0}))",
            &input,
            "",
            "preview",
            "{}",
        )
        .unwrap()
        .unwrap();
        let mut expected = image::load_from_memory(&input).unwrap().to_rgba8();
        expected.put_pixel(0, 0, *expected.get_pixel(2, 0));
        assert_eq!(image::load_from_memory(&png).unwrap().to_rgba8(), expected);
    }

    #[test]
    fn no_op_and_animation_bypass() {
        for source in ["return null", "return []"] {
            assert!(
                run(source, &fixture(ImageFormat::Jpeg), "", "reader", "{}")
                    .unwrap()
                    .is_none()
            );
        }
        assert!(
            run("throw Error()", b"GIF89a", "", "reader", "{}")
                .unwrap()
                .is_none()
        );
    }

    #[test]
    fn unsafe_or_invalid_plans_fail_before_copying() {
        let input = fixture(ImageFormat::Png);
        for source in [
            "return undefined",
            "return {}",
            "return Array(4097)",
            "return [null]",
            "return [{sx:0,sy:0,width:8,height:8,dx:1,dy:0}]",
            "return [{sx:4294967295,sy:0,width:1,height:1,dx:0,dy:0}]",
            "return [{sx:0,sy:0,width:0,height:1,dx:0,dy:0}]",
            "return [{sx:0,sy:0,width:1,height:1,dx:0.5,dy:0}]",
            "return Array(5).fill({sx:0,sy:0,width:8,height:8,dx:0,dy:0})",
            "$image.context.x = 1; return null",
        ] {
            assert!(run(source, &input, "", "reader", "{}").is_err(), "{source}");
        }
        assert!(run("return null", b"broken", "", "reader", "{}").is_err());
    }
}
