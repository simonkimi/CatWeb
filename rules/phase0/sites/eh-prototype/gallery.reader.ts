import { defineReader, defineParams } from 'catweb';
import { parsePreviews, parseImage, type GalleryParams } from '../eh/parser';
export default defineReader({
  params: defineParams<GalleryParams>(),
  list: {
    url: '/g/{id}/{token}/',
    query: ({ cursor }) => ({ p: cursor }),
    pagination: { type: 'fixed', start: 0, step: 1 },
    cache: 60,
    parse: parsePreviews,
  },
  image: { url: (item) => item.context.url, parse: parseImage },
});
