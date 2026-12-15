# 脚本函数

下面按符号列出参数、返回值和哪些脚本能调用。脚本种类的缩写：

| 缩写 | 脚本 |
| --- | --- |
| 字段 | [字段脚本](./field.md) |
| 整页 | [整页脚本](./page.md) |
| 结果 | [结果处理](./post-process.md) |
| 请求 | [请求处理器](./processors.md) |
| 响应 | [响应处理器](./processors.md) |
| 图片 | [图片转换器与 `$image`](./image-transformers.md) |

可以直接使用 `JSON`、`Math`、`Date`。没有 `$json`。变量接口是 `$var`。

[自定义动作](./actions.md)可使用本文中标为「整页」的函数，并通过 `$event` 读取点击对象。

## 节点

字段脚本、结果处理、整页脚本和请求处理器里，`$css`、`$xpath`、`$parseHtml` 返回的节点都有这些方法。响应处理器没有节点。

| 方法 | 返回 |
| --- | --- |
| `css(selector)` | 节点数组。空结果是 `[]` |
| `xpath(expression)` | 节点数组，或属性字符串、标量。`//` 从该节点所在文档的整页查，`.//` 相对这个节点 |
| `text()` | 文本 |
| `html()` | outer HTML |
| `attr(name)` | 属性字符串。没有该属性时为 `null` |
| `parent()` | 父节点。没有时为 `null` |
| `children()` | 子节点数组，包含文本节点 |

所有节点指向同一份只读文档。非法选择器、缺参数、或传入伪造节点，会抛出异常。

## $css 与 $xpath

可用：字段、整页、结果、请求。

```javascript
$css(node, selector)   // 节点数组
$xpath(node, expression)
```

节点必须放在第一个参数。页面脚本里的节点可以来自 `$parseHtml`。

## $parseHtml

可用：整页、请求。

```javascript
$parseHtml(html)  // 根节点
```

`html` 必须是字符串。解析不出根元素时抛出 `TypeError`。

## $mirror.get

可用：字段、整页、结果、请求。

`$mirror.get('api')` 返回本次脚本开始时选中的镜像地址，包含协议和端口，不带末尾斜杠。标识符忽略大小写，未知组抛出异常。脚本只能读取。`$fetch($mirror.get('api') + '/list')` 使用拼好的完整地址，`$fetch` 不解析占位符。图片自动换线的写法见[镜像组](../mirrors.md)。

## $isDark

可用：字段、整页、结果、请求。

```javascript
$isDark()  // boolean
```

返回这次解析或这次脚本开始时，界面是否为深色。它不是 `$var` 里的一个键。

## $setDisplay

只在字段脚本里设置显示文本。原文用 `return` 给出。

```javascript
$setDisplay(text | null | undefined)  // 显示文本。返回 undefined，不结束脚本
```

