# 列表、画廊、阅读器与自动补全解析

Rust 入口为 `parser::list_parser(&str, &ParserConfig)`，Flutter 入口为
`lib/src/rust/api/parser.dart` 的 `parseList(html: ..., config: ...)`。
调用 Flutter 接口前需要初始化 `RustLib`。参数和返回值使用 FRB 生成的类型，
与 `data/site_runtime` 的规则模型、现有 Dart 业务结果模型分别独立。
Flutter 的 `RustParserEngine` 已接入站点默认会话和列表页面，负责规则与结果模型
转换、分页信息、环境补丁和失败处理。画廊入口为
`parser::gallery_parser(&str, &ParserConfig)` / `parseGallery(html: ..., config: ...)`，
已接入 Flutter 画廊详情、预览分页和评论。阅读器入口为
`parser::reader_parser(&str, &ParserConfig)` / `parseReader(html: ..., config: ...)`，
返回 `ImageReaderResult`，已接入 Flutter 阅读页加载器。
自动补全入口为 `parser::autocomplete_parser(&str, &ParserConfig)` /
`parseAutoComplete(html: ..., config: ..., runtime: ..., dictionary: ...)`，
已接入搜索页；`html` 参数也接受 JSON 对象或数组响应。

规则、运行时快照、诊断及结果值模型统一使用 Freezed。FRB 模型通过 Rust 类型上的 `frb(dart_metadata = ("freezed"))` 标记生成
Freezed 类型，支持 `copyWith`、集合深度比较和只读集合。重新生成时应同时
生成所有对应的 `.freezed.dart` 文件。业务层 `StringResult` 同样使用 Freezed，
JSON、值比较和 `copyWith` 由生成代码提供；同步访问与转换方法保留在模型中。

配置使用当前 `ParserConfig` 格式，键名对应 `ParserSelectorKey`。
`item` 必填；单条记录可显式使用 `self`。条目字段的 XPath 使用标准语义：
`//` 从整页查询，`.//` 相对当前条目查询。`tag`、`badge` 查询各自的集合，
其 `.text`、`.color`、`.category` 字段相对集合节点执行；文本未配置时读取自身。
预览图使用 `preview.url`、`preview.cacheKey`、`preview.width`、
`preview.height`、`preview.x`、`preview.y`；评分键 `rating` 返回为 `star`。

列表、画廊、阅读器仅支持 HTML；自动补全支持 HTML 和 JSON。不兼容旧 Go 配置结构。字符串字段依次执行提取、正则和脚本，
之后再进行数值转换。替换表按完整值匹配，JavaScript 每次使用独立上下文，
以 `$arg` 接收输入，并提供下文的节点与变量接口。字段错误保留在结果的 `errors`
中，包含字段路径；缺少 `item` 属于顶层错误。Rust 返回 extras 提取结果和类型化
环境补丁，Flutter 执行器在页面及分页验证成功后提交环境更新。

画廊的 `cover.*` 解析封面，`thumbnail` 定位缩略图，`thumbnail.target` 提供
阅读目标，`thumbnail.*` 提取图片和雪碧图尺寸／偏移；`comment` 定位评论，
支持 `comment.content`、`comment.username`、`comment.time`、字符串
`comment.score` 和 `comment.avatar.*`。所有图片支持 `.cacheKey`。
缺少缩略图配置时只展示元数据；缺图或缺目标的条目保留原位置，UI 显示占位。
缩略图集合的查询错误会使页面失败；其他字段诊断保留在 `errors`。

画廊 `imageCount` 映射为分页总图片数，`pageCount` 仅是页面总数元数据；
`countPerPage` 映射到业务模型既有的 `countPrePage`，不覆盖端点
`pagination.pageSize`，随机索引始终按端点配置计算。模板支持
普通、大图及雪碧图缩略图；模板更新不迁移已有站点规则。

阅读器使用 `image.*`、`largerImage.*`、`rawImage.*` 三组图片字段，每组均支持
`url/cacheKey/width/height/x/y`。`rating` 是级别字符串，`score` 是数值评分；
另支持 `source`、`uploadTime`、`tag.*`、`badge.*`、`comment.*`、成功／失败标志
和 extras。评论头像同样支持缓存键和尺寸／偏移。页面元数据只解析返回，
本次未增加阅读器信息面板。

