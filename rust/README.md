# HTML 列表、画廊与阅读器解析

Rust 入口为 `parser::list_parser(&str, &ParserConfig)`，Flutter 入口为
`lib/src/rust/api/parser.dart` 的 `parseList(html: ..., config: ...)`。
调用 Flutter 接口前需要初始化 `RustLib`。参数和返回值使用 FRB 生成的类型，
与 `data/site_runtime` 的规则模型、现有 Dart 业务结果模型分别独立。
Flutter 的 `RustParserEngine` 已接入站点默认会话和列表页面，负责规则与结果模型
转换、分页信息、环境补丁和失败处理。画廊入口为
`parser::gallery_parser(&str, &ParserConfig)` / `parseGallery(html: ..., config: ...)`，
已接入 Flutter 画廊详情、预览分页和评论。阅读器入口为
`parser::reader_parser(&str, &ParserConfig)` / `parseReader(html: ..., config: ...)`，
返回 `ImageReaderResult`，已接入 Flutter 阅读页加载器。自动补全仍未实现。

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

当前仅支持 HTML，不兼容旧 Go JSON 配置。字符串字段依次执行提取、正则和脚本，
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
flutter test test/parser
flutter test test/site_runtime test/ui/gallery_test.dart
flutter test test/ui/rules_edit_page_test.dart test/ui/rules_editor_controller_test.dart
```

真实桥接测试可参考 `test/parser/rust_list_parser_test.dart`，其中展示了强类型配置
与嵌套结果。解析测试直接内嵌 HTML 和规则，不依赖外部测试样例文件。

## 字段 JavaScript 接口

`SelectorScript.javaScript(source: ...)` 保持“最后一个表达式作为返回值”的执行方式。
返回值按 JavaScript 的 `toString` 转换为字段字符串，随后才进行目标字段的数值转换。
多步逻辑可以直接写多条语句，或使用 IIFE；不是函数体，不能直接在顶层写 `return`。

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
prefix + ' / ' + $arg.trim()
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
| 通用 HTML | 按 selector 键名升序，不按 HashMap 遍历顺序 |

图片字段按 url、cacheKey、width、height、x、y 执行；标签按 text、color、category；
评论按 username、content、time、score、avatar；缩略图先图片字段，再 target。

FRB 的 `parseList`、`parseGallery`、`parseReader` 均增加可选 `runtime` 参数，
包含 `global`、`local`、`overrides` 三张 `ParserScalar` 变量表；省略时使用空快照。
Rust 保留原来的两参数入口，另提供 `*_parser_with_runtime`。原生结果 `environment`
是 extras 与成功 JS 写入合并后的权威补丁；`envs` 继续仅表示 extras 提取结果。
`ParserConfig`、`SelectorScript` 的规则 JSON 格式不变。本次没有整页 JS 模式或编辑器改动。

真实桥接、持久化和回滚测试见 `test/parser/rust_script_runtime_test.dart`。

## StringResult 与 MDX 翻译

仅 `tag.text`、`tag.category`、`badge.text`、`badge.category`、`failure`、
`language` 使用 Freezed 的 `StringResult { raw_value, translate }`，JSON 为
`{"rawValue":"group","translate":"社团"}`。其他字符串、数值和布尔字段保持
原来的类型，不附加译文，也不自动查词库。Rust 和 Flutter 字符串模型保持一致，
显示调用 `display()`，需要原始标签或分类时调用 `raw()`；分类按原文分组。
失败异常 message/toString 保留原文，界面读取 displayMessage。

SelectorRule 增加 `enableTranslate`（默认 false）和可选 `translateKey`，仅上述
六个字段使用这些选项。查询键留空时查询最终原文；填写时必须包含 `${0}`，
全部占位符一次性替换成最终原文。编辑器仅对这六个字段开放配置。
标题、评论、URL、ID、颜色、分页地址、extras 和数值不受这些选项影响。

```javascript
$setTranslate($translate("group:" + $arg));
$arg
```

`$translate(key)` 返回当前词库中的纯文本或 null，不套用 translateKey。
`$setTranslate(string|null|undefined)` 设置当前字段译文，最后一次设置为准，
返回 undefined 且不提前结束脚本；设置过译文且完成值为 undefined 时，保留 $arg。
开启翻译时，有效手动译文优先，否则自动查表；关闭时忽略译文。
手动设置值按普通文本处理。其他字段中的 $setTranslate 不附加译文，
但可显式调用 $translate 并使用其返回值作为普通脚本输出。

脚本异常或数值转换失败时，保留既有的字段回滚与默认值语义。
支持翻译的字符串在恢复默认值后仍可查表；查表故障仅添加字段诊断并回退原文，
不回滚已经成功的变量写入。

```dart
final dictionary = await openTranslationDictionary(path: localMdxPath);
final parser = RustParserEngine(dictionary: dictionary);
// 注入 SiteRenderConfigModel.parserEngine；全部解析结束后释放调用者句柄。
// dictionary.dispose();
```

MDX 使用 mdictlib 0.2.8（要求 Rust 1.97+），正文按块读取，首次普通查询构建
词头内存索引。每句柄预算 128 MiB、查询索引 64 MiB、单块 16 MiB、单条正文 1 MiB，
启用校验。不启用 LZO，不提供密码、MDD、图片、样式或 @@@LINK 解析。
HTML 释义转纯文本，移除 script/style、保留块换行并仅解码实体一次。
站点详情的“基础 / 翻译”支持导入单份 MDX，显示物理条目总数，并可移除。
词典按数据库站点 UUID 独立复制到应用持久目录的 `site_translations`，不随网页和
图片缓存清除，也不包含在分享的规则 JSON 中。导入不会自动开启字段翻译。
导入和移除会刷新当前站点页面；打开的页面在下一次解析时读取最新绑定。
正在使用的词典会等待解析结束再释放和删除；无效词典回退原文并提示错误。

合成词库位于 test/fixtures/mdx，可用 generate.py 重建；不含上游数据。
设置 CATWEB_TEST_MDX 后运行 test/parser/rust_translation_test.dart，
可验证本机 EH 词库；默认测试无需外部词库。
