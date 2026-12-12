# CatWeb

## 介绍

CatWeb一款网页采集器，对网页进行重新排版，以更适合在移动设备上使用

## 测试平台

软件支持跨平台，但仅在以下平台测试过

Android： Android 12 | 小米 11

iOS： iOS 15.4 | iPhone 13

Linux： Ubuntu（x86_64，需本地 GTK / Clang / Rust 工具链）

其他平台将在未来更新

## Linux 开发依赖

```bash
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libsqlite3-dev
# 另需已安装 Flutter、Rust（rustup）
cp .env.example .env   # 首次构建需要，.env 已列入 assets
flutter run -d linux
# 或
flutter build linux
```

## 功能

- [x] 列表，详情，搜索，阅读

## 站点规则

支持导入和编辑站点规则，配置列表、详情、搜索及阅读页面。规则编写与运行时数据流转说明见 [站点运行时文档](docs/src/site-runtime-v6.md)。

## 开发验证

```bash
cargo test --manifest-path rust/Cargo.toml --lib
cargo build --manifest-path rust/Cargo.toml --lib
flutter analyze --no-pub
```

## TODO
- [ ] 竖向阅读功能
- [x] 瀑布流布局
- [ ] Favicon显示
- [ ] 登录/记录Cookie功能
- [ ] 自定义任务功能, 用于实现网页高级控制

## 长远规划
- [x] 漫画站点采集, 例如Hentai类
- [x] 图片站点采集, 例如Booru类
- [ ] 文本站点采集, 例如小说站, 论文站
- [ ] 音频站点采集, 例如xx音乐, ASMR站点
- [ ] 视频站点采集
