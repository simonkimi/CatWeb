# 图片转换器

如果一张图片能正常解码，但里面的条带或方块顺序错了，可以给对应的图片选择器绑定转换器。脚本只计算矩形的位置，CatWeb 负责搬移像素。预览、阅读和保存都使用各自请求得到的成品。

## 绑定和复用

打开「解析器」，点开要处理的图片入口（例如「封面」或「原图」），在「图片处理参数」下方点「图片转换器」。可以选择已有转换器，也可以新建。返回解析器页，点「完成」保存修改。「高级 → 图片转换器」列出本站的名称和 ID，可在这里编辑和删除。修改脚本会影响所有引用它的图片组。

例如，JM 只给章节解析器的缩略图绑定「章节图片还原」。阅读器选择「直接使用条目图片」时会沿用缩略图的转换器和参数，其他解析器的封面不受影响。

| 解析器 | 可独立绑定的图片组 |
| --- | --- |
| 列表 | 列表封面 `preview` |
| 详情 | 封面 `cover`、缩略图 `thumbnail`、章节封面 `group`、评论头像 `comment.avatar` |
| 阅读器 | 图片 `image`、大图 `largerImage`、原图 `rawImage`、评论头像 `comment.avatar` |

导出规则时，站点的 `imageTransformers` 保存各转换器的 `id`、`name` 和 `script`。解析器的 `config.imageTransforms` 保存图片组和 ID 的对应关系，例如 `{"thumbnail":"jm-unscramble"}`。删除前需先解除选择器绑定。

整页脚本和结果处理脚本也能在图片对象上直接写 ID。脚本里的引用无法静态检查，删除转换器时要同步更新。

```json
{
  "url": "https://example.com/01.webp",
  "transformerId": "grid",
  "processingContext": { "order": [2, 0, 3, 1] }
}
```

## 脚本输入与返回值

脚本运行时可以读取下列只读字段，也能调用 [`$crypto.md5` 和 `$crypto.sha`](./host-api.md#crypto)。没有网络请求、Cookie、变量读写或原始像素接口。

| 字段 | 含义 |
| --- | --- |
| `$image.width`、`$image.height` | 解码器从文件中读出的像素尺寸，与显示尺寸无关 |
| `$image.format` | `jpeg`、`png` 或 `webp`，按文件内容识别 |
| `$image.url` | 图片对象的地址，保留请求处理器改写和重定向之前的值 |
| `$image.variant` | 预览 `preview` 或阅读 `reader` |
| `$image.context` | 该图的 `processingContext` 快照，默认是空对象。请求处理器更改的上下文不会覆盖它 |

在图片处理参数的字段脚本里，用 `return JSON.stringify({order: [2, 0, 3, 1]})` 传入每张图的排列。也可以在这里读取 `$var.get('idCode', 'default')` 或附加字段，随图传递。

转换脚本返回 `null` 或空数组时保留原文件。需要重排时返回矩形数组。左上角是原点，横坐标向右，纵坐标向下，单位为整数像素。每条指令从原图的 `(sx, sy)` 复制宽 `width`、高 `height` 的矩形到 `(dx, dy)`。画布大小不变，空白处保留原图，重叠处以后写入的内容为准。每次读取的都是未经修改的原图。

## 示例：重排四个方块

从左到右、从上到下给原图的四块编号 0 到 3。`order` 的每一项指定对应目标格应读取的原图编号。示例要求宽高均为偶数。

```javascript
const {width, height, context} = $image
const {order} = context
if (!order) return null
if (width % 2 || height % 2 || order.length !== 4) {
  throw Error('图片尺寸或排列不符合 2×2 网格')
}
const w = width / 2
const h = height / 2
return order.map((src, dst) => ({
  sx: (src % 2) * w, sy: Math.floor(src / 2) * h,
  width: w, height: h,
  dx: (dst % 2) * w, dy: Math.floor(dst / 2) * h
}))
```

## 示例：倒序搬移不等高条带

下面的例子把多余的行留在原图最后一条，搬移后它会成为第一条。把条数写在图片处理参数的 `count` 里。

```javascript
const {width, height, context} = $image
const n = context.count
if (!Number.isInteger(n) || n < 2 || n > height) return null
const h = Math.floor(height / n)
const extra = height % n
return Array.from({length: n}, (_, i) => ({
  sx: 0, sy: (n - 1 - i) * h,
  width, height: i === 0 ? h + extra : h,
  dx: 0, dy: i === 0 ? 0 : i * h + extra
}))
```

## 格式与缓存

- 网络响应中带有加密字节时，先用[响应处理器](./processors.md#图片)解密。单独重排时无需启用网络处理器。
- 支持静态 JPEG、PNG 和 WebP。搬移后输出无损 PNG，保存时使用 PNG 后缀。GIF、APNG 和动画 WebP 原样通过，不执行脚本。其他不支持的格式绑定转换器后会报错。
- 每张图最多 4096 个矩形，累计复制面积最多为原图的 4 倍。宽高必须为正，源和目标均不得越界。文件、解码像素缓冲区和输出文件各自上限为 64 MiB，单边最多 65535 像素。
- 允许缓存时，命中成品缓存会跳过解密和重排。转换器 ID、脚本、处理参数或预览与阅读用途不同会分开缓存。脚本异常、矩形无效或转换超限时显示图片加载失败，不缓存失败结果。
