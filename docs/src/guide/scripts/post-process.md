# 结果处理脚本

写在解析器「附加字段」页最下面的「脚本」。列表页、详情页、图片页和补全页都是：基础规则和附加字段都做完之后执行一次。脚本空着则跳过。

数据来源是「脚本」的页面不执行它。页面是空的或无法解析时也不执行。

能用的查询和变量函数与字段脚本相同：`$css`、`$xpath`、`$var`、`$dict`、`$isDark`。没有 `$fetch`、`$crypto`、`$time`、`$cookieStore`。`$setDisplay` 不决定这份脚本的结果。

## 传入什么

`$arg` 是这次解析的完整业务对象：条目、图片、分页、`isSuccess`、`failMessage` 和附加字段 `envs`。文本字段保持 `{rawValue, displayValue}`。脚本里看不到 `errors` 和 `environment`。

`$root`：

- HTML / XML：原始文档根节点。`$scope` 也是这个根，`$self` 为 `null`。数据来源是「父页面数据」时，根节点是这次带过来的片段。
- JSON：整份原始 JSON 值。`$scope` 和 `$self` 为 `null`。

`$var.get` 能读到这次规则已经成功产生的变量，以及结果里已经发布的字段。直接改 `$arg` 的属性不会更新这个快照。要给同一次脚本后面的逻辑或下一次请求留值，用 `$var.set`。

## 必须返回完整对象

```javascript
$arg.items = $arg.items.filter(item => item.idCode);
for (const item of $arg.items) {
  if (item.title) item.title.rawValue = item.title.rawValue.trim();
}
return $arg;
```

下列返回都会让整次解析失败：没有 `return`、`null`、数组、字符串、数字、循环引用、非有限数字、`undefined`、函数。

`envs` 必须还在，且 `id`、`lifetime` 和顺序与传入时一致。只能改 `value`，类型为字符串或 `null`。变化会写回 `extra` 命名空间。

返回对象里写了 `errors` 或 `environment` 也会被忽略。不能靠返回值改诊断，也不能靠它额外写入变量。变量仍要用 `$var.set`。

失败信息以 `postProcessScript:` 开头，并且不提交这次解析的任何变量写入。成功之后还要再经过页面的成功标志和分页校验，全部通过才提交变量。

## 脚本里的属性名

`$arg` 里的属性名是脚本要读写的字，不是解析器编辑器上的中文名称。文字项是 `{rawValue, displayValue}`。

| 编辑器里的名字 | 脚本里 |
| --- | --- |
| 标题、副标题、上传时间、语言、描述 | `title`、`subtitle`、`uploadTime`、`language`、`description` |
| 列表页、详情页的评分 | `star`，数字 |
| 图片页的级别、评分 | `rating` 是文字，`score` 是数字 |
| idCode | `idCode` |
| 列表封面、缩略图、章节封面 | `previewImage`，里面有 `url`、`width`、`height` |
| 详情页的缩略图 | `previews` |
| 详情页的章节 | `groups` |
| 详情页的每页图片数 | 结果处理里是 `countPerPage`。页面脚本返回详情时写成 `countPrePage` |
| 图片、大图、原图 | `image`、`largerImage`、`rawImage` |
| [图片转换器](./image-transformers.md) | `transformerId`，本站的转换器 ID |
| 图片处理参数（JSON） | `processingContext`，是对象 |
| 补全页的标题、副标题、补全内容 | `title`、`subtitle`、`complete`，是普通字符串 |
| 附加字段 | `envs`。只能改其中的 `value` |

列表的每一条在 `items` 里。详情页的评论在 `comments` 里，标签在 `tags` 里，徽章在 `badges` 里。
