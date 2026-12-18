# 页面公开类型的生成与解析

本文说明阶段 0 中 `.public.d.ts` 的来源，以及当前采用的 `.public.ts` 生成方案。实现位于 [tools/cli.mjs](tools/cli.mjs)，对应[设计决策](../../CatWeb_JS站点规则设计决策.md)第 14 节的页面引用与实例隔离要求。

`.public` 是阶段 0 实验选择的文件后缀。设计文档要求 CLI 自动处理页面公开类型，没有指定这个文件名。TypeScript 不会自动创建 `.public.d.ts` 或 `.public.ts`，这些文件由 CatWeb 实验 CLI 生成，作者无需手写。

## 为什么需要单独的公开类型

页面文件内部需要访问实例的 `page`、`main`、`source` 和 `on`；其他文件导入该页面时，只需要导航引用和目标参数类型。

例如 EH 画廊内部可以操作标题和注册生命周期：

```ts
// album.gallery.ts
import { defineGallery, defineParams } from 'catweb';
import { parseGallery, type GalleryParams } from './parser';

const params = defineParams<GalleryParams>();
const gallery = defineGallery({
  params,
  url: '/g/{id}/{token}/',
  parse: parseGallery,
});

gallery.on('load', () => {
  gallery.page.title = gallery.page.title?.trim() ?? '';
});

export default gallery;
```

列表文件仍使用普通导入：

```ts
import Gallery from './album.gallery';
```

列表应能推导出 `Gallery` 要求 `{ id: string; token: string }`，但不应获得 `Gallery.page` 或 `Gallery.main`。直接对原始页面运行 TypeScript 声明生成，会保留返回值的 `PageInstance` 类型；改成 `export default defineGallery(...)` 也不会自动隐藏实例。因此需要 CLI 生成一个更小的公开类型。

## `.public.d.ts` 为什么没有采用

阶段 0 最初尝试生成以下文件：

```text
album.gallery.ts              作者编写的页面
album.gallery.public.d.ts     CLI 生成的公开声明，已弃用
```

同时配置：

```json
{
  "compilerOptions": {
    "moduleSuffixes": [".public", ""]
  }
}
```

预期是让 `import Gallery from './album.gallery'` 优先取得公开声明。TypeScript 5.9.3 的实测结果不符合这一预期：在本工程的 Bundler 模块解析配置下，与本例有关的候选中，`album.gallery.public.ts` 和 `album.gallery.ts` 会早于 `album.gallery.public.d.ts` 被尝试。原始 `.ts` 存在时，解析已经命中源码。

`moduleSuffixes` 调整的是同一类扩展名候选的后缀顺序，不能让 `.public.d.ts` 自动越过 `.ts` 源码。将声明文件放在旁边，也不会覆盖同名源码的导出类型。

这个结论针对本工程的文件布局和解析配置，不意味着 `.d.ts` 无法描述页面公开类型。独立类型包、其他目录布局或额外解析机制仍可使用声明文件，本轮没有实现这些方案。

失败场景保存在 [tools/verify.mjs](tools/verify.mjs)：验证器在临时工程中把 `.public.ts` 改名为 `.public.d.ts`，确认消费方重新获得实例成员。测试结束后删除临时工程。

## 当前 `.public.ts` 方案

当前生成文件与源码使用相同的 `.ts` 扩展名，使 `moduleSuffixes` 可以先选中公开文件：

```text
album.gallery.ts             作者编写的页面
album.gallery.public.ts      CLI 生成的公开类型投影
```

公开文件的核心内容如下。实际生成器还会保留页面中的导入、类型声明和类型导出。

```ts
// album.gallery.public.ts，自动生成
import type { GalleryParams } from './parser';

declare const _page: import('catweb').PageRef<
  GalleryParams,
  import('catweb').ListItem,
  'gallery'
>;

export default _page;
```

`declare const` 只声明类型，没有创建页面实例。这个 `.ts` 文件只供类型解析使用，不是可独立执行的页面模块。

同一份页面源码由两个入口检查：编辑器和 tsc 直接检查 `album.gallery.ts` 时，局部变量 `gallery` 仍是完整实例；其他文件通过普通 import 解析页面时，先命中 `.public.ts`，获得 `PageRef`。

