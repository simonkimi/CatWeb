# CatWeb JS 站点规则设计决策

更新于 2026-12-21 · 阶段 6 图片仓库与三站离线验证 · 已整理至 Q315

**开发顺序**　先完成 JS 站点规则的全部功能和验收，从第 15 节的 EH 端到端原型开始。最后再为常规站点提供声明式 JSON 兜底方案。JSON 解释器、配置编辑器和 JSON 专属的导入、更新及验收都放在最后阶段。

**当前进度**　第 1 节确定声明式 JSON 和脚本规则共用 JS 运行环境，元数据统一遵循第 12 节。第 6 节说明 Reader 如何独立加载图片序列，以及从列表进入时如何显式传入已有分页。第 7 节说明后台如何从第一页收集图片地址。第 15 节的[阶段 1 本地原型](CatWeb_JS站点规则阶段1实施结果.md)已贯通，[阶段 2 本地验收](CatWeb_JS站点规则阶段2验收报告.md)已通过。[阶段 3 运行时选型与验收](CatWeb_JS站点规则阶段3运行时选型与验收报告.md)选定 Boa 0.22.0。[阶段 4 宿主验收](CatWeb_JS站点规则阶段4宿主网络与安装隔离验收报告.md)已完成，域名权限以 Q175、Q178、Q179 的主机匹配规则为准。[阶段 5 独立前台](CatWeb_JS站点规则阶段5前台SDK与原生页面验收报告.md)在 macOS 验证完整 EH。第 16 节汇总决策变更。Q186、Q187 继续暂缓。

**阶段 5 范围**　Flutter 通过独立入口使用原生控件，主应用保留现有 Parser。站点设置与本地显示偏好按安装分开保存，设置重载时重新读取登录状态并重建首个可见入口。Cookie 管理只切换本地样本会话。Reader 先支持单页左右翻页、竖向连续、缩放、默认／高清／原图及切章重建，双页后续补齐。阶段 7 接入正式登录。

**阶段 6 范围**　新 JS 站点采用方案 C。Dart 持有可见图片和相邻预加载的展示引用，Rust 持有安装级图片仓库、传输与离线任务。独立入口只提供测试控制和离线翻页。旧 Parser 与旧站点的 Dio 链路沿用原实现。详见[阶段 6 报告](CatWeb_JS站点规则阶段6图片资源与离线缓存验收报告.md)。

**阶段 0 实测补充（2026-12-18）**　[调研结果](CatWeb_JS站点规则阶段0调研结果.md)与 [TS 原型工程](rules/phase0/README.md)已提供三站静态规则、自动公开类型生成、Language Service 和构建验证。普通声明生成与 `.public.d.ts` 均不足以隔离同名源码，原型改用 `.public.ts`；裸回调中未填完的 params 不能完整补全，暂用显式返回类型／satisfies。阶段 0 当时未覆盖运行时隔离及端到端验收，字段仍以未来正式 SDK 为准。

这份文档记录已经确认的产品行为与 SDK 约定。原始[竞品调研与架构草案](CatWeb_规则架构调研与设计方案.md)保留调研依据。两份文档有出入时，按这里记录的后续决定理解。讨论中有重复题号，以主题和最后一次明确答复为准。示例展示调用关系，字段拼写、类型声明和编译器细节以未来 SDK 为准。

## 1. 作者与宿主各自负责什么（Q1–Q23、Q24–Q43）

作者可以用固定的 JSON 配置常规站点，也可以用 TypeScript 编写站点逻辑。Flutter 提供固定的原生列表、画廊、阅读器和交互控件。脚本规则允许自定义页面实例、数据来源、跳转和写操作。第一版不开放自由布局、模板、CSS 或任意组件树。新规则格式不兼容旧规则。用户数据库迁移是独立问题，尚未确定。

- **默认托管。** 普通站点给出 URL、提取数据的函数和跳转目标即可。宿主管理首次加载、分页、追加、刷新、取消、重试与加载状态。作者可自定义请求构造或单次取数逻辑。
- **创作与发布。** 脚本规则以 TS 为主，提供类型推导、编辑器补全、示例与面向 AI 的接口说明。允许多文件开发，构建为单个 `.site.js`，运行时执行标准 JS。宿主通过 `catweb` 模块提供 API。声明式规则直接保存、分享和发布 JSON 文件。
- **脚本页面组织。** `site.ts` 定义站点。`*.list.ts`、`*.gallery.ts`、`*.reader.ts` 使用类似 Vue 3 `<script setup>` 的文件顶层写法。构建工具把页面主体包装为每个实例独立执行的 `setup`，普通 TS 模块按站点运行环境共享。作者显式导出页面对象，其他页面导入后直接引用。SDK 导入和页面参数类型见第 14 节。
- **数据和事件分开。** `defineList`、`defineGallery` 和 `defineReader` 提供响应式 `page`、`config` 和独立的 `on` 事件接口。界面数据不携带函数。闭包、私有状态和事件处理留在 JS，原生层接收展示数据与变更。保留 `ref`、`reactive`、`computed`、`watch` 的使用习惯。普通数组可直接修改，托管分页集合只通过原始 Map 修改。SDK 批量提交变化，优先优化长列表追加和局部修改。
- **原生交互。** 作者用普通函数封装业务，按需注册 `useAction` 并用 `onTap` 绑定逻辑。无需全局 Action 注册表。异步按钮默认显示加载状态、防重复点击，异常后恢复，作者可自行处理错误。多步交互可以等待原生弹窗。原生提示与弹窗接口见第 2 节。
- **静态声明。** 宿主从 JSON 的 `meta` 或脚本文件头读取同一套元数据、更新地址和权限申请。导入前静态校验，用户确认后授予所需能力。运行时 `meta` 只读。宿主在访问资源时执行授权限制，新增权限需重新确认。

### 声明式 JSON 规则（Q301–Q315）

**最后阶段实施。** Q301–Q315 保留为 JSON 兜底方案的设计依据。以下配置和示例在 JS 功能完成后实施，JSON 支持不作为 JS 阶段的验收条件。

**格式与兼容性（Q301、Q308）。** 新版 JSON 顶层保留独立的 `schemaVersion`，从整数 `1` 重新开始。顶层 `meta` 与第 12 节的 `defineMeta` 参数使用相同的字段、类型和校验规则，更新地址放在 `meta.downloadURL` 和 `meta.updateURL`。导入时按新结构校验，旧文件即使版本号相同也不兼容。宿主不读取旧版 `update` 对象作为回退，也不迁移旧格式。

**页面和解析器（Q305、Q306）。** 保留独立的 `parsers`，页面或数据提供器通过 `parserId` 引用相应的解析器。多个页面可以共享同一份字段提取规则，各自定义请求、查询条件和跳转。JSON 页面类型与 SDK 对齐，限定为 `list`、`gallery`、`reader`。列表可提交搜索，自动补全属于脚本规则的高级能力，JSON 不提供自动补全页面或搜索建议配置。

下面用 EH 首页和收藏页说明解析器复用。示例只展示请求与引用关系，省略元数据、字段选择器和其他站点配置。`pages` 内部的字段拼写为示意。

```json
{
  "schemaVersion": 1,
  "pages": {
    "home": { "type": "list", "url": "/", "parserId": "eh-list" },
    "favorites": { "type": "list", "url": "/favorites.php", "parserId": "eh-list" }
  },
  "parsers": [
    { "id": "eh-list", "kind": "list" }
  ]
}
```

**请求范围（Q307）。** JSON 每个数据提供器最多声明一个请求。列表每次加载一页、画廊每次加载主体，都使用各自的一条请求配置。翻页时可复用同一配置。Reader 的 `list` 和可选的 `image` 各自最多声明一个请求，触发时机沿用第 6 节。JSON 不提供 `additional`、附加 Source 或依赖编排。第 3 节中通过脚本添加数据源的能力仅供脚本规则使用。

**解析器类型（Q309）。** 编辑器按使用位置筛选可选解析器和字段。导入时也检查引用是否存在、类型是否匹配。列表页使用列表解析器，画廊页使用画廊解析器。Reader 自行配置请求时，`list` 使用图片列表解析器，`image` 使用图片详情解析器。图片列表和图片详情是解析器类型，页面类型仍为三种。

**Reader 引用列表配置（Q310）。** Reader 的 `list` 可用 `pageId` 指向已有列表页。内置解释器只展开该页的请求、分页和列表解析配置，沿用原列表解析器。此时无需再指定图片列表解析器。列表页的跳转目标不随引用展开，因此列表可直接打开引用它的 Reader。列表条目应提供可直接阅读的图片地址，或提供给 `image` 取得图片所需的数据。

下面用 Safebooru 说明配置引用。示例省略了选择器和站点元数据，字段拼写为示意。

```json
{
  "schemaVersion": 1,
  "http": { "baseURL": "https://safebooru.org/" },
  "pages": {
    "home": {
      "type": "list",
      "url": "/index.php",
      "query": { "page": "dapi", "s": "post", "q": "index", "pid": "{cursor}", "limit": 50, "tags": "{search?}" },
      "pagination": { "type": "fixed", "start": 0, "step": 1, "pageSize": 50 },
      "parserId": "posts",
      "target": { "page": "reader", "passPages": true }
    },
    "reader": { "type": "reader", "list": { "pageId": "home" } }
  },
  "parsers": [{ "id": "posts", "kind": "list" }]
}
```

`pageId` 决定 Reader 如何独立取数，`passPages` 决定跳转时是否复制前台已有分页。二者相互独立。Reader 后续自行翻页，后台缓存直接按引用展开后的配置从第一页开始，无需创建列表实例。具体流程见第 6、7 节。

**全站 HTTP 设置（Q311）。** 基础地址使用 `http.baseURL`，默认请求头使用 `http.headers`，图片请求头使用 `http.image.headers`。内置解释器将其映射到第 8 节的 `http.configure()`。访问权限仍由 `meta.connect` 声明，示例中的站点也需要声明 `safebooru.org` 及所用图片域名。

**跨页数据（Q312、Q313）。** JSON 规则在上级页面解析时提取条目 ID 和作者显式声明的额外字段。目标页直接使用这些结构化值。取消将父页 HTML、XML 或 JSON 原始片段交给子页再次解析的机制。EH 列表提取作品 `id` 和 `token`，画廊据此构造自己的请求。Safebooru 列表直接从每个 `post` 提取预览、阅读和原图地址，Reader 无需重新解析父页 XML。第 6 节的 `passPages` 仍可传递已解析的分页副本。

**请求插值（Q314）。** JSON 与脚本规则共用 `{name}` 和 `{name?}`，分别表示必填和可选参数。下面的画廊请求需要 `id` 和 `token`。列表请求的 `cursor` 由宿主提供，缺少搜索词时省略整个 `tags` 查询参数。数值 `0` 仍保留。JSON 不支持旧版变量作用域、跨页变量写入、默认值运算符或表达式求值。

```json
{
  "url": "/g/{id}/{token}/"
}
```

```json
{
  "url": "/index.php",
  "query": { "pid": "{cursor}", "tags": "{search?}" }
}
```

**选择器（Q315）。** 每个字段使用显式选择器对象。编辑器生成完整配置，不提供字符串简写。查询支持 CSS、XPath 和 JSONPath，可提取文本或属性，也可配置正则、替换和默认值。选择器的字段默认值只用于取值阶段。下面展示标题和封面两个字段。

```json
{
  "title": {
    "queryType": "css",
    "selector": ".title",
    "function": "text"
  },
  "cover": {
    "queryType": "css",
    "selector": "img",
    "function": "attribute",
    "parameter": "src"
  }
}
```

**能力范围（Q302）。** JSON 只接受固定的声明式配置。选择器、正则、替换和字段回退等由内置逻辑处理。不得在 JSON 中嵌入作者提供的字段脚本、结果后处理脚本、整页脚本、网络处理脚本、自定义 Action 脚本或图片转换脚本。遇到这类配置时，导入校验应指出不支持的字段，拒绝执行。需要自定义逻辑的站点使用脚本规则。

**执行流程（Q303）。** 宿主静态校验 JSON 的结构、元数据和权限。用户确认安装后，运行时把解析得到的对象作为数据交给随应用发布的 JS 解释器。解释器将页面、请求和选择器配置映射为 SDK 的站点及页面定义。两种格式共用页面生命周期、网络与授权、解析能力、分页、Reader、离线缓存和 Flutter 控件。解释器不把配置文本拼成 JS 代码执行。

**交付形式（Q304）。** JSON 规则在编辑、保存、分享、更新时保持 JSON 格式。应用不提供将 JSON 导出为 JS 或 TS 源码的功能。应用内置的解释器随 CatWeb 发布，不打包进规则文件。

**验收场景。** 同一访问域名在 JSON `meta.connect` 与脚本 `defineMeta` 中产生相同的授权提示。导入旧版规则或含字段脚本的 JSON 时，在运行前报告格式问题。合法 JSON 站点的列表使用宿主分页，分享时得到原生 JSON 规则文件。修改共享列表解析器后，首页和收藏页都使用新的提取规则，仍分别请求各自的 URL。JSON 中声明自动补全或附加请求时，导入校验指出不支持的配置。

**引用校验。** 将 Safebooru 示例的 `pageId` 改为不存在的页面或画廊页，导入时报告引用位置和预期的列表页类型。将 `home.parserId` 指向图片详情解析器时也要报告类型不匹配。恢复有效引用后，离线缓存应能在没有前台列表实例时取得首批图片。

**跨页与取值验收。** 两个 EH 条目各自带有 `id` 和 `token`。点击第二项后，画廊请求使用第二项的两个值。Safebooru 首次无搜索词时请求包含 `pid=0` 且省略 `tags`。解析 `<img src="cover.jpg">` 时，示例封面选择器取到 `src` 的值。

### 数据传递（Q296–Q298）

所有传递的数据都必须能序列化，并能在接收端还原出所需的值。这个约定适用于所有页面类型和宿主接口，包括导航参数、查询条件、`initial`、临时业务数据、解析结果、条目及其 `context`、分页数据、事件参数、界面增量、后台任务和图片转换上下文。

**普通业务数据（Q297）。** 作者传递的普通业务值与第 13 节 `storage` 使用同一套 JSON 类型。数值必须有限，对象限普通对象，键为字符串。数组元素和对象字段也遵循这一约定，不能循环引用。

```ts
type Data =
  | string
  | number
  | boolean
  | null
  | Data[]
  | { [key: string]: Data }
```

宿主提供的分页 Map、网络二进制数据等特殊类型由 SDK 按对应接口单独处理。把任意 JS Map 放进业务 `context` 时仍须先转成符合 `Data` 的值。

