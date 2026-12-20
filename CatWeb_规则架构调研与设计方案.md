# CatWeb 规则架构调研与最终设计方向（JS 优先，JSON 为辅）

> 整理日期：2026-12-17\
> 用途：汇总对同类 iOS 看图/漫画 App、三大源生态（Mihon / Aidoku / Venera）、纯 JS vs 纯 WASM 路线及 JS 引擎（Boa vs QuickJS）的调研结论，以及最终敲定的 **CatWeb 新一代规则架构方向**，便于后续脱离聊天记录直接展开详细设计。

---

## 一、背景与最终定位结论

### 1. 为什么不兼容第三方生态（Aidoku / Mihon / Venera）
- 调研发现，Aidoku、Mihon、Venera 的共同特征是 **UI 与页面流由宿主写死**，源只能向固定插槽填数据：
  - **Aidoku** 基本只读，不能在列表/详情/阅读器上加自定义交互按钮，也不能定义新页面或任意跳转传参。
  - **Venera** 虽然有收藏、评论、评分、弹窗等交互，但仍是固定钩子，跳转目标也限定在 `search` 和 `category`。
- **CatWeb 的核心差异化在于高自由度与强交互**：
  - 源可以定义多个页面（`list` / `gallery` / `reader` / `autocomplete` 等）并在任意页面间带参跳转。
  - 把现有的 `action` 能力发扬光大（列表工具栏、列表项、详情页、标签、用户名、阅读器工具栏触发，支持弹窗选择、toast、状态切换、刷新、发请求写操作、打开新页面），让站点从“只读”变成“可交互”。
- 因此决定：**不兼容 Aidoku / Mihon / Venera**，而是基于 CatWeb 自己的页面与 `action` 体系，设计**“JS 优先、JSON 为辅”**的新一代规则架构。

### 2. 最终敲定的四条技术方向
1. **运行时单轨化（JS 优先，JSON 为辅）**：底层运行时只维护一套 JS 站点引擎；JSON 规则彻底瘦身，作为纯声明式前端（由内置轻量 JS 运行器解释执行，并支持在编辑器里一键导出为可读的 `.site.js` 继续修改）。
2. **不做纯 WASM 规则**：纯 JS 更适合表达动态页面、任意跳转、多步异步 `action` 交互，写源门槛低、AI 友好、且符合 App Store 4.7 条款边界；WASM 未来仅在极端重计算场景下作为可选算力模块考虑。
3. **JS 引擎策略（先 Boa，留口子换 QuickJS）**：现阶段沿用项目已接入的 `boa_engine 0.22.0`（纯 Rust、跨端零折腾），补齐 `RuntimeLimits`（循环/递归上限）与 `async` 网络，把引擎封装在独立 Rust trait 后；未来若第三方千行大源增多、需要严格内存上限（防 OOM）和墙钟超时，再平滑切换 `rquickjs`。
4. **接受较大重构换取长期低维护成本**：将现有 Rust 侧的 `list_parser` / `gallery_parser` / `reader_parser` / `post_process` / `network_processor` 拼接管道逐步收拢为纯宿主能力层（DOM 查询、JSONPath、加解密、词典、图片像素搬运、网络与 Cookie），统一暴露给 JS 运行时。

---

## 二、竞品调研总览（App Store 上架现状）

### 1. 六款主要看图/规则类 App 对比

