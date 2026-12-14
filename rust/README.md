# 列表、画廊、阅读器与自动补全解析

规则编写、页面数据、解析器和脚本接口以文档站 [docs/src/index.md](../docs/src/index.md) 为准。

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
之后再进行数值转换。替换表按完整值匹配，字段 JavaScript 在本次解析中复用 Boa 上下文，每段脚本以独立函数调用执行，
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
```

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
| `$var` | 变量读取与写入接口 |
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
$var.set('lastLink', link?.attr('href') ?? '');
$setResult(prefix + ' / ' + $arg.trim())
```

### 变量与数据流转

命名空间、生命周期、字段事务及 Dart/Rust 环境补丁的说明见 [站点规则文档](../docs/src/guide/data-flow.md)。

## 页面 JavaScript 接口

站点请求处理器通过 `$request` 读取实际请求，返回请求补丁。响应处理器在解码前处理字节，可返回 JSON、文本或 Uint8Array。
两者共用 `$bytes` 和 `$crypto.aesEncrypt/aesDecrypt`，完整契约见[请求与响应处理器](../docs/src/guide/scripts/processors.md)。
请求处理器内部的同步 `$fetch` 使用手动 Header/Cookie，并跳过两个处理器。

整页脚本通过 `runPageScript` 执行，脚本体必须 `return` 一个页面 JSON 对象。
Boa 标准 JavaScript 内置对象（如 `Date`、`JSON`、`Math`）可直接使用；
宿主提供的接口与字段脚本有以下区别：

- 两种脚本均有 `$css(node, selector)`、`$xpath(node, expression)`、`$var.get/has/set`、`$dict.search` 和 `$isDark()`。
- 页面脚本另有同步 `$fetch(url, config?)`、`$parseHtml(html)`、`$crypto`、`$time` 和 `$cookieStore`。
- `$parseHtml` 返回解析后的根节点，节点方法与字段脚本相同：`css/xpath/text/html/attr/parent/children`。
- `$arg/$root/$scope/$self/$setResult/$setDisplay` 属于字段脚本；页面脚本通过 `return` 提交对象。
- `$fetch` 返回 `{data, status, headers}`；被站点安全模式拦截时返回 `null`，请求错误抛出 JS 异常。

### 摘要

```javascript
$crypto.md5('abc');              // 900150983cd24fb0d6963f7d28e17f72
$crypto.sha('abc');              // 默认 SHA-256
$crypto.sha('abc', 'sha1');
$crypto.sha('abc', 'sha512');
```

输入须为字符串，按 UTF-8 编码计算，输出为小写十六进制字符串。
SHA 算法名支持 `sha1/sha224/sha256/sha384/sha512`，区分大小写。
AES 暂不提供。

### 时间

```javascript
const ms = $time.timestamp();                         // Unix 毫秒整数，无 unit 参数
const seconds = Math.floor(ms / 1000);                // 脚本自行转换为秒
$time.format(ms);                                    // 本地时间，默认 %Y-%m-%d %H:%M:%S
$time.format(0, '%Y-%m-%d %H:%M:%S', 'UTC');          // 1970-01-01 00:00:00
$time.format(0, '%Y-%m-%d %H:%M:%S %:z', '+08:00');  // 1970-01-01 08:00:00 +08:00
$time.format(123, '%S%.3f', 'UTC');                    // 00.123
```

`format(timestampMs, pattern?, timezone?)` 的时间戳必须是有限、整数、安全范围内的毫秒数，
且须落在日期库支持的范围内。格式采用 chrono 的 strftime 语法：`%Y/%m/%d` 为年／月／日，
`%H/%M/%S` 为时／分／秒，`%.3f` 为带小数点的毫秒，`%:z` 为时区偏移，`%%` 为字面量百分号。
时区默认 `local`（设备本地时间），也支持 `UTC` 和 `+HH:MM/-HH:MM` 固定偏移；不接受 IANA 时区名。
时间戳、格式或时区无效时抛出可捕获的 JS `TypeError`。

### Cookie Store

```javascript
const all = $cookieStore.get();                       // 全部 Cookie，包括过期和 URL 不匹配的记录
const alsoAll = $cookieStore.get({});
const sessions = $cookieStore.get({name: 'session'});
const active = $cookieStore.get({name: 'session', expired: false});
const domain = $cookieStore.get({domain: 'EXAMPLE.COM', secure: false});
```

