import { cdn, api } from './mirrors';
import {
  bytes,
  cookies,
  crypto,
  type Request,
  type Provider,
  type ListItem,
  type ListResult,
} from 'catweb';

const secret = '185Hcomic3PAPP7R';

export const pageSize = 80;

export async function beforeRequest(request: Request): Promise<Request> {
  const targets =
    typeof request.url === 'string' ? [request.url] : request.url.mirrors;
  await Promise.all(targets.map((url) => cookies.set('ipcountry', 'CN', url)));
  const ts = String(Math.floor(Date.now() / 1000));
  return {
    ...request,
    headers: {
      ...request.headers,
      token: crypto.md5(ts + secret),
      tokenparam: `${ts},2.1.15`,
    },
    query: {
      ...request.query,
      ...((typeof request.url === 'string'
        ? request.url
        : request.url.path
      ).includes('chapter_view_template')
        ? { v: ts }
        : {}),
    },
    context: { ...request.context, ts },
  };
}

export function afterResponse(value: unknown, request: Request): unknown {
  if (
    (typeof request.url === 'string' ? request.url : request.url.path).includes(
      'chapter_view_template',
    ) ||
    typeof value !== 'object' ||
    !value ||
    !('data' in value) ||
    typeof value.data !== 'string' ||
    !value.data
  )
    return value;
  const plain = crypto.aesDecrypt(bytes.base64Decode(value.data), {
    key: bytes.utf8Encode(
      crypto.md5(String(request.context?.ts ?? '') + secret),
    ),
    mode: 'ecb',
    padding: 'pkcs7',
  });
  return JSON.parse(bytes.utf8Decode(plain)) as unknown;
}

export interface AlbumRow {
  id: string | number;
  name: string;
  author?: string | string[];
  category?: { title: string };
  category_sub?: { title: string };
}

export interface Listing {
  content?: AlbumRow[];
  total?: number | string;
  redirect_aid?: string | number;
  search_query?: string;
}

export const cover = (id: string) => ({
  url: cdn.url(`/media/albums/${id}_3x4.jpg`),
});

export function toItem(row: AlbumRow): ListItem {
  const id = String(row.id);
  return {
    id,
    title: row.name,
    subtitle: Array.isArray(row.author)
      ? row.author.filter(Boolean).join(', ')
      : (row.author ?? ''),
    cover: cover(id),
    tags: row.category ? [{ text: row.category.title }] : [],
    badges: row.category_sub ? [{ text: row.category_sub.title }] : [],
  };
}

export function parseListing(res: Listing): ListResult<ListItem> {
  const total = Number(res.total ?? 0),
    items = (res.content ?? []).map(toItem);
  if (
    !items.length &&
    res.redirect_aid != null &&
    String(res.redirect_aid) !== ''
  ) {
    items.push(
      toItem({
        id: res.redirect_aid,
        name: res.search_query || String(res.redirect_aid),
      }),
    );
  }
  return {
    items,
    pagination: {
      totalCount: total,
      totalPages: Math.ceil(total / pageSize),
      pageSize,
    },
  };
}

export const listing: Provider<
  Listing,
  import('catweb').Result<ListResult<ListItem>>
> = {
  url: () => api.url('/categories/filter'),
  format: 'json',
  pagination: { type: 'fixed', start: 1, step: 1, pageSize },
  query: ({ cursor, query }) => ({
    page: cursor,
    order: '',
    c: query.c ?? 0,
    o: query.o ?? 'mr',
  }),
  parse: (res) => ({ page: parseListing(res) }),
};

export const categories = [
  { title: '全部', value: 0 },
  { title: '同人', value: 'doujin' },
  { title: '单本', value: 'single' },
  { title: '短篇', value: 'short' },
  { title: '韩漫', value: 'hanman' },
  { title: '美漫', value: 'meiman' },
  { title: 'Cosplay', value: 'doujin_cosplay' },
  { title: '3D', value: '3D' },
  { title: '英文站', value: 'english_site' },
  { title: '其他', value: 'another' },
];
