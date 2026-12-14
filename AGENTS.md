# CatWeb 协作指南

默认使用简体中文与用户沟通。

## 项目结构

CatWeb 根据站点规则采集网页，并将内容重新排版为适合移动设备的列表、详情和阅读页面。

- Flutter 应用从 `lib/main.dart` 启动。界面、数据和网络代码分别位于 `lib/ui/`、`lib/data/` 和 `lib/network/`。
- Rust 解析逻辑位于 `rust/src/parser/`。修改跨语言接口时，从 `rust/src/api/` 入手，根据 `flutter_rust_bridge.yaml` 重新生成绑定。Dart 绑定位于 `lib/src/rust/`。
- 修改站点规则或页面间的数据传递时，先查阅[站点规则文档](docs/src/guide/overview.md)。

## 本地开发与验证

在仓库根目录运行以下命令。首次构建需要 Flutter、Rust 和作为资源打包的 `.env` 文件。

```sh
cp -n .env.example .env
flutter pub get
flutter run
```

根据改动选择验证命令。

| 改动范围 | 命令 |
| --- | --- |
| Dart 静态检查 | `flutter analyze --no-pub` |
| Flutter 测试 | `flutter test`，可追加 `test/` 下的具体测试文件路径 |
| Rust 单元测试 | `cargo test --manifest-path rust/Cargo.toml --lib` |
| Rust 库构建 | `cargo build --manifest-path rust/Cargo.toml --lib` |

真实 FRB 集成测试要先构建 Rust 库，再把 `CATWEB_TEST_RUST_LIBRARY` 指到对应动态库。Linux 为 `rust/target/debug/librust_lib_catweb.so`。变量运行时测试在 `test/data/site_runtime/variable_runtime_test.dart`，网络处理器集成测试在 `test/integration/network_processors_ffi_test.dart`。

修改 Drift、Freezed 或 JSON 序列化定义后，运行 `dart run build_runner build` 更新生成文件。修改 `lib/l10n/` 下的翻译资源后，运行 `flutter gen-l10n`。