Rust 保留可选字段错误和部分结果；Flutter 在失败标志命中、有效成功规则未命中，
或三种图片均无非空 URL 时拒绝页面，环境补丁不提交。字段错误不会阻止其他画质
加载。默认画质依次尝试普通图／大图／原图，大图画质依次尝试大图／普通图／原图，
原图画质依次尝试原图／大图／普通图；URL 为空的对象会跳过。
阅读器结果为单页，`itemCount=1`、`isLast=true`，没有 continuation。
阅读页解析失败可手动重试，重试强制重新获取文档，避免继续使用失败页面的缓存。

新模板和编辑器仅使用完整图片字段；裸键 `largerImage`、`rawImage` 不作为 URL
别名解析。Schema 仍为 v2，不自动迁移已保存规则，需要手动改键或重新创建站点。

```powershell
# Rust 验证
cargo test --locked --manifest-path rust/Cargo.toml
cargo clippy --locked --manifest-path rust/Cargo.toml --all-targets -- -D warnings
cargo fmt --manifest-path rust/Cargo.toml -- --check

# FRB 绑定（生成器须与依赖保持 2.13.0）
flutter_rust_bridge_codegen generate --no-build-runner --no-auto-upgrade-dependency --stop-on-error
dart run build_runner build
cargo fmt --manifest-path rust/Cargo.toml

# 包含真实动态库调用；测试自动执行 cargo build --locked
flutter test test/dictionary
flutter test test/site_runtime test/ui/gallery_test.dart
flutter test test/ui/rules_edit_page_test.dart test/ui/rules_editor_controller_test.dart
```

站点词典导入和持久化测试见 `test/dictionary/site_dictionary_test.dart`。

## 字段 JavaScript 接口

`SelectorScript.javaScript(source: ...)` 作为函数体执行。用 `$setResult(value)` 或
`return value` 设置原文；返回值按 JavaScript 的 `toString` 转换为字段字符串，随后才进行
目标字段的数值转换。多步逻辑可以直接写多条语句。

| 接口 | 含义 |
| --- | --- |
| `$arg` | 提取、正则处理后的字符串 |
| `$root` | 整页 HTML 根元素 |
| `$scope` | selector 执行前的上下文，例如当前列表项、标签或评论 |
| `$self` | selector 选中的节点；XPath 属性对应所属元素，XPath 标量对应 `null` |
| `$css(node, selector)` | 节点参数必填且在第一位，返回节点数组 |
| `$xpath(node, expression)` | 节点参数必填且在第一位，返回节点／属性字符串数组，或标量 |
| `$vars` | 变量读取与写入接口 |
| `$isDark()` | 本次解析开始时界面是否为深色模式，返回布尔值 |

节点提供 `css(selector)`、`xpath(expression)`、`text()`、`html()`、`attr(name)`、
`parent()`、`children()`。`html()` 返回 outer HTML，`children()` 包含文本等子节点，
缺失属性或父节点返回 `null`。所有节点共享同一份只读页面 DOM。XPath 文本节点
保留节点身份；XPath 属性查询结果是字符串。CSS／XPath 空节点集返回 `[]`，非法
表达式、缺失参数和伪造节点抛出 JS 异常。XPath `//` 从整页查询，`.//` 相对指定节点。

selector 未命中且没有默认值时，不执行 JS；未命中但提供默认值时，`$self` 为 `null`。
完全通过 JS 提取时请使用 `queryType: self`，此时 `$self` 与 `$scope` 指向同一节点。
集合定位规则（如 `item`、`tag`）仍然只执行查询，不运行提取、正则和脚本。

```javascript
const prefix = $css($root, 'h1')[0]?.text() ?? '';
const link = $css($self, 'a')[0];
$vars.set('lastLink', link?.attr('href') ?? '', 'local');
$setResult(prefix + ' / ' + $arg.trim())
```

### 变量作用域与字段事务

```javascript
$vars.get(name, scope = 'merged')
$vars.has(name, scope = 'merged')
$vars.set(name, value, scope = 'local')
```

读取支持 `merged`、`local`、`global`，写入支持 `local`、`global`；变量名必须是
非空字符串。缺失变量返回 `undefined`，存在且值为 `null` 的变量仍然 `has() === true`。
变量仅支持字符串、布尔、有限数字、`null`；数组、对象、BigInt、undefined、NaN、Infinity
不可写入。`null` 表示存储空值，不表示删除。整数和浮点数在桥接中区分，JS 内均为
Number；超过 `Number.MAX_SAFE_INTEGER` 的精确值应使用字符串。

