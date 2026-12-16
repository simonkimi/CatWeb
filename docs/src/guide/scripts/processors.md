# 请求与响应处理器

写在站点选项的请求处理器和响应处理器里。编辑器在「高级」里提供两个入口，各自有启用开关、作用范围和脚本。

函数签名见 [脚本函数](./host-api.md)。可运行的样本见 [处理器示例](./processor-examples.md)。

## 在编辑器里怎么开

「高级」里分别进入请求处理器和响应处理器。默认关闭。打开「启用」之后，再勾选作用范围：

| 开关 | 管什么 |
| --- | --- |
| 页面请求 | 页面自己发出的请求 |
| 页面脚本请求 | 页面脚本里 `$fetch` 发出的请求 |
| 图片请求 | 图片地址。默认不勾 |

请求处理器还可以勾「允许缓存稳定结果」。响应处理器没有这一项。脚本写在同一页的「脚本」里。

数据来源是「父页面数据」，以及页面脚本直接返回的页面内容，不经过处理器。

```mermaid
flowchart TD
  template[请求模板]
  cookies[固定 Header Cookie 与已保存的 Cookie]
  requestProcessor[请求处理器]
  network[缓存或网络]
  inflate[HTTP 解压]
  responseProcessor[响应处理器]
  decode[解析页面或解码图片]
  template --> cookies --> requestProcessor --> network --> inflate --> responseProcessor --> decode
```

固定 Header 按名称忽略大小写合并。页面请求和脚本里的 `$fetch` 共用站点已保存的 Cookie。处理器读到的是这次请求的只读快照。

脚本或配置一变，缓存指纹就变，旧缓存不再命中。

## 请求处理器

选择[镜像组](../mirrors.md)后，`$request.url` 是本次尝试的实际地址。请求处理器可用 `$mirror.get('api')` 读取当前线路。换线时重新计算请求头中的镜像占位符，再执行请求处理器。

同步函数体。能用 `$request`、`$var`、`$dict`、`$time`、`$crypto`（含 AES）、`$bytes`、`$cookieStore` 和 `$fetch`，以及 `$css`、`$xpath`、`$parseHtml`、`$isDark`。

`$request` 是冻结快照，改请求只能靠返回值：

```javascript
$request.url;
$request.method;
$request.headers.get('authorization'); // 忽略大小写，没有则是 null
$request.cookies;                      // [{name, value}]
$request.body;                         // {type, value}
$request.bodyType;                     // none / json / form / text / bytes
$request.target;                       // 页面请求是 document，页面脚本请求是 fetch，图片请求是 image
$request.endpointId;                   // 图片请求可以没有
$request.imageVariant;                 // preview / reader，可以没有
$request.context;                      // 只读 JSON 对象
$request.attempt;                      // 从 1 开始
```

`body` 的 `json` 值是 JSON，`bytes` 值是 `Uint8Array`，`text` 和已经编码的 `form` 值是字符串。二进制是独立副本。

`return null` 表示不改。空脚本跳过。非空脚本忘了 `return` 会失败。没返回的顶层字段保持原值。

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

| 字段 | 行为 |
| --- | --- |
| `headers` | 增量覆盖。值为 `null` 时删除该头 |
| `cookies` | 替换这次的完整 Cookie 列表，不写入站点存储。值必须已经是合法的 Cookie 文本 |
| `body` | `none`、`json`、`form`、`text`、`bytes`。`form` 的 `value` 是标量字段，由程序做表单编码 |
| `context` | 可序列化的 JSON 对象，交给同一次请求的响应处理器 |
| `url` | 无用户名密码的绝对 `http` 或 `https`。改完仍检查安全域名 |
| `method` | `GET`、`POST`、`PUT`、`DELETE`、`PATCH`、`HEAD`、`OPTIONS` |

未知的顶层键会失败。`Content-Length`、`Transfer-Encoding`、`Connection` 由程序维护。`Content-Length` 会按最终 body 重算。`Host` 可以改，也可用 `null` 删除；它只改发出的 HTTP 头，连接地址和 TLS SNI 仍由 URL 决定。body 先带上默认 `Content-Type`，再应用 headers，最后应用 cookies。

校验成功后先提交 `$var`，再发外层请求。失败不提交，持久化失败也不发送。页面请求和页面脚本里的请求共享当前操作的变量。图片请求只读站点的 `scope` 和 `global`。取消之后，没完成的处理结果不再提交。