| 环节 | 使用的文件 | 结果 |
| --- | --- | --- |
| 页面内部的类型检查 | 作者的 `.gallery.ts` | 可操作本页实例 |
| 其他模块导入页面 | 生成的 `.gallery.public.ts` | 保留目标参数，隐藏实例成员 |
| JS 转换与打包 | 作者的 `.gallery.ts` | 页面代码进入 setup 工厂 |
| 发布 | `dist/*.site.js` | 不携带 `.public.ts` 模块 |

## CLI 如何生成和检查

`generate()` 扫描 `sites/` 下的 `*.list.ts`、`*.gallery.ts`、`*.reader.ts`，读取 AST，并执行以下处理：

1. 检查默认导出来自 `defineList`、`defineGallery` 或 `defineReader`，支持直接默认导出调用和顶层局部变量默认导出。
2. 从配置中的显式 `defineParams<T>()` 取得参数类型；没有声明时使用 `{ id: string }`。
3. 保留页面中的导入、接口、类型别名和类型导出，生成只默认导出 `PageRef` 的 `.public.ts`。
4. 仅在内容变化时写入文件，并清理已失去对应页面源码的公开文件。

页面只允许一个运行时默认导出。`export interface`、`export type` 及显式类型再导出可保留；额外的运行时值导出会被 CLI 拒绝。共享函数、常量和状态应放在普通 TS 模块中。

`check()` 在完整 TS 检查通过后，还会比较源码实例与公开投影的参数类型，要求两者可以相互赋值。这样可以发现从共享配置隐式注入参数等造成的投影不一致。这个额外检查属于 CLI，单独执行 `tsc --noEmit` 不包含它。

生成器目前只支持上述明确的页面结构；任意工厂表达式、复杂 `typeof` 依赖或任意值推导的声明展开，尚未实现。生成的公开引用也统一使用 `ListItem`，没有完整公开页面内部的条目上下文类型。

## 如何使用和更新

在 `rules/phase0` 中执行：

```sh
npm ci
npm run generate
npm run check
```

日常开发使用 `npm run watch`。保存 `sites/**/*.ts` 会触发生成、完整检查和重新打包；生成文件本身被忽略，避免重复触发。修改 SDK 或 tsconfig 后需重启 watch。

`check` 和 `build` 都会先生成公开类型。编辑器不会自动执行 CLI：首次打开工程前需要生成，修改页面参数后也需要 generate 或正在运行的 watch。生成物缺失时，解析可能回落到源码；生成物过期时，消费方可能仍看到旧参数。

作者始终导入 `./album.gallery`，不要显式导入 `./album.gallery.public`，不要手改生成文件。`.public.ts` 已加入忽略规则，可由命令重建；工作区默认隐藏这些文件。编辑器“跳转到定义”目前会打开公开文件，查看实现需打开同名页面源码。

公开投影保留参数类型，但不能消除所有上下文推导限制。EH 导航回调建议标注 `Navigation<typeof Gallery>` 返回类型，使未填完的 `params` 对象也提示 `id` 和 `token`；完整示例见 [README](README.md)。

## 与打包和运行时的边界

esbuild 使用独立的 `tsconfigRaw`，不沿用用于公开投影的 `moduleSuffixes`。页面插件读取原始源码，将模块导入保留在顶层，把页面实例构建和页面内代码转换为 `registerPage(..., setup)`，再合并为单文件。自动验证检查打包输入中没有 `.public.ts`，避免把只有类型声明的投影当成实际页面。

公开投影只约束正常 TypeScript 使用方式。它不能阻止类型断言、`any`、直接访问源码路径或纯 JS 绕过类型检查，也不提供权限与实例的运行时隔离。运行时只能通过页面引用导航、进入时才执行 setup、同页多开彼此独立等要求，仍需阶段 1 的宿主实现与测试。

当前验证覆盖直接导出、局部变量导出、页面内外补全、导航参数正反例、参数变更后的 Language Service 与 CLI 更新，以及打包时排除公开文件。运行 `npm run verify` 可重现；完整结果见[阶段 0 调研报告](../../CatWeb_JS站点规则阶段0调研结果.md)。
