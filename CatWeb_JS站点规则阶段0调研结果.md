# CatWeb JS 站点规则阶段 0 调研结果

2026-12-18 · 已完成静态实验 · 未进行站点运行验收

阶段 0 已找到可复现的路径：**TypeScript Compiler API 负责结构与类型校验、公开类型生成和静态声明读取，esbuild 插件负责页面 setup 转换和单文件打包，MagicString 负责源码映射。** EH、JM、Safebooru 均已改写为 TS 原型并成功构建。三份 JS 产物通过 Boa 0.22.0 的纯语法解析。

工程位于 [rules/phase0](rules/phase0/README.md)，与当前 Dart 规则并存。按本轮要求，阶段 0 提前提供了 JM、Safebooru 的 TS 源码；阶段 6 的运行、离线缓存和三站功能验收仍未开始。

## 环境与复现

| 工具 | 实测版本 | 用途 |
| --- | --- | --- |
| Node.js | 26.3.0，macOS arm64 | CLI 与验证进程；工程声明最低 Node 22，未另测 Node 22 |
| TypeScript | 5.9.3，锁定 | Compiler API、Language Service、完整类型检查 |
| esbuild | 0.27.2，锁定 | TS 转译、模块合并、IIFE 单文件输出 |
| MagicString | 0.30.21，锁定 | 页面 setup 转换及输入 source map |
| @jridgewell/trace-mapping | 0.3.31，锁定 | 校验构建后的映射位置 |
| Boa | 0.22.0，沿用 Rust Cargo.lock | `Script::parse`，不执行 JS |

EH 分页测试需要 libxml2 的 `xmllint`。在 `rules/phase0` 运行 `npm ci`、`npm run check`、`npm run build`、`npm run verify`。最后一个命令包含 23 组验证，输出本次可重建的 `dist/verification.json`。本轮记录保存在 [验证快照](rules/phase0/validation/phase0-verification.json)。Boa 命令见工程 README。

编辑器验证调用真实 TypeScript Language Service，覆盖补全、Quick Info、跳转和增量诊断；未对 VS Code GUI 做人工验收。工作区文件已配置工程 TS 版本。

## 0.1 参数推导边界

输入为真实 EH 列表、画廊和 Reader，以及 [导航正反例](rules/phase0/fixtures/navigation.ts)。`strict`、`exactOptionalPropertyTypes`、`noUncheckedIndexedAccess` 均开启。反例使用 `@ts-expect-error`，某一行被错误放过会产生 TS2578，使验证失败。

| 输入／操作 | 预期 | 实测 | 承担层次 |
| --- | --- | --- | --- |
| 只要求字符串 id 的 JM 专辑，直接 `target: Album` | 允许 | 通过 | TS |
| id 外只有可选 category | 允许直跳 | 通过 | TS |
| EH Gallery 或 Reader 只传页面引用／`{page, passPages}` | 必须要求 token | 两种简写均拒绝 | TS 重载 |
| EH 显式映射 id、token | 允许 | 通过，实际条目的 context.token 推导为 string | TS |
| 显式指定部分泛型、将 EH 赋给仅需 ID 的引用 | 不允许丢失 token 约束 | 列表直跳、映射和画廊 Reader 漏参均拒绝，补全目标泛型与参数后通过 | TS，PageRef 的参数类型保持不变性 |
| EH 与 JM 联合目标 | 直跳须所有目标均接受 ID，映射按分支校验 | 拒绝漏参，可用 Navigation<typeof Gallery \| typeof Album> 标注正确分支 | TS，分发条件类型 |
| 显式映射缺 token／token 为 number | 定位调用方 | 拒绝，常见 TS2769，嵌套原因含缺字段或类型不匹配 | TS 重载、NoInfer |
| 只用 initial.title 携带 token | 不能补必填参数 | 拒绝 | TS |
| self 仅 id／显式完整映射 | 与目标参数规则相同 | 默认 id 可直跳；EH self 直跳、缺参、错类型、initial 补参均拒绝 | TS |
| XPath 节点未经 nodeType 收窄就调用 getAttribute | 拒绝 | 拒绝；收窄为 ELEMENT_NODE 后可调用 url | TS |
| 业务数据显式包含 `title: undefined` | 拒绝 | 拒绝 | TS，实际传递校验仍待宿主实现 |

发现过一个静默漏检：把直接目标和导航回调放进同一个条件联合类型后，和 Provider／条目推导组合时，回调目标泛型会退化为宽泛 Ref，缺 token 或 token:number 均可能通过。失败签名及两条输入保存在 [inference-boundaries.ts](rules/phase0/fixtures/inference-boundaries.ts)。当前 SDK 对直接目标和映射回调使用独立重载，正式反例全部命中。单独的简化导航函数可能不会复现这个问题，必须带真实 Provider 推导一起测。

这仍是静态类型系统：`any`、类型断言、纯 JS 和非有限数值无法仅靠声明保证安全；实际传递的数据、权限和页面实例必须由运行时校验。`passPages` 当前只检查声明形状，不证明两个提供器的数据与分页语义兼容。

