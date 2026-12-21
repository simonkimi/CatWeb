import { defineParams, defineReader } from 'catweb';
import { parsePreviews, parseImage, type GalleryParams } from './parser';

const params = defineParams<GalleryParams>();

export default defineReader({
  params,
  list: {
    url: '/g/{id}/{token}/',
    query: ({ cursor }) => ({ p: cursor }),
    cache: 60,
    pagination: { type: 'fixed', start: 0, step: 1 },
    parse: (doc: import('catweb').Document) => ({ page: parsePreviews(doc) }),
  },
  image: { url: (item) => item.context.url, parse: parseImage },
});
