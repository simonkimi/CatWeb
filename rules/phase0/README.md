# TS 规则阶段 0 实验工程

此工程把现有 EH、JM、Safebooru 规则改写成多文件 TS，用于检查作者体验和构建链路。独立 Flutter 入口提供 `globalThis.__catweb` 供受控原型使用。主应用尚未接入新规则。完整结论见 [阶段 0 调研结果](../../CatWeb_JS站点规则阶段0调研结果.md)。

使用 Node.js 22 或更高版本。分页验证会调用 libxml2 的 `xmllint`，macOS 已自带，Debian 和 Ubuntu 可安装 `libxml2-utils`。从仓库根目录执行：

```sh
cd rules/phase0
npm ci
npm run generate
npm run check
npm run build
npm run verify
```

`build` 已包含生成、结构检查和完整类型检查。`verify` 运行 23 组验证，输出 `dist/verification.json`。其中 EH 样本在 Node.js 中使用模拟 SDK 调用构建产物的导航回调和预览解析器。增量开发运行 `npm run watch`，SDK 或 tsconfig 变化后需重启。

在 `site.ts` 顶层用 `const meta = defineMeta({...})` 声明元数据，通过 `export default defineSite({ meta, ... })` 直接引用该常量。支持显式写成 `meta: siteMeta`。站点配置最外层禁止展开与计算字段，防止静态声明被覆盖。

可以用 VS Code 打开 [catweb-rules.code-workspace](catweb-rules.code-workspace)，选择工程的 TypeScript 5.9.3。先运行 `generate`；编辑器本身不会生成公开声明。工作区隐藏生成文件，但跳转仍能打开它们。自动验证使用 TypeScript Language Service，没有进行编辑器 GUI 人工验收。

| 入口 | 对应现有规则 | 已改写内容 |
| --- | --- | --- |
| [EH](sites/eh/site.ts) | `lib/data/demo_sites/ehentai_debug_definition.dart` | 首页、热门、关注、收藏、画廊、独立 Reader；搜索提示、筛选、收藏动作与词典显示 |
| [JM](sites/jm/site.ts) | `lib/data/demo_sites/jmcomic_definition.dart` | 分类、榜单、搜索、专辑、章节 Reader；签名、解密、镜像、并发评论、图片还原 |
| [Safebooru](sites/safebooru/site.ts) | `lib/data/demo_sites/safebooru_definition.dart` | XML 列表、可选搜索、独立 Reader、显式 passPages、各档图片地址 |

`*.list.ts`、`*.gallery.ts`、`*.reader.ts` 是页面。内部默认导出实例；CLI 自动生成同目录的 `*.public.ts`，仅用于 TypeScript 导入时的导航引用。`moduleSuffixes` 选择公开投影，esbuild 仍打包原页面源码。生成文件不要手改，也不要直接导入它们。

`.public` 是本轮实验选择的后缀，由 CLI 生成。最初尝试的 `.public.d.ts`、改用 `.public.ts` 的原因和生成流程，见[页面公开类型的生成与解析](PAGE_PUBLIC_TYPES.md)。

EH 导航建议显式标注返回类型，以便尚未填写完 `params` 时也获得 token 补全：

```ts
import { defineList, type Navigation } from 'catweb';
import Gallery from './album.gallery';
import { listing } from './lists';

export default defineList({
  ...listing,
  target: (item): Navigation<typeof Gallery> => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
  }),
});
```

不标注返回类型仍可检查完整调用的缺参和错类型；当前空对象补全仅提示 id。`self` 可在参数对象上使用 `satisfies GalleryParams` 获得完整补全。页面实例成员只允许在本页面内部使用。

若回调按条件选择页面，用 `Navigation<typeof Gallery | typeof Album>` 标注返回类型，每个分支分别返回匹配的页面和参数。直接跳转要求所有候选页面都接受单独的 ID。显式填写 `defineList` 的前几个泛型时，后续泛型会采用默认值。此时需为带必填参数的目标补全泛型，例如 `defineList<Document, ListItem, IdParams, typeof Gallery>`。完整正反例见 [navigation.ts](fixtures/navigation.ts)。

在仓库根目录运行 Boa 的纯语法验证：

```sh
cargo run --manifest-path rust/Cargo.toml --example check_site_syntax -- \
  rules/phase0/dist/eh.site.js \
  rules/phase0/dist/jm.site.js \
  rules/phase0/dist/safebooru.site.js
```

