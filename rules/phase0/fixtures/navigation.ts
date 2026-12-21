import {
  defineList,
  defineGallery,
  defineParams,
  self,
  Node,
  type PageRef,
  type Navigation,
  type IdParams,
  type ListItem,
  type Document,
} from 'catweb';
import Gallery from '../sites/eh/album.gallery';
import Reader from '../sites/eh/gallery.reader';
import Album from '../sites/jm/album.gallery';
import { settings } from '../sites/eh/settings.generated';
import type { GalleryParams } from '../sites/eh/parser';
import type { ImageContext } from '../sites/jm/chapter.reader';

const parse = (_: Document) => ({
  page: { items: [{ id: '1', context: { token: 'abc' } }] },
});

defineList({ url: '/', parse, target: Album });

defineList({
  url: '/',
  parse,
  target: (item) => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
  }),
});

declare const Optional: PageRef<
  { id: string; category?: string },
  ListItem,
  'gallery'
>;

defineList({ url: '/', parse, target: Optional });

const list = { url: '/', parse };
defineList<Document, ListItem>({ ...list, target: Album });
// @ts-expect-error 显式前两个泛型时，默认目标也必须能接收仅含 id 的参数
defineList<Document, ListItem>({ ...list, target: Gallery });
// @ts-expect-error 显式泛型不能让回调漏传 token
defineList<Document, ListItem>({
  ...list,
  target: (item) => ({ page: Gallery, params: { id: item.id } }),
});
// @ts-expect-error 不允许把 EH 显式拓宽为只需 id 的页面
const idOnly: PageRef = Gallery;
defineList<Document, ListItem, IdParams, typeof Gallery>({
  ...list,
  target: (item) => ({ page: Gallery, params: { id: item.id, token: 'abc' } }),
});

declare const useEH: boolean;
const mixed = useEH ? Gallery : Album;
// @ts-expect-error 联合导航也不能将 EH 与仅含 id 的参数组合
const mismatched: Navigation<typeof mixed> = {
  page: Gallery,
  params: { id: '1' },
};
const idTargets = useEH ? Optional : Album;
defineList({ ...list, target: idTargets });
// @ts-expect-error 联合目标中的 EH 需要 token
defineList({ ...list, target: mixed });
// @ts-expect-error 对象简写同样检查每一个目标
defineList({ ...list, target: { page: mixed } });
// @ts-expect-error 回调返回的目标不能与其他分支的参数错配
defineList({
  ...list,
  target: (item) => ({ page: mixed, params: { id: item.id } }),
});
// @ts-expect-error 分支必须为自己的页面提供参数
defineList({
  ...list,
  target: (item) =>
    useEH
      ? { page: Gallery, params: { id: item.id } }
      : { page: Album, params: { id: item.id } },
});
defineList({
  ...list,
  target: (item): Navigation<typeof mixed> =>
    useEH
      ? { page: Gallery, params: { id: item.id, token: item.context.token } }
      : { page: Album, params: { id: item.id } },
});

// @ts-expect-error token 必填，不能只靠条目 ID 跳转
defineList({ url: '/', parse, target: Gallery });

// @ts-expect-error Reader 也要求 token
defineList({ url: '/', parse, target: Reader });

// @ts-expect-error 缺少 token，错误必须出现在调用方
defineList({
  url: '/',
  parse,
  target: (item) => ({ page: Gallery, params: { id: item.id } }),
});

// @ts-expect-error token 类型不匹配
defineList({
  url: '/',
  parse,
  target: (item) => ({ page: Gallery, params: { id: item.id, token: 123 } }),
});

// @ts-expect-error initial 不能填补必填参数
defineList({
  url: '/',
  parse,
  target: (item) => ({
    page: Gallery,
    params: { id: item.id },
    initial: { title: item.context.token },
  }),
});

// @ts-expect-error 对象简写也不能绕过必填参数
defineList({ url: '/', parse, target: { page: Gallery, passPages: true } });

// @ts-expect-error 导入方不能访问 page
Gallery.page.title = '跨页改状态';

// @ts-expect-error 导入方不能访问 main
Gallery.main.load();

// @ts-expect-error 不能通过局部实例返回值的形式公开 source
Album.source({});

const params = defineParams<GalleryParams>();

const parseGallery = (_: Document) => ({ page: { title: 'test' } });

defineGallery<Document>({
  url: '/',
  parse: parseGallery,
  // @ts-expect-error 显式响应泛型不能让 Reader 漏传 token
  target: { read: Reader },
});

defineGallery({
  params,
  url: '/',
  parse: parseGallery,
  target: {
    recommendation: (item) => ({
      page: self,
      params: { id: item.id, token: 'abc' },
    }),
  },
});

defineGallery({
  params,
  url: '/',
  parse: parseGallery,
  // @ts-expect-error self 直跳也检查 token
  target: { recommendation: self },
});

defineGallery({
  params,
  url: '/',
  parse: parseGallery,
  target: {
    // @ts-expect-error self 映射缺少 token
    recommendation: (item) => ({ page: self, params: { id: item.id } }),
  },
});

defineGallery({
  params,
  url: '/',
  parse: parseGallery,
  target: {
    // @ts-expect-error self 参数类型错误
    recommendation: (item) => ({
      page: self,
      params: { id: item.id, token: 42 },
    }),
  },
});

defineGallery({
  params,
  url: '/',
  parse: parseGallery,
  target: {
    // @ts-expect-error self 不能借 initial 补参数
    recommendation: (item) => ({
      page: self,
      params: { id: item.id },
      initial: { title: 'abc' },
    }),
  },
});

defineGallery({
  url: '/',
  parse: parseGallery,
  target: { recommendation: self },
});

const settingsBoolean: boolean = settings.translateTags;

const language: 'chinese' | 'japanese' = settings.language;

// @ts-expect-error 自动生成的设置只读
settings.translateTags = false;

// @ts-expect-error 不存在的设置应报错
settings.missing;

// @ts-expect-error 未提供字段的 undefined 不能混入 JSON 业务值
const invalidInitial: import('catweb').GalleryData = { title: undefined };

declare const doc: Document;

const node = doc.xpath('//a');

if (node?.nodeType === Node.ELEMENT_NODE) node.url('href');

// @ts-expect-error XPath 普通节点必须先收窄为元素
node?.getAttribute('href');

const namedType: ImageContext = {
  chapterId: 1,
  scrambleId: 1,
  filename: '001',
};

void settingsBoolean;

void language;

void invalidInitial;

void namedType;
