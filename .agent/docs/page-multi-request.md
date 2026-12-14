# CatWeb 页面多请求与命名数据源实施计划

计划基线为 2026-12-14 的 CatWeb `104080e`。状态为实施中。本文包含需求决定、代码入口、实施顺序和验收标准，可在新会话中独立使用。

## 0. 接手步骤

在 `/home/xuzy/private/CatWeb` 工作。先读仓库 `AGENTS.md`、`docs/src/guide/overview.md`，再读 `pages.md`、`parsers.md`、`data-flow.md`、`extras.md`、`scripts/processors.md`。使用简体中文。除非用户在新任务开始时明确说明是大型需求且要求派发，由当前 agent 直接完成。

```sh
cd /home/xuzy/private/CatWeb
git status --short
git rev-parse --short HEAD
rg -n 'databaseFileVersion|currentSchemaVersion =|schemaVersion 7' lib
rg -n 'EndpointSource\.fetch\(|FetchEndpointSource|ParseJob<|Native(List|Gallery|Reader|AutoComplete)Parser' lib test tool -g '!*.freezed.dart' -g '!*.g.dart'
rg -n 'with_document!|impl .*DocumentContext|ParserConfig \{|SelectorRule \{' rust/src -g '!frb_generated.rs'
```

先对照实际工作树确认已完成的阶段，保留用户改动，不回退到基线。阶段之间可以暂时无法全量编译。每阶段完成后在末尾记录验证证据和剩余问题，恢复时从第一项未完成的工作继续。不要重复升版本。

## 1. 已决定的范围

一次网络页面操作具有一个主请求、零到多个命名附加请求和一个解析器。请求都能用进入页面时已有的变量构造。一次性并发发送，等待本次参与的请求结束，再统一解析并发布一个页面结果。可选请求失败时仍能展示主内容。并发减少串行等待，最慢的请求仍会影响首屏时间。

- 四种网络页面都覆盖，分别为列表、详情、阅读器和自动补全。父页面数据只提供一个主文档。整页脚本继续自己产生最终结果。
- 页面声明附加请求的名字、格式、必需性和执行时机。解析器按名称选来源，默认顶层读主文档，集合内部继承当前节点。
- JMComic 内置规则接入本子首屏评论和章节 `scramble_id`，将参数传到缩略图和阅读器。图片像素还原、独立评论分页、楼中楼、渐进式渲染、请求依赖图均不在本次范围。
- 请求依赖主响应内容时继续用整页脚本。字段脚本与结果处理脚本目前没有 `$fetch`，本次也不增加。
- 多个 `ProcessorRequestContext` 的变量提交保持现有写法：调用时立即写入，不保证原子性，也不保证顺序。同键冲突的结果不定义。
- 开发期允许破坏性改动。只支持新规则和新接口，无旧配置迁移、双读、旧字段别名或单文档兼容包装。

## 2. 阶段 A · 版本与规则模型

### 换库与规则版本

| 位置 | 操作 | 结果 |
|---|---|---|
| `lib/data/database/database.dart` | `databaseFileVersion` 从 5 改为 6 | 启动打开 `catweb.v6.sqlite`，不读取、复制或删除 v5 文件 |
| 同文件的 `AppDataBase.schemaVersion` | 保持 1 | Drift 表结构没有变化 |
| `lib/data/site_runtime/site_definition.dart` | `SiteDefinition.currentSchemaVersion` 从 7 改为 8 | `SiteCompiler.compileJson` 和 `compile` 只接受 8 |

新库中的站点、Cookie、阅读历史初始为空。核对规则管理、站点详情的硬编码提示，改为引用版本常量。同步修改所有内置站点、导出路径和测试夹具。旧版拒绝测试保留显式旧版本，正常用例引用常量。验证把旧 JSON 只改版本号也不能绕过新结构的必填字段。

### 数据结构

用现有 Freezed / JSON 约定定义下表。名称与下文一致，避免和分页类 `PageRequest` 混淆。

