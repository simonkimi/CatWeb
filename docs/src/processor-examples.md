# 请求与响应处理器示例

本文集中说明请求签名、Header/Cookie 编码、响应解密和图片数据解密的用法。App 的处理器页面用于设置开关、作用范围和脚本，接口解释、流程图和样本演示在文档站维护。

完整输入输出约定见[请求与响应处理器](network-processors.md)。

## 配置入口与执行顺序

在规则高级选项中分别设置请求处理器和响应处理器。普通页面与页面脚本请求默认可选，图片需要单独勾选。请求处理器默认禁用其结果缓存，只有业务结果可稳定复用时才开启“允许缓存稳定结果”。

```mermaid
flowchart TD
    A[请求模板] --> B[固定 Header/Cookie 与 Cookie Jar]
    B --> C[请求处理器]
    C --> D[缓存或网络传输]
    D --> E[HTTP 解压]
    E --> F[响应处理器]
    F --> G[选择器、fetch 解码或图片解码]
```

请求处理器返回补丁，未返回的字段保留原值。响应处理器返回处理后的 JSON、文本或字节。两者返回 null 时透传，非空脚本必须有明确返回值。

## Header 与 Cookie 编码

假设请求指向 `https://example.com/api`，需要将会话值中的空格和中文编码后发送。

```javascript
const session = '中 文';
return {
  headers: {'X-Client': 'CatWeb'},
  cookies: [{name: 'session', value: encodeURIComponent(session)}]
};
```

发送的 Cookie 为 `session=%E4%B8%AD%20%E6%96%87`。这里的 cookies 替换本次完整 Cookie 列表。若需保留其他 Cookie，应从 `$request.cookies` 构造完整列表。

## 跨阶段传递解密参数

请求处理器将本次协议使用的密钥随 context 传给配对的响应处理器。示例密钥仅用于说明数据类型，实际规则应使用站点协议规定的参数。

```javascript
const key = '0123456789abcdef';
return {
  headers: {'X-Protocol-Key': key},
  context: {...$request.context, key}
};
```

响应处理器从 `$request.context.key` 取得同一次请求的参数。重试会重新计算请求，避免把其他并发请求的参数用于本次响应。

## Base64 JSON 响应样本

原始响应正文如下。

```json
{"data":"eyJpdGVtcyI6W119"}
```

使用以下响应脚本。

```javascript
const envelope = $response.json();
const text = $bytes.utf8Decode($bytes.base64Decode(envelope.data));
return {kind: 'json', value: JSON.parse(text)};
```

传给后续 JSON 选择器的内容如下。

```json
{"items":[]}
```

## AES 解密样本

以下示例使用已知 AES-128 ECB 测试向量，验证 Hex、Uint8Array 和无填充解密之间的数据流。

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

预期结果如下。

```json
{"hex":"00112233445566778899aabbccddeeff"}
```

对于响应中 Base64 编码的 AES 密文字段，按协议解码并使用本次请求参数解密。

```javascript
const envelope = $response.json();
const bytes = $crypto.aesDecrypt($bytes.base64Decode(envelope.data), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'json', value: JSON.parse($bytes.utf8Decode(bytes))};
```

CBC 还需传入 16 字节 IV。AES 工具支持 16、24、32 字节密钥，具体模式和填充必须与协议一致。

## 图片文件解密

如果整个图片文件经过 AES 加密，在响应处理器中返回解密后的文件字节。

```javascript
const value = $crypto.aesDecrypt($response.bytes(), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'bytes', value, contentType: 'image/jpeg'};
```

网页接口也可能将加密图片放在 JSON 的 data 字段中。例如服务器返回以下结构，其中 data 是 Base64 编码的密文。

```json
{"data":"由服务器返回的 Base64 密文"}
```

对应的响应处理器先还原密文字节，再解密成图片文件。

```javascript
const envelope = $response.json();
const value = $crypto.aesDecrypt($bytes.base64Decode(envelope.data), {
  key: $bytes.utf8Encode($request.context.key),
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'bytes', value, contentType: 'image/png'};
```

处理器输出的是原始图片文件字节。图片显示和保存都消费这份解密结果，contentType 使用图片实际格式。processingContext 可携带密钥标识、IV 等本次解密所需参数。

## 本地验证

在仓库根目录运行以下命令验证编码、AES、缓存、图片与取消行为。

```sh
cargo test --locked --manifest-path rust/Cargo.toml --lib
cargo build --locked --manifest-path rust/Cargo.toml --lib
flutter test --no-pub
```

macOS 可启用真实 Rust 桥接及本地 HTTP 集成测试。

```sh
flutter test --no-pub \
  --dart-define=CATWEB_TEST_RUST_LIBRARY="$PWD/rust/target/debug/librust_lib_catweb.dylib" \
  test/integration/network_processors_ffi_test.dart
```

其他平台将动态库路径改为对应产物。内部同步 `$fetch` 会执行脚本指定的网络请求，取消后不会发布结果，但正在进行的原生调用可能等待到超时。
