# 网络请求与响应处理器

schema v7 同时提供 `options.requestProcessor` 与 `options.responseProcessor`。旧 `headerScript` 和旧 schema 直接拒绝导入。规则编辑器的高级选项中提供两个独立入口，以及启用开关、作用范围和脚本配置。接口说明和演示示例统一放在文档站。

## 配置与执行顺序

```json
{
  "options": {
    "requestProcessor": {
      "enabled": true,
      "targets": ["document", "fetch", "image"],
      "cacheable": false,
      "script": "return null;"
    },
    "responseProcessor": {
      "enabled": true,
      "targets": ["document", "fetch", "image"],
      "script": "return null;"
    }
  }
}
```

默认关闭，默认 targets 为 document、fetch，图片需显式启用。脚本或配置变化会自动改变缓存指纹，使对应旧缓存失效。

```text
请求模板 → 固定 Header/Cookie → Cookie Jar → requestProcessor
→ 缓存或网络 → HTTP 解压 → responseProcessor → 选择器 / fetch 解码 / 图片解码
```

parent 数据源、页面脚本返回的业务对象和应用自身的下载请求不进入此链路。固定 Header 以忽略大小写的名称合并。两个客户端共享站点 Cookie Jar，处理器获得独立的请求快照。

## requestProcessor

脚本是同步函数体。提供标准 JavaScript、`$request`、`$var`、`$dict`、`$time`、`$crypto`、`$bytes`、`$cookieStore` 和同步 `$fetch`，不支持 async/await。

```javascript
$request.url;
$request.method;
$request.headers.get('authorization'); // 忽略大小写，缺失返回 null
$request.cookies;                      // [{name, value}]
$request.body;                         // {type, value}
$request.bodyType;                     // none / json / form / text / bytes
$request.target;                       // document / fetch / image
$request.endpointId;                   // 图片可为空
$request.imageVariant;                 // preview / reader，可为空
$request.context;                      // 只读 JSON 对象
$request.attempt;                      // 从 1 开始
```

body 的 json 值为 JSON，bytes 值为 Uint8Array，text 和已经编码的 form 值为字符串。快照只读，修改请求必须返回补丁。二进制输入是独立副本。

```javascript
const headers = {...$request.headers};
headers['x-signature'] = $crypto.md5($request.url);

return {
  url: 'https://example.com/api?q=cat',
  method: 'POST',
  headers: {...headers, 'x-obsolete': null},
  cookies: [{name: 'session', value: encodeURIComponent('中 文')}],
  body: {type: 'json', value: {query: 'cat'}},
  context: {...$request.context, key: '0123456789abcdef'}
};
```

`return null` 表示透传，空脚本跳过，非空脚本遗漏 return 会失败。未返回的顶层字段保留原值。headers 为增量覆盖，null 删除字段。cookies 替换本次完整 Cookie 列表，不持久化，值必须先由脚本显式编码成合法 Cookie 文本。

body 支持 none、json、form、text、bytes。输出 form 的 value 为标量值对象，由宿主进行表单编码。body 先生成默认 Content-Type，然后应用 headers 覆盖，最后应用 cookies，结果与对象字段书写顺序无关。

允许 GET、POST、PUT、DELETE、PATCH、HEAD、OPTIONS。URL 必须为无内嵌凭据的 HTTP(S) 绝对地址，修改后仍检查安全域名。Host、Content-Length、Transfer-Encoding、Connection 由传输层维护。Content-Length 会重新计算。

处理器校验成功后提交 `$var` 写入，再发送外层请求。失败时不提交，持久化失败也不发送。页面请求及页面脚本内的请求共享当前操作变量，图片请求只读取站点 scope/global。取消后不再提交未完成的处理结果。

内部 `$fetch` 只发送手动传入的 Header/Cookie，跳过固定规则、Cookie Jar 自动发送和两个处理器。需要 Cookie 时通过 `$cookieStore.get()` 读取后显式传入。内部响应 Cookie 只更新该脚本的内存快照。内部请求遵守域名白名单，每次处理器最多 16 次，累计网络等待预算 30 秒，单次响应上限 8 MiB。

## responseProcessor

响应处理器独立执行，提供 `$request` 的实际发送快照、`$response`、`$bytes`、`$crypto` 和 `$time`，没有 `$fetch` 或共享变量写入。

```javascript
$response.url;                   // 最终 URL
$response.status;                // HTTP 状态只读
$response.headers.get('content-type');
$response.bytes();               // 独立 Uint8Array
$response.text();                // 根据 charset 严格解码，默认 UTF-8
$response.json();                // 严格解码后解析 JSON
```

