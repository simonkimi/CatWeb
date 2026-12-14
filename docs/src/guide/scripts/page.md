# 整页脚本

页面的数据来源选「脚本」时，打开这一页就运行页面脚本，不再发请求，也不再用解析器。它不跑 [结果处理](./post-process.md)。

脚本必须 `return` 一个对象。返回 `null`、数组、字符串、数字，或者漏写 `return`，这一页失败。变量写入来自 `$var.set`，写在返回对象里的 `environment` 不会被采用。

脚本里可以 `$fetch` 拉数据，再用 `$parseHtml` 或 `JSON.parse` 取出字段。`$fetch` 会走站点的请求处理器和响应处理器。

下面对象里的属性名是脚本里要写的字，和解析器编辑器上的中文名称不是同一套。对照见 [结果处理](./post-process.md#脚本里的属性名)。

## 所有页面都要遵守的形状

没写的字段可以省略。没写 `envs` 和 `errors` 时会自动补上。

文本字段可以直接写字符串，会按 `{ "rawValue": "..." }` 收下。也可以自己写 `{ "rawValue": "原文", "displayValue": "显示" }`。

这些键会被包装：`title`、`subtitle`、`language`、`uploadTime`、`description`、`failMessage`、`text`、`category`、`username`、`content`、`time`、`score`、`source`、`rating`、`paper`。自动补全只有 `failMessage` 按这个规则包装，它的标题保持普通字符串。

`failMessage` 有内容，或 `isSuccess` 为 `false` 时，页面失败。

父片段写成：

```json
{ "format": "html", "content": "<div>...</div>" }
```

`format` 为 `html`、`xml` 或 `json`。

图片对象：

```json
{
  "url": "https://example.com/1.jpg",
  "cacheKey": "1",
  "width": 100,
  "height": 100,
  "x": 0,
  "y": 0,
  "processingContext": { "keyId": "chapter-key" }
}
```

`processingContext` 必须是对象。它会跟着这张图进入响应处理器和[图片转换器](./image-transformers.md)。使用转换器时，在图片对象上写 `transformerId`。

## 列表

```javascript
return {
  items: [
    {
      idCode: '100',
      title: '标题',
      subtitle: '副标题',
      uploadTime: '2024-01-01',
      star: 4.5,
      imageCount: 20,
      language: 'ja',
      previewImage: { url: 'https://example.com/cover.jpg' },
      tags: [{ text: 'tag', category: 'artist', color: '#ccc' }],
      badges: [],
      parentData: { format: 'json', content: '{"id":100}' }
    }
  ],
  nextPage: '2',
  pageCount: 10,
  totalCount: 100,
  countPerPage: 10,
  isSuccess: true
};
```

列表和详情的评分写成 `star`。分页字段要和页面上的分页方式对得上，见 [页面](../pages.md#分页)。

## 详情

缩略图在 `previews`，章节在 `groups`。整页脚本里每页图片数的字段名是 `countPrePage`。结果处理脚本里同一含义的字段叫 `countPerPage`，两边不要混用。

```javascript
return {
  title: '标题',
  subtitle: '',
  language: 'ja',
  uploadTime: '2024-01-01',
  description: '简介',
  star: 5,
  imageCount: 40,
  pageCount: 2,
  countPrePage: 20,
  coverImage: { url: 'https://example.com/cover.jpg' },
  previews: [
    {
      target: '1',
      previewImage: { url: 'https://example.com/t/1.jpg' },
      parentData: { format: 'json', content: '{"page":1}' }
    }
  ],
  groups: [],
  tags: [],
  badges: [],
  comments: [
    {
      username: 'user',
      content: 'hello',
      time: '2024-01-01',
      score: '1',
      avatar: { url: 'https://example.com/a.png' }
    }
  ],
  nextPage: null,
  isSuccess: true
};
```

`groups` 非空时，分页条数按章节计算，否则按 `previews`。

## 阅读器

`image`、`largerImage`、`rawImage` 三组至少有一个非空 `url`。`rating` 是级别字符串，`score` 是数字。

```javascript
return {
  image: { url: 'https://example.com/1.jpg', processingContext: { keyId: 'k' } },
  largerImage: { url: 'https://example.com/1-large.jpg' },
  rawImage: null,
  uploadTime: '2024-01-01',
  source: 'https://example.com',
  rating: 'general',
  score: 4,
  tags: [],
  badges: [],
  comments: [],
  isSuccess: true
};
```

## 自动补全

`title`、`subtitle`、`complete` 保持字符串，不要包成 `{rawValue}`。

```javascript
const keyword = $var.get('search', 'default') ?? '';
return {
  items: [
    { title: keyword, subtitle: '', complete: keyword }
  ],
  isSuccess: true
};
```

选中一条建议时，搜索框使用 `complete`，没有则用 `title`。

## 脚本能用的函数

整页脚本拥有 `$css`、`$xpath`、`$parseHtml`、`$fetch`、`$var`、`$dict`、`$isDark`、`$crypto.md5` / `sha`、`$time`、`$cookieStore`。

没有 `$arg`、`$setDisplay`、`$bytes`，也没有 AES。AES 和字节工具只在 [请求与响应处理器](./processors.md) 里。函数说明见 [脚本函数](./host-api.md)。
