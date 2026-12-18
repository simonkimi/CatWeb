//! 阶段 0：只解析 JS 语法，不执行站点或宿主接口。
use boa_engine::{Context, Script, Source};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let paths: Vec<_> = std::env::args().skip(1).collect();
    if paths.is_empty() {
        return Err("用法: cargo run --example check_site_syntax -- <site.js> ...".into());
    }
    let mut context = Context::default();
    for path in paths {
        let bytes = std::fs::read(&path)?;
        Script::parse(Source::from_bytes(&bytes), None, &mut context)
            .map_err(|error| format!("{path}: {error}"))?;
        println!("Boa 语法通过: {path}");
    }
    Ok(())
}
