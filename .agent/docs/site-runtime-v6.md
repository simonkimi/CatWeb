# 站点运行时 v6 数据流转

本文面向站点规则作者和项目开发者，说明命名空间、变量生命周期、父子页面上下文及 Dart/Rust 之间的数据传递。

## 规则配置与请求模板

规则 schema 为 v6，每个 parser 的 `config.format` 必须指定 `html`、`xml` 或 `json`：

- HTML：CSS、XPath。
- XML：XPath，严格按 XML 解析，保留大小写和结构。
- JSON：JSONPath，不支持属性提取。

编辑器按格式限制选择器类型。切换格式会清空不兼容的选择器表达式；`self` 在所有格式中通用，表示当前节点或值，选中后不显示选择器输入框；也可使用 XPath `.` 或 JSONPath `$`。文档解析失败返回空结果，字段或集合选择器解析失败返回对应空值，并保留诊断信息。网络错误、无效配置及站点明确返回的失败仍作为错误处理。

列表的条目链接可指向画廊或图片查看器。直接打开查看器时从点击的图片开始，沿用列表数据和分页继续浏览。

请求模板支持 `${name}`（空时输出空串）、`${name!}`（缺失或 null 时报错）和 `${name??默认值}`。
变量名和命名空间忽略大小写，前缀、默认值和变量值保留原样。当前页面的 `idCode` 合入 context，无前缀引用 `${idCode}`。列表内部条目有自己的 `idCode`，解析条目不会改写页面 ID；点击条目后，其 ID 成为子页的页面 ID。搜索词仍使用 `${search}`。请求输入的覆盖顺序为页面 context < 本次输入 < 分页变量。

可选插值使用 `${prefix?name}` 或 `${?name}`。例如 `${_p?parent:part}` 在父条目的 `part=1` 时输出 `_p1`，缺失、null 或空字符串时省略；`0` 和 `false` 均保留。query/header 和 JSON/form 中的可选空值会删除整项，URL、纯文本和展示文案只移除该插值。独立插值可保留原始值类型。

v6 数据有五个命名空间。无前缀读取当前条目已产生的结果、当前页已产生的结果，再回退到请求输入和 context。`${extra:token}` 读取附加规则，`${js:token}` 读取脚本变量，`${parent:meta.token}` 读取当前条目父 JSON。`${auto:token}` 按 js → extra → 无前缀 → parent 回退，跳过缺失、null 和空字符串。parent 和 auto 只读。

附加规则使用 `lifetime`，可选 `default`（随 context）、`scope`（当前站点会话）、`global`（按站点持久化）。JS 使用 `$var.get('token')` 读取自己的变量，可指定 `$var.get('idCode', 'default')` 读取其他空间。`$var.set('token', value)` 只写 js 空间，已有键沿用生命周期，新键随 context；第三个参数可以显式改变生命周期。字段的返回值仍决定该字段的业务结果。

列表配置 `parentData` 选择器，画廊预览配置 `thumbnail.parentData` 选择器，通常选 `self`。子页可通过 `${parent:xxx}` 引用原始 JSON 对象，或者使用 parent 数据源直接重解析 HTML/XML/JSON 片段。阅读器切图会一起切换当前页面 ID 和父片段。

Safebooru 示例使用 DAPI XML 接口、瀑布流列表和图片查看器，无页面脚本。生成可导入的规则文件：

```bash
dart run tool/export_safebooru_rule.dart
# 输出 build/safebooru.json，在规则管理中导入
```

本版数据库使用独立文件 `catweb.v5.sqlite`。不读取、迁移或删除旧版本数据库；旧站点规则、历史和 Cookie 不会自动载入。规则仅接受 v6，旧版规则需要手动升级。旧扁平变量环境不会自动归入新版命名空间。


## JavaScript 变量与字段事务

```javascript
$var.get(name, namespace = 'js')
$var.has(name, namespace = 'js')
$var.set(name, value, lifetime?)

const id = $var.get('idCode', 'default');
const token = $var.get('token', 'extra');
$var.set('token', token, 'scope');
return $arg;
```