最终 2xx 响应进入脚本。非 2xx 沿用各传输路径的错误语义，不能用处理器将 HTTP 错误伪装成成功。

```javascript
const envelope = $response.json();
const plain = $crypto.aesDecrypt($bytes.base64Decode(envelope.data), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'json', value: JSON.parse($bytes.utf8Decode(plain))};
```

允许以下输出。

```javascript
return null;
return {kind: 'json', value: {items: []}};
return {kind: 'text', value: '<html>...</html>', contentType: 'text/html; charset=utf-8'};
return {kind: 'bytes', value: $response.bytes(), contentType: 'image/png'};
```

JSON 必须完整可序列化，拒绝循环、函数、undefined 和非有限数。bytes 只接受 Uint8Array，并保留 subarray 的范围。JSON 和文本规范化为 UTF-8，JSON 使用固定 JSON 内容类型。转换后移除失效的长度、压缩和校验元数据。原 HTTP 状态、重定向和 Set-Cookie 不能通过返回值修改。处理后 MIME 不会自动更改规则的 parser format。

页面脚本 `$fetch` 的 responseType 支持 text、json、bytes，并允许 `context: {...}` 传递本次处理参数。requestProcessor 返回的 context 会进入配对的 responseProcessor，不依赖后续共享变量变化。

## 加密、编码与图片解密

```javascript
$bytes.utf8Encode(text);
$bytes.utf8Decode(bytes);
$bytes.base64Encode(bytes);
$bytes.base64Decode(text);
$bytes.hexEncode(bytes);
$bytes.hexDecode(text);

$crypto.aesDecrypt(bytes, {key, mode: 'cbc', padding: 'pkcs7', iv});
$crypto.aesEncrypt(bytes, {key, mode: 'ecb', padding: 'none'});
```

AES 使用 RustCrypto，支持 16、24、32 字节 key，ECB/CBC 与 pkcs7/none。CBC 必须提供 16 字节 IV，ECB 拒绝 IV。错误密钥长度、分组长度、IV 和 PKCS7 都会报错。没有提供 GCM 等其他模式。

图片模型的 processingContext 为 JSON 对象。声明式规则使用 `image.processingContext`、`preview.processingContext` 等字段选择器提取 JSON 文本。页面脚本可直接在图片对象中返回该属性。上下文经过 Rust 模型、FRB、Dart 模型和图片仓库传入处理器，切换画质与保存时也保留。

```json
{"url":"https://example.com/001.jpg","processingContext":{"chapterId":"42","keyId":"chapter-key"}}
```

图片请求的处理器负责解密 HTTP 响应中的加密数据，输出原始 JPEG、PNG 等图片文件字节。解密后的字节交给现有图片组件显示，保存时使用同一份文件内容。

```javascript
if ($request.target !== 'image') return null;
const value = $crypto.aesDecrypt($response.bytes(), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'bytes', value, contentType: 'image/jpeg'};
```

如果密文位于 JSON 字段中，先通过 `$response.json()` 取出字段，并使用 `$bytes.base64Decode()` 等工具还原密文字节，再进行解密。contentType 应与解密后原始图片的格式一致。

## 缓存、重试与限制

请求处理器默认禁用对应请求的磁盘/文档缓存，稳定变换可通过 cacheable 显式开启。缓存键包含两个处理器的配置指纹、实际 URL、method、body、Header/Cookie、context、请求来源和图片用途。动态时间戳也参与身份，可能降低命中率。缓存键只保存摘要，不直接拼入凭据。

响应成功转换后才写入缓存。命中时直接使用处理后的正文，不重新解密。强制刷新、脚本变化、context 变化和认证变化会使用不同的结果。图片资源任务还按上下文和站点认证变化分区。失败转换不写缓存，也不作为连接失败自动重试。

Dio 的重试每次从原请求重新执行 requestProcessor。改写为非幂等方法后不会沿用 GET 的自动重试资格。重定向由宿主控制，不再次运行请求处理器，保留本次 context，逐跳检查域名，跨来源时重新选择凭据。

处理器通过 FRB 在工作线程运行。单次输入/输出字节上限 64 MiB。Boa 限制 100 万次循环和 128 层递归。

上述执行预算不等于完整的进程内存隔离或任意原生调用的即时中止。取消和站点关闭会阻止后续提交、发布及缓存写入，同步内部网络调用可能持续到超时。本地运行示例脚本时，其中显式编写的 `$fetch` 会发起网络请求。

验证入口包含 Rust 单元测试、Flutter 测试，以及设置 `CATWEB_TEST_RUST_LIBRARY` 后的真实 FRB、本地 HTTP、缓存和图片集成测试。