请求开始时读取一次快照，合并优先级为：持久变量 < 局部变量 < 请求输入 < 分页变量。
`set` 修改对应作用域；高优先级请求覆盖值不变，可用显式 scope 读取被遮蔽的更新。
字段内可以立即读取自己的写入。只有脚本执行、返回值字符串转换及目标类型转换全部
成功，写入才对后续字段可见。任一步失败均回滚该字段全部写入，保留字段路径诊断，
按规则使用默认值或空值；默认值不会恢复失败写入。数值转换失败时会尝试转换默认值。
脚本自己捕获并处理的异常不构成字段失败。

每个字段、条目和解析调用的普通 JS 全局变量仍然隔离；跨字段共享必须通过 `$vars`。
其他成功字段继续解析并保留写入。整页验证、分页验证失败或提交前取消时，整页补丁不
提交。持久变量写入站点环境，局部变量写入当前流程返回的 `RequestContext`。

### 实际执行顺序

extras 保持既有位置，按配置数组顺序执行；有效提取值会立即更新对应变量范围。
JS 与 extras 对同范围同名变量按执行先后覆盖；缺失提取值和空 ID 不更新变量。

| 解析器 | 顺序 |
| --- | --- |
| 列表 | nextPage、success、failure → extras → 逐个 item：title、subtitle、uploadTime、language、idCode、paper、rating、imageCount、preview、tag、badge |
| 画廊 | title、subtitle、language、uploadTime、description、nextPage、success、failure、rating、imageCount、pageCount、countPerPage、cover、tag、badge → extras → 缩略图 → 评论 |
| 阅读器 | uploadTime、source、rating、success、failure、score、image、largerImage、rawImage、tag、badge、评论 → extras |
| 自动补全 | success、failure → extras → 按条目顺序执行 title、subtitle、complete |
| 通用 HTML | 按 selector 键名升序，不按 HashMap 遍历顺序 |

图片字段按 url、cacheKey、width、height、x、y 执行；标签按 text、color、category；
评论按 username、content、time、score、avatar；缩略图先图片字段，再 target。

FRB 的 `parseList`、`parseGallery`、`parseReader`、`parseAutoComplete` 均支持可选 `runtime` 参数，
包含 `global`、`local`、`overrides` 三张 `ParserScalar` 变量表；省略时使用空快照。
Rust 保留原来的两参数入口，另提供 `*_parser_with_runtime`。原生结果 `environment`
是 extras 与成功 JS 写入合并后的权威补丁；`envs` 继续仅表示 extras 提取结果。
`ParserConfig`、`SelectorScript` 的规则 JSON 格式不变。本次没有整页 JS 模式或编辑器改动。

真实桥接、持久化和回滚测试见 `test/parser/rust_script_runtime_test.dart`。

## SQLite 词典与字段显示值

词典 JSON 必须包含数字 `version: 1`，其余顶层对象各自导入一张 SQLite 表。
表名匹配 `[A-Za-z_][A-Za-z0-9_]*`，值为字符串到字符串的对象，允许空对象和零张表。
空白键不入库；值允许空字符串或纯空白，正常入库并计数。原始大小写和空白保留；查询列仅 trim 后做 Unicode 小写，
不折叠内部空白或替换全角冒号。非法表名、非对象、非字符串值拒绝整次导入。

```json
{"version":1,"rows":{"female:big breasts":"巨乳"},"reclass":{"doujinshi":"同人志"}}
```

Rust 使用 bundled SQLite；单次事务写入同目录临时库，成功后原子替换目标文件。
`importDictionary(jsonPath: ..., sqlitePath: ...)` 返回所有表的行数之和。
`openDictionary(path: ...)` 只读打开导入的 SQLite，共享句柄通过锁串行查询。
站点 UUID 绑定保存在 `site_dictionaries/<uuid>/dictionary.sqlite` 和 `metadata.json`，
独立于应用数据库和网页／图片缓存，不包含在分享的规则 JSON 中。
加载故障回退原文并报告一次错误。
导入、移除刷新绑定，移除等待正在解析的用户释放句柄。

```javascript
const hits = $dict.search("rows", "巨", {field: "value", mode: "prefix", limit: 20});
if (hits.length) $setDisplay(hits[0].display);
```