get/has 支持 js、extra、default、parent、auto。auto 按 js → extra → default → parent 查找，
跳过缺失、null 和空字符串，保留 0 和 false。显式 has 以键是否存在判断，已保存 null 仍然为真；
auto 的 has 以回退后能否找到有值结果判断。变量名及命名空间忽略大小写。

set 始终写 js 空间，键名匹配 `[A-Za-z_][A-Za-z0-9_.-]*`，不能携带命名空间前缀。
已有键省略 lifetime 时沿用原生命周期，新键使用 default。显式传入 default、scope 或 global
才会改变生命周期。每次成功写入只保留一个目标位置，迁移到 context 或 session 时删除旧持久记录。
不同空间的同名键独立。值支持字符串、布尔、有限数字和 null；null 是已保存的空值，删除旧位置由补丁完成。
超过 Number.MAX_SAFE_INTEGER 的精确值应使用字符串。

无前缀 default 空间读取当前条目已产出的字段，再读取当前页已产出的字段，最后回退到请求输入。
当前字段转换前的原文通过 $arg 获得，成功产出后才对后续字段可见。文本字段读取原文，数值字段保留数值类型。
列表条目不会改写页面 context 的 idCode，导航时所选条目的 ID 合入新页面 context。
parent 空间通过单独的 parentJson 读取原始 JSON 属性，嵌套属性使用点号路径。它和 auto 均只读。

附加规则使用 `lifetime: "default" | "scope" | "global"`，提取结果写入 extra 空间。
脚本返回值决定当前字段或 extra 的提取值，set 产生独立的 js 写入。字段执行、返回值转换和目标类型校验
全部成功后，写入才对后续字段可见。任一步失败均回滚该字段写入，默认值只填原文。
字段显示值沿用 $setDisplay，地址、ID、数值和 extras 丢弃显示值。

含 JS 的文档集合按文档顺序执行，同次解析的 js 变量可以跨字段和条目传递。
每个条目的结果读取视图相互隔离，嵌套标签和评论使用当前作用域的结果。
纯提取的 HTML/XML 集合保留并行，JSON 使用相同的条目隔离语义。
普通 JS 全局变量沿用脚本引擎行为，跨解析调用的状态应使用 $var 和明确生命周期。

## 执行顺序与桥接

extras 按数组顺序执行，保留各类解析器的执行位置。
列表在分页及成功/失败标志后、条目前执行；画廊在元数据后、缩略图前执行；
阅读器在图片和评论后执行；自动补全在成功/失败标志后、建议项前执行。
一个 extra 的成功结果可被后面的规则读取。

FRB runtime 使用 global、scope、local 三张标量环境表，键为 js:key 或 extra:key，
overrides 单独保存合并后的无前缀请求/context 数据，dark 为独立布尔字段。
parentJson 单独承载父 JSON 对象。省略 runtime 使用空快照。
返回 environment 是唯一待提交补丁，三张表里的同一键只出现一次，目标表决定生命周期。
envs 只记录 extras 提取值及生命周期，Flutter 不会再次提交 envs。
页面及分页验证成功后，Flutter 串行提交站点共享变量。持久化完成后发布 scope 和返回的 context，
失败保留原状态。scope 在 SiteSession 销毁时清空，global 按站点保存。

整页脚本使用相同 $var 接口，通过 return 对象提供页面数据，与 js 变量写入独立。
字段脚本继续支持 $setResult 和 $setDisplay；整页对象仍通过页面模型解码与分页校验。
旧 $vars 接口和旧 persistent 布尔规则需要升级到 v6。