作者可以在当前 JS 环境中使用闭包、函数、响应式对象和 DOM 节点。传递时提取业务值，函数、订阅、运行中的页面实例和仅在本次运行有效的句柄不随数据传递。例如从节点读取链接后传递 URL。导航声明可以引用页面定义，跨环境只需传递能定位该定义的标识和参数。页面代码由接收方在自己的运行环境中加载。

分页加载器仍使用第 4 节的响应式 Map。交接时保留逻辑页码、各页条目和空页，接收方据此创建独立的 Map。界面增量仍只传递变更所需的数据。可序列化是对传递内容的要求，具体编码由各接口决定。

**传递时校验（Q298）。** JS 局部赋值不触发检查。实际传递业务数据时，如果遇到 `undefined`、`BigInt`、非有限数值、函数、DOM 节点或循环引用等不支持的值，SDK 立即拒绝本次传递并报告具体字段路径和类型，遇到循环引用时指出循环所在的路径。不得静默删字段、改成 `null` 或自动转成字符串。可选业务字段缺省时直接省略该键，显式传入 `null` 仍表示一个值。 第 4 节的查询参数在传递前由请求构造器处理。第 9 节的 `xpathNumber()` 可在 JS 中返回 `undefined`，作者组装业务数据时应省略对应字段。

**验收示例。** 假设 `node` 是已找到的 DOM 元素，作者在 JS 中可用它查询内容。若提交的列表解析结果中 `page.items[0].context.node` 仍为该元素，错误应指出 `page.items[0].context.node` 和 DOM 元素类型。改为传递 `{ url: node.url('href') }` 后，链接字符串可以正常传递。

## 2. 页面、刷新与状态（Q12–Q23、Q31–Q36、Q51–Q54、Q105–Q106、Q112、Q191–Q197）

同一页面可以同时打开多个实例，局部变量、闭包、事件和订阅各自独立。进入页面时先用显式传入的 `initial` 预渲染，再运行本次加载。打开子页后，父页可以继续留在导航栈里。第一版不做等待子页回传结果或重启后恢复整套前台页面栈。

| 操作 | 页面脚本 | 展示内容 `page` | 导航配置 `config` |
| --- | --- | --- | --- |
| 初次打开 | 创建实例，执行 setup 和首轮加载 | 先展示 initial，各请求完成即更新 | 从声明初始化 |
| 提交新搜索、分类、筛选或排序 | 销毁旧实例，重新执行 setup | 清空，从第一页开始 | 重新初始化 |
| 下拉刷新 | 销毁旧实例，重新执行 setup | 请求前清空，不重放 initial | 重新初始化 |
| 保存设置或替换规则 | 销毁本站前台 JS 环境，重开默认入口 | 从首页重新加载 | 按新配置初始化 |
| 加载前后页 | 保留实例 | 按页组合 | 保留，可显式更新 |
| 打开子页，父页仍在栈中 | 父页执行 onHide，原请求继续 | 可继续更新 | 保留 |
| 返回父页 | 执行 onShow，不自动重发 | 展示最新内容和原滚动位置 | 保留 |
| 页面退出并销毁 | 取消该实例的请求 | 释放 | 释放 |
| 切换站点 | 销毁原站点前台运行环境 | 释放 | 释放 |

**预渲染（Q229）。** `initial` 直接初始化 `page`。之后按普通 JS 赋值处理。只更新标题时原封面仍在，赋值 `cover: null` 时不显示封面。请求失败不回滚此前的修改。

**重建（Q227、Q232、Q239）。** 刷新保留导航参数和已提交的搜索词、分类、筛选、排序。提交新条件使用同样的重建流程，带入新条件。清空旧数据、滚动位置、分页游标和临时状态，失败也不恢复旧内容。动态配置回到声明默认值，作者可用普通模块变量保留收藏夹名称。编辑输入框或尚未确认筛选时无需重建。分类标题改变时按稳定的 `value` 保持选中项，避免重复请求。

**隐藏与销毁（Q230、Q240、Q244、Q267，以 Q278 为准）。** 页面生命周期包括 `onLoad`、`onShow`、`onHide`、`onDispose`。请求跟随页面实例存活。A 打开 B，A 仍在栈中时，A 的 JS、网络、解析和响应式更新继续运行，A 的加载结果仍归 A 所有。隐藏使旧交互失效，隐藏期间不显示该页的弹窗和 Toast，不允许主动跳转。回到 A 不补发交互。父页首次加载也遵守这一规则，切到 B 不会产生“请求已被取消”提示。

页面退出或重建时执行 `onDispose`，取消关联请求，释放回调和响应式订阅。宿主核对实例及操作身份，丢弃迟到结果和事件，拒绝失效操作后续发起的网络请求、页面提交、弹窗及导航。即使作者捕获取消异常，宿主仍执行上述检查。宿主不强制中断任意 JS 局部计算，也无法回滚模块变量修改、已发出的写请求或已提交的持久化写入。

| 状态位置 | 存活范围 |
| --- | --- |
| 页面文件中的变量、ref、闭包 | 本次 setup |
| 普通模块顶层变量与响应式状态 | 当前站点的当前 JS 运行环境 |
| `storage` | 按本地安装隔离，异步持久化，跨会话保留。接口和并发行为见第 13 节 |
| Cookie | Rust 按站点管理并持久化，图片请求和 WebView 登录共用这份会话，见第 8 节 |

### 原生提示与弹窗（Q191–Q197）

**交互入口（Q194）。** 只有用户主动触发的事件及其后续异步流程可以调用 `alert`、`confirm`、`prompt` 和 `select`。同一事件可以等待网络请求、调用普通辅助函数并连续发起多次交互。

| 执行位置 | 前台轻提示 | 交互弹窗 |
| --- | --- | --- |
| 用户点击触发的 `onTap`、`useAction` 回调，用户主动提交评论 | 允许 | 允许 |
| `setup`、`onLoad`、`onShow`、自动加载下一页 | 允许 | 禁止 |
| `parse`、`watch`、HTTP 拦截器 | 允许 | 禁止 |

即使请求来自用户点击，HTTP 拦截器和解析回调仍按各自的执行位置判断。控制权回到原点击回调后可以继续弹窗。前后台的 `onLoad` 都只允许 `ui.toast` 这类无需用户响应的轻提示，调用辅助函数或经过 `await` 也不会改变限制。后台按第 7 节忽略轻提示。

**违规调用（Q195）。** 在禁止交互的执行位置调用弹窗 API 时，SDK 立即抛出异常，错误信息指出调用的 API 和所在位置。例如在 `onLoad` 中调用 `ui.select()` 时，错误信息为 `ui.select() cannot be called during onLoad`。前后台均在显示弹窗或等待输入前完成这项检查。开发与正式运行时行为一致。下表中的取消值仅适用于允许发起的交互。

Flutter 提供固定原生控件。简单提示可直接传字符串，需要标题、占位文案或选项时使用配置对象。

| 调用示例 | 正常完成 | 用户取消或关闭 |
| --- | --- | --- |
| `ui.toast('收藏成功')` | 立即返回，无需等待 | 无需响应 |
| `await ui.alert('登录已失效')` | `void` | `void` |
| `await ui.confirm('确定删除收藏吗？')` | `true` | `false` |
| `await ui.prompt({ title: '新建收藏夹', placeholder: '请输入名称' })` | 输入的字符串，包括空字符串 | `null` |
| `await ui.select({ title: '选择收藏夹', options })` | 选中项的原始 `value`，由 TS 推导类型 | `null` |

例如用户点击 EH 的收藏按钮后，脚本在点击回调中等待选择。收藏夹 ID 为 `0` 时仍应提交。

```ts
async function favorite() {
  const folders = await api.getFolders()
  const folderId = await ui.select({
    title: '选择收藏夹',
    options: folders.map(f => ({ label: f.name, value: f.id })),
  })
  if (folderId === null) return
  if (!(await ui.confirm('确定收藏到这个文件夹吗？'))) return
  await api.favorite(id, folderId)
  ui.toast('收藏成功')
}
```

**页面销毁。** 弹窗归发起交互的页面实例所有。用户主动取消时，等待中的调用按上表正常返回。若页面在等待期间销毁，宿主关闭弹窗，以 SDK 内部取消异常结束等待并静默处理，丢弃迟到的选择结果。上例中若页面在选择或确认期间销毁，正常执行路径会在相应的 `await` 处中止，不再提交收藏。已发出的写操作仍遵循本节的销毁规则。

**页面暂时隐藏（Q196）。** 页面被其他页面覆盖时，宿主关闭该页面正在显示的弹窗，取消排队中的弹窗，并使此前发起的交互失效。沿用页面销毁时的内部取消异常，保留原页面实例和其他状态。即使用户后来返回该页面，旧操作也不能再弹窗或主动跳转（Q230、Q278）。

**并发弹窗（Q197）。** 宿主按收到弹窗请求的顺序排队，同一时间只显示一个。出队前再次检查所属页面实例是否仍然可见、发起交互的操作是否仍然有效。失效的请求按取消异常处理，继续检查下一项。

**验收场景。** 用户点击收藏后，脚本开始请求收藏夹列表。用户进入阅读器，随后返回画廊，此时列表才返回。旧点击流程请求打开选择器时，宿主静默取消这次交互，保留画廊原有的滚动位置。用户再次点击收藏时可以正常选择文件夹。

## 3. Source 数据源（Q44–Q62、Q66–Q67）

每页有主加载 `main`，可以用 `source(...)` 增加单次请求。附加 Source 可用于评论、标签、章节、作者等数据。分页归宿主的列表或图片加载器管理，见第 4 节。

| 解析结果顶层字段 | 语义 | 示例 |
| --- | --- | --- |
| `page` | 本次取得的页面字段或交给宿主的单页数据 | 标题、评论、`items`、`pagination` |
| `config` | 导航页面的展示配置变更 | 标题、分类、筛选项、搜索提示、布局偏好 |
| `context` | 本次解析的 JS 私有业务数据 | 作者 ID、章节参数、分类映射 |

三个字段均可省略。分页解析结果里的 `page.items` 和 `page.pagination` 是输入数据，宿主用它们更新对应页和游标。作者无法通过页面实例取得渲染用的展平数组。`config` 只开放原生界面允许改变的属性，权限与客户端配置由宿主管理。

`parse(data, request)` 可同步返回或返回 Promise。第二参数提供只读的 `params`、`query`、`page`、`isFirst`、`cursor`、`signal` 和 `response`。作者可等待词典查询、存储读写，也可以直接修改响应式状态。推荐让 `parse` 专注解析，分页时它可能反复执行。依赖请求优先用 `source.after`，SDK 不禁止在解析期间发起网络请求（Q225、Q251、Q257）。

```ts
// album.gallery.ts · 示意站点，辅助函数由作者提供
import { defineGallery } from 'catweb'
import { parseComments, parseAuthor } from './parser'

const gallery = defineGallery({
  url: '/album/{id}',
  async parse(res: AlbumResponse) {
    return {
      page: { title: res.name, cover: res.cover },
      context: { authorId: res.authorId },
    }
  },
})
const { main, source, on } = gallery

const comments = source({
  url: '/comments/{id}',
  parse: res => ({ page: { comments: { items: parseComments(res) } } }),
})

source.after(main, ({ context }) => {
  if (context.authorId == null) return null
  return {
    url: '/author',
    query: { id: context.authorId },
    parse: res => ({ page: { uploader: parseAuthor(res) } }),
  }
})

export default gallery
```

### 加载与单上游依赖（Q228、Q234–Q236、Q251、Q258、Q260、Q265–Q268）

- `main` 控制页面主体的加载和错误状态。附加请求默认并发，先完成就先展示，失败不阻塞主体。必须一起取得的数据由作者用 `Promise.all()` 组合。取消 `required`、必需依赖链、首屏暂存和手动 `ready()`，Q228 的组合检查随之取消。
- `source.after(main, factory)` 在本页面实例内只等待单个上游首次成功解析，传入该次结果快照。首次失败后重试成功才触发，返回 `null` 就跳过。上游翻页、再次 `load()` 都不重复触发。整页重建后重新计算。取消多上游数组、`afterEach` 和依赖链刷新传播。
- `immediate: false` 可延迟首次加载。`load()` 每次显式调用都重新请求。要单独重载评论，作者可先清空评论字段，再调用 `comments.load()`。只有整页提供刷新，不提供单个 Source 的 `refresh()`。
- 单次 Source 公开 `loading`、`error`、最近一次成功解析的 `context` 和 `load()`。删除公开的 `status`、`retry()`、`cancel()`。宿主负责取消和原生失败重试，作者可重新调用加载方法。`loadMore()`、`hasMore`、逻辑页码 `page` 和 `pages` 只属于具备分页能力的加载器。

### 赋值与响应式更新（Q225、Q226、Q237、Q238、Q242）

解析成功并校验实例有效后应用返回值。普通字段按 `Object.assign(page, result.page)` 和 `Object.assign(config, result.config)` 浅赋值。未提供的字段保持原值，显式提供的值按 JS 语义覆盖，嵌套对象整体替换。多个请求写同一字段时按实际赋值顺序生效，不维护声明优先级。需要固定先后关系时用 `after` 或普通异步代码控制。

`context` 只保留最近一次成功结果。条目需要的私有数据写入 `item.context`。取消逐页上下文、`getContext(page)` 和事件自动注入的分页上下文。

修改响应式状态后自动更新界面。SDK 合并同一轮同步修改，只发送发生变化的内容。遇到 `await` 时之前的修改可以先显示，随后抛错也不回滚。作者希望一起显示时先用局部变量准备数据，再同步赋值。无需手动提交，具体调度时机由原型验证。

## 4. 分页与请求参数（Q37–Q38、Q55–Q67）

| 模式 | 请求如何推进 | 典型场景 |
| --- | --- | --- |
| 省略 | 单次请求 | JM 专辑详情 |
| `fixed` | `start + (page - 1) * step`，默认起点 1、步长 1 | Safebooru、JM 列表、EH 查看器预览 |
| `nextUrl` | 使用响应提取的下一页链接，相对地址以本次最终 URL 为基准 | EH 列表 |
| `cursor` | 将响应给出的不透明游标传入下一次请求 | 返回 nextCursor 的 API |

逻辑 `{page}` 从 1 开始，`{cursor}` 表示请求实际使用的值。参数可在路径、查询参数或 POST 请求体中使用。支持可选参数与 JS 函数构造。固定分页直接读取 `totalPages`，或由作者明确提供 `totalCount` 和 `pageSize` 计算总页数。信息不足按未知总页数处理。取消从首页自动学习容量，过滤后的条目数也不用于推算步长（Q264）。

