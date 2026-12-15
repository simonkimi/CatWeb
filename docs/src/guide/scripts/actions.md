# 自定义动作

动作在用户点击时运行。一个站点可以复用同一份脚本，例如把「收藏」同时放在详情页和列表条目菜单里。

1. 在「高级 → 自定义动作」中新建动作，填写标题、图标和点击脚本。动作 ID 可在新建时修改，保存后固定。
2. 打开「页面 → 目标页面 → 动作」，在需要的位置选择动作。也可以从这里直接新建。
3. 点已绑定的动作可设置初始选中状态、调整顺序、编辑或解除绑定。编辑动作会影响所有引用它的页面。删除动作前先解除全部绑定。

## 先选择再提交

脚本第一次执行时，`$event.choice` 为 `null`。单独返回 `select` 可显示一次选择框。每项的 `title` 是显示文字，`value` 是唯一字符串，`destructive: true` 以红色标记删除类操作。用户取消后不再执行。选中后，应用携带原始事件和本次选择重新执行脚本，`$event.choice` 是选中项的 `value`，`$event.choiceTitle` 是该项的显示文字。

```javascript
if ($event.choice == null) {
  return {select: {
    title: '选择收藏夹',
    items: [
      {title: '稍后阅读', value: '0'},
      {title: '喜欢', value: '1'}
    ]
  }};
}
return {toast: '已选择编号 ' + $event.choice};
```

把实际提交请求放在选择后的分支中。第一阶段成功写入的随上下文变量会带入第二阶段，取消选择不会撤销已经发送的请求或已提交的共享变量。

## 给详情页加收藏按钮

标题和选中标题都支持变量模板。如果详情解析器已通过附加字段读取当前收藏夹名称，可以把选中标题设为 `${extra:folderName??已收藏}`。没有名称时显示「已收藏」。收藏状态由初始选中变量决定，不能仅凭收藏夹列表是否有数据来判断。

把标题设为「收藏」，图标选 `heart`，选中标题和图标填「已收藏」和 `heart_fill`。绑定到「详情操作按钮」。

假设站点接收 JSON 请求，并在成功时返回 `{"success":true}`。下面的接口路径、参数和判断条件要按实际站点修改。

```javascript
const selected = !$event.selected;
if (!$event.idCode) return {error: '缺少画廊 ID'};

const res = $fetch('/api/favorite', {
  method: 'POST',
  data: {id: $event.idCode, favorite: selected},
  responseType: 'json'
});
if (!res) return {error: '站点安全模式阻止了请求'};
if (res.status === 401) return {error: '请先登录'};
if (res.status !== 200 || !res.data?.success) {
  return {error: '操作失败'};
}
return {selected, toast: selected ? '收藏成功' : '已取消收藏'};
```

要在打开详情时显示正确的状态，可以在详情解析器中添加[附加字段](../extras.md) `isFavorite`，保存范围选「随上下文」。点已绑定的「收藏 → 初始选中状态」，填 `extra:isFavorite`。匹配值留空时，布尔值 `true`、数字 `1`、字符串 `"true"` 和 `"1"` 都会选中。若网页用 `saved` 表示已收藏，匹配值就填 `saved`。

选中变量也可以写 `js:saved`、`default:flag` 或 `parent:saved`。在列表条目上，每条的独立状态可以放在该条的 JSON 父数据中，用 `parent:saved` 读取。未配置或未取到变量时默认未选中。点击后 `selected` 只更新当前对象的按钮，刷新后重新读取。应用不会为初始状态额外发请求。

## 点击标签搜索

把动作绑定到详情的「点击标签」。一个页面只绑定一个标签动作，脚本可以按分类或来源决定要做什么。下面的示例用标签原文作为搜索词，即使界面显示的是译名，也能搜索原文。

```javascript
const tag = $event.tag;
const text = tag?.text?.rawValue?.trim();
if (!text) return {};
return {search: {endpointId: 'gallery-list', query: text}};
```