`$dict` 每个字段脚本都可用。`search(table, text, options?)` 返回 `{raw, display}` 数组，
原始 key 为 raw，原始 value 为 display。field 为 key／value／any（默认 any），
mode 为 exact／prefix／contains（默认 prefix）。limit 默认为 20，小于 1 使用默认值，
大于 50 钳为 50。exact 比较规范化文本；prefix 使用索引范围；contains 使用 instr。
any 合并两列条件并按 key 去重。结果按 norm 字符长度、原始 key 排序；any 使用两列
中命中查询的 norm 长度的较小值。空文本返回空数组。无词典时任何查询均返回空数组；有词典时，
非法参数或未知表抛出 JS 异常。查询值通过参数绑定，表名须校验并属于导入的表。

可见字段使用 `StringResult {rawValue, displayValue}`，显示用 `display()`，
分组、失败异常和类型转换使用 `raw()`。displayValue 非空白时优先显示，否则使用原文。
这些字段包括列表 title／subtitle／uploadTime／paper／language，画廊 title／subtitle／
uploadTime／description／language，阅读器 uploadTime／source／rating，评论 username／
content／time／score，标签和徽章 text／category，以及所有结果的 failMessage。
阅读器 score 仍为数值。自动补全条目的 title／subtitle／complete 保持普通字符串。

`$setDisplay(string|null|undefined)` 只设置当前字段显示值，空白、null、undefined 清空，
多次设置以最后一次为准。函数返回 undefined，不结束脚本；仅设置显示值时保留 `$arg`。
可用 `$setResult(...)` 或 `return ...` 显式设置原文。地址、ID、颜色、数值和 extras
在字段结束时丢弃显示值。脚本异常、结果字符串转换或数值转换失败时，显示值和变量
写入一起回滚；默认值只填原文。引擎不自动查词典，显示值由脚本决定。

E-Hentai 模板通过这些通用接口查询 EhTagTranslation 格式：
`{"version":1,"translate":{"language:english":"英语","rows:female":"女性","reclass:doujinshi":"同人志","female:big breasts":"巨乳"}}`。
`translate` 是这份站点词典的表名，完整词头作为 key，不按命名空间拆表。
列表语言和标签使用 title 中的词头，画廊标签先还原链接里的 URL 编码和 `+`；
标签分类查询 `rows:`，画廊类型查询 `reclass:`。查询固定使用 key 精确匹配，
通过 `$setDisplay` 设置显示值，原文和分类分组键保持不变。无词典或未命中时显示原文。
这些站点规则位于 `lib/data/site_runtime/ehentai_debug_definition.dart`，引擎不解释词头。

示例词表和持久化测试见 `test/fixtures/dictionary`、`test/dictionary`。
Rust 查询、字段事务测试见
`rust/src/parser/dictionary_tests.rs`。

## HTML／JSON 自动补全

自动补全沿用 `item/title/subtitle/complete/success/failure` 和 extras。
`item` 必须配置节点查询，单条记录使用 `self`；结果为 `AutoCompleteResult`，
其中条目 title／subtitle／complete 是普通可空字符串，failMessage 为 `StringResult`。
空集合是成功结果；集合查询错误或页面失败标志由 Flutter 拒绝，字段错误保留在诊断中。
成功结果携带实际 itemCount、isLast=true 和环境补丁，没有分页 continuation。

忽略前导空白后，以 `{` 或 `[` 开头的响应按 JSON 解析；非法 JSON 直接失败，
其余响应按 HTML 解析。JSONPath 使用 RFC 9535 语法，兼容省略根前缀的 `tags.*`、
`tags[*]`、`[*]`，也支持标准 `$.tags[*]`。字段路径相对当前条目，首个命中用于字段，
全部命中用于集合。self 或空字段选择器读取当前 JSON 值；未配置字段仍返回空值。
JSON 字符串直接传给后续转换，数字、布尔、null、对象和数组序列化为紧凑 JSON。
因此现有 E-Hentai 模板的 `JSON.parse($arg)` 脚本无需修改。

JSON 字段使用 jsonPath／self 查询，不支持 CSS、XPath 和 attribute 提取。
正则、替换、默认值、脚本、变量事务与 HTML 共用同一处理管线。
JSON 脚本保留 `$arg/$vars/$dict/$isDark/$setResult/$setDisplay`，
DOM 专用 `$root/$scope/$self` 为 null；DOM 查询函数不能用于 JSON 值。
条目显示值不保留，脚本需要翻译标题时应直接返回所需字符串。
JSON 支持此次仅用于自动补全，没有改变站点 schema 或迁移用户保存的规则。

搜索输入绑定控制器焦点；输入变化立即取消前一请求，防抖 300ms 后请求新关键词。
取消的迟到结果不回填，选中条目使用 complete，缺失时回退 title。