**可选查询参数（Q299、Q314）。** JSON 请求可用 `{search?}` 等可选占位符，缺少值时省略相应查询参数。 构造请求时，允许在 `query` 中用 `undefined` 表示省略该参数。请求构造器在 JS 端移除这些键，再将请求交给宿主。`0`、`false` 和空字符串都保留。例如 `{ pid: undefined, favcat: 0, enabled: false, q: '' }` 生成 `favcat=0&enabled=false&q=`。普通业务数据仍按第 1 节校验。

| 场景 | 参数 | start | step | pageSize | 前三次请求 |
| --- | --- | ---: | ---: | --- | --- |
| Safebooru DAPI | pid | 0 | 1 | 50 | 0、1、2 |
| EH 查看器预览 | p | 0 | 1 | 可直接提供总页数 | 0、1、2 |
| JM 列表 | page | 1 | 1 | 80 | 1、2、3 |
| 假设的偏移接口 | pid | 0 | 42 | 42 | 省略、42、84 |

```ts
// 偏移接口用请求函数省略首页参数
pagination: { type: 'fixed', start: 0, step: 42, pageSize: 42 },
query: ({ isFirst, cursor }) => ({ pid: isFirst ? undefined : cursor }),
```

固定分页支持直接跳页和双向加载，向前插入时维持视觉位置。URL 和游标分页根据服务端提供的前后页信息决定可用方向。SDK 自动处理重复触发、各页重试及加载状态。

### 分页数据的所有权（Q252、Q256、Q261–Q263、Q268、Q270、Q271）

只有宿主管理的列表和图片序列支持分页。删除通用 `collection` 绑定。Gallery、章节、画廊评论和普通附加 Source 均为单次加载。逐图评论归对应图片。

宿主按逻辑页码保存响应式 `Map<number, Item[]>`，重取成功只替换对应页。宿主按页码升序展平供渲染，作者只操作原始 Map，页面实例不暴露展平后的 `items`，也不提供其只读副本。宿主不反向推断作者操作的意图或自动修正总数、游标。

```ts
// main 为列表分页加载器
main.pages.get(2)![0].favorite = true
main.pages.get(2)!.splice(2, 1)
main.pages.set(2, newItems)
```

条目事件提供 `item` 和所属逻辑页码 `page`，可通过页码定位 Map 中的原始数组。事件中的条目引用对应原始对象。原生展示所需的条目标识见第 5 节。

### 空页与结束条件（Q253–Q255）

| 模式 | 解析得到 `[]` |
| --- | --- |
| `cursor` 或 `nextUrl`（含 EH 列表） | 直接结束，即使响应仍给出下一游标或链接 |
| `fixed`，未知总页数 | 结束分页 |
| `fixed`，已知总页数 | 将本页保存为 `[]`，自动请求下一页，直到有数据或到达末页 |

保留重复游标检测。已知总页数时无需额外的连续空页计数。已加载的其他页保持不变。例如前两页为 `[A,B]`、`[C,D]`，第 3 页为空且共有 4 页，宿主自动加载第 4 页 `[F]`，显示 `[A,B,C,D,F]`。重取第 2 页得到 `[E]` 后显示 `[A,B,E,F]`。

## 5. 入口、列表与跳转（Q68–Q79、Q83、Q198）

**脚本主动跳转（Q198）。** 打开列表、画廊或调用 `ui.search()` 时沿用第 2 节的用户触发限制。点击上传者、Badge 或按钮后可以直接跳转，也可以等待请求完成后再跳转。`setup`、`onLoad`、`parse`、HTTP 拦截器等自动执行的代码不得主动跳转，违规时按 Q195 立即抛出异常。用户点击原生控件后，宿主按 `target` 导航。若目标是画廊，导航到达画廊即结束。进入阅读器需要用户在画廊中另行触发阅读操作，见第 6 节。

`site.ts` 通过 `defineSite({ entries, search })` 组织导航。入口可引用同一页面并显式传入不同参数。首次加载站点时按当时的登录状态确定入口，本次前台运行期间不做响应式重算（Q233、Q241）。导航样式和可用页面类型由宿主决定。

- **搜索。** 支持当前列表搜索和独立搜索页面。`ui.search()` 默认使用全站搜索入口，列表可声明自己的搜索行为。仅脚本规则支持自动补全。建议列表属于搜索控件，复用 Source 的请求与解析能力，也可调用本地词典函数。宿主处理防抖、请求取消和过期结果。
- **筛选。** 原生控件包括单选、多选、开关、文本、数字和范围。Flutter 管理默认值、编辑、重置和确认。JS 可以将选择转换为站点所需的查询参数，例如 EH 分类位掩码。
- **布局。** 支持网格、瀑布流和图文列表。站点指定默认布局及比例，用户可覆盖。列数、间距和平台适配交给 Flutter。
- **条目（Q224）。** 保留业务 `id` 和展示 `key`，默认使用 `idcode` 识别条目。业务 ID 可以重复。作者可显式指定稳定的 `key` 关联点击和增量更新。点击校验所属实例与条目，已删除条目的迟到事件丢弃。可附带独立的 `item.context`。文本接受字符串或 `{ raw, display }`，图片接受 URL 或包含尺寸、缓存标识等信息的对象，SDK 负责规范化。
- **点击。** 普通 `target: Gallery` 仅传 `params.id`。其他参数、`initial` 和临时业务数据必须显式提供。`on.items.tap` 可以完全接管跳转。第一版不提供继续默认跳转的 `open()` 事件回调或自定义长按菜单。
- **字段差异。** Uploader 支持点击。Tag 只有文本和可选颜色，无分类和点击。Badge 支持分类、原文与译名、颜色、业务上下文和点击。按 Q83 的后续答复，列表与画廊采用一致的 Tag 和 Badge 区分。

```ts
// 普通跳转可以只写 target: Gallery。预览和额外参数按需映射。
target: item => ({
  page: Gallery,
  params: { id: item.id, category: item.context.category },
  initial: { title: item.title, cover: item.cover, uploader: item.uploader },
})
```

### EH 收藏夹用一次请求更新列表和分类

[现有 EH 规则](lib/data/demo_sites/ehentai_debug_definition.dart)从同一份 HTML 提取条目、下一页 URL 和十个收藏夹名称。保留「全部」以及编号 0–9。请求全部时省略 `favcat`，编号 0 必须正常传递。下例沿用旧规则的位置索引，缺少名称时不移动后续编号。缺失整组信息的响应省略 `config`。

```ts
import { defineList } from 'catweb'
import Gallery from './eh.gallery'
import { parseItems } from './parser'

const fallback = Array.from({ length: 10 }, (_, i) => ({
  title: 'Favourite ' + i, value: String(i),
}))

export default defineList({
  url: '/favorites.php',
  query: { favcat: '{tab?}' },
  target: item => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: { title: item.title, cover: item.cover },
  }),
  pagination: 'nextUrl',
  config: { title: '收藏', tabs: [{ title: '全部' }, ...fallback] },
  parse(doc) {
    const names = fallback.map((_, i) =>
      doc.querySelector('.ido .nosel .fp:nth-child(' + (i + 1) + ') .i')
        ?.getAttribute('title')?.trim()
    )
    const folders = fallback.map((f, i) => ({
      value: f.value, title: names[i] || f.title,
    }))
    return {
      page: {
        items: parseItems(doc),
        pagination: {
          nextUrl: doc.querySelector('#unext')?.getAttribute('href') ?? null,
        },
      },
      ...(names.some(Boolean)
        ? { config: { tabs: [{ title: '全部' }, ...folders] } }
        : {}),
      context: { folders },
    }
  },
})
```

## 6. 画廊和阅读器（Q80–Q101、Q208–Q214）

### Gallery

- **画廊范围（Q263、Q269、Q270、Q272）。** Gallery 自身不分页。`groups` 更名为 `chapters`，与 `previews` 可同时显示。章节一次取得，作者负责排列顺序。缩略图由画廊展示，EH 仅展示第一页。点击「加载更多」进入 Reader 的预览界面，画廊本身不追加缩略图。
- 可共用 `target: Reader` 或分别指定 `target.chapter`、`target.preview` 和 `target.read`。章节可打开 Reader 或下一层 Gallery。映射额外参数仍须显式声明。
- **画廊入口（Q211）。** 打开画廊后始终停留在画廊，只有用户主动点击「阅读」、章节、可阅读的预览图或缩略图区的「加载更多」时才进入阅读器。即使章节和缩略图都为空、已有阅读目标或只有一本作品，宿主也不自动跳转。规则没有开启自动跳转的选项。
- **单本阅读。** 无需构造虚拟章节。用户点击「阅读」后，宿主可按声明的阅读目标使用作品 ID 打开阅读器。预览支持独立缩略图、带尺寸及偏移坐标的精灵图、完整图片直读和按 ID 进入单图解析。
- 作品元数据含标题、副标题、上传者、封面、语言、评分、上传时间、图片数、简介、Tag 和 Badge。`info` 支持附加文本键值对。受限 HTML 简介优先级较低，保留基础排版及宿主管理的链接，不执行脚本或样式。
- 画廊评论可随主体返回，或通过独立 Source 一次加载。宿主提供评论提交等原生交互。自定义按钮有 `primary` 和 `toolbar` 两个位置，阅读、缓存等原生功能由宿主管理。

### 相关推荐与同页跳转（Q208–Q210、Q212–Q214）

**推荐作品（Q208、Q212）。** 画廊底部的原生推荐区展示 `page.recommendations`，类型为 `ListItem[]`。条目复用列表的数据结构，可随画廊主体一起解析，也可以从独立 Source 加载。即使推荐先返回，评论加载后仍排在推荐区上方。

**展示范围（Q213、Q214）。** 推荐区只展示首批条目，支持点击作品跳转。宿主不为推荐区绑定分页，不提供「加载更多」或「查看全部」入口，滚动到底部也不请求下一页。

**验收场景。** 用户打开一部没有章节和预览图的作品。画廊展示作品信息、评论及底部推荐。即使站点在推荐响应中返回下一页地址，用户滑到底部也只看到首批推荐。点击推荐作品会打开另一个画廊。用户点击「阅读」后才进入对应作品的阅读器。

**当前页面定义（Q209）。** 从 `catweb` 显式导入 `self`，用 `target.recommendation` 指定点击推荐作品时的目标。`self` 指向当前画廊的页面定义。最简单的写法只传被点击条目的 ID。

```ts
// album.gallery.ts
import { self, defineGallery } from 'catweb'
import { toListItem } from './parser'

export default defineGallery({
  url: '/album/{id}',
  target: { recommendation: self },
  parse: res => ({
    page: {
      title: res.title,
      cover: res.cover,
      recommendations: res.related.map(toListItem),
    },
  }),
})
```

第 14 节的参数检查同样适用于 `self`。若目标画廊还要求 `token`，须从推荐条目显式映射该作品的参数。预渲染字段也由作者按需传入。

```ts
target: {
  recommendation: item => ({
    page: self,
    params: { id: item.id, token: item.context.token },
    initial: { title: item.title, cover: item.cover },
  }),
}
```

**重复打开与返回（Q210）。** 每次点击推荐作品都把一个新画廊实例压入导航栈，独立执行 `setup`。即使页面定义、作品 ID 和其余参数全部相同，也不复用或移动栈里的旧实例。

**验收场景。** 用户从 A 的推荐区依次打开 B、C，又从 C 打开 A。此时栈为 A₁ → B → C → A₂。A₂ 独立加载作品信息和首批推荐，A₁ 的滚动位置和已加载的推荐条目保持原状。连续返回三次应依次看到 C、B、A₁。

### Reader

**列表数据提供器与图片数据提供器（Q284、Q289、Q292、Q295）。** 所有阅读器都用 `defineReader` 定义，显式声明自己的 `list` 取得图片序列。删除内置 `imageReader`。列表直读也遵循同一约定，条目已有图片地址时只需声明 `list`。可以一次取得整章，也可以由宿主按页加载。一个条目代表一个阅读位置，列表页码与图片位置分别计算。List 和 Reader 可以从普通 TS 模块导入同一份请求与解析规则，各自持有独立的分页 Map、游标、加载状态和请求。

可选的 `image` 按需取得单个条目的真实图片地址和图片级数据。条目已有可用图片地址时直接使用。补全一张图不会推进列表页码。图片文件由宿主按第 8 节下载。保留统一的 Reader，取消 `single`、`chapter` 模式分类。

**提供器声明。** `list` 和 `image` 复用 URL、请求配置、缓存和解析约定。只有 `list` 使用宿主分页。EH 的 `list` 从画廊页提取缩略图和详情链接，`image` 负责阅读时的详情请求。

```ts
// EH · Reader 自行取得画廊页，画廊实例的同一请求也启用缓存
export default defineReader({
  list: {
    url: '/g/{id}/{token}/',
    query: { p: '{cursor}' },
    pagination: { type: 'fixed', start: 0 },
    cache: 60,
    parse: parsePreviews,
  },
  image: {
    url: item => item.context.url,
    parse: parseImage,
  },
})
```

```ts
// posts.ts · Safebooru 示例，省略辅助函数和类型导入
export const posts = {
  url: '/index.php',
  pagination: { type: 'fixed', start: 0, step: 1, pageSize: 50 },
  query: ({ cursor, query }) => ({
    page: 'dapi', s: 'post', q: 'index', pid: cursor,
    limit: 50, tags: query.keyword || undefined,
  }),
  parse: parsePosts, // 列表条目包含预览图和可直接阅读的图片地址
} as const
```

```ts
// posts.reader.ts
import { defineReader } from 'catweb'
import { posts } from './posts'

export default defineReader({ list: posts })
```

```ts
// home.list.ts
import { defineList } from 'catweb'
import { posts } from './posts'
import Reader from './posts.reader'

export default defineList({
  ...posts,
  target: { page: Reader, passPages: true },
})
```

**列表进入阅读器（Q292、Q293、Q296）。** 跳转方显式声明传递已加载的分页，示例暂用 `passPages: true`。宿主在跳转时按第 1 节的约定一次性传递已加载的逻辑页码和条目副本、分页游标、总数等已知分页信息、已提交的查询条件和点击位置。空页也按原逻辑页码保留。作品等导航参数仍按第 14 节传递。作者保证两端的条目结构与分页规则兼容，宿主不比较提供器是否相同。 JSON 的 `list.pageId` 复用配置时同样遵循此约定，见第 1 节 Q310。

