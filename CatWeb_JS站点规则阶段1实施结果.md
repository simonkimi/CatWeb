# CatWeb JS 站点规则阶段 1 实施结果

EH 收藏列表、画廊、Reader 已在本地样本下贯通。规则由 TypeScript 构建，Rust 使用 Boa 0.22.0 执行，xmloxide 解析 HTML，@vue/reactivity 3.5.47 收集更新，FRB 2.13.0 向 Flutter 发送 UTF-8 字节。原有应用仍从 lib/main.dart 启动。

## 从源码启动

在仓库根目录准备 Flutter、Rust、Node.js 22 以上版本及 npm。macOS 需要 Xcode 和 CocoaPods。使用项目的 Flutter 版本和 Rust 工具链。

```sh
cp -n .env.example .env
flutter pub get
npm --prefix rules/phase0 ci
npm --prefix rules/phase0 run build:phase1
flutter run -d macos -t rules/phase0/dist/phase1/main.dart
```

[构建工具](rules/phase0/tools/phase1.mjs)在忽略提交的 dist/phase1 下生成独立入口、SDK、单文件规则、元数据、源码映射、样本和图片。入口将本地资源嵌入 Dart，避免给正式应用增加测试资源。修改 TS、SDK 或 HTML 后重新执行构建并重启。规则与 SDK 分别加载，SDK 命令入口仅由宿主持有。

## 手动检查

1. 首屏有山岚、星河和林间。选「风景」检查编号 0，再选「全部」并点击下一页，列表应有 5 项。第 2 页不含收藏夹名称，应保留第 1 页配置。
2. 打开调试面板，暂停 gallery。点击星河，观察初始标题和封面。comments 默认暂停。先放行评论，再放行画廊，检查评论保留、标题变为「星河 · 作品详情」。
3. 点加载更多，先预览再翻页，检查共有 5 张，预览期间没有 image 请求。点击单张进入阅读，切换或返回预览。画廊只保留 3 张缩略图。调试面板的 hit 表示 p=0 复用了原始响应，Reader 有自己的解析记录。
4. 重置后再进入画廊，点击阅读，在隐藏的画廊上放行评论。返回后可见评论。也可以让评论失败，检查主体和阅读入口仍可用。
5. 暂停开关决定后续请求的默认行为。对已等待的请求单独选择放行或失败。重置会重建 JS 环境，已有追踪记录按 runtimeId 区分。面板可复制 JSONL 及统计汇总。

## 实现与观测

- [本地样本](test/fixtures/js_runtime/eh/routes.json)仅使用合成作品、测试 token 和本地生成的几何图案。编号 1–9 的收藏夹共用一组简化条目。所有文档按 fixture.invalid 的路径与查询参数精确匹配，未匹配时直接报错。图片从 Dart 内存读取。image 请求统计对应单图 HTML 详情。
- [最小规则](rules/phase0/sites/eh-prototype/site.ts)复用阶段 0 的解析器和导航辅助函数。列表与 Reader 使用已有 ListResult，SDK 将其映射到分页 Map 和分类配置。画廊主体省略 comments，独立 Source 按完成顺序赋值。预览位置与作品参数分开传递。
- [Rust 宿主](rust/src/js_runtime/mod.rs)按会话独占工作线程，命令完成后处理 Boa 微任务。样本响应通过工作队列恢复 Promise。请求和缓存由 JS 管理，Rust 读取样本内容、管理 DOM 句柄。宿主不连接公网。当前只面向受控脚本，资源上限、正式权限和外部规则安装留待后续。
- [运行时](rules/phase0/runtime/index.js)使用私有注册表、冻结引用、独立 effectScope 和页面栈。隐藏实例继续更新，销毁时停止订阅、取消等待和释放文档。分页按 Map 键订阅，条目按展示标识更新。
- [Flutter 入口组件](lib/ui/js_prototype/app.dart)使用轻量原生页面和 IndexedStack。调试面板按实例列出请求、更新、错误。用 runtimeId、instanceId 和 batchId 关联 generated、sent、received、applied。frame 记录可见页面下一次帧回调，不代表独立 GPU 绘制时间。Rust 和 Dart 使用各自的单调时钟。sent.bytes 与 received.bytes 统计业务 JSON，控制事件、图片与 FRB 封装开销另计。

## 验证

```sh
npm --prefix rules/phase0 run verify
npm --prefix rules/phase0 run verify:phase1
cargo test --locked --manifest-path rust/Cargo.toml --lib
flutter analyze --no-pub
```

阶段 0 验证需要 xmllint。阶段 1 验证会构建动态库并显式传入 CATWEB_TEST_RUST_LIBRARY。直接运行 Flutter 测试而未指定动态库时，真实桥接用例会跳过。

在 macOS 上，阶段 0 的 23 组验证、Rust 136 个单元测试、网络处理器与变量运行时 31 个回归用例、[阶段 1 的 4 组真实 FRB 测试](test/integration/js_runtime_ffi_test.dart)和 Flutter 静态检查通过。原入口和原型入口均已完成 macOS Debug 构建。Widget 测试执行收藏、评论先到、画廊及点击阅读。其余场景通过 FRB 命令和状态记录检查，包括销毁后放行已取消请求、纯 JS 引用隔离、同页多开、合批、非法值路径、分页、缓存、隐藏更新及字节数核对。

未连接真实站点，未进行桌面人工逐项验收。阶段 2 仍需在设备上记录完整交互、精确载荷、序列化时间、1,000 条追加 50 条和单项更新，检查是否重复传输。阶段 1 的小样本结果不能替代上述验收。