## 0.2 页面公开类型

文件命名的来源、解析顺序、生成流程和作者操作见[页面公开类型的生成与解析](rules/phase0/PAGE_PUBLIC_TYPES.md)。`.public` 是阶段 0 的实现选择，设计文档只要求自动生成公开类型，并未规定该后缀。

| 方案 | 输入与预期 | 实测／原因 |
| --- | --- | --- |
| 原生 declaration emit | 直接默认导出 Reader，局部变量默认导出 Gallery；希望隐藏 page/main | 两种都输出 PageInstance，导入方仍见实例，失败 |
| 同目录 `.public.d.ts` + moduleSuffixes | 希望优先选择公开声明 | 失败。TS 先尝试全部 `.ts` 候选，再尝试 `.d.ts`；同名源码存在时提前命中。verify 在临时工程保留自动最小复现 |
| 自动生成 `.public.ts` + moduleSuffixes | 外部是 PageRef，内部仍是 PageInstance | 通过。外部补全只有 kind；page/main/source/on/params 均不出现，访问 page/main 报 TS2339 |
| export interface、export type、具名 type re-export | 允许类型共享 | 通过，JM Reader 的 ImageContext 已用于消费方验证 |
| 额外 const/function/value re-export/export * | 只能有一个运行时默认导出 | CLI 拒绝，错误包含原始文件、行、列 |

页面命名为 `*.list.ts`、`*.gallery.ts`、`*.reader.ts`。CLI 接受直接默认导出 define 调用，以及先存入顶层局部变量再默认导出。参数通过显式 `defineParams<T>()` 给出，生成器保留类型声明、类型导出和导入，再生成 `PageRef<T>`。CLI 还比较实际返回实例与公开投影的参数，拒绝不一致结果。此原型没有实现任意工厂、任意值表达式或复杂 `typeof` 依赖的声明展开。

这些公开文件仅用于编辑器／tsc；打包器绕过 `moduleSuffixes`，读取真正的页面源码。产物输入清单验证没有误打包 `.public.ts`。类型投影无法提供运行时隔离：当前只有 setup 注册结构，尚无正式 registerPage 实现。

## 0.3 编辑器、命令行与增量更新

| 操作 | 预期 | 实测 | 触发方式／限制 |
| --- | --- | --- | --- |
| 干净副本，删除全部生成物后生成并检查 | catweb 导入与工程可解析 | 普通 tsc --noEmit 通过 | 首次 npm ci 后 generate；build/check 也自动生成 |
| `import { ... } from 'catweb'` 补全 | SDK 定义可见 | defineList、defineGallery、defineReader、defineParams、defineMeta、defineSite 均出现 | tsconfig paths，不要求编辑器插件 |
| 裸导航回调中尚未填完的 `params: {}` | 希望提示 id/token | **仅提示 id**，未达到完全无注解补全 | 回调完成后缺参仍报错，不能把这一项算成补全成功 |
| 回调标注 `Navigation<typeof Gallery>` 返回类型 | 提示目标参数 | 提示 id、token | EH 各列表已采用；self 处使用 `satisfies GalleryParams` 提供参数对象上下文 |
| 页面内部访问实例 | 补全 page/main/source/on | 通过 | 与外部公开投影同时成立 |
| 跳转页面／SDK 符号 | 有可用定义位置 | 页面跳至 `.public.ts`，SDK 跳至 sdk/catweb.d.ts | 页面暂不能一键跳回原始 setup 源码，需打开同名文件 |
| 外部 `Gallery.page` | 编辑器和 CLI 同时报错 | 两者均 TS2339，定位消费方 | 同一份 tsconfig 和生成物 |
| 将真实画廊 defineParams 的 token 改为 number | CLI 与同一个 LS 都跟进 | 调用方出现错误，Quick Info 变成 token:number | generate 后更新；验证在临时副本完成，不修改用户源码 |
| watch 保存错误参数再恢复 | 自动再生成、报错和恢复 | 通过真实文件监听与子进程测试 | 监听 sites/**/*.ts，100ms 防抖，忽略生成物；SDK/tsconfig 变化须重启 |

编辑器不会凭空执行生成器。若不运行 generate/watch，参数投影可能过期；无生成物时还可能回落到实例源码。这是作者工具的必要准备步骤。当前仅有显式命令／watch，不声称编辑器打开工程即自动完成所有生成。

## 0.4 转换、打包与 Boa