Reader 用这些数据初始化自己的列表，从点击位置开始阅读，已有分页无需重新请求。之后的翻页和图片信息补全只更新 Reader。列表与 Reader 互不回写，不互相调用加载方法。未显式声明时不传分页，Reader 用自己的 `list` 加载。传入分页是一次性的前台优化，独立运行 Reader 无需父页面。

**前台触发时机（Q291）。** 仅在阅读时按需调用 `image`。打开预览、翻预览页或滚动缩略图只使用列表数据。预览与阅读始终使用同一份条目数据，切换外观不复制数据，已补全的图片信息仍可用。

| 站点与入口 | 列表数据提供器 | 图片数据提供器 |
| --- | --- | --- |
| EH · Gallery → Reader | Reader 从画廊页 HTML 按页提取缩略图和每张图的详情链接 | 按相应条目的 `/s/` 链接解析真实图片地址 |
| JM · Gallery → Reader | 章节接口一次返回整章图片，结合模板准备转换上下文 | 直接用列表中的地址，省略额外解析 |
| Safebooru · List → Reader | 两端复用 `posts` 规则，可显式传入已加载分页，后续由 Reader 自行加载 | 直接用条目中的各档画质地址，省略额外解析 |

**EH 的画廊页与画廊实例。** 画廊实例仅展示首批缩略图。点击「加载更多」进入 Reader 预览，点击缩略图按位置进入阅读。Reader 自己的列表数据提供器可以请求同一个画廊页 `/g/{id}/{token}/?p=0`。两端显式设置 `cache` 后，相同键可复用 HTTP 响应，各自解析，分页 Map 和加载器相互独立。作者负责维持位置一致，宿主不补偿自定义起始页导致的偏移。

**预览和阅读（Q273、Q274）。** 两种外观共用一个 Reader 实例和同一份图片序列。切换时保留预览滚动位置和当前图片位置。进入新 Reader 执行一次 setup，切章时重建。

单图请求各自持有结果，邻图预加载不会覆盖当前图片。工具栏 `useAction` 在点击时取得稳定的当前图片快照。支持图片级来源、上传者、时间、评级、评分、标签、徽章、评论和私有上下文。

只保留 `image`、`largerImage`、`rawImage` 三档画质。第一版不做任意画质列表或 `resolveImage`。Reader 级别的 `transform` 函数依据图片尺寸和单图 `context` 返回矩形搬移指令，返回 `null` 表示跳过。Rust 执行像素处理。站点给出阅读方向、显示模式和适配方式的默认值，用户可覆盖。宿主控制预加载与并发，第一版不向脚本开放相关参数。

## 7. 后台缓存与规则更新（Q101–Q112、Q186–Q190）

同一站点的后台任务使用独立于前台的 JS 环境，允许无界面加载 Reader。普通全局变量隔离，持久化存储和站点登录会话由宿主共享。作者看不到 `runtime.mode`。切换站点只销毁原前台环境，后台任务可以继续。

**离线数据来源（Q294、Q296）。** 提交缓存时，宿主向后台传递 Reader 页面定义的标识、导航参数、已提交的查询条件（搜索、分类、筛选、排序）和所选画质。后台根据标识加载规则中的 Reader 定义，独立创建 Reader，从逻辑第一页开始收集完整图片序列，章节阅读按所选章节收集。即使前台从中间页开始阅读，后台也不继承前台的分页 Map、当前游标、JS 对象或闭包，无需创建 List 或 Gallery 实例。

EH 由 Reader 分页取得图片条目并调用 `image` 收集真实地址。JM 直接加载所选章节。Safebooru 由 Reader 自己执行 `posts` 规则，沿用提交时的查询条件遍历所有页。已有 HTTP 响应符合第 8 节的缓存键、时效和会话条件时可复用。地址收集完成后的下载与恢复仍按下表执行。

**后台执行 Reader（Q188）。** 收集图片地址时，后台可以执行完整的 Reader `setup`，包括作者在顶层直接发起并等待的请求。例如先执行 `const info = await api.getChapterInfo(id)`，再把 `info.imageUrl` 传给 `defineReader`。顶层直接调用的其他请求也可能执行。下载清单仍只保存与下载相关的数据。

**暂缓（Q186、Q187）。** 暂不引入 Source 的 `download: true` 标记，也暂不设计为下载自动追溯上游依赖的机制。只请求下载所需数据仍是目标，目前不保证自动跳过评论等附加请求。常规 `source.after` 仍按第 3 节执行。

| 行为 | 第一阶段，收集真实图片地址 | 第二阶段，按完整清单下载 |
| --- | --- | --- |
| 离开阅读器或切换站点 | 继续收集 | 继续下载 |
| 应用退出 | 能拦截主动退出时先提示，退出后收集失败 | 保存进度，可暂停和恢复 |
| 重启 | 不恢复收集过程，回原画廊重新提交 | 从持久化清单和进度恢复 |
| 更新该站点规则 | 收集期间禁止 | 允许，包括暂停期间 |
| 失败 | 重新提交缓存 | 保留成功图片，失败后回原画廊重新提交 |

收集完成后保存图片顺序、真实地址、画质、缓存标识、必要的图片请求配置、可切换镜像的组标识与相对路径、转换器引用信息和转换上下文。无需持久化 JS 堆、闭包或半完成的收集进度。恢复下载时按目标 URL 重新取得 Cookie，并可独立加载转换逻辑。真实地址和镜像的使用顺序见第 8 节。规则更新后若转换器缺失，相关图片下载失败。地址过期在普通网络重试失败后按失败处理，第一版不自动重跑页面刷新地址。系统强制终止可能没有退出提示机会。列表直接看图的缓存从原列表入口重新提交。

**独立转换（Q231、Q245）。** 转换器必须能脱离 Reader 实例独立加载，可引用普通模块的纯计算函数。动态输入通过可序列化的图片 `context` 显式传递。恢复时无需重跑 Reader 的 setup、重新请求章节或恢复闭包。宿主不保留旧脚本，不另设转换器版本、兼容检查或上下文迁移机制。新版转换逻辑与旧上下文不兼容导致的错误图片不在本轮处理范围内。

### 图片仓库与转换产物

转换器在普通 TS 模块中使用具名导出的 `defineImageTransform('稳定 ID', fn)`。Reader 引用该声明。构建器为转换器生成可独立求值的入口，随单文件规则交付。转换器接收尺寸、地址、画质及可序列化上下文，返回矩形数组或 `null`。JS 不接触像素。未转换的图片与动图保留原文件。静态 PNG 和 WebP 无损编码，JPEG 使用质量 100 重新编码，允许少量像素变化。相同格式不保证保留原始元数据。

在线键包含安装、显式缓存键或 URL、实际画质和转换描述。共享下载按存活引用的最高优先级调度，最后一个引用释放才取消。缩略图走 FRB 二进制，阅读大图走文件路径。刷新产生新文件，仍被使用的旧文件延迟清理。在线文件可命中 14 天，离线文件单独复制并按任务保存。清理在线缓存不影响离线文件。进程中断后，未收集完的任务需重新提交，已有清单的任务按页校验并恢复。

### 无界面运行 Reader（Q189、Q190）

收集图片地址时，宿主执行 Reader 的 `setup` 和 `onLoad`，销毁实例时执行 `onDispose`。后台没有页面显示或隐藏过程，因此跳过 `onShow` 和 `onHide`。作者可在 `onLoad` 初始化前后台都需要的数据，在 `onShow` 上报实际阅读记录。

宿主先按第 2、5 节检查调用位置。例如后台 `onLoad` 调用 `ui.confirm()` 或主动跳转时立即抛出异常。若脚本未处理该异常，缓存任务失败并记录原因。下表的交互取消行为仅预留给通过调用位置检查的操作，现有后台生命周期没有用户点击入口。

| 后台脚本发起的操作 | 宿主行为 |
| --- | --- |
| Toast、加载提示、页面跳转 | 忽略，保持用户当前界面不变 |
| 消息弹窗、确认弹窗、输入框、选择器 | 无需等待输入，按第 2 节立即返回关闭或取消结果 |
| 未处理的业务异常 | 将缓存任务标记为失败并记录错误原因 |

**验收场景。** 用户在站点 A 点击缓存时选择原图，提交后切换到站点 B。A 的后台 Reader 使用已选画质收集图片地址。`onLoad` 中的 Toast 被忽略，B 的界面不受影响，任务无需等待用户输入。若脚本抛出未处理的业务异常，任务失败并记录原因。

## 8. 网络、权限、登录与错误处理（Q113–Q138）

**请求按用途分工。** Rust 通过异步 reqwest 获取站点文档与 API 数据，执行脚本请求和解析。同一安装的图片仓库使用 Rust reqwest 下载，管理磁盘缓存与离线任务。Flutter 决定何时申请、调整优先级和释放展示引用，并解码图片。需要图片还原时沿用 Q94、Q99 的转换协议，JS 计算矩形，Rust 搬移像素。

| 场景 | Rust 负责 | Dart / Flutter 负责 |
| --- | --- | --- |
| Source、Action、脚本 `http` | 构造和发送请求、执行拦截器、解析 HTML/XML/JSON、返回展示数据 | 更新原生页面 |
| EH 单图 | 请求 `/s/{id}`，从 HTML 解析各画质地址，下载并缓存 | 选择画质，持有展示引用并显示 |
| JM 整章 | 解析章节与模板，生成图片清单及转换上下文，下载并按需还原图片，缓存最终文件 | 管理当前图片和相邻预加载 |
| 离线缓存 | 独立收集、保存清单和文件，恢复时载入转换器并续传未完成的页 | 提交任务、显示进度和离线文件 |

### 会话、权限与镜像

- **Q119**　站点网络会话独立于 JS 运行环境。前后台共享同一站点的登录状态和网络配置。切换站点可释放前台 JS，后台任务继续持有会话。最后一个使用者释放后可以回收连接。文档与图片共用该安装的 Rust 连接池。
- **Q117、Q123、Q126**　Rust 的 `CookieStore` 按站点持久化 Cookie，负责域名、路径、Secure 和过期检查。前台 JS 退出后登录状态仍可用于后台下载。最后阶段接入 WebView 后，Flutter 将本站登录 Cookie 同步给 Rust。
- **Q118、Q121、Q248、Q249、Q259**　Rust 统一管理镜像组及故障切换。作者通过 `defineMirror` 声明候选地址。静态 meta 列出授权所需的域名等资源。两条请求链路都要检查最终访问地址与每次重定向，镜像切换不得扩大授权。

### 作者调用方式

- **Q114、Q122**　第一版只提供站点默认 `http` 客户端，允许通过 `http.configure(...)` 配置基础地址与拦截器，单次请求可覆盖普通配置。Source 和手动请求复用它。图片使用独立的宿主策略，避免把 API 响应解码器用于图片。
- **Q115**　支持异步 `beforeRequest` 和 `afterResponse`。每个请求有独立的 `context`，响应处理可取回，避免并发请求互相覆盖。
- **Q116**　支持自动识别和指定 `json`、`html`、`xml`、`text`、`bytes`。Source 的 `parse` 首参为处理后的数据，第二参数提供响应信息。HTML/XML 用 Rust DOM 句柄查询。

### 响应缓存（Q269、Q277、Q281–Q283、Q285–Q288）

**显式开启（Q287）。** 文档与 API 请求默认不缓存。`cache` 以秒为单位，省略或为 `0` 时关闭。只提供 `cacheKey` 不会开启缓存。缓存按本地安装隔离，最长保留到本次站点会话结束。图片文件沿用独立的长期磁盘缓存。

```ts
await http.get('/favorites.php')                         // 列表每次请求
await http.get(albumUrl, { cache: 60 })                  // 缓存 60 秒
await http.get(signedUrl, {
  cache: 60 * 10,
  cacheKey: `album:${id}:page:${page}`,
})
```

| 请求 | 开启条件与缓存键 | 有效范围 |
| --- | --- | --- |
| GET | `cache` 大于 0，默认使用请求拦截器处理后的完整 URL，可显式指定 `cacheKey` | 指定秒数内有效，最长到本次站点会话结束 |
| POST 等其他方法 | 同时提供大于 0 的 `cache` 和显式 `cacheKey` | 同 GET |
| 图片文件 | 图片 URL 或自定义缓存键 | 长期磁盘缓存，预览中主动刷新时使对应图片缓存失效 |

**键与拦截器顺序（Q286）。** 先执行 `beforeRequest`，再用显式 `cacheKey` 或拦截器处理后准备发送的完整 URL 查缓存。默认键保留动态参数。作者希望跨时间戳复用响应时，自行构造稳定的键，保留作品、页码等区分内容的参数。宿主只缓存 HTTP 响应。命中后跳过实际发送，每个调用方仍使用自己的请求上下文执行 `afterResponse` 和页面解析。页面主动刷新绕过旧缓存，成功后更新已开启的缓存。

**并发与取消（Q288）。** 仅合并已开启缓存、同一安装且缓存键相同的进行中请求。未开启缓存的调用各自发送。某个页面实例销毁时只取消它自己的等待，最后一个等待者退出时才取消底层请求。按 Q278，页面被覆盖仍然有效。

**验收场景。** EH 画廊与 Reader 同时请求第一页，均设置 `cache: 60` 且键相同。网络层只发送一次，两个调用方各自处理响应。若响应前退出 Reader，画廊仍正常收到结果。有效期内重新打开 Reader 时重新执行响应拦截器和解析，过期后重新请求。普通收藏列表省略 `cache`，相同 URL 的两次并发调用独立发送。

**图片刷新（Q285）。** 用户在图片预览中刷新当前图时，仅使对应的图片文件缓存失效，用已取得的真实 URL 重新下载。保留图片序列和文档响应，不重新请求用于解析地址的页面或接口。例如 EH 刷新时只请求图片文件，不重新访问 `/s/` 详情页。原地址已过期时按普通图片加载失败处理。

### 图片请求与离线恢复（Q123–Q125）

1. **确定地址（Q127）。** 在线看图和离线下载优先请求已解析的真实 URL。只有通过 `cdn.url(path)` 等镜像对象构造的地址才携带镜像组和相对路径，允许失败时换域。普通字符串 URL 固定使用原地址，即使主机恰好属于镜像组也不自动替换。绑定原主机的签名地址应以普通字符串传入。
2. **准备请求。** 宿主合并 `http.configure({ image: { headers } })` 中的站点默认图片头与单图 `headers`。单图同名字段优先。Rust 发送前按当前目标 URL 匹配 Cookie。清单保存请求配置，Cookie 随当前会话取用。
3. **下载与回写。** Rust reqwest 执行图片请求，跳过站点 API 的 JS 请求和响应拦截器。Rust 按每次响应的 URL 处理 `Set-Cookie`，后续文档请求和图片请求共享变更。
4. **切换地址（Q128）。** Rust 根据下表判断是否允许切换并继续下载。镜像切换或重定向后，按新目标重新检查授权、匹配请求头并获取 Cookie。固定地址在普通重试耗尽后按第 7 节的失败流程处理。

