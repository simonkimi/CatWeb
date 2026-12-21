//! Rules describe rectangles only. Neither compressed data nor pixels enter Boa.
use super::{page_tools, processor_tools::MAX_BYTES};
use boa_engine::{Context, JsValue, Source, js_string};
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

type Reply = std::sync::mpsc::Sender<std::result::Result<Vec<Block>, String>>;
type Job = (String, serde_json::Value, u32, u32, Reply);
/// Each installation serializes pure plans. Pixel buffers stay on the bounded CPU pool.
#[derive(Default)]
pub(crate) struct TransformRuntime {
    sender: std::sync::Mutex<Option<std::sync::mpsc::Sender<Job>>>,
}
impl TransformRuntime {
    fn calculate(
        &self,
        source: &str,
        info: serde_json::Value,
        w: u32,
        h: u32,
    ) -> Result<Vec<Block>> {
        let mut queue = self.sender.lock().unwrap();
        if queue.is_none() {
            let (tx, rx) = std::sync::mpsc::channel::<Job>();
            std::thread::Builder::new()
                .name("catweb-transform".into())
                .stack_size(16 << 20)
                .spawn(move || {
                    let mut context = Context::default();
                    let mut programs = std::collections::HashMap::new();
                    for (script, input, width, height, reply) in rx {
                        let result =
                            compute(&mut context, &mut programs, &script, input, width, height);
                        let _ = reply.send(result.map_err(|e| e.to_string()));
                    }
                })?;
            *queue = Some(tx);
        }
        let (reply, rx) = std::sync::mpsc::channel();
        queue
            .as_ref()
            .unwrap()
            .send((source.to_owned(), info, w, h, reply))
            .map_err(|_| "transform worker stopped")?;
        drop(queue);
        Ok(rx.recv()??)
    }
}
fn plan(source: &str, info: serde_json::Value, w: u32, h: u32) -> Result<Vec<Block>> {
    compute(
        &mut Context::default(),
        &mut Default::default(),
        source,
        info,
        w,
        h,
    )
}
fn compute(
    mut ctx: &mut Context,
    programs: &mut std::collections::HashMap<String, JsValue>,
    source: &str,
    info: serde_json::Value,
    w: u32,
    h: u32,
) -> Result<Vec<Block>> {
    if programs.is_empty() {
        ctx.runtime_limits_mut().set_loop_iteration_limit(1_000_000);
        ctx.runtime_limits_mut().set_recursion_limit(128);
        ctx.runtime_limits_mut().set_stack_size_limit(10240);
        page_tools::install_crypto(ctx)?;
    }
    let image = JsValue::from_json(&info, ctx)?;
    if !programs.contains_key(source) {
        let body = format!(
            r#"(function($image) {{
          "use strict";
          (function freeze(obj) {{
            if (obj && typeof obj === 'object') {{
                Object.values(obj).forEach(freeze);
                Object.freeze(obj);
            }}
          }})($image);
          {source}
        }})"#
        );
        programs.insert(source.to_owned(), ctx.eval(Source::from_bytes(&body))?);
    }
    let result = programs[source]
        .as_callable()
        .ok_or("invalid transform")?
        .call(&JsValue::undefined(), &[image], ctx)?;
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
            return Err(std::io::Error::other("encoded image exceeds 64 MiB"));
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
    run_inner(source, bytes, url, variant, context_json, None)
}

pub(crate) fn restore(
    runtime: &TransformRuntime,
    source: &str,
    bytes: &[u8],
    url: &str,
    variant: &str,
    context_json: &str,
) -> Result<Option<Vec<u8>>> {
    run_inner(source, bytes, url, variant, context_json, Some(runtime))
}
fn run_inner(
    source: &str,
    bytes: &[u8],
    url: &str,
    variant: &str,
    context_json: &str,
    runtime: Option<&TransformRuntime>,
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
    let same_format = runtime.is_some();
    let calculate = |src: &str, data, w, h| match runtime {
        Some(r) => r.calculate(src, data, w, h),
        None => plan(src, data, w, h),
    };
    let blocks = calculate(
        source,
        serde_json::json!({ "width":width, "height":height,"format":format, "url":url, "quality":variant,"variant":variant, "context":context }),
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
    if same_format && format == "jpeg" {
        image::codecs::jpeg::JpegEncoder::new_with_quality(&mut png, 100).write_image(
            &out,
            width,
            height,
            color.into(),
        )?;
    } else if same_format && format == "webp" {
        image::codecs::webp::WebPEncoder::new_lossless(&mut png).write_image(
            &out,
            width,
            height,
            color.into(),
        )?;
    } else {
        PngEncoder::new_with_quality(&mut png, CompressionType::Fast, FilterType::Adaptive)
            .write_image(&out, width, height, color.into())?;
    }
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

#[cfg(test)]
mod same_format_tests {
    use super::*;
    #[test]
    fn codecs_and_uneven_bands() {
        let runtime = TransformRuntime::default();
        for fmt in [ImageFormat::Jpeg, ImageFormat::Png, ImageFormat::WebP] {
            let src = image::RgbImage::from_fn(173, 211, |x, y| {
                image::Rgb([x as u8, y as u8, ((x + y) / 2) as u8])
            });
            let mut file = Cursor::new(Vec::new());
            src.write_to(&mut file, fmt).unwrap();
            let raw = file.into_inner();
            let decoded = image::load_from_memory(&raw).unwrap().to_rgb8();
            let out=restore(&runtime,"return [{sx:0,sy:100,width:173,height:111,dx:0,dy:0},{sx:0,sy:0,width:173,height:100,dx:0,dy:111}]",&raw,"url","image","{}").unwrap().unwrap();
            assert_eq!(image::guess_format(&out).unwrap(), fmt);
            let actual = image::load_from_memory(&out).unwrap().to_rgb8();
            assert_eq!(actual.dimensions(), decoded.dimensions());
            let mut sum = 0.0;
            for (x, y, pixel) in actual.enumerate_pixels() {
                let original = decoded.get_pixel(x, (y + 100) % 211);
                for (v, t) in pixel.0.iter().zip(original.0) {
                    sum += (*v as f64 - t as f64).powi(2);
                }
            }
            let mse = sum / actual.len() as f64;
            if fmt == ImageFormat::Jpeg {
                let psnr = 10.0 * (255.0 * 255.0 / mse).log10();
                println!(
                    "JPEG100 input={} output={} mse={mse} psnr={psnr}",
                    raw.len(),
                    out.len()
                );
                assert!(psnr > 35.);
            } else {
                assert_eq!(sum, 0.);
            }
            assert!(
                restore(&runtime, "return null", &raw, "url", "image", "{}")
                    .unwrap()
                    .is_none()
            );
        }
    }
}