| 工具／方案 | 输入 | 实测与职责 |
| --- | --- | --- |
| TS transpileModule | `const count: number = 'wrong'` | 接受，无语义诊断；只能转译，不能代替完整检查 |
| TS Compiler API / tsc | 三站和正反例，解析导出类型 | 执行完整语义检查、结构检查、参数投影一致性检查；适合负责类型与静态结构 |
| 原生 declaration emit | 真实 Reader/Gallery | 可输出声明，但不会自动缩小公开面；无需把完整 emit 当成隔离机制 |
| 单独 esbuild 转译 | 相同 number=string 输入 | 同样接受；打包前必须检查类型 |
| esbuild + CatWeb 页面插件 | 三站多文件输入 | 每站生成一个 IIFE `.site.js`；额外 `.map` 为调试文件，`.meta.js` 仅为文件头 |
| 循环页面引用 | EH Home ↔ Gallery | 构建通过；6 个 EH 页面均注册 setup，defineList/Gallery/Reader 调用不在模块初始化层直接执行 |
| 普通模块共享 | EH parser、JM api、Safebooru posts | 每站输入清单中各只有一个模块，保留普通打包共享语义 |
| 页面顶层 await | 正反例输入 | CLI 拒绝并给出源码位置；改放异步 load/on(load) |
| 普通模块顶层 await | 最小输入，IIFE 输出 | esbuild 拒绝；首轮不支持。异步函数内 await 保留 |
| 源码映射 | EH setup 内修改标题语句 | 构建输出准确映射回 album.gallery.ts 第 68 行；验证行号随源码自动计算 |
| Boa 0.22.0 | 三份最终 .site.js | Script::parse 全通过；证明语法可解析，不证明宿主 API 或异步行为可用 |

页面转换将 import 保留在模块顶层，把实例构建和页面内语句放进 registerPage 的 setup 工厂；默认导出先保存在局部变量，执行后续语句后才 return，避免原始默认导出后还有代码时提前退出。MagicString 的输入映射继续交给 esbuild，不能只靠拼接字符串就声称源码位置正确。

**选型建议**：阶段 1 沿用该分工，先实现 registerPage 与宿主 SDK，验证循环引用、同页多开、setup 惰性执行、普通模块按环境共享和纯 JS 隔离。验证器额外用 Node.js 模拟 SDK 执行 EH 的画廊和 Reader setup，确认阅读和预览沿用当前画廊参数、推荐跳转使用推荐作品参数。用 xmllint 对三个独立页码单元格和无分页栏样本求值，分别得到 3 和 1。真实宿主及多实例隔离仍待阶段 1 验证。不要为满足补全而立即引入自定义语言服务插件；先使用生成的类型投影，保留返回类型／satisfies 的显式提示方式。

## 0.5 静态元数据与 settings

从 site.ts 的命名导入（含别名）识别 defineMeta，通过 AST 读取字面量，不 import 或执行规则。拒绝字段标识符、字符串拼接、函数调用、插值模板、对象展开和动态计算；错误指向原始源码。三站 `.site.js` 和 `.meta.js` 的文件头内容一致，独立文件头可直接 JSON.parse 读取。生成器要求顶层 const 持有 defineMeta 返回值，默认导出的 defineSite 必须直接引用该常量。拒绝顶层展开、计算字段、动态替换和同名遮蔽。完整权限和安装 schema 尚未实现。

settings 与 meta 复用同一静态字面量读取器。目前只实验 switch 和 select：EH 的 translateTags 生成 readonly boolean，language 生成 `'chinese' | 'japanese'`，错误字段和修改只读值会报错。类型与取值注册在每站的 settings.generated.ts 中，通过宿主 getSettings 获取；没有把三站的设置揉成全局联合，也没有实现正式设置持久化或保存后的页面重建。

## 三站转换范围与后续边界

| 站点 | 已转写的行为声明 | 变化及未验证项 |
| --- | --- | --- |
| EH | 首页／热门／关注／收藏，动态收藏夹，nextUrl，id/token，Gallery 首批预览、独立 Reader list/image、60 秒显式缓存、裁剪、标签词典显示、搜索建议、筛选及收藏动作 | 不再传父页原始 HTML；证书绕过未沿用。收藏动作改成 async 与原生选择框声明。登录、响应缓存、HTTP 错误语义和写操作结果均未实测；未添加阶段 1 专用独立评论样本 |
| JM | 分类／榜单复用列表、特殊搜索结果、80 条分页、专辑和评论分开 Source、章节与模板并发、MD5 签名、AES 解密、镜像／图片请求头、矩形还原 | 无章节专辑声明为直接阅读，不再生成虚拟章节。当前 load 是原型自定义取数入口；JSON 响应接口假定类型而非做完整运行时 schema 校验。未检验真实 API、图片像素和 Reader 导航 |
| Safebooru | XML count，未知总数省略而 0 保留，pid=0，50 条分页，可选 tags，sample/file 各档图与尺寸回退，列表和 Reader 复用 posts，passPages | 没有验证分页副本、定位第 120 张、图片下载或后台从首页收集 |

生成产物依赖尚未实现的 `globalThis.__catweb`，**不保证能执行，不能当作现有应用可安装规则发布**。本阶段未改 Flutter、FRB、Rust 运行时或内置 Dart 模板入口；Rust 只增加了不执行脚本的语法检查 example。未运行整套 Flutter/Rust 单元测试，因为没有改动应用运行逻辑。