```ts
const cdn = defineMirror(['https://img1.example.com', 'https://img2.example.com'])
// 站点设置默认图片请求头，单张图片可以覆盖 Referer
http.configure({
  image: {
    headers: { 'User-Agent': 'Example/1.0', Referer: 'https://example.com/' },
  },
})

const cover = {
  url: cdn.url('/albums/123.jpg'),
  headers: { Referer: 'https://example.com/album/123' },
}
```

**验收场景**

- EH 登录后看图。首版使用现有 Cookie 登录，Rust 请求阅读页取得新 Cookie 后，图片仓库请求匹配的图片地址时能使用最新值。图片响应更新的 Cookie 对下一次 Rust 请求生效。跨域跳转只携带新目标匹配的 Cookie。
- JM 恢复离线下载。重启后先试清单中的真实 URL，允许换域的图片在网络故障时可改用已授权的备用镜像，无需重新请求章节。绑定原主机的签名图片保持原 URL。

### Cookie 权限与镜像故障处理（Q126–Q128）

**使用登录状态与读取 Cookie 分开授权。** `@connect` 指定允许访问的域名。宿主为获准的请求自动携带当前站点中符合目标 URL 的 Cookie。即使脚本没有 `@grant cookies`，也可能以用户身份发起收藏等操作，导入时应明确说明这一点。

脚本直接读写获准域名下的普通 Cookie 需要额外声明 `@grant cookies` 并获得授权。`HttpOnly` 始终由宿主管理，脚本不能读取、修改或删除。请求、响应拦截器和返回给 JS 的请求与响应信息均隐藏原始 `Cookie` 和 `Set-Cookie` 头，避免形成另一条访问路径。图片请求的 Cookie 匹配与更新均由 Rust 内部完成。

**自动换域（Q246、Q248、Q249、Q259）。** 只有通过 `defineMirror` 返回的对象构造的地址参与自动换域。普通字符串 URL 固定使用原地址。作者选择镜像 API 即允许该请求在可切换的故障下重发，包含 POST。宿主不判断业务幂等性。收藏、评论等操作若不能接受重复提交，作者应使用固定地址。

```ts
const api = defineMirror(['https://api1.example.com', 'https://api2.example.com'])
await http.get(api.url('/albums/123'))
```

用实际请求自动探测，首次按声明顺序尝试。成功后本次运行优先使用该地址。遇可切换故障时依次尝试下一个，回到本次起点前停止并报错，每个候选最多尝试一次。例如当前使用 B，顺序为 B → C → A。无额外探测、测速、评分、定时检查或用户手动选择。故障判定沿用下表。

| 结果 | 默认行为 |
| --- | --- |
| DNS 解析失败、连接失败或超时 | 尝试同组已授权的备用镜像 |
| HTTP 502、503、504 | 尝试同组已授权的备用镜像 |
| HTTP 401、403 | 按普通请求失败处理，保留原错误，不切换镜像，不自动处理登录状态 |
| HTTP 404 | 返回资源不存在 |
| HTTP 429 | 遵守限流和服务端指定的等待时间 |
| TLS 证书校验失败 | 终止请求，保持证书校验 |

**验收补充**　相同 CDN 主机上的两个地址同时遇到 503，只有镜像对象生成的地址可切换。固定地址提交评论超时不得自动再次提交。未授予 `cookies` 时，正常登录会话仍然可用，脚本和拦截器读不到原始 Cookie。授予后依然保护 HttpOnly。

### 登录范围与开发顺序（Q129–Q135）

| 阶段 | 确认的范围 |
| --- | --- |
| 第一版 | 沿用现有 Cookie 登录方式。宿主按站点对应的 Cookie 是否存在判断本地登录状态。无需额外账号接口、脚本 `check()` 或账号密码表单。 |
| 后续 | 增加用户清除本站 Cookie 的能力。不提供脚本 `logout()` 钩子。清除本地 Cookie 不保证服务端会话失效。 |
| 最后阶段 | 接入原生 WebView 登录。遇到需要用户完成的 Cloudflare 验证时，提供可见的 WebView 让用户在站点页面内完成验证。 |

**登录条件（Q133）。** 作者在 `defineSite` 中声明 `login.cookies`。Rust 按站点检查所有指定名称的 Cookie 是否存在、未过期且匹配目标站点。全部满足才判定本地已登录。未声明登录条件的站点不显示登录状态。这个判断不要求脚本获得 `@grant cookies`，也不向脚本提供 Cookie 值。

```ts
import { defineSite, loggedIn } from 'catweb'
import Home from './home.list'
import Favorites from './favorites.list'

export default defineSite({
  login: { cookies: ['member_id', 'session_id'] },
  entries: [
    { title: '首页', page: Home },
    ...(loggedIn ? [{ title: '收藏', page: Favorites }] : []),
  ],
})
```

**一次性判断（Q233、Q241，取代 Q134）。** 每次初始化站点前台环境时检查一次登录条件，`loggedIn` 是本次加载的布尔值。取消响应式登录状态、Cookie 变化订阅和动态导航重算。用户主动修改登录 Cookie 后重新加载站点。网络响应引起的 Cookie 新增、过期或移除照常生效，后续请求使用当前匹配的 Cookie，导航入口等到下次加载站点时重新判断。

**请求失败（Q135）。** 即使 `loggedIn` 为真，服务端仍可能拒绝访问。401、403 进入普通请求失败流程。宿主不根据状态码清除 Cookie、唤起登录或自动重放请求。Cloudflare 验证通过本身不表示账号已登录。

**验收场景**　仅有 `member_id` 时载入站点，收藏入口隐藏。用户补齐有效的 `session_id` 并重载后显示收藏。若会话中途过期，当前入口保持原样，请求可正常报错。下次载入站点时重新判断并隐藏收藏。

**最后阶段的参考。** [原调研](CatWeb_规则架构调研与设计方案.md)记录了 Venera 的 WebView 登录和 Nemu 的 Cloudflare 处理能力。设计时可参考用户进入站点页面、完成操作和回到原页面的体验。是否支持嵌入式 WebView 需在目标站点和平台验证。前台验证入口、取消后的提示、后台任务如何等待用户处理都留到该阶段讨论。沿用 Q128 的错误处理规则，普通 403 不能直接当作 Cloudflare 验证，验证完成后也不自动重放写操作。

### 自动处理请求失败与业务异常（Q136–Q138）

**网络失败。** 宿主自动处理请求失败，作者无需识别专用的 `HttpError` 类型或逐个请求编写 `try/catch`。SDK 按当前操作决定反馈位置。页面销毁或刷新主动取消的旧请求静默结束。普通错误处理不自动重放写操作，作者显式使用镜像 API 时按 Q248、Q259 处理。

**业务失败。** HTTP 成功时，作者可以在 `parse` 中用普通 JS 异常报告业务失败。同步抛错或异步解析失败时，SDK 放弃本次返回的 `page`、`config` 和 `context`，不触发依赖成功结果的下游请求。此前直接修改的响应式数据保留。调试模式记录调用栈和源码位置。新规则无需填写 `isSuccess` 或 `failMessage`。

```ts
parse(res) {
  if (res.code !== 0) throw new Error(res.message || '站点返回错误')
  return { page: { items: res.items } }
}
```

| 失败位置 | 默认行为 |
| --- | --- |
| 主请求 | 页面显示错误和重试入口 |
| 加载上一页或下一页 | 保留已加载的分页数据，在失败位置提供重试 |
| 附加数据源 | 保留主体内容，通过 `source.error` 暴露错误 |
| Action | Toast 提示并恢复按钮状态 |
| 图片 | 显示占位，点击可重试 |
| 搜索建议 | 隐藏建议，用户仍可正常提交搜索 |

**验收场景**　EH 加载第二页时抛出异常，第一页仍可浏览。重试成功后只追加一次第二页数据，成功返回空数组时按第 4 节的空页规则处理。JM 详情已经显示后，若可选评论请求失败，保留详情和阅读入口，作者可通过 `comments.error` 获取错误。

实现前可对照 [Dart 站点会话](lib/network/runtime/site_session.dart)、[Dio 传输](lib/network/runtime/dio_http_transport.dart)、[Cookie 持久化](lib/data/database/cookie_jar_storage.dart) 和 [Rust 脚本请求](rust/src/parser/fetch.rs)。当前 Rust 请求路径使用阻塞接口，异步迁移与两端会话衔接仍需实现和验证。

## 9. HTML、XML 和 JSON 解析（Q139–Q149）

**只读文档与节点。** HTML 和 XML 共用查询接口。`querySelector(selector)` 返回首个匹配节点，未命中返回 `null`。`querySelectorAll(selector)` 返回普通 JS 数组，未命中返回 `[]`，可直接调用 `map`。用 `getAttribute(name)` 读取原始属性，用 `textContent` 读取文本。文档和节点也提供 `xpath(expression)`，覆盖 EH 的复杂节点定位与 Safebooru 的 `/posts/@count`。

**链接。** `node.url(name)` 读取指定属性并解析为绝对地址。默认基准是跟随重定向后取得文档的最终 URL。HTML 有有效的 `<base href>` 时按该基准解析。托管分页的 `nextUrl` 仍接受相对地址，按第 4 节处理。需要遵循 HTML 中的 `<base>` 时可直接传入 `node.url('href')` 的结果。实际请求仍需通过域名权限检查。

```ts
// EH · 保留原始属性或取得下一页的完整地址
const next = doc.querySelector('#unext')
const rawHref = next?.getAttribute('href')
const nextUrl = next?.url('href') ?? null

// Safebooru · 从 XML 节点数组提取列表条目
const items = xmlDoc.querySelectorAll('post').map(post => ({
  id: post.getAttribute('id'),
  cover: post.url('preview_url'),
}))
```

例如响应最终地址为 `https://example.com/gallery/list`，HTML 中有 `<base href="/archive/">`，链接属性为 `href="page2"`。`getAttribute('href')` 返回 `page2`，`url('href')` 返回 `https://example.com/archive/page2`。

**JSON。** 默认把已解析的 JSON 作为普通 JS 值交给作者。JM 列表直接使用 `res.content.map(toItem)`。多层提取可调用 `json.query(res, path)`，例如 `json.query(res, '$.content[*].id')`。查询结果始终是数组，单个匹配保留为单元素数组，未命中时返回 `[]`。

**XPath 类型化查询（Q142、Q300）。** `xpath(expr)` 取首个节点，`xpathAll(expr)` 取节点数组。`xpathString(expr)` 和 `xpathBoolean(expr)` 分别按 XPath 字符串和布尔语义求值。`xpathNumber(expr)` 的返回类型为 `number | undefined`。合法表达式求值后缺少可转换的值或数字解析失败时，SDK 返回 `undefined`。合法数字 `0` 原样返回。表达式语法错误仍按 Q143 抛出异常。

**查询错误（Q143）。** 合法的单节点查询无匹配返回 `null`，集合查询无匹配返回 `[]`，属性不存在返回 `null`。CSS、XPath、JSONPath 表达式语法错误抛出异常，沿用解析失败流程，调试面板显示表达式和代码位置。

**字符串文档（Q144）。** `html.parse(content, { baseURL })` 和 `xml.parse(content, { baseURL })` 可直接解析脚本取得的字符串。第二个参数可省略。返回与 HTTP 自动解析一致的只读文档，DOM 保留在 Rust，JS 通过节点句柄查询。

**节点返回值（Q145）。** `xpath(expr)` 按文档顺序取首个匹配节点，`xpathAll(expr)` 取全部匹配节点。元素、文本和属性都返回只读节点，均可通过 `textContent` 读取内容。保留文本节点原有的空白。`nodeType` 用于区分节点类型，TypeScript 据此收窄类型。`getAttribute()` 等元素专属方法只对元素开放。

以 `<p id="42">前<b>中</b>后</p>` 中的 `p` 元素为上下文，下面的结果可以用作验收样例。

| 表达式 | 结果 |
| --- | --- |
| `p.xpath('text()')?.textContent` | `'前'` |
| `p.xpathAll('text()').map(n => n.textContent)` | `['前', '后']` |
| `p.xpathAll('.//text()').map(n => n.textContent)` | `['前', '中', '后']` |
| `p.xpath('@id')?.textContent` | `'42'` |
| `p.xpathString('text()')` | `'前'`，XPath 1.0 将节点集转为字符串时取文档顺序中的首个节点 |
| `p.xpathString('.')` 或 `p.textContent` | `'前中后'` |
| `p.xpathNumber('count(text())')` | `2` |
| `p.xpath('@missing')` 与 `p.xpathAll('@missing')` | 分别为 `null` 和 `[]` |

**标量误用（Q146）。** 宿主根据 XPath 的实际求值类型判断结果。`xpath()` 和 `xpathAll()` 收到数字、字符串或布尔值时抛出 `TypeError`，提示实际类型和可用的取值方法。即使结果是 `0`、空字符串或 `false`，也按类型错误处理。语法错误和合法空节点集按 Q143 处理。

例如 `p.xpath('count(text())')` 提示「表达式返回数字，请使用 `xpathNumber('count(text())')`」。`p.xpathAll('string(.)')` 提示改用 `xpathString('string(.)')`。

**布尔结果和空值转换（Q147–Q148）。** `xpathBoolean(expr)` 按 XPath 1.0 规则返回布尔值。判断 EH 是否有下一页链接可用 `doc.xpathBoolean('//a[@id="unext"]')`。节点集只要有匹配就为真，即使节点文本为空。需要链接地址时直接取节点即可。

| XPath 输入 | `xpathString` | `xpathNumber` | `xpathBoolean` |
| --- | --- | --- | --- |
| 空节点集 | `''` | `undefined` | `false` |
| 匹配属性 `count="0"` 的节点集 | `'0'` | `0` | `true` |
| 匹配属性 `count="unknown"` 的节点集 | `'unknown'` | `undefined` | `true` |

**总数未知（Q300）。** Safebooru 用 `xpathNumber` 读取 `/posts/@count`。属性缺失或内容无法解析成数字时，作者省略 `totalCount`，分页按第 4 节的未知总数规则处理。明确返回的 `0` 表示总数为零。若显式提交 `totalCount: undefined` 或 `totalCount: NaN`，按 Q298 报错。

