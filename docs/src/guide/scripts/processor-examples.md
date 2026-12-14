# 处理器示例

输入输出约定见 [请求与响应处理器](./processors.md)。下面都是响应处理器或请求处理器的函数体。

## Header 与 Cookie

请求指向 `https://example.com/api`，会话值里的空格和中文要先编码。

```javascript
const session = '中 文';
return {
  headers: {'X-Client': 'CatWeb'},
  cookies: [{name: 'session', value: encodeURIComponent(session)}]
};
```

发出去的 Cookie 是 `session=%E4%B8%AD%20%E6%96%87`。`cookies` 会换掉这次的整份列表。要留下其他 Cookie，从 `$request.cookies` 拼出完整数组再返回。

## 把密钥交给响应处理器

请求处理器把这次用的密钥放进 `context`。示例密钥只说明类型，实际规则用站点协议规定的参数。

```javascript
const key = '0123456789abcdef';
return {
  headers: {'X-Protocol-Key': key},
  context: {...$request.context, key}
};
```

响应处理器从 `$request.context.key` 读取同一次请求的参数。重试会重新跑请求处理器，不会把别的请求的参数用到这次响应上。

## Base64 JSON

原始正文：

```json
{"data":"eyJpdGVtcyI6W119"}
```

响应脚本：

```javascript
const envelope = $response.json();
const text = $bytes.utf8Decode($bytes.base64Decode(envelope.data));
return {kind: 'json', value: JSON.parse(text)};
```

交给后面 JSON 选择器的内容：

```json
{"items":[]}
```

## AES 解密

下面是一组 AES-128 ECB、无填充的解密例子。

```javascript
const ciphertext = $bytes.hexDecode('69c4e0d86a7b0430d8cdb78070b4c55a');
const key = $bytes.hexDecode('000102030405060708090a0b0c0d0e0f');
const plaintext = $crypto.aesDecrypt(ciphertext, {
  key,
  mode: 'ecb',
  padding: 'none'
});
return {kind: 'json', value: {hex: $bytes.hexEncode(plaintext)}};
```

预期结果：

```json
{"hex":"00112233445566778899aabbccddeeff"}
```

正文里是 Base64 的 AES 字段时，按协议解码再用这次请求的参数解密：

```javascript
const envelope = $response.json();
const bytes = $crypto.aesDecrypt($bytes.base64Decode(envelope.data), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'json', value: JSON.parse($bytes.utf8Decode(bytes))};
```

CBC 还要传入 16 字节 IV。密钥可以是 16、24 或 32 字节，模式和填充必须与协议一致。

## 图片文件解密

整个图片文件做了 AES 时，返回解密后的文件字节。

```javascript
const value = $crypto.aesDecrypt($response.bytes(), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'bytes', value, contentType: 'image/jpeg'};
```

加密图片也可能放在 JSON 的 `data` 字段里，内容是 Base64 密文：

```json
{"data":"由服务器返回的 Base64 密文"}
```

先还原密文字节，再解成图片文件：

```javascript
const envelope = $response.json();
const value = $crypto.aesDecrypt($bytes.base64Decode(envelope.data), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'bytes', value, contentType: 'image/png'};
```

输出是原始图片字节。显示和保存都用这份结果，`contentType` 用图片的实际格式。密钥标识、IV 等参数可以放在图片的 `processingContext` 里，经请求处理器带到 `$request.context`。
