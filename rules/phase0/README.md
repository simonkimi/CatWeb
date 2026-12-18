# TS 规则阶段 0 实验工程

此工程把现有 EH、JM、Safebooru 规则改写成多文件 TS，用于检查作者体验和构建链路。SDK 是类型原型，JS 产物依赖尚未实现的 `globalThis.__catweb`；不能导入当前 Flutter 应用。完整结论见 [阶段 0 调研结果](../../CatWeb_JS站点规则阶段0调研结果.md)。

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

产物是 `dist/{eh,jm,safebooru}.site.js`、对应 `.meta.js` 和外置 source map。每站只有一个可执行 JS 文件；`.meta.js` 只含相同静态文件头。宿主可只读文件头，不执行规则。网络、页面实例隔离、响应式、缓存和 Flutter 展示均留待后续阶段。