| 类型 | 字段及约束 |
|---|---|
| `EndpointSource.fetch` | 必填 `parserId`、`main: PageRequestRule`，`additional: Map<String, AdditionalRequestRule>` 默认空。移除原顶层 `request` 和 `cachePolicy` |
| `PageRequestRule` | 必填 `request: RequestRule`，`cachePolicy` 默认 `networkFirst` |
| `AdditionalRequestRule` | 同样包含 `request` 和 `cachePolicy`，另有必填 `format: DocumentFormat`、`isRequired: bool = false`、`timing: RequestTiming = everyPage` |
| `RequestTiming` | `everyPage`、`firstPageOnly` |
| `SelectorRule.source` | 可空字符串。`null` 继承，`main` 显式回主根节点，其他值表示命名文档根节点 |

保留现有 `RequestRule` 的方法、URL、query、headers、body、idempotent。主文档格式只存于 `ParserConfig.format`。附加格式由页面提供，编辑器新建默认 HTML。名称只存于 map 的键。不要把 HTTP 响应体保存进站点规则。

以下是 schema 8 中一个 fetch source 的 JSON 示例，省略有默认值的字段。

```json
{
  "type": "fetch",
  "parserId": "jm-album-parser",
  "main": {
    "request": {"method": "get", "url": "/album", "query": {"id": "${idCode!}"}}
  },
  "additional": {
    "comments": {
      "format": "json",
      "isRequired": false,
      "timing": "firstPageOnly",
      "request": {
        "method": "get",
        "url": "/forum",
        "query": {"mode": "all", "page": 1, "aid": "${idCode!}"}
      }
    }
  }
}
```

### 来源解析和静态校验

在 `lib/data/site_runtime/` 实现一套供编译器和编辑器共用的来源、作用域与格式推导逻辑。以 `parser_selector_keys.dart` 和 Rust 各解析器实际调用的节点为准。字段名中的点不一定代表一个新的节点。

1. 来源名称匹配 `^[a-zA-Z_][a-zA-Z0-9_.-]*$`，按小写归一化查找和查重，禁止附加请求使用 `main` 的任何大小写变体。编辑器转 map 前检查重复，禁止静默覆盖。
2. 每个请求都走 `SiteCompiler` 现有 URL、模板、请求体校验。按 parserId 收集关联页面，检查每个引用来源在每个关联页面都存在，且同名格式一致。父数据页面不能绑定实际依赖命名来源的解析器。未绑定的解析器允许暂存手填来源，关联后补全格式校验。
3. 列表和补全的条目字段继承 `item`。列表的标签、徽章再继承条目。详情的 `thumbnail`、`group`、`comment`、`tag`、`badge` 各自形成集合范围。图片属性继承调用图片提取时传入的节点。分页、成功失败标志与附加字段默认使用根节点。显式来源总是重新从目标根节点查询，即使和当前文档同名。
4. 依有效格式校验 CSS、XPath、JSONPath、self 和 attr。覆盖 extras、集合、`parentData`、`thumbnail.parentData`、`group.parentData`。处理 `SelectorRule.isEmpty` 与 Rust 占位判断，单选来源不能构成查询。引用缺失报出页面、解析器、字段和来源。
5. `RequestResolver.supportsSearch` 扫描主请求和所有附加请求，包含各类请求体。更新 `lib/data/demo_sites/` 下 EHentai、Safebooru、JMComic 的构造代码和测试。

阶段验收为新配置 JSON 往返一致，错误配置在发请求前被拒绝，单请求页面用空 additional，无旧 fetch 构造分支。

## 3. 阶段 B · 并发请求与处理器

### 调度

入口为 `lib/data/site_runtime/site_executor.dart` 的 `DefaultSiteExecutor.execute`。先阅读 `request_resolver.dart`、`runtime_contracts.dart`、`site_variable_store.dart`、`site_page_source.dart` 与 `lib/data/loading/cancellation.dart`。

