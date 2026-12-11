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

规则 schema 为 v5，每个 parser 的 `config.format` 必须指定 `html`、`xml` 或 `json`：

- HTML：CSS、XPath。
- XML：XPath，严格按 XML 解析，保留大小写和结构。
- JSON：JSONPath，不支持属性提取。

编辑器按格式限制选择器类型。切换格式会清空不兼容的选择器表达式；`self` 在所有格式中通用，表示当前节点或值，选中后不显示选择器输入框；也可使用 XPath `.` 或 JSONPath `$`。文档解析失败返回空结果，字段或集合选择器解析失败返回对应空值，并保留诊断信息。网络错误、无效配置及站点明确返回的失败仍作为错误处理。

列表的条目链接可指向画廊或图片查看器。直接打开查看器时从点击的图片开始，沿用列表数据和分页继续浏览。

请求模板支持 `${name}`（空时输出空串）、`${name!}`（缺失或 null 时报错）和 `${name??默认值}`。
变量名和 `parent` 属性路径大小写不敏感，前缀、默认值和变量值保留原样。导航传入的条目变量为 `idCode`，可写作 `${idcode}`、`${idCode}` 或 `${IDCODE}`。变量覆盖顺序仍为全局环境 < 局部上下文 < 请求输入 < 分页变量，不受键名大小写影响。
可选插值使用 `${prefix?name}` 或 `${?name}`，替代旧 `${name?}` 写法。例如 `${_p?part}` 在 `part=1` 时输出 `_p1`，在变量缺失、null 或空字符串时省略；`0` 和 `false` 不视为空。
在 query/header 和 JSON/form 字段中，可选变量为空会删除整项；在 URL、纯文本 body 和展示文案中仅移除该插值及其内部前缀，保留周围文本。无前缀的独立插值保留原始类型，拼接前缀或其他文本时输出字符串。

导航到子页面时，可通过 `${parent.xxx}` 或 `${parent.meta.token}` 引用当前条目 `parentData` 中的原始 JSON 属性，并可使用 `${_p?parent.part}`、`${parent.token!}` 等语法。列表需配置 `parentData` 选择器，图库预览需配置 `thumbnail.parentData` 选择器（通常使用 `self`）。阅读器切换图片时会更新为该图片条目的父对象；HTML/XML 片段和非对象 JSON 不提供对象属性，缺失属性遵循所用模板的空值规则。

Safebooru 示例使用 DAPI JSON 接口、瀑布流列表和图片查看器，无页面脚本。生成可导入的规则文件：

```bash
dart run tool/export_safebooru_rule.dart
# 输出 build/safebooru.json，在规则管理中导入
```

本版数据库使用独立文件 `catweb.v5.sqlite`。不读取、迁移或删除旧版本数据库；旧站点规则、历史和 Cookie 不会自动载入。旧版规则 schema 也不再接受。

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