```ts
const count = doc.xpathNumber('/posts/@count')
const pagination = count === undefined ? {} : { totalCount: count }
```

**节点类型（Q149）。** 只读节点沿用浏览器 DOM 的常量名和数值，包括 `Node.ELEMENT_NODE`（1）、`Node.ATTRIBUTE_NODE`（2）和 `Node.TEXT_NODE`（3）。类型声明用 `nodeType` 区分节点，TypeScript 在判断后可补全对应方法。

```ts
const next = doc.xpath('//a[@id="unext"]')
if (next?.nodeType === Node.ELEMENT_NODE) {
  const nextUrl = next.url('href')
}
```

## 10. 词典查询与译文展示（Q150–Q155）

词典接口异步返回查询结果。规则作者利用普通 JS 将结果组织为 `Text`，自行决定原文、显示名和回退方式。SDK 不提供 `dict.translate()`。

| 调用 | 返回值与用途 |
| --- | --- |
| `await dict.get(name, key)` | 按完整键精确查找，命中返回译文字符串，未命中返回 `null`。 |
| `await dict.getMany(name, keys)` | 按输入顺序返回 `(string \| null)[]`，每个键对应一个位置，未命中保留 `null`。 |
| `await dict.search(name, query, options)` | 返回 `{ raw, display }[]`，可用于搜索建议。 |

Rust 对一次批量请求中的重复键去重，再按原顺序还原结果。常用查询结果在站点会话内缓存，词典更新时使对应缓存失效。

**EH 示例。** 词典查询键可包含分类前缀。若键为 `language:chinese`，条目原文为 `chinese`，点击徽章搜索时仍需取原文。作者可以在解析函数中批量构造展示文本。

```ts
import { dict } from 'catweb'

async function badgeTexts(rows: { key: string, raw: string }[]) {
  const values = await dict.getMany('translate', rows.map(row => row.key))
  return rows.map(({ raw }, i) => {
    const display = values[i]
    return display == null ? { raw } : { raw, display }
  })
}
```

**验收场景。** 假设词典只收录 `language:chinese` → `中文`。输入 `['language:chinese', 'missing', 'language:chinese']` 时，结果为 `['中文', null, '中文']`。输入空数组时返回空数组。更新词典后，再次查询同一键应取得更新后的译文。

**词典未安装或停用（Q153）。** 宿主在调试日志中说明原因，列表和画廊继续展示原文。`get()` 返回 `null`，`getMany()` 返回与输入等长且每项为 `null` 的数组，`search()` 返回 `[]`。例如输入两个键时，批量结果是 `[null, null]`，条目位置保持对应。

**搜索建议（Q154）。** `dict.search()` 支持按原文或译文搜索，提供精确、前缀和包含匹配。结果保留原始键 `raw` 与显示名 `display`。下面的 EH 示例按译文前缀查询，用户看到「中文」，选择后用原始键 `language:chinese` 作为搜索词。

```ts
const hits = await dict.search('translate', '中', {
  field: 'display',
  mode: 'prefix',
  limit: 20,
})
const suggestions = hits.map(({ raw, display }) => ({
  title: display,
  complete: raw,
}))
```

**更新时机（Q155）。** 词典更新后立即使对应查询缓存失效，已展示的内容保留本次解析时的译文。加载新数据或刷新页面时使用最新词典。例如第一页加载后将某个词条从「中文」改为「汉语」，第二页新解析的同一词条显示「汉语」，第一页仍显示「中文」。整页刷新后重新解析的条目统一使用「汉语」。

## 11. 站点自定义设置与首页（Q156–Q164）

**原生设置项。** 作者通过 `defineSite({ settings })` 声明本站偏好。Flutter 在站点设置页复用筛选控件，支持单选、多选、开关、文本、数字和范围。设置项可提供标题、说明、默认值和分组。

```ts
// site.ts，省略站点入口等其他配置
export default defineSite({
  settings: {
    translateTags: {
      type: 'switch',
      title: '翻译标签',
      default: true,
    },
    language: {
      type: 'select',
      title: '首选语言',
      default: 'chinese',
      options: [
        { title: '中文', value: 'chinese' },
        { title: '日文', value: 'japanese' },
      ],
    },
  },
})
```

**存储与读取。** 宿主负责默认值、类型校验和按站点持久化。构建工具从声明生成 TypeScript 类型，页面可直接读取 `settings.translateTags` 和 `settings.language`。`settings` 是只读的响应式对象，作者无需用 `storage` 另存设置。

**保存设置后回到站点首页（Q158、Q159、Q232）。** 站点或页面设置变更保存成功后，宿主清空本站整个前台导航栈，销毁所有页面实例和前台 JS 环境，取消关联请求并丢弃迟到结果。按新设置重新初始化站点，从默认入口第一页执行 setup 和加载流程。旧搜索、筛选、分页、滚动位置和详情页都不带回新栈。作者无需注册 `watch()` 或手动重载。取消编辑或保存失败时保留原设置和导航栈。

**后台缓存（Q160）。** 修改设置只重置前台导航。地址收集和图片下载照常进行，无需为缓存任务额外保存设置快照。已收集的真实图片地址、下载进度和恢复流程沿用第 7 节的规则。

**规则升级（Q161）。** 宿主按设置键校验已保存的用户选择。类型和取值仍有效时保留。类型改变或选项被移除导致旧值无效时采用新版默认值。用户从未修改过的项目跟随新版默认值。

**验收场景。** 用户从 EH 首页搜索作品并打开画廊，随后关闭「翻译标签」并保存。应用回到 EH 默认入口，列表重新加载并展示原文。点击返回无法进入之前的搜索结果或画廊。正在下载的图片继续下载。若下次规则升级时该开关仍有效，保留用户选择的关闭状态。

**默认首页与空状态（Q162、Q163）。** 首次打开站点或保存设置后重开首页时，宿主按 `entries` 的当前顺序选取第一个可见入口。无需额外声明首页。如果所有入口都隐藏，Flutter 显示原生空状态，提供「站点设置」「Cookie 管理」和「重新加载」。重新加载时再次按当前可见入口选择首页。

**首页加载失败（Q164）。** 设置保存成功后，首页请求或解析失败时保留已保存的新设置，显示具体错误并提供「重试」和「站点设置」。重试沿用新设置。旧导航栈已经清空，加载失败不会恢复旧栈。

**验收场景。** `entries` 依次声明「收藏」「首页」，其中「收藏」仅在登录时可见。打开站点时，已登录用户进入「收藏」，未登录用户进入「首页」。如果两个入口都不可见，则显示空状态。如果已选中的「收藏」请求失败，显示该入口的错误，保留用户设置，不跳到第二个入口。

## 12. 规则身份、版本与更新授权（Q165–Q179）

### 静态声明与类型提示（Q174）

两种规则共用同一套静态元数据。脚本作者在 `site.ts` 中调用 `defineMeta`，构建工具据此生成文件头。JSON 作者直接填写顶层 `meta` 对象。宿主对两种来源执行相同的身份匹配、版本与 SDK 兼容性检查、更新地址读取及权限审查。

下面是 JSON 规则的格式版本和元数据片段。实际文件还需要页面和解析器等配置。

```json
{
  "schemaVersion": 1,
  "meta": {
    "namespace": "example",
    "id": "gallery",
    "name": "示例画廊",
    "version": "1.2.0",
    "api": 1,
    "author": "Example",
    "downloadURL": "https://example.com/gallery.json",
    "connect": ["example.com", "img.example.com"]
  }
}
```

脚本规则的声明示例如下。编辑器根据 `defineMeta` 提供类型检查和补全。页面、登录条件和请求逻辑等运行时配置由站点代码管理。

```ts
import { defineMeta } from 'catweb'

export const meta = defineMeta({
  namespace: 'example',
  id: 'eh',
  name: 'E-Hentai',
  version: '1.2.0',
  api: 1,
  author: 'Example',
  downloadURL: 'https://example.com/eh.site.js',
  updateURL: 'https://example.com/eh.meta.js',
  connect: ['e-hentai.org', '*.hath.network'],
  grant: ['cookies'],
})
```

`defineMeta` 的参数只接受静态数据。CLI 在构建时提取声明，拒绝字段值中的函数调用和动态计算，生成脚本开头的注释文件头。手写 JS 可直接编写相同格式的文件头。宿主只读取文件头即可审查权限，无需执行脚本。运行时的 `meta` 只读，脚本无法通过改写对象扩大授权。

### 域名范围与安装授权（Q175、Q176）

`connect` 中的每一项对应一条 `@connect` 声明，允许访问的域名取各项的并集。

| 声明 | 匹配范围 | 示例 |
| --- | --- | --- |
| `example.com` | 仅指定域名 | 不包含 `api.example.com` |
| `api.example.com` | 仅指定子域名 | 不包含 `img.api.example.com` |
| `*.example.com` | 任意层级子域名，排除主域名 | 包含 `a.b.example.com`，排除 `example.com` 和 `badexample.com` |
| `*` | 任意 URL 主机 | 包括直接填写的 IP、本机和局域网 |

同时访问主域名和全部子域名可写 `connect: ['example.com', '*.example.com']`。第 8 节中的站点请求、图片请求、镜像和每次重定向都按目标地址检查。独立的规则更新请求按 Q173 处理。通配符只扩大域名范围，脚本直接读写普通 Cookie 仍需 `@grant cookies`，并受第 8 节的 Cookie 隔离和 `HttpOnly` 限制。

第一版按整份声明授权。导入前展示全部申请的域名和能力，用户同意全部权限后才能安装，取消则不安装。升级时在对比页突出新增范围，用户接受新版全部权限后才替换。拒绝时保留旧版和原有授权。作者无需处理用户只批准部分声明的情况。

### 基础功能与敏感权限（Q177）

宿主默认提供 HTML、JSON 和 XPath 解析、本站独立的 `storage`、本站设置、词典查询、原生 UI 和页面跳转。作者可以直接使用这些功能，无需在 `meta` 中逐项声明。

只有涉及敏感操作的能力需要显式申请。宿主按实际操作检查权限，即使请求由原生控件触发，也要检查目标地址。

| 操作 | 声明要求 |
| --- | --- |
| 站点发起网络请求或加载远程图片 | 必须通过 `connect` 声明允许访问的目标。未声明的目标不可访问 |
| 请求自动携带匹配的 Cookie | 宿主按第 8 节处理，无需额外声明 `cookies` |
| 脚本直接读取或修改普通 Cookie | 必须声明 `grant: ['cookies']`，仅限本站已授权的域名 |

例如，站点只需使用已有登录状态加载画廊时，声明画廊和图片的访问域名即可。解析页面、查询词典和跳转到阅读器都无需另行申请权限。

### 本机与局域网访问（Q178）

为兼容 Fake-IP 代理，宿主只检查 HTTP(S) URL 中规范化的主机。域名大小写、国际化域名、末尾点和 IPv6 字面量按统一规则处理。授权不查询 DNS，不检查解析结果或实际连接 IP，也不固定连接地址。精确或通配授权的域名均可解析到回环、局域网或 Fake-IP。直接填写 IP 时按该 IP 匹配，单独授权域名不授予直接访问 IP 的权限。

文档、API 和图片统一在拦截器执行后、镜像切换及每次重定向时检查目标。未声明时拒绝网络访问。禁止脚本设置 Host 和原始 Cookie 头，保持 TLS 证书验证。

### 导入与升级时的权限提示（Q179）

宿主在同一个确认页说明访问范围和实际影响。多个权限组合后产生的风险也在该页突出展示，用户一次确认整份声明。

| 申请的权限 | 确认页说明 |
| --- | --- |
| `connect: ['*']` | 允许访问所有主机，包括本机和局域网服务。 |
| `grant: ['cookies']` | 允许脚本读取和修改本安装中获准域名的普通 Cookie。 |
| 同时申请以上两项 | 脚本可以读取本站的普通 Cookie，并将其发送到其他主机。 |

即使只授权指定域名，也须提示该域名可能指向本机或内网。组合提示依据新版的完整授权范围判断。例如旧版已有 `*`，新版只增加 `cookies`，升级时也要显示组合提示。不同本地安装按 UUID 隔离，脚本不能读取其他安装的 Cookie，也不能直接读写 `HttpOnly` Cookie。

### 规则身份与本地安装

`meta.namespace` 和 `meta.id` 共同标识一份规则，对应脚本文件头的 `@namespace` 和 `@id`。宿主沿用[现有规则身份匹配方式](lib/data/site_runtime/rule_identity.dart)，根据这两个字段查找可更新的本地站点。名称、作者、图标和版本号可以变化。任一身份字段改变时按新规则处理，不自动替换已有安装。

同一规则可以安装多次。每个本地站点拥有独立 UUID、Cookie、设置和 `storage`。同一规则的各个安装独立保存更新地址、自动检查开关、跳过的版本和授权。

### 版本与兼容性

**三个版本字段（Q308）。** JSON 顶层 `schemaVersion` 是 JSON 文件结构的版本，新格式从 `1` 开始，仅 JSON 使用。`meta.api` 表示需要的 CatWeb SDK 主版本，`meta.version` 是作者发布的规则版本。宿主分别校验 JSON 结构和 SDK 兼容性，更新比较只使用规则版本。下表给出脚本文件头中的对应声明。

| 文件头字段 | 示例 | 用途 |
| --- | --- | --- |
| `@version` | `1.2.0` | 作者发布的规则版本，遵循语义化版本规则 |
| `@api` | `1` | 规则要求的 CatWeb SDK 主版本，使用整数 |
| `@downloadURL` | `https://example.com/eh.site.js` | 完整脚本地址，可单独用于检查更新 |
| `@updateURL` | `https://example.com/eh.meta.js` | 可选的轻量更新信息地址 |
| `@changelog` | `修复收藏夹翻页` | 可选的本次更新说明，显示在规则对比页 |

宿主在加载候选规则前读取静态声明并检查 SDK 兼容性。首次导入遇到不支持的 `api` 版本时提示升级 CatWeb。更新时遇到不兼容版本，保留当前可用的旧规则。

### 发布文件与更新请求（Q171、Q173）

JSON 规则直接发布 JSON 文件，更新地址和规则版本从 `meta` 读取。脚本规则发布可直接导入的 `.site.js`。下面的单文件和双文件示例专用于脚本规则，示例仅展示与更新有关的文件头字段。

**单文件发布。** 只填 `@downloadURL` 时，宿主从该地址获取 `.site.js`，读取静态文件头比较版本，全程无需执行脚本。

```js
// @version     1.2.0
// @downloadURL https://example.com/eh.site.js
```