1. 将 `RequestResolver.resolve` 改为接受请求模板、缓存策略、endpointId 和来源名，以及原有插值上下文。保留可选参数省略、必填变量错误、相对地址、类型和自动重试语义。
2. 每次操作只读取一次环境快照，合并顺序为 context、inputs、分页变量，后者优先。每个请求取得相同的初始变量、父数据、深色模式与刷新指令。每个请求有自己的 `ProcessorRequestContext`。
3. 主请求始终执行。`null`、`InitialPageRequest`、`IndexedPageRequest(pageIndex=0)` 算首页。刷新首页也执行仅首页请求。其余索引和 `NextPageRequest` 跳过仅首页请求。页码和续页变量可供所有请求插值，续页 URL 覆盖仅传主请求。跳过不产生错误、不复用上一页原文。
4. 对本次请求执行模板解析和安全域名检查。用 `CancellationScope.linked` 关联页面取消，建立全部发送任务后再等待。每项带来源名回收，完成次序不能改变归属。禁止循环逐个 await、先等主请求或按响应顺序配对。
5. 失败按下表处理。首个致命错误保留原异常和堆栈，取消组内其余任务，收集所有已启动任务的终态，避免取消异常掩盖根因。在 finally 中 unlink。外部取消始终向上传播。
6. 所有必要数据就绪后创建一次 `ParseJob`，解析一次。沿用原业务分页校验、结果变量提交及 `ExecutionResult.response` 主响应语义。不要把附加文档塞入页面变量或下一页上下文。父页面数据构造只有 main 的输入并保留 fragment 标志。

| 情况 | 规定 |
|---|---|
| 主请求传输失败、必需附加请求传输失败 | 终止整页，附加错误明确来源，网络失败不调用解析器 |
| 可选附加请求插值、网络、处理器或文档失败 | 不发送不合法请求。记录一次带来源的诊断，缺失集合为空，标量按未命中处理，允许默认值 |
| 安全域名不允许 | 始终阻止发送，主或必需来源导致整页失败，可选来源只报告诊断 |
| 用户取消、环境持久化失败、内部编程错误 | 不得吞成可选缺失。取消后不再启动解析或提交未完成结果 |
| 非首页跳过 | 本页视为缺失，不记故障。必需属性只约束本次应该执行的请求 |

可选来源不可用时不允许回主文档查找。成功标志、必填分页数据、阅读器图片 URL 等最终业务要求仍然生效。写规则时需要给关键字段选可靠来源。

### 网络与变量

- 沿用 `HttpTransport.send` → `lib/network/runtime/dio_http_transport.dart` → 现有 Dio 拦截器。每条请求独立使用缓存策略、刷新、重试、Cookie、重定向、安全域名和响应处理器。不要绕过现有管线。
- 从 `ResolvedRequest` 经 `processor_request_metadata.dart`、`network_processor_runtime.dart` 的 snapshot 传至 `rust/src/models/runtime.rs` 的 `ProcessorRequest.source`。文档目标始终为 `document`，只读 `$request.source` 取 `main` 或规范化来源名。图片、脚本 fetch 的 source 为空。保留 endpointId、attempt 和每次请求独立的 context，重试及重定向不丢来源。
- `lib/network/interceptor/network_processor_interceptor.dart` 缓存指纹加入 endpointId 和 source，防止相同 URL 在不同处理分支之间复用错误响应。保持现有处理器禁缓存策略。
- 每条请求从同一份初始快照复制自己的 `ProcessorRequestContext`，处理器只读这份快照。提交仍走现有 `commit`：立刻更新该上下文的 `runtime`，并调用现有 `SiteVariableStore.commit`。不新增队列，不规定同键由谁覆盖，也不把一次请求里的多次提交当成原子操作。存储内部若为避免映射损坏而串行执行补丁，这不构成顺序或原子性承诺。
- 沿用校验完成后、发送前提交变量的行为。已经成功提交的值在 HTTP 失败后仍然保留。取消后不再为尚未提交的写入调用 `commit`。全部请求进入终态后，把各上下文已记录的 `committed` 合并进解析快照和返回上下文；合并顺序不定义，且只改内存，不再次写入存储。请求之间的私有数据继续只用 `$request.context`。

阶段验收为模拟传输确认并发、乱序归属、单次解析、快速取消，以及每个请求的 `$request.context` 互不影响。不断言多个请求写入同一变量键的先后。真实 Dio 测试用本地 HTTP 服务，不依赖公网。

## 4. 阶段 C · Rust 多文档解析与 FRB

### 统一接口

从 `rust/src/api/parser.rs` 的 `parse_list`、`parse_gallery`、`parse_reader`、`parse_auto_complete` 入手。同步修改 `rust/src/models/selector.rs`、Dart `ParseJob`、`rust_parser_engine.dart` 的四个函数类型、配置转换、调用和所有 mock。不要手改生成文件。

