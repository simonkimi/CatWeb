import {
  defineParams,
  defineGallery,
  self,
  search,
  type Navigation,
} from 'catweb';
import Reader from './gallery.reader';
import Home from './home.list';
import { parseGallery, tokenOf, type GalleryParams } from './parser';
import { initial } from './navigation';
import { changeFavorite } from './actions';

const params = defineParams<GalleryParams>();

const gallery = defineGallery({
  params,
  url: '/g/{id}/{token}/',
  query: { p: 0 },
  cache: 60,
  parse: parseGallery,
  target: {
    recommendation: (item) => ({
      page: self,
      params: { id: item.id, token: tokenOf(item) } satisfies GalleryParams,
      initial: initial(item),
    }),
    // 预览项只标识阅读位置，Reader 从当前画廊的参数独立加载。
    reader: (): Navigation<typeof Reader> => ({
      page: Reader,
      params: gallery.params,
    }),
  },
  events: {
    badge(badge) {
      const raw = badge.text.trim();
      if (!raw) throw new Error('标签为空');
      search(Home, badge.category ? `${badge.category}:"${raw}$"` : raw);
    },
    user(name) {
      if (name.trim()) search(Home, `uploader:"${name.trim()}"`);
    },
  },
  actions: [
    {
      title: '收藏',
      async run() {
        await changeFavorite(gallery.params, gallery.page);
      },
    },
    {
      title: '类似画廊',
      async run() {
        const title = (gallery.page.title ?? '')
          .replace(/\[.*?\]|\(.*?\)|\{.*?\}/g, '')
          .replace(/"/g, ' ')
          .replace(/\s+/g, ' ')
          .trim();
        if (!title) throw new Error('未找到可搜索的画廊标题');
        search(Home, `title:"${title}"`);
      },
    },
  ],
});

// 页面内部保留实例补全；Home 反向导入本页，作为真实循环引用样本。
gallery.on('load', () => {
  gallery.page.title = gallery.page.title?.trim() ?? '';
});

gallery.on('dispose', () => {});

export default gallery;
