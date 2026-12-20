import {
  defineParams,
  defineGallery,
  type Document,
  type Navigation,
  search,
} from 'catweb';
import { parseGallery, type GalleryParams } from '../eh/parser';
import Reader from './gallery.reader';
import Favorites from './favorites.list';

const params = defineParams<GalleryParams>();
let commentsReady!: () => void;
const received = new Promise<void>((resolve) => {
  commentsReady = resolve;
});
const gallery = defineGallery({
  actions: [
    {
      title: '合批测试',
      async run(): Promise<void> {
        gallery.page.title = '星河 · 同步修改';
        gallery.page.cover = { url: 'https://fixture.invalid/img/105.png' };
        await received;
        throw new Error('PHASE2_AFTER_COMMENTS');
      },
    },
  ],
  params,
  url: '/g/{id}/{token}/',
  query: { p: 0 },
  cache: 60,
  async parse(doc: Document) {
    const { comments, ...page } = (await parseGallery(doc)).page;
    return { page };
  },
  target: {
    reader: (): Navigation<typeof Reader> => ({
      page: Reader,
      params: gallery.params,
    }),
  },
  events: { badge: (badge) => search(Favorites, badge.text) },
});
gallery.source({
  url: '/prototype/comments/{id}',
  parse: (doc: Document) =>
    doc.querySelectorAll('.c1').map((n) => ({
      username: n.querySelector('.c3 a')?.textContent ?? '',
      content: n.querySelector('.c6')?.textContent ?? '',
    })),
  apply(comments) {
    gallery.page.comments = comments;
    commentsReady();
  },
});
export default gallery;