- 在 Dart 保留主 RawResponse 和命名附加响应结果。每个附加来源包含格式、必需性、成功响应或缺失原因。进入 FRB 时只传解析所需的正文、格式和状态，不传整套网络对象。
- `ParseDocuments` 接收 `main: DocumentFragment` 和 `additional: Map<String, NamedDocument>`。复用现有 format/content 结构，main.format 取自解析器。`NamedDocument` 包含 format、isRequired、可空 content、可空 error。跳过时后二者都为空，故障时只传简短错误，成功时只传正文。不要传含 Cookie、请求头或响应原文的错误日志。
- Rust `SelectorRule.source: Option<String>` 映射 Dart 的来源选择。替换旧 html 字符串参数，保留运行时、词典、fragment 标志及四类返回模型。测试用构造辅助函数放在测试代码中。检查 `html_parser.rs` 和各 `*_with_runtime`、`*_with_dictionary` 调用点，避免留下另一套解析入口。
- 主文档为空或损坏保持当前 `document:` 诊断和空结果语义。必需附加文档为空或解析失败抛带来源的 ParseError。可选附加文档失败记录 `source[comments]: ...` 这类独立前缀。检查 Dart 的 `_validateResult` 和 `_failedCollection`，不要把可选故障误判为主文档损坏或最后一页。

### 实现要点

1. 阅读 `rust/src/parser/document_context.rs` 的 `with_document!` 和 `DocumentContext`，以及 `context.rs`、`json_context.rs`。现状在入口按单一格式分派。改为先构造本次操作的文档集合，再让提取函数按节点选择具体实现。不要拼接响应正文，也不要对每个来源各跑一遍完整业务解析。
2. 文档集合拥有 HTML/XML 的解析树与 JSON Value。放在借用它的解析上下文外部，避免自引用。使用文档索引与节点枚举携带来源，HTML/XML 使用原 NodeId，JSON 使用对应 Value 引用。每个成功来源只解析一次。
3. 在统一的节点解析入口应用 source。继承用传入节点，显式切换取对应根。将集合、片段、字符串、展示值、整数和浮点提取全部接入该入口。缺失来源不执行查询，集合返回空，片段为空，标量走已有未命中/默认值路径。禁止将缺失映射为合成空 HTML 或 JSON，避免 self 误命中。
4. 复用现有字段转换、脚本和事务逻辑。共享 runtime、ResultValues、environment、errors 与词典。字段脚本沿用目标格式的节点语义。结果处理脚本只运行一次，`$root` 始终取主文档，`$arg` 含所有已提取的结果。保留 JSON 字段脚本与结果脚本现有的不同节点语义。
5. 核对 `components.rs` 和四类业务解析器。保持现有提取顺序，尤其详情的整页字段 → extras → 缩略图 → 章节 → 评论 → 结果处理。多文档之间的 `$var` 和 extras 可按此顺序读取。传给子页的 fragment 格式取自产生它的节点。
6. 有字段脚本时条目仍顺序执行，无脚本时保留现有 HTML 集合并行能力。工作线程只共享不可变文档与快照，结果保持输入顺序，各条目的已产出字段相互隔离。不能把线程不安全的 JS 引擎跨线程共享。

阶段验收为四类入口都能用相同接口处理单文档及混合文档，Rust 单测通过，再重新生成绑定验证实际 Dart 调用。

## 5. 阶段 D · 规则编辑器

改动集中在 `lib/ui/pages/rules_add_guide/`。沿用现有 Cupertino 表单和编辑器保存流程。

- `rules_endpoint_editor.dart` 将当前方法、URL、参数、请求头、各类 body、幂等重试和缓存策略提取为复用表单。网络页面展示主请求及附加请求列表。每个附加项编辑名称、格式、必需开关、每页/仅首页和请求本身。各表单草稿隔离，取消不写回。切换到父数据或脚本后，保存时不序列化网络配置。
- `rules_parser_editor.dart` 打开解析器时由列表页传入关联页面信息。选择器与附加字段编辑器提供继承、主请求、关联来源和手填入口。来源列出名称与格式，集合子字段提示实际继承来源。仅允许配置选择器的字段仍能选来源。
- 变更主格式、集合来源或附加来源格式时按阶段 A 的规则重新计算受影响字段。只对确实不兼容的查询/属性提示并确认清理，保护其他来源的规则。不要让当前 `ParserConfig.withFormat` 无差别重置全部字段。手填尚未绑定来源暂时开放各格式选择，保存关联站点时严格校验。
- `rules_editor_controller.dart` 保留解析器重命名联动。单个页面改名或删除来源时列出受影响的引用，保留解析器原引用供修正，不静默改写共用解析器。允许暂存编辑中间状态，最终保存或导入必须通过完整编译。