**双文件发布。** 作者还可声明 `@updateURL`。官方 CLI 从同一份声明生成只含静态文件头的 `.meta.js`，作者无需单独维护。宿主先检查轻量文件，发现符合更新条件的版本后才下载完整脚本。

```js
// @version     1.2.0
// @updateURL   https://example.com/eh.meta.js
// @downloadURL https://example.com/eh.site.js
// @changelog   修复收藏夹翻页
```

沿用[现有更新检查逻辑](lib/data/site_runtime/rule_update.dart)。轻量文件提供了新的下载地址时优先使用，缺省时沿用本地下载地址。完整脚本的 `@namespace`、`@id` 和 `@version` 须与更新信息一致。缺少可用下载地址或校验失败时保留原安装。两个地址均未配置时，本站的更新控件不可用。

**独立请求。** 宿主使用独立的 HTTP 客户端检查版本和下载规则。请求不携带站点 Cookie，不运行站点 JS，不经过站点拦截器或镜像选择。两个地址都无需列入 `@connect`，也不会为脚本增加网络访问权限。即使当前站点脚本初始化失败，宿主仍能根据已保存的静态声明检查更新。

### 自动检查更新与手动检查（Q170）

沿用[现有规则更新流程](lib/ui/pages/rules_add_guide/rule_update_flow.dart)。站点设置中的开关叫「自动检查更新」，默认关闭。所有升级都要经过用户确认。

- 开启后，每次启动 CatWeb，首次进入本站时检查一次，包括启动时恢复的当前站点。按本地 UUID 分别计次。切走再切回不会重复检查，也不会在后台定时检查其他站点。
- 发现新版且仍停留在发起检查的站点时，打开规则对比页。切走后不再弹出这次检查的提示。自动检查失败或没有新版时不打扰用户。
- 用户可以确认升级、下次再说、跳过此版本或关闭本站的自动检查。直接返回等同于「下次再说」。跳过只针对该版本，后续更高版本仍会提示。
- 用户可随时在站点设置里点「检查更新」。手动检查忽略自动检查开关和跳过记录，显示检查结果或错误。同一安装已有检查在进行时复用该请求。

### 版本比较与链接变更（Q168、Q169）

规则身份匹配后，自动检查和手动检查都只按 SemVer 版本优先级判断是否有新版。链接变化不单独触发升级或授权弹窗。

| 候选版本与本地版本的关系 | 检查更新时的处理 | 用户直接导入规则文件时的处理 |
| --- | --- | --- |
| 更高 | 提示升级。若新版提供了新的下载链接，本次按新链接获取规则 | 可确认升级 |
| 相同 | 忽略，即使内容或链接变化也保留本地规则和链接 | 内容变化时明确提示同版本覆盖 |
| 更低 | 忽略 | 明确提示降级，用户确认后才替换 |

新版文件头声明的更新地址随用户确认升级一起保存，供下次检查使用。用户取消、校验失败或安装失败时，保留原规则、链接和授权。例如本地为 `1.2.0`、地址为 A，远端仍为 `1.2.0` 时改成 B 不生效。远端升至 `1.2.1` 且声明 B 时，用户确认升级成功后，下次从 B 检查。

### 规则对比页与确认生效（Q172）

宿主从下载的完整规则读取静态声明，与本地版本比较。对比页展示版本、作者、名称等元数据变化，列出新增和移除的域名及权限，突出新增的访问范围。有 `@changelog` 时显示作者的更新说明。用户可以查看待安装的 JSON 内容或 JS 源码。第一版不生成逐行 JS 差异。

普通升级也须在对比页确认。升级、手动覆盖和降级都要检查 SDK 兼容性及权限变化。对比页列明新增域名、扩大访问范围和新增能力（例如 Cookie 读写），用户同意后才授予。缩减的权限在替换时收回。沿用[现有覆盖安装流程](lib/ui/pages/rules_add_guide/rule_install.dart)，只替换选中的本地安装，按第 11 节保留有效设置。

**替换生效（Q232）。** 升级、降级或覆盖成功后，立即销毁该安装的前台运行环境，取消旧请求，应用新授权。当前正在使用的安装按新规则重开默认首页。沿用本地 UUID、Cookie、有效设置和 `storage`。按第 7 节，收集离线图片地址期间禁止替换规则。进入图片下载阶段后允许更新，包括暂停期间。若恢复下载时缺少必要的转换器，按下载失败处理。

**验收场景。** 同一规则分别安装为 A、B，均开启自动检查。本次启动按 A → B → A 进入，各检查一次。新版增加一个 CDN 域名，A 确认升级，B 跳过此版本。B 继续使用旧规则，手动检查仍可查看被跳过的版本。两个安装的 Cookie、设置和存储保持隔离。

## 13. 本站脚本存储（Q180–Q185）

`storage` 是宿主默认提供的异步键值存储。数据按本地安装的 UUID 隔离，切换站点或重启后仍然保留。同一安装的前台页面和后台缓存任务共享已写入的数据，各自的 JS 对象保持独立。

### 读写与清理（Q180）

| 接口 | 行为 |
| --- | --- |
| `await storage.set(key, value)` | 保存或替换一个键对应的完整值 |
| `await storage.get<T>(key)` | 读取值，键不存在时返回 `undefined` |
| `await storage.get<T>(key, fallback)` | 仅在键不存在时返回默认值 |
| `await storage.has(key)` | 判断键是否存在，值为 `null` 时仍返回 `true` |
| `await storage.remove(key)` | 删除指定键 |
| `await storage.keys()` | 列出本安装的全部脚本存储键 |
| `await storage.clear()` | 清空本安装的脚本存储，保留 Cookie、站点设置、浏览历史和下载缓存 |

### 值类型与读取示例（Q181）

存储值遵循第 1 节的 `Data` 类型和传递时校验规则。宿主负责序列化和反序列化。读取对象或数组得到独立副本，修改后需再次调用 `set` 才能持久化。`get` 在键缺失时返回的 `undefined` 表示未命中，不可将其作为值存入 `storage`。

```ts
const recent = await storage.get<string[]>('recent', [])
recent.unshift(galleryId)
await storage.set('recent', recent.slice(0, 20))

await storage.set('cursor', null)
await storage.get<string | null>('cursor', 'first') // null
await storage.remove('cursor')
await storage.get<string | null>('cursor', 'first') // 'first'
await storage.get<string | null>('cursor')          // undefined
```

### 前后台共享（Q182）

宿主保证单次读写的原子性。同一键以最后一次成功写入的完整值为准，其他环境在写入完成后再次读取即可获得新值。例如前台先写入游标 A，后台随后成功写入 B，前台下次读取会得到 B。前台先前取得的副本保持原值。

分开的 `get` 和 `set` 不构成原子操作。若两个环境都读取旧数组并分别追加，后写入的数组会覆盖前一次结果。第一版不提供事务、跨环境订阅或自动合并。

### 规则替换、分享与清理（Q183–Q185）

脚本存储归本地安装所有。升级、降级或同版本覆盖已有安装时，沿用原 UUID 并保留全部 `storage` 数据。数据结构变化由规则作者自行处理，第一版无需专门的迁移接口。

分享规则只包含对应的 JSON 或脚本文件，不附带 `storage`。导入时选择创建新安装，宿主为它分配独立 UUID 和空存储。选择覆盖已有安装时，保留目标安装自己的数据。

用户侧仅支持整体清除，不单独提供脚本存储管理页或逐项查看、编辑、删除功能。此限制只适用于用户界面。脚本仍可调用 `storage.remove(key)` 删除指定键，或用 `storage.clear()` 清空当前安装的脚本存储。

**验收场景。** 安装 A 保存了阅读器偏好，分享脚本后创建安装 B。B 读取相同键时得到 `undefined`。A 升级后仍可读到原值，B 的写入和清理均不影响 A。

## 14. TypeScript 页面模块与参数（Q199–Q207）

**显式导出页面（Q199、Q247、Q250）。** 页面统一采用 `defineList`、`defineGallery`、`defineReader`。可以直接默认导出调用结果，也可以先保存到局部变量再 `export default gallery`。无需额外包一层 `definePage`。CLI 负责隔离对外页面引用类型，不补写隐式默认导出。导入页面对象不发请求，每次进入时创建独立实例并执行 `setup`。

**显式导入 SDK（Q200）。** 作者从 `catweb` 按需导入 `defineList`、`defineGallery`、`defineParams`、`ref`、`ui` 等函数或对象。编辑器可通过标准 TypeScript 模块补全并插入导入语句。示例中的局部代码片段可省略无关导入。

### 页面默认导出与参数声明（Q201–Q203）

页面文件用 `export default` 导出 `defineList()`、`defineGallery()` 或 `defineReader()` 返回的对象。只接收默认 ID 的简单画廊可以直接导出调用结果。

```ts
// album.gallery.ts
import { defineGallery } from 'catweb'
import { parseGallery } from './parser'

export default defineGallery({
  url: '/album/{id}',
  parse: parseGallery,
})
```

需要附加数据源、事件或响应式状态时，先把返回对象保存在局部变量中，再从中取得所需成员，最后默认导出同一个对象。CLI 将页面顶层业务代码包装为按实例执行的 `setup`。其他模块导入该页作为跳转目标时，不会提前发起请求。

EH 画廊需要额外的 `token`。作者用 `defineParams<T>()` 声明参数，在 `defineGallery` 配置中显式传入 `params`。这样 TypeScript 能沿着函数参数和返回值推导目标页的参数类型。

```ts
// eh.gallery.ts
import { defineParams, defineGallery } from 'catweb'
import { parseGallery, parseComments } from './parser'

const params = defineParams<{ id: string, token: string }>()
const gallery = defineGallery({
  params,
  url: '/g/{id}/{token}/',
  parse: parseGallery,
})

const { source } = gallery
source({ url: '/comments/{id}', parse: parseComments })

export default gallery
```

上例的附加评论请求仅演示页面内如何使用 `source`。实际站点按自身接口组织请求。

### 跳转方的类型检查（Q204）

SDK 只自动传入条目 ID。只要 `{ id: item.id }` 满足目标页的参数类型，就可以写 `target: Gallery`。其他字段即使与条目属性同名，也需要作者显式传入。

| 目标页的参数 | 直接写 `target: Gallery` |
| --- | --- |
| 未调用 `defineParams()` 或只需要匹配类型的 `id` | 允许 |
| 除 `id` 外只有 `category?`、`page?` 等可选参数 | 允许，可选参数保持缺省 |
| 还需要 `token` 等必填参数 | TypeScript 报错，调用方需显式映射 |

例如列表导入上述 EH 画廊后，通过页面对象获得参数补全和类型检查。

```ts
// eh.list.ts
import { defineList } from 'catweb'
import Gallery from './eh.gallery'
import { parseItems } from './parser'

export default defineList({
  url: '/',
  parse: parseItems,
  target: item => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: { title: item.title, cover: item.cover },
  }),
})
```

**验证范围。** TypeScript 5.9.3 的最小类型原型已验证普通 ID 跳转、附加可选参数和显式传入必填参数均可通过检查。漏传 `token`、给字符串参数传数字或直接跳转到需要 `token` 的页面均报错。第 5 节的 `initial` 只用于预渲染，不能补齐必填参数。完整 SDK、CLI 生成代码和页面实例隔离仍待验证。

### 页面引用与实例隔离（Q205–Q207）

**导入页面（Q205）。** 页面文件内部可以使用 `defineGallery()` 返回的 `page`、`main`、`source` 和 `on`。其他模块通过默认导入只取得用于导航和参数推导的页面引用。编辑器不应补全实例成员，TypeScript 应拒绝下列两种操作。运行时也不向导入方暴露实例，纯 JS 规则同样受此限制。

```ts
import Gallery from './album.gallery'

Gallery.page.title = '修改另一页的标题' // 类型错误
Gallery.main.load()                 // 类型错误
```

**其他导出（Q206）。** 页面文件可使用 `export type`、`export interface` 等具名类型导出。页面对象是唯一的运行时导出。共享的值、函数和响应式状态放在普通 TS 模块中，由需要的页面显式导入。

**循环引用与同页跳转（Q207）。** 支持使用普通 `import` 让列表和画廊互相引用。导入时建立页面引用，真正进入目标时才执行其 `setup`。同一个画廊定义也可以作为自己的跳转目标，例如用户在作品 A 的推荐区点击作品 B，两者使用同一份 `album.gallery.ts`，各自持有自己的参数、数据源和事件回调。

**验收场景。** 列表进入画廊 A，点击推荐作品打开画廊 B，再从 B 点击上传者打开列表。每次进入新页面只执行该实例的初始化。B 的标题、评论和请求状态独立于 A。若 A 的评论此时才返回，只更新仍存活的 A。跳转到 B 时仍按 Q204 检查必填参数。

**类型验证。** TypeScript 5.9.3 的临时样例表明，直接导出完整的局部对象会让导入方也能访问实例。改用只含页面引用的公开类型声明后，外部访问 `page` 和 `main` 都会报错，页面内部仍可操作状态，漏传必填 `token` 仍会报错。此样例手工提供公开声明，CLI 自动生成、编辑器解析、运行时隔离和循环引用尚待验证。

## 15. 验收样本与验证边界

本节先用 TS 编写站点规则，构建为 `.site.js` 验证 JS 功能。首个端到端原型使用 EH。Safebooru 和 JM 的 JS 验收也直接使用脚本规则。等 JS 功能全部完成后，再用 Safebooru 验证第 1 节的声明式 JSON 方案。

| 样本 | 重点检查 |
| --- | --- |
| [Safebooru](lib/data/demo_sites/safebooru_definition.dart) | XML 取总数，pid 从 0 每次加 1，搜索参数可省略，瀑布流直接打开多画质图片，显式传入已有分页，Reader 独立翻页，后台从第一页收集。 |
| [EH](lib/data/demo_sites/ehentai_debug_definition.dart) | 列表从 `#unext` 取下一页，收藏夹名称动态变更，画廊只展示首批缩略图，Reader 从 p=0 独立分页，缩略图裁剪，逐图请求，徽章按原文搜索。 |
| [JM](lib/data/demo_sites/jmcomic_definition.dart) | 分类与榜单复用分页，搜索特殊结果，专辑和评论并发、按完成顺序展示，单本无需虚拟章节，章节与模板共同提供图片处理所需信息。 |

