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
const gallery = defineGallery({
  params,
  url: '/g/{id}/{token}/',
  query: { p: 0 },
  cache: 60,
  parse(doc: Document) {
    const { comments, ...page } = parseGallery(doc).page;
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
  },
});
export default gallery;