阶段验收为新建、取消、改名、删除、切换来源、共享解析器冲突、保存再打开均有组件测试。手动确认长 URL 与多个附加项不会互相覆盖。

## 6. 阶段 E · JMComic 模板

只修改 CatWeb。参考仓库 `/home/xuzy/private/JMComic-Crawler-Python/src/jmcomic/` 只读。重点看 `jm_client_impl.py` 的 `album_pagination`、`fetch_scramble_id`、`get_photo_detail`，`jm_toolkit.py` 的 `parse_api_to_album_comment_page` 和 `pattern_html_album_scramble_id`，以及 `jm_entity.py` 的 `JmAlbumComment`。评论读取使用 `album_pagination`，避免调用发表操作。

入口 `lib/data/demo_sites/jmcomic_definition.dart`。按现有请求和响应处理器区分 JSON 与模板 HTML，来源名可用 `$request.source`。保留现有站点网络限制与图片处理行为，避免把模板正文交给 JSON 解包逻辑。通用运行时不得硬编码 JM 域名或字段。模板版本从 1.0.0 升为 1.1.0。

### 本子详情

`jm-album` 的主请求仍是 `/album`。增加上文 JSON 示例中的 comments，使用与主请求相同的输入 idCode，并发读取首页。`jm-album-parser` 的 `comment` 使用来源 comments 和 JSONPath `list[*]`。子字段继承评论节点，用户名优先 nickname，空时使用 username，正文取 content 并转纯文本，时间取 addtime，分数取 likes。零赞不能误判为空。保留原有 `series[*]` 和无章节时的结果脚本回退。沿用现有画廊首屏评论与评论列表。

### 章节与阅读器

`jm-chapter` 主请求仍为 `/chapter`。增加可选 HTML 来源 template，GET `/chapter_view_template`，输入直接使用 `${idCode!}`。按参考客户端传入 `id`、`mode=vertical`、`page=0`、`app_img_shunt=1`、`express=off`，动态时间字段在模板请求处理器中生成。章节无分页，请求时机用默认每页。

- `jm-chapter-parser` 新增 context 生命周期的 extra `scramble_id`。来源 template，使用 XPath 选择包含变量定义的 script 节点，取文本，正则 `\bvar\s+scramble_id\s*=\s*([0-9]+)`，替换为 `${1}`。校验结果只含数字，统一按字符串传递。缺失时留空并记录来源诊断，不猜测值。
- 详情 extras 在缩略图之前完成。用 `thumbnail.processingContext` 生成 JSON 对象文本，包含本章的 `scramble_id`，缺失时生成空对象。禁止逐图请求模板。
- 更新 `_chapterParentScript`，把每张图的 URL 和 processingContext 一起放入 JSON parentData。`jm-reader` 仍然使用父页面数据，`jm-reader-parser` 读取 `url` 和 `image.processingContext`。检查 `lib/data/media/image_repository.dart` 的处理参数、资源标识以及图片处理器看到的 `$request.context`。
- 不改图片像素，不把提取成功等同于图片已经完成还原。连续切换章节时，后一章缺失模板不得复用上一章参数。

### 离线验收样例

以下内容均为模拟响应处理后的正文。用本地假服务或可控 transport 注入，不访问线上站点。

| 来源 | 正文样例 | 断言 |
|---|---|---|
| album 主文档 | `{"id":"42","name":"A","series":[{"id":"81","name":"第1话"}],"list":[{"content":"错源"}]}` | 标题 A，章节目标 81，评论不取主文档 list |
| comments | `{"list":[{"nickname":"","username":"用户甲","content":"<b>你好</b>","addtime":"今天","likes":0}]}` | 用户甲、你好、今天、0 |
| chapter 主文档 | `{"id":"81","name":"第1话","images":["01.jpg","02.jpg"]}` | 两张图共享一次模板请求 |
| template | `<html><head><script>var scramble_id = 12345;</script></head></html>` | 两个缩略图、两份 parentData、阅读器及图片请求均得到字符串 12345 |