`$setDisplay` 传入空白、`null` 或 `undefined` 会清空显示值。多次调用以最后一次为准。详见 [字段脚本](./field.md#返回值)。

## $var {#var}

可用：字段、整页、结果、请求。响应处理器不能读写变量。

```javascript
$var.get(name, namespace = 'js')
$var.has(name, namespace = 'js')
$var.set(name, value, lifetime?)
```

`namespace` 可以是 `js`、`extra`、`default`、`parent`、`auto`。名字和命名空间忽略大小写。

`get` 找不到时返回 `undefined`。`default` 先看当前这一条已经取出的字段，再看当前页已经取出的字段，最后回到这次请求带上的值。`parent` 用点号读父 JSON，只读。`auto` 按 js、extra、default、parent 的顺序找，跳过没有值、`null` 和空字符串，保留 `0` 和 `false`。

`has` 看键在不在。已经存过的 `null` 仍然算有。`auto` 的 `has` 要等回退之后真能找到一个非空值才为真。

`set` 永远写到 `js` 空间。名字必须匹配 `[A-Za-z_][A-Za-z0-9_.-]*`，不能写成 `extra:token` 这种带前缀的形式。值只能是字符串、布尔、有限数字或 `null`。超过 `Number.MAX_SAFE_INTEGER` 的整数请写成字符串。

第三个参数取 `default`、`scope` 或 `global`，分别对应附加字段里的「随上下文」「当前站点会话」「持久保存」。省略时，旧的名字保持原来的保存范围，新的名字用 `default`。见 [页面间数据](../data-flow.md#几套名字)。

```javascript
const id = $var.get('idCode', 'default');
const token = $var.get('token', 'extra');
$var.set('token', token, 'scope');
```

字段脚本里，这次 `set` 要等字段成功才对后续字段可见。请求处理器要等脚本校验成功才提交，然后再发外层请求。

## $dict.search {#dictsearch}

可用：字段、整页、结果、请求。

```javascript
$dict.search(table, text, options?)
// => [{ raw, display }, ...]
```

`raw` 是词典的键，`display` 是词典的值。`options`：

| 字段 | 取值 | 默认 |
| --- | --- | --- |
| `field` | `key`、`value`、`any` | `any` |
| `mode` | `exact`、`prefix`、`contains` | `prefix` |
| `limit` | 1 到 50。小于 1 时用默认值，大于 50 时钳成 50 | 20 |

没有为这个站点导入词典时，任何查询都返回 `[]`。空文本也返回 `[]`。有词典时，未知表名或非法参数会抛错。

比较前会 trim 并做 Unicode 小写，不折叠内部空格。`any` 会合并键和值两列的命中，并按键去重。结果按规范化文本的长度、再按原始键排序。

词典 JSON 在站点详情里导入，不写进规则文件。顶层必须有数字 `version: 1`，其余每个对象是一张表。表名匹配 `[A-Za-z_][A-Za-z0-9_]*`，值是「字符串到字符串」。

```json
{
  "version": 1,
  "rows": { "female:big breasts": "巨乳" },
  "reclass": { "doujinshi": "同人志" }
}
```

查到词典结果后，用 `$setDisplay` 设置显示值，原文留在 `rawValue`。程序不会自动替换字段。

```javascript
const hits = $dict.search('rows', $arg, { field: 'key', mode: 'exact', limit: 1 });
if (hits.length) $setDisplay(hits[0].display);
return $arg;
```

## $fetch

可用：整页、请求处理器。

```javascript
$fetch(url, config?)
// => { data, status, headers } 或 null
```

被站点安全模式拦住时返回 `null`。网络错误、非法参数抛出异常。`headers` 是普通对象。

| 配置 | 默认 | 说明 |
| --- | --- | --- |
| `method` | `GET` | |
| `headers` | `{}` | 字符串到字符串 |
| `withCookies` | `true` | 整页脚本里为真时，按 URL 附带未过期的 Cookie |
| `cookies` | `{}` | 额外的名值对 |
| `params` | `{}` | query |
| `data` | 无 | 对象会按 JSON POST。也可以传字符串 |
| `timeout` | `30000` | 毫秒 |
| `responseType` | `text` | `text`、`json`、`bytes` |
| `context` | `{}` | 对象。整页脚本的 `$fetch` 会把这份对象交给配对的响应处理器，成为 `$request.context` |

单次响应上限 8 MiB。

整页脚本的 `$fetch` 会执行站点的两个处理器，并带上站点已保存的 Cookie。请求处理器内部的 `$fetch` 不会再进处理器，也不会自动带已保存的 Cookie；需要 Cookie 时先 `$cookieStore.get()`，再放进 `headers` 或 `cookies`。这种请求每次处理器最多 16 次，累计等待预算 30 秒，同样遵守域名白名单。它收到的 `Set-Cookie` 只在这次脚本里有效，不会写回站点。

## $crypto

`md5` 和 `sha` 可用：整页、请求、响应、图片。

```javascript
$crypto.md5(text)            // 小写十六进制，UTF-8
$crypto.sha(text, algo?)    // 默认 sha256
```

`algo` 取 `sha1`、`sha224`、`sha256`、`sha384`、`sha512`，区分大小写。输入必须是字符串。

`aesEncrypt` 和 `aesDecrypt` 只在请求处理器和响应处理器里。字段脚本、整页脚本和结果处理没有这两个方法，也没有 `$bytes`。

```javascript
$crypto.aesDecrypt(bytes, { key, mode, padding, iv? })  // Uint8Array
$crypto.aesEncrypt(bytes, { key, mode, padding, iv? })
```

`key` 是 16、24 或 32 字节的 `Uint8Array`。`mode` 为 `ecb` 或 `cbc`。`padding` 为 `pkcs7` 或 `none`。CBC 必须给 16 字节 `iv`，ECB 不能带 `iv`。没有 GCM。密钥长度、分组长度或填充不对都会抛错。

## $time

可用：整页、请求、响应。

```javascript
$time.timestamp()                         // 毫秒，没有单位参数
$time.format(timestampMs, pattern?, tz?)  // 字符串
```

`timestamp()` 固定返回毫秒。要秒的话自己除以 1000。

`format` 的时间戳必须是有限的安全整数毫秒。`pattern` 用 strftime：`%Y` `%m` `%d` `%H` `%M` `%S`，`%.3f` 是带小数点的毫秒，`%:z` 是时区偏移，`%%` 是百分号。缺省模式是 `%Y-%m-%d %H:%M:%S`。

`tz` 默认 `local`。还可以是 `UTC`，或 `+08:00` 这种固定偏移。不接受 `Asia/Shanghai` 这类时区名。时间戳、格式或时区无效时抛出 `TypeError`。

```javascript
const ms = $time.timestamp();
$time.format(ms);
$time.format(0, '%Y-%m-%d %H:%M:%S', 'UTC');       // 1970-01-01 00:00:00
$time.format(0, '%Y-%m-%d %H:%M:%S %:z', '+08:00'); // 1970-01-01 08:00:00 +08:00
```

## $cookieStore

可用：整页、请求。响应处理器会删掉这个对象。

```javascript
$cookieStore.get(filter?)  // Cookie 数组的副本
```

省略参数或传入 `{}` 返回当前站点存储里的全部记录，包括过期的、以及和当前 URL 不匹配的。过滤字段按 AND 组合：

| 字段 | 匹配 |
| --- | --- |
| `name` | 精确，区分大小写 |
| `domain` | 精确，忽略 ASCII 大小写。不匹配子域 |
| `path` | 精确，区分大小写。不做前缀匹配 |
| `secure` | `true` 或 `false` |
| `hostOnly` | `true` 或 `false` |
| `expired` | `true` 或 `false` |

值为 `undefined` 的条件当作没设置。未知字段、`null` 或类型不对会抛出 `TypeError`。

每条记录是 `{name, value, domain, path, secure, hostOnly, expired}`。修改返回的数组不会改存储。同名但域或路径不同的记录都保留。

整页脚本里，`$fetch` 收到的 `Set-Cookie` 会立刻出现在随后的 `get()` 里，脚本结束后不写回持久化存储。`$fetch` 自动带 Cookie 时仍会跳过过期记录，并按域、路径和 Secure 匹配 URL。把 Cookie 全读出来，不等于下一次请求会带上全部 Cookie。

## $bytes

只在请求处理器和响应处理器里。单次上限 64 MiB。

```javascript
$bytes.utf8Encode(text)    // Uint8Array
$bytes.utf8Decode(bytes)   // 非法 UTF-8 会抛错
$bytes.base64Encode(bytes)
$bytes.base64Decode(text)
$bytes.hexEncode(bytes)
$bytes.hexDecode(text)
```

## $request 与 $response

这两个对象的字段、返回补丁的形状、缓存和字节上限写在 [请求与响应处理器](./processors.md)。这里只标出它们出现的位置：

- 请求处理器：可写的是返回的补丁。`$request` 本身是冻结的快照，包含 `url`、`method`、`headers`、`cookies`、`body`、`target`、`endpointId`、`imageVariant`、`context`、`attempt`。
- 响应处理器：同样能读 `$request`（这次实际发出的快照），并用 `$response.url`、`$response.status`、`$response.headers.get`、`$response.bytes()`、`$response.text()`、`$response.json()` 读响应。只有 HTTP 2xx 会进入脚本。

返回 `null` 表示不修改。