早期临时原型使用 Boa 0.22.0 和 `@vue/reactivity` 3.5.47，验证了响应式变更、首屏暂存、批量通知和停止作用域后的订阅清理。就绪与批处理由原型实现。1,000 条响应式数据全量序列化约 11 毫秒，手动取出单项追加后只序列化新增项约 0.05 毫秒。该对比不含自动变化检测、项目完整构建特性、Flutter 通信、渲染或真机开销。后续引擎、异步调度和资源限制实测见第 15 节。完整权限模型仍待验证。

### Safebooru 的独立阅读与缓存验收（Q292–Q296）

以下为补充验收场景，首个端到端原型仍使用 EH。

| 操作 | 预期结果 |
| --- | --- |
| 按每页 50 条加载前三页，带搜索条件点击第 120 张，显式传入分页 | Reader 定位到第 120 张，无需重新请求前三页。切换预览与阅读共用 Reader 自己的数据 |
| 在 Reader 中加载第 4 页后返回列表 | Reader 自行请求 `pid=3`。原列表仍只有前三页，滚动位置不变。未开启 HTTP 缓存时列表以后可自行请求第 4 页 |
| 省略分页传递声明后打开 Reader | Reader 使用自己的列表规则加载，不依赖原列表实例 |
| 显式传入分页，包含空页和带 `context` 的条目，随后修改 Reader 中的条目 | 还原后逻辑页码、空页和业务字段完整，原列表中的条目不随之变化 |
| 从阅读中途提交缓存，再退出前台站点 | 后台按原查询条件从 `pid=0` 开始，收集至末页。无需加载 List 或 Gallery，画质沿用提交时的选择 |

### 首个端到端原型（Q215–Q220，阶段 2 本地验收已通过）

**实际操作路径（Q215）。** 使用 EH 收藏列表 → 画廊 → 单图阅读。以本节的 EH 规则为样本，沿用第 5 节的收藏夹解析方式和第 14 节的画廊参数约束。

| 操作 | 可观察的结果 |
| --- | --- |
| 打开收藏，依次选择「全部」和编号 0 的收藏夹 | 同一次 HTML 解析更新条目和收藏夹名称。「全部」省略 `favcat`，编号 0 正常传递 |
| 按 `#unext` 指向的地址追加下一页 | 第一页仍在，新增条目按顺序出现。记录本次跨语言传输量 |
| 点击带有 `id` 和 `token` 的条目，暂缓详情响应 | 通过显式传入的 `initial` 先显示标题和封面，详情请求使用所选作品的两个参数 |
| 放行画廊响应 | 展示完整详情，用户仍停留在画廊。仅在用户主动阅读后进入阅读器 |
| 在画廊点击缩略图区的「加载更多」 | 打开 Reader 预览模式，画廊保持首批缩略图。两端显式设置 `cache` 且命中同一有效缓存时，第一页只发一次 HTTP，两个页面各自解析 |
| 仅在 Reader 预览中浏览两页缩略图 | 按需取得列表页，`image` 调用次数为 0，EH 不发起 `/s/` 详情请求 |
| 点击缩略图或「阅读」并切换图片 | 列表数据提供器确定顺序，图片数据提供器按需解析所选条目。同一列表页内切图不推进列表页码。切换外观保留同一 Reader 实例，邻图先返回也不会覆盖当前图 |

**本地数据与响应顺序（Q216）。** 使用脱敏的本地样本，去掉真实账号、Cookie 和签名链接。用测试程序控制请求完成或失败的时点。为验证独立 Source，给画廊增加可单独放行的评论响应。这是原型的测试安排，不要求 EH 实际提供独立评论接口。

| 放行顺序 | 验收结果 |
| --- | --- |
| 评论先返回，画廊后返回 | 保持预渲染内容，立即展示评论，主体加载状态由主请求控制 |
| 画廊先返回，评论后返回 | 主体可立即阅读。进入 Reader 后放行评论，隐藏中的画廊继续更新，返回即可看到评论 |
| 评论失败，画廊成功 | 保留画廊内容，仍能进入阅读器 |
| 退出画廊 A，打开 B，再放行 A 的响应 | 已销毁的 A 不再提交界面更新，B 的标题、评论和图片保持原样 |

**真实执行与测量（Q217）。** 将 TypeScript 站点构建为 `.site.js`，由 Rust 运行 JS，通过实际跨语言接口把更新交给 Flutter 原生控件。验收要检查 Flutter 实际显示的内容和交互结果。可参考[现有 Flutter 与 Rust 集成测试](test/integration/network_processors_ffi_test.dart)加载本地动态库的方式。

在同一组分页样本下，分别记录首屏、追加一页、评论补入时的 Rust → Dart 更新次数、有效载荷字节数及是否重复携带旧条目。单独记录已销毁实例的迟到更新是否到达 Flutter 和是否被应用。报告注明样本条数、运行设备和构建模式，区分桥接数据量与 JS 内序列化耗时。本地样本实测值见[阶段 2 验收报告](CatWeb_JS站点规则阶段2验收报告.md)。

### 原型入口与运行时（Q218、Q219）

使用独立的 Flutter 测试入口打开 EH 收藏列表，尽量复用现有列表、画廊和阅读器控件。可为原型重新设计数据层和运行时，保留现有入口用于对照。

| 环节 | 首轮原型选型 |
| --- | --- |
| 脚本执行 | Rust 中的 Boa 0.22.0 执行由 TypeScript 构建出的 JS |
| 响应式状态 | `@vue/reactivity` 追踪变化，SDK 收集并合并需要展示的更新 |
| 跨语言通信 | `flutter_rust_bridge` 将更新从 Rust 交给 Dart |
| 界面 | Flutter 原生控件应用变更并展示结果 |

**阶段 3 决策（2026-12-20）。** [macOS 验收](CatWeb_JS站点规则阶段3运行时选型与验收报告.md)后，后续 SDK 采用 Boa 0.22.0。站点运行环境独占线程，环境内串行处理命令和宿主响应。Promise 微任务按入队顺序执行，每 256 个任务检查环境取消、关闭与预算。活跃操作登记与增量批次归属分别维护。环境重建生成新 ID，旧代命令、响应和批次失效。业务异常保留已提交的更新，致命异常清理环境再重建。

受控原型采用 1,000,000 次循环、256 层递归、10,240 个 VM 栈槽和每次排空 16,384 个微任务的实验限制。资源超限与正常页面退出分开处理。同步 JS 与原生 DOM 调用尚无可靠的墙钟中断，单环境 JS 堆没有硬上限。运行不受控规则前需要落实这些保护。iOS、Android、Linux 验证留待后续。

**阶段 4 决策（2026-12-20）。** 宿主为每个受控安装创建不透明会话。多个环境复用同一个会话句柄，共享原始响应缓存、镜像偏好和词典绑定。Cookie 与脚本存储按安装 UUID 使用独立 SQLite 文件。请求和数据库操作由 Tokio 调度，结果回到所属 Boa 线程。命令的 `actionDone` 仅表示可运行任务已排空，宿主任务另有 `asyncStart`、`asyncDone` 和失效丢弃记录。Dio 逐跳向 Rust 请求图片配置并交回响应，两个客户端都关闭自动重定向。接入正式安装前仍应沿用受控规则及独立入口。

### 增量更新必须通过的验收场景（Q220）

规则作者照常操作响应式数据。SDK 自动识别变化、合并同批修改并生成增量数据。调用方无需手写跨语言更新指令。以下为三个独立场景，列表通过 `main.pages` 修改原始分页数据，画廊使用 `page`。

| 操作 | Rust → Dart 允许发送的业务内容 | Flutter 预期结果 |
| --- | --- | --- |
| 已有 1,000 条，通过加载下一页向 `main.pages` 新增一页 50 条 | 仅新增的 50 条及必要的分页状态 | 顺序显示 1,050 条，原 1,000 条保持不变 |
| 执行 `main.pages.get(1)![0].favorite = true` | 仅目标条目的定位信息和变更的收藏字段 | 对应条目的收藏状态变化 |
| 画廊主体已显示，执行 `page.comments = comments` | 仅评论区域的变化 | 评论区域更新，主体内容保持原状 |

允许附带识别页面实例和应用变更所必需的控制信息。验收时检查实际桥接载荷与 Flutter 最终状态。若重发未变化的旧条目或整个画廊，即使界面正确也判定该场景失败。早期手动截取新增项的序列化耗时不能证明 SDK 已自动识别变化。

区分同一实例内的局部修改和第 2 节的整页刷新。刷新销毁旧实例，新的首屏可完整发送。第 4 节的单页重取仍只替换该页，空页不得清掉其他页。

### 提交与定位（Q220–Q224、Q242）

**UI 提交时机。** Q242 取代 Q221 的候选方案。测试同一轮同步修改标题和封面时合并更新，等待评论期间前两项可以先显示。随后即使抛错也不回滚。取消手动 `updateUi()` 和回调结束提交的约定。

**列表条目。** 按第 5 节区分业务 ID 与展示标识。首个原型只验证追加和局部更新，不要求重排。

**原型边界（Q223）。** 目前没有观察到 Flutter 漏收增量的情况。首个原型不引入版本补偿或整页重同步机制。第 2 节中丢弃已销毁页面的迟到结果仍按原计划验证。

## 16. 决策变更与讨论断点

正文和验收按最后确认的行为编写。以下索引说明容易误用旧答案的地方。

| 早期约定 | 现行决定 | 对应章节 |
| --- | --- | --- |
| Q221 回调结束提交，Q225–Q229 涉及解析和预览 | Q237、Q242 采用浅赋值和固定自动响应式更新，失败不回滚 | 2、3、15 |
| Q228 必需源检查，Q234–Q236 简化调度 | 取消首屏等待和单源刷新。Q251、Q258 保留一次性单上游依赖 | 3 |
| Q230、Q240、Q244 隐藏时取消请求 | Q278 以实例销毁为取消时点。隐藏只限制交互，Q267 的失效检查用于已销毁实例 | 2 |
| Q243、Q276、Q290 曾考虑共用加载器或绑定父列表 | Q292–Q294 统一为独立 Reader。画廊与 Reader 可复用 HTTP 响应，List 可显式传入分页副本，后台独立加载 | 6、7、8 |
| Q252、Q256 考虑作者操作展平数组 | Q261、Q262、Q271 仅公开原始 Map。Q263、Q268 删除任意集合分页绑定 | 4 |
| Q246 区分读写请求是否换域 | Q248、Q249、Q259 由作者选择镜像 API，实际请求自动探测，无手动选址 | 8 |
| Q247 讨论导出包装 | Q250 统一使用 define 系列并直接默认导出，CLI 处理公开类型 | 14 |
| Q275、Q279、Q280 讨论单图和整章阅读 | Q284 统一 Reader，列表数据提供器管理图片序列，图片数据提供器按需补全单个条目 | 6 |
| Q281 普通 GET 默认缓存 | Q287 改为显式给出缓存秒数，省略或为 0 时关闭 | 8 |

### 本轮确认（Q284–Q315）

- **Q284**　列表数据提供器负责图片序列。EH 另用图片数据提供器解析详情，JM 和 Safebooru 无需额外解析。
- **Q285**　图片刷新只重新下载图片，沿用已有真实地址。
- **Q286**　默认键取请求拦截器处理后的完整 URL，作者可指定 `cacheKey`。命中后仍执行响应拦截器和页面解析。
- **Q287**　`cache` 按秒显式开启，`cacheKey` 只指定键。
- **Q288**　仅合并已开启缓存的同键并发请求。最后一个等待者退出才取消底层请求。
- **Q289**　`list` 和可选的 `image` 复用请求与解析声明，只有列表分页。
- **Q290**　列表来源必须显式声明。Q292 将原先的父列表引用改为 Reader 自己的列表规则。
- **Q291**　前台只在阅读时按需执行图片数据提供器，预览只加载列表。
- **Q292**　List 与 Reader 可共用规则，各自加载和维护数据。取消父实例依赖和双向写回。
- **Q293**　跳转时显式声明才一次性复制已加载分页、分页信息、查询条件和点击位置。`passPages` 为示例拼写。
- **Q294**　后台只启动 Reader，携带导航参数、查询条件和画质，从第一页收集完整图片序列。
- **Q295**　删除内置 `imageReader`，统一通过 `defineReader` 声明阅读器。
- **Q296**　所有传递的数据均须可序列化。分页副本只用于前台加速，Reader 可在没有前台对象和闭包的情况下独立运行。
- **Q297**　普通业务数据统一使用 JSON 类型，数值必须有限。分页 Map 和网络二进制等宿主类型由 SDK 分别处理。
- **Q298**　实际传递时校验。遇到不支持的值，报出字段路径和类型，不静默删除或转换。
- **Q299**　请求构造器在传递前省略值为 `undefined` 的查询参数，保留 `0`、`false` 和空字符串。
- **Q300**　`xpathNumber()` 在取不到数字或数字解析失败时返回 `undefined`。总数未知时省略 `totalCount`，总数为 `0` 时保留。
- **Q301**　JSON 顶层 `meta` 与 `defineMeta` 对齐，不兼容旧规则格式。
- **Q302**　JSON 仅支持声明式配置，移除作者编写的所有脚本入口。
- **Q303**　内置 JS 解释器读取 JSON 数据，复用同一套 SDK 和宿主运行环境。
- **Q304**　不提供 JSON 转 JS 或 TS 的源码导出功能。
- **Q305**　保留独立的 `parsers`。页面通过 `parserId` 复用解析器，例如 EH 首页和收藏页。
- **Q306**　JSON 页面类型对应 `list`、`gallery`、`reader`，不提供自动补全。
- **Q307**　每个 JSON 数据提供器最多声明一个请求，不提供附加请求或依赖编排。
- **Q308**　保留独立的顶层 `schemaVersion`，新 JSON 格式从 `1` 开始。
- **Q309**　编辑器按使用位置筛选解析器及字段，导入时校验引用和类型。
- **Q310**　Reader 可通过 `list.pageId` 复用列表页的请求、分页和解析配置，运行时独立加载。
- **Q311**　`http` 统一配置基础地址、默认请求头和图片请求头，域名权限由 `meta.connect` 控制。
- **Q312**　JSON 页面跳转支持条目 ID 和显式声明的额外字段，使用简单参数引用。
- **Q313**　上级页面提取结构化字段，取消 JSON 规则中父页原始片段的传递和二次解析。
- **Q314**　JSON 请求用 `{name}` 和 `{name?}` 表示必填和可选参数，沿用 SDK 插值语法。
- **Q315**　选择器保留对象结构，支持 CSS、XPath、JSONPath、属性提取、正则、替换和默认值，由编辑器生成配置。

**实施顺序补充。** 先完成 JS 规则功能与验收，再在最后阶段实现 Q301–Q315 的声明式 JSON 兜底方案。