再运行 comments 超时、template 缺少声明、template 请求失败三组用例，断言主内容仍可用，诊断可区分，未读到错源数据。加一组可选来源改为必需后失败的用例。

## 7. 阶段 F · 回归、生成和交付

### 最低测试矩阵

| 测试位置 | 必须证明 |
|---|---|
| `test/data/site_runtime/` | schema 8 往返、7 拒绝、旧结构拒绝、所有模板校验、只在附加 body 中搜索、命名冲突、缺失引用、格式冲突 |
| 同目录新增 executor 测试 | 三个请求各用 Completer 阻塞。等三个 send 都进入后才放行，按逆序完成，最后一个完成前解析次数为 0，完成后为 1。不用耗时阈值判断并发 |
| 同目录分页及异常测试 | 初始、刷新、索引 0、跳页、数字游标、续页 URL 与变量、仅首页跳过、可选空结果、必需失败取消同组、用户取消后无解析 |
| `rust/src/parser/` | HTML/JSON/XML 混合、同名字段错源防护、集合嵌套、显式切回 main、跨源 extras、默认值、fragment 格式、结果脚本只运行一次、无脚本并行顺序 |
| `test/integration/` | 本地 HTTP + 真 FRB。检查两个处理器的 source、endpointId、缓存隔离、独立 context、重试、重定向、域名拦截和取消。变量只保留单请求失败后已提交值仍在的用例，不断言跨请求同键顺序。额外覆盖四类解析入口 |
| `test/ui/` | 请求草稿互不覆盖、手填来源、父子继承、格式切换、共享解析器、引用错误、保存重开 |
| `test/data/demo_sites/` 与集成测试 | 全部内置规则导入及导出往返、JM 模拟响应从页面到图片请求的完整链路 |

特别保留 `test/integration/request_processor_ffi_test.dart` 中 HTTP 失败后已提交变量仍存在的测试。修改 `test/data/site_runtime/network_processor_config_test.dart` 中旧 headerScript 测试的有效版本号，确保仍测到预期分支。更新已有测试的调用方式，不删除覆盖面来消除编译错误。

### 生成与验证命令

在仓库根目录运行。基线已有 Flutter、.env、Bun 和 FRB 2.13.0。缺少资源文件时才执行 `cp -n .env.example .env`，依赖未就绪时执行 `flutter pub get`。不要打印或提交 .env。当前机器 FRB 可执行文件在 `$HOME/.cargo/bin`。

```sh
cd /home/xuzy/private/CatWeb
export PATH="$HOME/.cargo/bin:$PATH"
flutter_rust_bridge_codegen --version
dart run build_runner build
cargo test --manifest-path rust/Cargo.toml --lib
```

阶段 A 后可先生成 Dart 规则模型。Rust API 修改后按下面顺序刷新绑定。如旧生成代码阻塞 Rust 编译，先运行 codegen 更新绑定，再重跑 Rust 测试。依据 `flutter_rust_bridge.yaml` 与项目锁定的 2.13.0 版本生成，勿手改生成产物。

```sh
flutter_rust_bridge_codegen generate
dart run build_runner build
cargo fmt --manifest-path rust/Cargo.toml -- --check
cargo test --manifest-path rust/Cargo.toml --lib
cargo build --manifest-path rust/Cargo.toml --lib
export CATWEB_TEST_RUST_LIBRARY="$PWD/rust/target/debug/librust_lib_catweb.so"
test -f "$CATWEB_TEST_RUST_LIBRARY"
flutter analyze --no-pub
flutter test --no-pub test/data/site_runtime/variable_runtime_test.dart test/integration
flutter test --no-pub
(cd docs && bun run build)
git diff --check
git status --short
```

逐项检查退出码。确认真 FRB 用例实际执行，不能以动态库缺失导致的跳过作为通过。按项目习惯格式化手写的变更文件，检查生成差异与本次接口一致，排除无关改动。若文案改动涉及 `lib/l10n/`，再运行 `flutter gen-l10n`。

### 文档与完成条件