`get(filter?)` 总是返回数组，每条记录为
`{name, value, domain, path, secure, hostOnly, expired}`。
可选过滤字段为 `name/domain/path/secure/hostOnly/expired`，多个条件按 AND 组合；
字符串为属性精确匹配，domain 忽略 ASCII 大小写，name/path 区分大小写。
domain 不进行子域匹配，path 不进行路径前缀匹配，也不进行隐式 URL 匹配。
布尔过滤支持 `true` 和 `false`；值为 `undefined` 的条件视为未设置。
未知字段、`null`、错误类型或非对象过滤参数抛出 JS `TypeError`。

Cookie 仅来自当前站点 UUID 对应的存储，不跨站点读取；同名但不同域／路径的记录分别保留。
过期状态在读取持久化快照时计算；存储中已被清理删除的记录无法恢复，损坏记录跳过。
返回对象为副本，修改数组或记录不会修改请求 Cookie。

`$cookieStore` 与 `$fetch` 共用本次页面脚本的内存 Cookie 集合，`$fetch` 收到的 `Set-Cookie`
更新立即可读，执行结束后不回写持久化存储。读取全部 Cookie 不会使请求自动携带全部 Cookie：
`$fetch` 仍跳过标记过期的记录，并按 Domain／Path／Secure 匹配。
例如页面脚本可使用 `$cookieStore.get({name: 'session'})[0]?.value` 手动取值。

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
这些站点规则位于 `lib/data/demo_sites/ehentai_debug_definition.dart`，引擎不解释词头。

示例词表见 `rust/testdata/dictionary`，列表和画廊样例见 `rust/testdata/parser`。Rust 查询、字段事务测试见 `rust/src/parser/dictionary_tests.rs`。

## HTML／JSON 解析与自动补全

自动补全沿用 `item/title/subtitle/complete/success/failure` 和 extras。
`item` 必须配置节点查询，单条记录使用 `self`；结果为 `AutoCompleteResult`，
其中条目 title／subtitle／complete 是普通可空字符串，failMessage 为 `StringResult`。
空集合是成功结果；集合查询错误或页面失败标志由 Flutter 拒绝，字段错误保留在诊断中。
成功结果携带实际 itemCount、isLast=true 和环境补丁，没有分页 continuation。

忽略前导空白后，以 `{` 或 `[` 开头的响应按 JSON 解析；非法 JSON 直接失败，
其余响应按 HTML 解析。JSONPath 使用 RFC 9535 语法，兼容省略根前缀的 `tags.*`、
`tags[*]`、`[*]`，也支持标准 `$.tags[*]`。字段路径相对当前条目，首个命中用于字段，
全部命中用于集合。self 或空字段选择器读取当前 JSON 值；未配置字段仍返回空值。
空集合选择器视为占位配置；选择当前节点作为单元素集合须显式使用 self。
JSON 字符串直接传给后续转换，数字、布尔、null、对象和数组序列化为紧凑 JSON。
因此现有 E-Hentai 模板的 `JSON.parse($arg)` 脚本无需修改。

JSON 字段使用 jsonPath／self 查询，不支持 CSS、XPath 和 attribute 提取。
正则、替换、默认值、脚本、变量事务与 HTML 共用同一处理管线。
JSON 脚本保留 `$arg/$var/$dict/$isDark/$setResult/$setDisplay`，
DOM 专用 `$root/$scope/$self` 为 null；DOM 查询函数不能用于 JSON 值。
条目显示值不保留，脚本需要翻译标题时应直接返回所需字符串。
JSONPath 同样适用于列表、画廊详情、阅读器和通用字段解析，包括图片、标签、徽章、评论、分页和 extras。
各级集合中的字段路径相对当前 JSON 节点；数值字段沿用 HTML 的转换、默认值和变量回滚规则。
HTML 仍支持 CSS／XPath；HTML 文档上的 JSONPath 查询会返回字段诊断。站点 schema 和已有规则无需迁移。

搜索输入绑定控制器焦点；输入变化立即取消前一请求，防抖 300ms 后请求新关键词。
取消的迟到结果不回填，选中条目使用 complete，缺失时回退 title。

## 解析结果处理脚本

`ParserConfig.postProcessScript` 在列表、画廊、阅读器和自动补全的普通规则与 extras
全部完成后执行一次，空白时跳过。`$root` 是原始 HTML/XML 根节点或原始 JSON 值，
`$arg` 是完整业务结果，文本保留 `{rawValue, displayValue}`，附加字段位于 `envs`。
脚本必须 return 修改后的完整对象；异常或输出类型不合法会返回顶层
`postProcessScript:` 错误，使整次解析失败，不提交解析变量。
接口、extra 值同步及示例见[结果处理脚本](../docs/src/guide/scripts/post-process.md)。