| App | 中国区 | 商业模式（美区为主） | 源生态 / 写源方式 | E 站 / 禁漫情况 | 核心特点与不足 |
|---|---|---|---|---|---|
| [Nemu](https://apps.apple.com/us/app/nemu-manga-reader/id6808391831) | 有 | 完全免费，无广告无内购 | 跑 Aidoku `.aix`（[GitHub](https://github.com/nemu-pm/nemu)） | [第三方目录](https://github.com/nori5555/nemu-registry)含 E 站、禁漫等 196 源 | 用隐藏 WKWebView 的 WebKit WASM 引擎跑源；自带 Cloudflare 求解器 |
| [Tachimanga](https://apps.apple.com/us/app/tachimanga/id6447486175) | 无 | 广告 + $1.99/月、$9.99/年、终身 $24.99+ | Mihon `.jar` 扩展（[Keiyoushi](https://github.com/keiyoushi/extensions-source)） | 主仓库因 [FAKKU DMCA](https://github.com/keiyoushi/extensions-source/issues/14260) 下架 E 站；禁漫仍在 | 用户量最大（美区 5700+ 评分）；未给扩展暴露 WebView（[issue #15755](https://github.com/keiyoushi/extensions-source/issues/15755)） |
| [Yomu](https://apps.apple.com/us/app/yomu-manga-webtoon-reader/id6760745234) | 无 | 广告 + $2.99/月、$14.99/年、终身 $34.99 | Mihon 仓库（[官网](https://yomureader.app/)；Aidoku 未证实） | 未核实 | 功能杂（iCloud、AI 上色、翻译、NAS） |
| [KiokuYomi](https://apps.apple.com/us/app/kiokuyomi/id6795781367) | 有 | $1.99/月、$9.99/年、终身 $21.99（中区 ¥148） | 表单声明式规则 + 订阅（[文档](https://kiokuyomi.com/getting-started/custom-rules/)、[GitHub](https://github.com/kiokuyomi-Community/kiokuyomi)） | [规则目录](https://github.com/ROOOU/kiokuyomi-sources) 268 条，含 E 站、绅士漫画 | **定位与 CatWeb 原 JSON 路线最接近**；`.kyyrule` 加密签名；无法处理动态签名/任意 JS |
| [Inkveil](https://apps.apple.com/us/app/inkveil-comic-reader/id6767468474) | 有 | 广告 + 去广告终身 $6.99 / ¥48 | 声称兼容书源（Venera 未证实，无公开格式文档） | 未核实 | 差评集中在无可用源、iPad 闪退 |
| [Unweb](https://apps.apple.com/us/app/unweb-reader-browser/id6832263804) | 无 | 7 天试用，终身 $14.99 / 月 $4.99 / 年 $9.99 | JSON 规则 + 可选受限 JS（[规则教程](https://www.aivoxx.com/unweb/rules-tutorial.html)） | 未核实 | 偏阅读浏览器；提供[官方 AI 写源提示词](https://www.aivoxx.com/unweb/ai.html)；脚本默认 JSC，域名受限 |

- **其他参考路线**：
  - 规则老牌：[Yealico](https://yealico.app/site-rule-wiki/)（纯 JSON 声明式 + 二维码分享，去广告 + 买站点名额 + 订阅，无图片重排）。
  - 浏览器过滤路线：[Moe Browser](https://apps.apple.com/us/app/moe-browser-manga-anime/id6466486279)（12 月加广告被骂）、[爱闪漫](https://apps.apple.com/cn/app/id6503345294)。
  - 视频壳路线：已有 [DXPlay](https://apps.apple.com/cn/app/dxplay/id6810130195) 等上架，并非空白市场。

---

## 三、三大源生态与竞品技术路线拆解

### 1. Aidoku（Rust → WASM `.aix`）
- **仓库与参考**：[Aidoku 主仓库](https://github.com/Aidoku/Aidoku)、[aidoku-rs](https://github.com/Aidoku/aidoku-rs)、[宿主 imports 定义](https://github.com/Aidoku/aidoku-rs/tree/main/crates/lib/src/imports)、[Aidoku-Community/sources](https://github.com/Aidoku-Community/sources)（209 个社区源，含 32 中文、57 成人）。
- **包结构**：`.aix` 本质是 zip，内含 `Payload/main.wasm`、`source.json`、`filters.json`、`settings.json`、`icon.png`。
- **运行时**：官方用 `wasm3` 解释器；Nemu 在 iOS 上放进不持久化的 WKWebView Worker 用 WebKit 自带 WASM 引擎跑。
- **宿主开放接口**：7 组 imports——`std`、`env`、`defaults`、`net`、`html`、`js`（含 WebView 读写 Cookie）、`canvas`（画布按矩形复制像素）。
- **实战源码剖析（E 站与禁漫）**：
  - **E 站**：[`sources/multi.ehentai/src/lib.rs`](https://github.com/Aidoku-Community/sources/blob/main/sources/multi.ehentai/src/lib.rs)
    - `register_source!(EHentai, Home, ListingProvider, DeepLinkHandler, ImageRequestProvider, DynamicListings)`。
    - 首页采用**流式局部更新**：先用 `send_partial_result` 推空骨架，再并发 `Request::send_all` 拉 5~6 个接口，每块回来再推 `BigScroller` / `MangaList` / `Scroller` 组件。
    - 详情页把整个画廊包装成 1 话漫画；`get_page_list` 把 `gid/imgkey/mpvkey` 放进 `PageContext`，由 `get_image_request` 按需解析真实图床地址。
    - ExHentai 登录靠 `settings.json` 文本框手填 `ipb_member_id` 与 `ipb_pass_hash`。
  - **禁漫**：[`sources/zh.jmcomic/src/lib.rs`](https://github.com/Aidoku-Community/sources/blob/main/sources/zh.jmcomic/src/lib.rs)
    - `register_source!(JMComic, Home, ListingProvider, PageImageProcessor, DeepLinkHandler, BasicLoginHandler, NotificationHandler)`。
    - 图片重排实现 `PageImageProcessor.process_page_image`，从 `PageContext` 读 `ep_id` 和文件名算切块数，调用 `Canvas.copy_image` 倒序搬移横条；API 响应的 AES 解密在 WASM 内部完成。
- **跨边界通信与 UI 限制**：
  - 所有返回结构体用 `postcard` 序列化到 WASM 线性内存，传指针给宿主反序列化后交给固定原生模板渲染。
  - **核心局限**：页面流固定（首页/列表/搜索 → 详情 → 阅读器 + 设置页），跳转只传 `Manga.key` / `Chapter.key` / `Listing.id`；**无任何自定义 `action` 按钮、弹窗或写操作接口**（仅设置页有 `SettingValue::Button` + `handle_notification`）。

### 2. Venera（纯 JS 类 + QuickJS）
- **仓库与文档**：[venera 主仓库](https://github.com/venera-app/venera)（已停更）、[源开发文档](https://github.com/venera-app/venera/blob/master/doc/comic_source.md)、[JS API 文档](https://github.com/venera-app/venera/blob/master/doc/js_api.md)、[venera-configs 规则库](https://github.com/venera-app/venera-configs/tree/main)（36 个 `.js` 文件）。
- **实战源码剖析**：
  - **E 站**：[`ehentai.js`](https://github.com/venera-app/venera-configs/blob/main/ehentai.js)（1570 行，61.7 KB）——支持 WebView/Cookie 登录、探索、分类、游标搜索、多收藏夹增删、评分、评论与评论投票、标签点击、EHEvent 检测。
  - **禁漫**：[`jm.js`](https://github.com/venera-app/venera-configs/blob/main/jm.js)（1112 行，38.3 KB）——支持账号登录、动态域名刷新按钮（`type: "callback"`）、点赞、评论、签到、`onImageLoad` 图片还原。
- **优点**：
  - 单文件即完整站点，类内自由组织状态和工具函数；原生 `async/await` 网络（`Network.get/post/fetchBytes` 返回 Promise）；内置 `Convert`（md5/hmac/AES/RSA）和 `UI.showMessage/showDialog/showInputDialog/showSelectDialog`。
  - 配有带 JSDoc 的 `_template_.js`，编辑器有补全，AI 也极易生成。
- **缺点**：
  - **页面与交互位仍是宿主写死**：`PageJumpTarget` 只能跳 `search` 或 `category`；交互只能塞进固定钩子，不能像 CatWeb 那样自定义页面和任意位置挂 `action`。
  - **图片处理写法很脏**：`jm.js` 把 `modifyImage` 代码拼成字符串返回，运行时在独立 Isolate 新建 JS 引擎去 `eval` 再跑像素操作，难以调试且无法捕获闭包变量（CatWeb 的矩形搬移协议明显更干净）。

### 3. Mihon / Keiyoushi（Kotlin `.jar` / APK）与 Unweb（JSON + 受限 JS）
- **Mihon**：[Keiyoushi 扩展源码](https://github.com/keiyoushi/extensions-source)（1731 个扩展），[禁漫扩展](https://github.com/keiyoushi/extensions-source/tree/main/src/zh/jinmantiantang)用 OkHttp 拦截器 + Android `Bitmap`/`Canvas` 重排图片。iOS 端需内嵌 JVM 并模拟 Android API，维护与审核风险最高。
- **Unweb**：JSON 规则（CSS / XPath / JSONPath / 正则）+ 4 个可选 JS 钩子（`beforeRequest`、`afterResponse`、`parse`、`transform`），域名白名单 + 导入授权机制值得 CatWeb 借鉴。

---

## 四、关键技术路线对比

### 1. 纯 JS 规则 vs 纯 WASM 规则（面向 CatWeb 的高自由度与强交互）

| 对比维度 | 纯 JS 规则 | 纯 WASM 规则 |
|---|---|---|
| **自由页面、任意跳转、Action** | **极佳**：直接返回原生 JS 对象（`{ select, toast, selected, refresh, open, error }`），新增交互形态零成本 | **繁琐**：需设计并版本化二进制 ABI（postcard/msgpack + 线性内存指针），每次加页面或 action 类型都要改 ABI 和 SDK |
| **多步异步交互流程** | **极佳**：原生 `async/await`（如弹窗选收藏夹 → POST → toast → 打开评论页） | **别扭**：WASM 调用默认同步，多步异步网络 + UI 交互需宿主阻塞或手搓状态机 |
| **写源门槛与 AI 辅助** | **低**：单文件 `.site.js` + `.d.ts`，改完即跑，ChatGPT/Claude 可直接产出可运行源 | **高**：需 Rust/AssemblyScript 工具链、编译打包，AI 难以脱离本地环境验证 |
| **图片重排与性能** | JS 只算矩形坐标数组，真正解码与像素搬运在 Rust 宿主，**性能完全不是瓶颈** | 计算密集占优，但像素搬运同样应交给 Rust 宿主，优势发挥不出来 |
| **工程维护成本** | CatWeb 已有 Rust + Boa，只需升级执行层与协议 | 需新增 wasmi 解释器、完整宿主 ABI、SDK crate、打包 CLI，工作量数倍 |
| **App Store 审核风险** | [审核指南 4.7](https://developer.apple.com/app-store/review/guidelines/) 明确允许解释执行的 JS 插件（不暴露原生 API） | 不在 4.7 明文白名单内，踩 2.5.2 的风险相对更高 |

**结论**：选 **纯 JS 规则**。

### 2. JS 引擎对比：Boa 0.22 vs QuickJS（`rquickjs`）

| 对比维度 | Boa 0.22（CatWeb 当前已接入） | QuickJS / `rquickjs` |
|---|---|---|
| **参考文档** | [`NativeFunction`](https://docs.rs/boa_engine/latest/boa_engine/native_function/struct.NativeFunction.html) / [`RuntimeLimits`](https://docs.rs/boa_engine/latest/boa_engine/vm/struct.RuntimeLimits.html) | [`rquickjs` GitHub](https://github.com/delskayn/rquickjs) / [docs.rs](https://docs.rs/rquickjs/latest/rquickjs/index.html) |
| **跨端构建（iOS/Android/Win）** | **纯 Rust，零折腾**（已在 `rust/Cargo.toml` 中） | 需编译 C 库，iOS/Android 无预生成绑定需开 `bindgen`（依赖 libclang），Windows MSVC 仍为实验状态 |
| **异步 Promise 支持** | `NativeFunction::from_async_fn` 原生返回 Promise（要求闭包 `Copy`） | `futures` feature 提供 `AsyncRuntime` / `AsyncContext`，与 tokio 契合度极佳 |
| **资源限制与防卡死** | 仅支持**循环次数**与**递归深度**上限（JS `try/catch` 无法捕获）；**无内存上限、无墙钟超时** | 原生支持 **`set_memory_limit`**（防大数组 OOM）与 **`set_interrupt_handler`**（按耗时掐断） |
| **启动速度与内存占用** | 相对偏重，解析/搬像素放宿主后一般够用 | 极轻量、启动快、移动端实战成熟（Venera 等采用） |

**结论**：**先继续用 Boa 0.22** 把纯 JS 规则协议定型，补齐循环/递归上限；**把引擎封装在独立 Rust trait 后**，避免业务逻辑耦合 `boa_engine::JsValue`，后期按需无痛切换 `rquickjs`。

---

## 五、CatWeb 现状盘点（当前代码基线）

本地仓库路径：`/workspace/CatWeb`

- **已有良好基础（可直接演进或复用）**：
  - `rust/Cargo.toml`：已集成 `boa_engine 0.22.0`、`xmloxide`、`serde_json_path`、`image`、`aes`/`md-5`/`sha1`/`sha2`、`reqwest`、`rusqlite`。
  - `rust/src/api/parser.rs` & `rust/src/parser/page_script.rs`：已有 `run_page_script`，已把 `xmloxide` 的 CSS/XPath、词典、`$fetch` 接进 Boa 并返回 JSON。
  - `rust/src/parser/image_transform.rs`：已有“脚本算矩形数组、Rust 搬像素”的安全高效图片还原协议。
  - `lib/data/site_runtime/site_executor.dart`：已有抽象接口 `SiteExecutor`、`SiteOperation`、`ExecutionResult`、`page_script_result.dart`、`action_executor.dart`。
  - `lib/data/site_runtime/rule_risk.dart`：已有导入规则风险检查基础。
- **现有 JSON 规则的痛点（促使转向 JS 优先）**：
  - `lib/data/site_runtime/site_definition.dart`（724 行，41 个 sealed class / enum）过于庞大；存在 7 种脚本且各自可用 API 不一致。
  - `lib/data/demo_sites/ehentai_debug_definition.dart` 中塞了 16 处字段 JS；`jmcomic_definition.dart` 中用 `_albumGroupScript` 硬凑分组、把图片上下文拆两段脚本拼 JSON 字符串传递。
  - `rust/src/parser/script.rs:624` 与 `page_script.rs:42` 未设置 `RuntimeLimits`；脚本走 Rust `reqwest` blocking 而主请求走 Dart Dio，两套网络栈导致 `Set-Cookie` 不互通；缺少日志接口和脚本 API 版本号。

---

## 六、最终确定的架构方案：JS 优先，JSON 为辅

### 1. 分层架构

```text
┌──────────────────────────────────────────────────────────┐
│  作者层（两种写法，统一产物）                                │
│  1. 纯 JS 规则（.site.js）—— 复杂站、强交互、自定义页面与跳转   │
│  2. 精简 JSON 规则 —— 80% 常规站，可视化编辑 + 一键导出为 JS   │
└───────────────────────────┬──────────────────────────────┘
                            │ 内置轻量 JS 运行器解释 JSON / 直接加载 JS
                            ▼
┌──────────────────────────────────────────────────────────┐
│  统一 JS 站点运行时（Rust trait 抽象：先 Boa 0.22，可换 rquickjs）│
│  - 统一生命周期：pages[id].load / actions[id] / transforms[id]│
│  - 统一安全护栏：api 版本号、能力/域名白名单、循环/递归/超时限制  │
└───────────────────────────┬──────────────────────────────┘
                            │ 宿主原生能力（重活全在 Rust / Dart）
                            ▼
┌──────────────────────────────────────────────────────────┐
│  宿主能力层（ctx）                                         │
│  - ctx.http（与主请求共用同一网络/Cookie/代理/CF 管线，async） │
│  - ctx.html / ctx.xml / ctx.json（DOM 留 Rust，返回句柄查询）  │
│  - ctx.crypto（md5/sha/hmac/aes/base64） & ctx.dict（词典） │
│  - ctx.store（站点键值存储） & ctx.log（调试日志）            │
│  - ctx.ui（select / input / confirm 等交互回调）             │
│  - 图片转换器（JS 返回矩形搬移指令，Rust 负责解码与像素拼接）    │
└───────────────────────────┴──────────────────────────────┘
                            │ 统一页面模型 & Action 返回协议
                            ▼
┌──────────────────────────────────────────────────────────┐
│  Flutter UI 层（复用现有 list / gallery / reader / action UI）│
└──────────────────────────────────────────────────────────┘
```

### 2. 纯 JS 站点协议草图（仅示意，待细化）

```js
// jm.site.js
export default defineSite({
  id: "jm",
  version: "1.0.0",
  api: 1,
  capabilities: ["net:18comic.vip,cdn-*", "cookies", "storage"],

  pages: {
    category: {
      kind: "list",
      tabs: ["每周必看", "同人", "单本"],
      async load({ tab, page, search, filters }, ctx) {
        const res = await ctx.http.get(`${api}/categories/...`, { params: { page } });
        return { items: res.json().content.map(toItem), next: page + 1 };
      },
    },
    album: {
      kind: "gallery",
      async load({ id }, ctx) {
        const a = await apiGet(ctx, `/album?id=${id}`);
        return {
          title: a.name,
          tags: a.tags,
          groups: a.series.length ? a.series : [{ id, title: a.name }],
          target: { page: "chapter" },
        };
      },
      actions: ["favorite", "openComments"],
    },
    chapter: {
      kind: "reader",
      async load({ id }, ctx) {
        const c = await apiGet(ctx, `/chapter?id=${id}`);
        return {
          images: c.images.map((f) => ({
            url: `${cdn}/media/photos/${c.id}/${f}`,
            context: { epId: c.id, filename: f },
            transform: "jmUnscramble",
          })),
        };
      },
    },
    comments: {
      kind: "list",
      async load({ id, page }, ctx) {
        /* 自定义评论列表页 */
      },
    },
  },

  actions: {
    favorite: async (event, ctx) => {
      if (!ctx.store.get("loggedIn")) return { error: "请先登录" };
      const folder = await ctx.ui.select("选择收藏夹", await listFolders(ctx));
      if (folder == null) return {};
      await apiPost(ctx, "/favorite", { aid: event.id, folder });
      return { selected: true, toast: "已收藏" };
    },
    openComments: (event) => ({
      open: { page: "comments", params: { id: event.id } },
    }),
  },

  transforms: {
    jmUnscramble(img) {
      /* 计算切块并返回矩形搬移数组，宿主搬像素 */
    },
  },
});
```

### 3. JSON 规则的定位与瘦身清单
- **运行方式**：运行时用 App 内置的通用 JS 解释器执行精简 JSON（避免字符串拼接代码生成的转义坑）；编辑器里额外提供 **“导出为 JS（Eject）”** 按钮，把 JSON 转成可读的 `.site.js` 源码，方便用户无缝升级到高级自定义。
- **保留**：页面类型与跳转目标（`item` / `reader` / `group`）、分页、CSS / XPath / JSONPath + 正则与默认值、镜像组 / 请求头 / Cookie / 安全模式、图片转换器矩形协议、与 JS 共用的 `action` 绑定协议。
- **砍掉（全部交由纯 JS 规则承担）**：
  - `SelectorScript.javaScript`（仅保留 `replace` 映射表）
  - `postProcessScript`（结果后处理脚本）
  - 请求/响应处理器里的加解密与动态签名脚本
  - `EndpointSource.script`（整页脚本直接归纯 JS）
  - 复杂插值语法（只留 `${x}` 与 `${parent:x}`）
  - 未接入的列表筛选、`additional` 附加请求、多套 `$var` 作用域

### 4. 风险分级与安全边界
- 沿用并升级 `lib/data/site_runtime/rule_risk.dart`：
  - **纯 JSON 规则**：标记为“纯声明式、无任意脚本”。
  - **纯 JS 规则**：必须声明 `capabilities`（如允许访问的域名列表、`cookies`、`storage`），导入时向用户明确展示权限并确认。
- 所有 JS 调用强制经过统一资源限制（循环上限、递归上限、未来切 QuickJS 后加内存与墙钟超时）。

---

## 七、后续详细设计待定清单（有空时逐项敲定）

1. **核心类型协议（`api: 1` + `.d.ts`）**：敲定 `list` / `gallery` / `reader` / `autocomplete` 四种页面的标准返回字段、分页游标格式、以及跨页 `open({ page, params })` 参数约定。
2. **Action 交互协议升级**：在现有 `select / toast / selected / refresh / search / open / error` 基础上，决定是否新增 `input`（评论输入框）、`confirm`（确认弹窗）、`form`（多字段表单）以及全局/局部刷新粒度。
3. **网络与 Cookie 统一**：决定 `ctx.http` 是通过 FRB 回调走 Dart Dio（天然共用 CookieJar / 代理 / WebView 登录 / 未来 Cloudflare 过盾），还是 Rust `reqwest` 与 Dart 同步 CookieJar。
4. **Rust JS 引擎抽象 trait**：定义最小 `JsSiteEngine` trait（`load_site` / `call_page` / `call_action` / `call_transform`），先用 Boa 0.22 实现，确保 DOM 句柄（`node_ref`）跨边界调用性能可接受。
5. **精简 JSON Schema 与 Eject 导出器**：确定精简后的 JSON v2 字段，写内置通用 JS 运行器与 JSON → `.site.js` 代码生成器。
6. **调试与测试体验**：给纯 JS 规则配套 `ctx.log` 调试面板，以及脱离 UI 的离线单测工具，方便自己和社区写源、配合 AI 生成源。