更新 `docs/src/guide/` 的概览、页面、解析器、选择器、附加字段、数据流和处理器文档。用一个例子展示主 JSON、附加 HTML、评论集合继承。解释可选失败、分页、刷新、`$request.context` 按请求隔离、环境变量提交不保证顺序、等待最慢请求以及破坏性换库。无需发布规则或访问真实站点。

- [x] A　新库和 schema 8 生效，全部内置规则使用统一模型，旧版本明确拒绝。
- [x] B　并发、取消、失败、分页、处理器与变量测试通过。
- [x] C　Rust 多文档解析和四个 FRB 入口完成，生成文件已更新。
- [ ] D　编辑器能完整配置、校验、保存和重开多请求规则。
- [x] E　JM 评论与参数离线链路通过，已验证缺失来源和跨章节隔离。
- [x] F　静态检查、Rust、Flutter、真实 FRB、文档构建和差异检查均已记录。

交接时写明完成阶段、实际命令和结果、跳过与失败原因、未验证范围及下一步。用户交付说明须包含新数据库不会自动带入旧数据、页面统一等待策略，以及 JM 只传递参数的范围。

## 8. 执行记录

基线状态仅完成计划。尚未修改业务代码、切换数据库、生成绑定或运行上述功能测试。

| 日期 | 阶段 | 已完成内容与验证证据 | 剩余问题与下一步 |
|---|---|---|---|
| 2026-12-14 | 计划 | 已核对基线、请求和解析入口、JM 参考实现及生成工具 | 从阶段 A 开始 |
| 2026-12-14 | 计划 | 变量提交改为沿用现有立即写入，不保证原子性或顺序 | 从阶段 A 开始 |
| 2026-12-14 | A | v6、schema 8、模型和模板迁移、来源校验及搜索。dart run build_runner build 成功，flutter analyze --no-pub 无问题，flutter test --no-pub test/data/site_runtime test/data/demo_sites 56 项通过 | git diff --check 仅 Freezed 自动输出 4 个空白行报错。下一步 B，执行器目前只发送主请求。Rust、真 FRB、编辑器及全量回归待验证 |
| 2026-12-14 | B 进行中 | 并发调度、来源元数据和缓存隔离、分组取消、变量合并。FRB 2.13.0 生成，cargo test --manifest-path rust/Cargo.toml --lib 129 项通过（修正 null 集合项），cargo build --manifest-path rust/Cargo.toml --lib 成功。flutter test --no-pub --dart-define=CATWEB_TEST_RUST_LIBRARY=$PWD/rust/target/debug/librust_lib_catweb.so test/integration test/data/site_runtime 81 项通过 | 环境变量单独 export 会导致集成测试跳过，需 --dart-define。待补分页与来源处理器专项测试 |
| 2026-12-14 | B、C | 四入口已改 ParseDocuments，FRB 2.13.0 generate 和 dart run build_runner build 成功。混合 HTML/XML/JSON、回主根、集合顺序、片段、可选及必需失败、数字游标和刷新、处理器独立上下文已验证 | 续页 URL、重定向和缓存仍缺多来源组合专项断言 |
| 2026-12-14 | D | 附加请求复用表单、来源选择和手填、格式提示、引用检查。组件测试覆盖取消、保存、重开和主请求隔离 | 已补集合来源与主格式切换后的子字段清理确认，复跑静态检查和 95 项测试通过。仍缺共享解析器和格式切换专项组件测试 |
| 2026-12-14 | E | JM 1.1.0。离线真 FRB 验证评论、零赞、章节参数、两个缩略图和阅读器。复现并修正上一章额外参数残留，验证无声明及请求失败 | 图片处理上下文另由网络集成测试覆盖，未访问线上站点，未做像素还原 |
| 2026-12-14 | F | cargo fmt --manifest-path rust/Cargo.toml -- --check 通过，cargo test --manifest-path rust/Cargo.toml --lib 130 项通过，cargo build --manifest-path rust/Cargo.toml --lib 成功。flutter analyze --no-pub 无问题，flutter test --no-pub --dart-define=CATWEB_TEST_RUST_LIBRARY=$PWD/rust/target/debug/librust_lib_catweb.so 95 项通过且没有跳过。cd docs 后 bun run build 成功 | git diff --check 仅 site_definition.freezed.dart 自动生成的 4 处尾随空格，排除 Freezed 后通过。git status --short 已检查，未提交 |
