import {
  http,
  type Document,
  type Provider,
  type ListResult,
  type Query,
} from 'catweb';
import { parseItems, type GalleryItem } from './parser';

export const listing: Provider<Document, ListResult<GalleryItem>> = {
  url: '/',
  pagination: { type: 'nextUrl' },
  parse: parseItems,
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
        .filter(([key, value]) => key.includes('f') && value)
        .map(([key]) => [key, 'on']),
    ),
  };
}

export async function suggest(keyword: string) {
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