产物是 `dist/{eh,jm,safebooru}.site.js`、对应 `.meta.js` 和外置 source map。每站只有一个可执行 JS 文件；`.meta.js` 只含相同静态文件头。宿主可只读文件头，不执行规则。三站都进行类型检查和打包。EH 原型另有完整的页面交互回归，JM 与 Safebooru 使用脱敏响应检查解析。

## 阶段 4 本地 HTTP 回归

在本目录运行下列命令。先按仓库指南准备 Flutter 与 Rust 工具链。证书专项使用支持 `-addext` 的 OpenSSL 生成一次性自签名证书，仅测试客户端信任该证书。

```sh
npm run verify:phase4
npm run verify:phase4 -- --profile
npm run verify:phase4 -- --audit validation/phase4
```

前两条命令把结果写入单独的 `dist/phase4-*`。每个 EH 用例使用随机回环端口和独立临时安装。Profile 在 macOS 独立入口预热一次，再运行五轮。验收档案仅在本机保存，不提交到 Git。若本机没有 `validation/phase4`，先运行 Profile 验收，再把审计命令中的路径换成输出的 `PHASE4_OUTPUT` 目录。内存样本仍由 `verify:phase2` 和 `verify:phase3` 覆盖。参见[阶段 4 报告](../../CatWeb_JS站点规则阶段4宿主网络与安装隔离验收报告.md)。

## 阶段 5 独立前台

在仓库根目录生成并打开本地 EH 样本。保持窗口可见，以便桌面回放获取真实 Flutter 帧。

```sh
npm --prefix rules/phase0 run build:phase1
flutter run -d macos -t rules/phase0/dist/phase1/main.dart
```

入口使用新建的临时安装和回环服务器。打开第二项「星河」可测试收藏、预览和阅读。菜单里的 Cookie 管理可以切换测试登录状态。重载后按入口声明重新计算可见性。设置保存在该安装中，重新启动演示程序会创建新安装。不要输入真实账号信息。

```sh
npm --prefix rules/phase0 run verify:phase5
npm --prefix rules/phase0 run verify:phase5 -- --profile
npm --prefix rules/phase0 run verify:phase5 -- --audit validation/phase5
```

前两条命令使用独立的 `dist/phase5-*` 目录。第三条命令也可将路径换成控制台的 `PHASE5_OUTPUT`。Profile 记录第 0 轮预热和第 1 至 5 轮正式回放。`summary.json` 汇总请求、界面操作、增量、前台专项及文件摘要。原始记录和截图只在本机保留。

`dist/phase1/full.site.js` 和 `dist/phase1/eh.site.js` 都从 `sites/eh` 构建。前者供独立入口与收藏写入测试使用。后者通过 `tools/eh-acceptance.js` 接入 13 项历史回归所需的独立评论、受控异常与首项收藏操作。旧原型仅保留历史报告与本地审计材料。参见[阶段 5 验收报告](../../CatWeb_JS站点规则阶段5前台SDK与原生页面验收报告.md)。

## 阶段 6 图片仓库与离线测试

在仓库根目录运行。独立入口仅连接本机样本，使用临时测试安装。菜单「离线测试与切站」可以切换 EH、Safebooru 和 JM。在 Reader 中打开该菜单，选择画质并提交，可暂停、继续、清除在线缓存、查看离线文件及删除任务。跨进程恢复用例复用同一个测试目录，手动重启独立入口会创建新安装。

```sh
npm --prefix rules/phase0 run build:phase1
flutter run -d macos -t rules/phase0/dist/phase1/main.dart
npm --prefix rules/phase0 run verify:phase6
npm --prefix rules/phase0 run verify:phase6 -- --profile
npm --prefix rules/phase0 run verify:phase6 -- --audit validation/phase6
```

验证输出在命令打印的 `PHASE6_OUTPUT` 目录。审计参数也可直接指向该目录。完整 Profile 包含一轮预热、五轮正式回放和单独的进程恢复验证。原始证据目录不提交 Git。新规则的图片请求统一由 Rust 负责，历史阶段 4、5 的本地 Dio 记录仍可独立审计。

转换器见 [JM 示例](sites/jm/transform.ts)。在普通 TS 文件顶层直接调用 `defineImageTransform` 并具名导出，使用唯一字符串字面量 ID。计算只依赖传入的图片信息、纯函数和允许的计算工具。离线恢复按 ID 从当前包载入，页面闭包和旧版本脚本不会写入清单。