整页脚本另提供 `$crypto.md5/sha`、`$time.timestamp/format` 和 `$cookieStore.get(filter?)`，
完整接口及示例见 [页面 JavaScript 接口](../../rust/README.md#页面-javascript-接口)。
`timestamp()` 固定返回毫秒，无单位参数。Cookie 从当前站点持久化存储取得完整快照，包含过期记录；
省略过滤返回全部，显式过滤才缩小范围。`$fetch` 自动发送时继续跳过标记过期的记录，并匹配请求 URL。
Cookie 内存更新只在本次页面脚本内共享，不作为 environment 补丁持久化；上述新工具不安装到字段脚本。

## 解析结果处理脚本

在 **规则编辑 → 附加字段** 最下方配置“脚本”，JSON 对应
`parser.config.postProcessScript`，缺省为空字符串，schema 仍为 v6。
列表、画廊、阅读器和自动补全完成全部基础规则、附加字段和集合解析后执行一次。
独立整页脚本入口不执行此步骤；原始文档为空或无法解析时沿用文档诊断，不执行脚本。

- `$root`：本次解析的原始 HTML/XML 根节点；JSON 格式为完整原始 JSON 值。
  parent 数据源解析时，指本次传入的父片段根。
- `$arg`：当前类型的完整业务结果对象，包括集合、图片、分页、
  `isSuccess/failMessage` 和附加字段 `envs`。文本保留 `{rawValue, displayValue}` 结构。
- 必须 `return` 完整修改后的对象；没有 return、返回 null/数组/标量、类型不匹配、
  循环引用、非有限数字、undefined、函数等无效结果都会使整次解析失败。

```javascript
$arg.items = $arg.items.filter(item => item.idCode);
for (const item of $arg.items) {
  if (item.title) item.title.rawValue = item.title.rawValue.trim();
}
return $arg;
```

脚本提供字段脚本的 `$css/$xpath/$var/$dict/$isDark` 能力，不提供 `$fetch` 或页面脚本工具。
输出只使用 return；`$setResult/$setDisplay` 不决定此脚本的业务结果。
`$var` 可读取本次规则已成功产生的变量和完整结果快照；直接修改 `$arg` 不会改变
本次脚本中 `$var.get` 的结果快照。跨脚本共享状态应使用 `$var`。

`envs` 保留原有 ID、顺序和生命周期，只允许调整 value（字符串或 null）；变化后的值
同步写入 extra 命名空间，null 表示保存空值。`environment` 和原有解析诊断由宿主管理，
不能通过返回对象伪造变量补丁或删除诊断。脚本或返回模型校验失败时，错误带
`postProcessScript:` 前缀，且不提交本次解析的任何变量写入。成功后的结果再经过现有页面
成功状态与分页校验，全部通过后才提交变量。此前已提交的 Header 脚本变量遵循原有规则。

## 动态 Header 脚本

在规则编辑器的 **Headers → 脚本** 中配置，JSON 对应 `options.headerScript`（缺省为空字符串）。
现有 `options.headers` 固定规则保持不变，schema 仍为 v6，无需迁移。

脚本作为函数体执行，通过 `return` 返回字符串到字符串的对象。宿主提供页面脚本的全部接口：
`$var.get/has/set`、`$dict.search`、`$isDark()`、`$parseHtml`、`$css`、`$xpath`、
`$crypto`、`$time`、`$cookieStore` 和同步 `$fetch`，并额外提供只读字符串 `$url`。
`$url` 是本次实际发起请求的完整绝对 URL，包含最终 query/params。`Date/JSON/Math` 等标准 JS 对象同样可用。
没有字段脚本的 `$arg/$setResult/$setDisplay`，也不使用 `async/await`。

普通页面、图片和页面脚本中的 `$fetch` 均按以下顺序合并 Header：
请求显式配置 → 匹配域名的固定规则 → Header 脚本结果。未返回的字段保留，同名字段忽略大小写，后者覆盖前者。
未配置脚本，或返回 `null/undefined/空白字符串/{}` 时沿用固定规则；对象内的空字符串值表示发送空值。
结果必须是字符串值对象；数组、非空字符串、数字值、非法 Header 名称／值及脚本异常会阻止本次请求并显示错误。

例如 [Pixiv 认证](https://arvinsyt.github.io/Pixiv-API/auth) 的两个 Header 应在同一次计算中使用同一时间：

```javascript
if (!$url.startsWith('https://oauth.secure.pixiv.net/') &&
    !$url.startsWith('https://app-api.pixiv.net/')) return null;

const time = $time.format($time.timestamp(), '%Y-%m-%dT%H:%M:%S%:z');
return {
  'X-Client-Time': time,
  'X-Client-Hash': $crypto.md5(
    time + '28c1fdd170a5204386cb1313c7077b34f83e4aaf4aa829ce78c231e05b0bae2c'
  )
};
```

`$var` 沿用现有命名空间和生命周期。页面请求与页面脚本内的 `$fetch` 可读取当前操作的变量、输入和 parent；
图片请求读取站点 global/scope，default/parent 没有页面数据，default 写入仅限本次图片请求。
Header 脚本与返回值校验成功后立即提交变量（即使返回空 Header 对象），后续 HTTP 或页面解析失败也保留已提交的 scope/global。
脚本或 Header 校验失败则回滚本次写入；持久化失败则不发送请求。后续解析和返回的页面 context 可读取成功写入的局部变量。

Header 脚本内部的 `$fetch` **只使用手动配置的 Header/Cookie**：不继承外层 Header、不注入站点固定 Header、
不自动发送存储中的 Cookie，也不再次执行 Header 脚本。即使写了 `withCookies: true`，该内部请求仍不自动携带存储的 Cookie。
需要 Cookie 时可以通过 `$cookieStore` 读取后显式传入 `headers.Cookie` 或 `cookies`。
内部 `$fetch` 仍遵守站点安全模式和域名白名单，响应 Cookie 仅在该 Header 脚本的内存快照内更新。

```javascript
let token = $var.get('token');
if (!token) {
  const response = $fetch('/token', {
    headers: {'X-Client': 'manual'},
    responseType: 'json'
  });
  if (!response) throw new Error('Token request blocked by safe mode');
  token = response.data.token;
  $var.set('token', token, 'scope');
}
return {'Authorization': 'Bearer ' + token};
```

每次 Header 脚本使用独立 JS 上下文；共享状态通过 `$var` 保存。底层自动重定向不额外逐跳执行脚本；
由传输层显式重新发起的请求按该次 URL 重新计算。请求取消或站点关闭后，不再提交仍在计算中的写入或发送外层请求。


## 页面与条目上下文

当前界面的 `idCode` 保存在页面 context 中。列表或画廊内部条目的 `idCode` 保存在各自结果中。解析条目时读取该条目已经产出的字段，回到页面请求时使用页面 context。

以画廊 `G` 中的条目 `A`、`B` 为例，画廊请求和翻页使用 `G`；点击 `B` 后，阅读器的页面 ID 为 `B`；切到 `A` 时，页面 ID 和父片段一起切换。返回画廊后，其 ID 仍为 `G`。

每个加载页的条目关联该页成功返回的 context。加载第二页后点击第一页的条目，导航仍从第一页的 context 派生子页。所选条目没有 ID 时，子页会显式存入 null，之后根据端点配置使用该条目的父片段或报告缺失目标。

## 验证入口

```bash
cargo test --locked --manifest-path rust/Cargo.toml --lib
cargo clippy --locked --manifest-path rust/Cargo.toml --all-targets -- -D warnings
flutter test --no-pub
flutter analyze --no-pub

# Linux: 真实 FRB 回调、Dio 和 Rust $fetch 集成测试（其他平台改为对应动态库）
cargo build --locked --manifest-path rust/Cargo.toml
flutter test --no-pub --dart-define=CATWEB_TEST_RUST_LIBRARY="$PWD/rust/target/debug/librust_lib_catweb.so"
```

变量运行时测试位于 `test/data/site_runtime/variable_runtime_test.dart`，Rust 命名空间和结果读取测试位于 `rust/src/parser/variable_tests.rs`。解析器的其他字段、词典和格式接口见 [Rust 解析器说明](../../rust/README.md)。
