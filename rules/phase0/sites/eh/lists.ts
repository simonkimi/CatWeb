import {
  http,
  dict,
  ui,
  type Document,
  type Provider,
  type ListResult,
  type Query,
} from 'catweb';
import { parseItems, type GalleryItem } from './parser';

export const listing: Provider<
  Document,
  import('catweb').Result<ListResult<GalleryItem>>
> & {
  events: { badge(b: import('catweb').Badge): void; user(name: string): void };
} = {
  events: {
    badge(b) {
      const raw = b.text.trim();
      if (raw) ui.search(b.category ? b.category + ':"' + raw + '$"' : raw);
    },
    user(name) {
      if (name.trim()) ui.search('uploader:"' + name.trim() + '"');
    },
  },
  url: '/',
  pagination: { type: 'nextUrl' },
  async parse(doc) {
    const { items, pagination } = await parseItems(doc);
    return { page: { items, ...(pagination ? { pagination } : {}) } };
  },
};

export const filterNames = [
  'misc',
  'doujinshi',
  'manga',
  'artistcg',
  'gamecg',
  'imageset',
  'cosplay',
  'asianporn',
  'nonh',
  'western',
];

export function homeQuery(query: Query) {
  let mask = 0;
  filterNames.forEach((key, i) => {
    if (query[`b_${key}`] === false) mask |= 1 << i;
  });
  return {
    f_search: query.keyword,
    advsearch: 1,
    ...(mask ? { f_cats: mask } : {}),
    ...Object.fromEntries(
      Object.entries(query)
        .filter(([key, value]) => key.startsWith('f_') && value)
        .map(([key]) => [key, 'on']),
    ),
  };
}

export async function suggest(keyword: string) {
  const local = await dict.search('translate', keyword, {
    field: 'display',
    mode: 'prefix',
    limit: 20,
  });
  if (local.length)
    return local.map(({ raw, display }) => ({ title: display, complete: raw }));
  const res = await http.request<{
    tags: Record<string, { ns: string; tn: string; mns: string; mtn: string }>;
  }>({
    url: 'https://api.e-hentai.org/api.php',
    format: 'json',
    method: 'POST',
    body: { method: 'tagsuggest', text: keyword },
  });
  return Object.values(res.tags).map((t) => ({
    title: `${t.ns}:${t.tn}`,
    subtitle: `${t.mns}:${t.mtn}`,
  }));
}