`endpointId` 是已启用搜索的本站列表 ID。把站点接受的搜索词原文交给 `query`，目标列表按自己的规则读取 `search`。应用在上方打开独立的列表，返回时保留原页面和位置。

## 点击用户名搜索上传的画廊

在详情解析器的「副标题」中提取上传者用户名，在「详情 → 动作 → 点击用户名（上传者）」中绑定动作。标题下方和简介下方的用户名都会响应点击。没有绑定时保留原来的文本展示。

假设列表 `by-author` 已启用搜索，并把 `${search}` 作为请求中的上传者参数。下面的动作会将用户名原文传给该列表，保留名字中间的空格。

```javascript
const name = $event.user?.rawValue?.trim();
if (!name) return {};
return {search: {endpointId: 'by-author', query: name}};
```

## 点击时能读什么

脚本是同步函数体，可用[整页脚本](./page.md)的所有[脚本函数](./host-api.md)。`$event` 是本次点击的数据快照，不适用的字段为 `null`。修改快照不会直接改变界面。

| `$event.trigger` | 入口 | 数据 |
| --- | --- | --- |
| `listToolbar` | 列表顶部 | `page` 为首屏列表结果 |
| `listItem` | 长按或右键点击条目 | `item` 为条目，`page` 为条目所在分页，`index` 从 0 开始 |
| `galleryButton` | 详情信息下方 | `page` 为详情首页结果 |
| `tagTap` | 点击详情标签 | `page` 同上，`tag` 有 `text`、`category`、`color`、`source`，来源为 `tags` 或 `badges` |
| `userTap` | 点击画廊上传者 | `user` 为详情 `page.subtitle`，包含 `rawValue` 和可选的 `displayValue` |
| `readerToolbar` | 在线阅读器顶部 | `page` 为当前图片的阅读器结果，`image` 为当前画质的图片，`index` 从 0 开始 |

所有入口都能读取 `actionId`、`endpointId`、`trigger`、`selected` 和操作对象的 `idCode`（可能为空）。文本字段用 `rawValue` 取原文，显示名用 `displayValue`，未设置显示名时回退到原文。工具栏空间不够时，点击更多按钮查看其余动作。

`$var.get` 使用当前对象的[上下文](../data-flow.md)。`$fetch` 和整页脚本共用站点网络规则，包括 Cookie、安全模式、镜像函数和请求、响应处理器。安全模式拦截时返回 `null`，网络异常会抛错。只导入可信的规则，点击动作可能使用登录状态向站点提交更改。

## 返回结果

必须返回一个对象。没有界面操作时返回 `{}`。

| 字段 | 效果 |
| --- | --- |
| `select` | 单独返回一次，显示选择菜单，选中后通过 `$event.choice` 继续 |
| `error` | 非空错误文本。终止动作并保留原按钮状态 |
| `toast` | 显示文本提示 |
| `selected` | 布尔值，切换当前动作的选中状态 |
| `refresh` | 为 `true` 时刷新当前列表、详情或当前图片 |
| `search` | 传入 `endpointId` 和非空 `query` |
| `open` | 打开本站列表或详情。传入 `endpointId`，可附带 `variables` 和 `parentData` |

`search` 与 `open` 只能选一个。跳转不会自动带上来源页的搜索词、ID 和分页参数。目标页如需这些数据，在 `open.variables` 中传入字符串、数字、布尔值或 `null`。目标使用父页面数据时要提供 `parentData`。

```javascript
const author = $event.page.subtitle?.rawValue;
if (!author) return {error: '未找到作者'};
return {
  open: {
    endpointId: 'author-gallery',
    variables: {author},
    parentData: {format: 'json', content: JSON.stringify({author})}
  }
};
```

脚本执行成功且结果通过校验后才提交动作的 `$var.set`。随上下文的写入可供当前对象的后续动作和动作打开的页面使用。已成功提交的请求处理器变量单独保留。动作不会自动重试。离开页面或切图后，旧结果不会操作新界面，已经发给站点的请求仍可能生效。