请求处理器内部的 `$fetch` 只发送脚本自己传入的 Header 和 Cookie，跳过固定规则、已保存的 Cookie 和两个处理器。需要 Cookie 时用 `$cookieStore.get()` 读出来再传进去。这次 `$fetch` 收到的 `Set-Cookie` 只在当前脚本里有效。它遵守域名白名单，每次处理器最多 16 次，累计等待 30 秒，单次响应上限 8 MiB。

## 响应处理器

在 HTTP 解压之后、选择器或图片解码之前运行。只有最终状态为 2xx 的响应会进入脚本。非 2xx 仍按原来的错误处理，不能靠处理器把 HTTP 错误变成成功。

能用 `$request`（这次实际发出的快照）、`$response`、`$bytes`、`$crypto` 和 `$time`。没有 `$fetch`、`$var`、`$cookieStore`、`$dict` 和 DOM 查询。

```javascript
$response.url;
$response.status;
$response.headers.get('content-type');
$response.bytes();  // 独立的 Uint8Array
$response.text();   // 按 Content-Type 的 charset 解码，默认 UTF-8，非法编码会失败
$response.json();   // 先按文本解码，再 JSON.parse
```

`return null` 表示不改正文。否则返回：

```javascript
return {kind: 'json', value: {items: []}};
return {kind: 'text', value: '<html>...</html>', contentType: 'text/html; charset=utf-8'};
return {kind: 'bytes', value: $response.bytes(), contentType: 'image/png'};
```

`kind` 为 `json` 时，内容类型固定为 `application/json; charset=utf-8`。JSON 必须能完整序列化，拒绝循环、函数、`undefined` 和非有限数字。`bytes` 只接受 `Uint8Array`。文本和 JSON 会规范成 UTF-8。转换后去掉已经失效的长度、压缩和校验头。HTTP 状态、重定向和 `Set-Cookie` 不能通过返回值修改。处理完的 MIME 不会自动改解析器的文档格式。

整页脚本 `$fetch` 的 `context` 和请求处理器返回的 `context` 都会出现在配对的响应处理器里，不依赖之后的共享变量。

## 图片

要还原图片内部的条带或网格顺序，在对应选择器上绑定[图片转换器](./image-transformers.md)。若同时配置了图片响应处理器，先解密文件，再进行像素重排。

选择器里的 `processingContext` 必须是 JSON 对象文本。整页脚本可以直接在图片对象上写这个对象。它会跟着图片请求进入处理器，换画质和保存时也还在。

```json
{"url":"https://example.com/001.jpg","processingContext":{"chapterId":"42","keyId":"chapter-key"}}
```

要勾选「图片请求」。脚本里这次请求的 `$request.target` 是 `image`。处理器把响应解成原始 JPEG、PNG 等文件字节，显示和保存用的是同一份内容。`contentType` 写成解密后的真实格式。密文如果包在 JSON 字段里，先取出再解码，样本见 [处理器示例](./processor-examples.md#图片文件解密)。

AES 的模式、填充和密钥长度见 [脚本函数](./host-api.md#crypto)。

## 缓存、重试与限制

请求处理器默认让这次请求不进磁盘缓存和文档缓存。结果稳定、可以复用时，把 `cacheable` 设为 `true`。

脚本、配置、地址、请求内容、Cookie、`context` 或图片用途变化后，不会再用旧的处理结果。请求里如果带了每次都变的时间戳，缓存就很难命中。

响应转换成功才写入缓存。命中时直接用处理后的正文，不再解密。失败的转换不写缓存，也不当成连接失败去自动重试。

自动重试时，每次都从原请求重新跑请求处理器。改成非幂等方法之后，不再沿用 GET 的自动重试。重定向中途不再跑请求处理器，但保留这次的 `context`，每一跳都检查域名。

单次输入或输出上限 64 MiB。脚本最多 100 万次循环、128 层递归。取消和关闭站点之后，未完成的处理结果不会再提交，也不会写入缓存。

## 区分同一页的请求

请求处理器和响应处理器都可以读取 `$request.endpointId` 和 `$request.source`。页面请求的 `target` 都是 `document`，主请求的来源是 `main`，附加请求使用小写名称。图片和脚本 fetch 没有页面来源名。每条请求独立维护 `$request.context`，可以在请求处理器里写入时间戳，供对应的响应处理器使用。重试和重定向保留来源。
