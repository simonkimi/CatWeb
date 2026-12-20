/** 阶段 0 类型实验；声明不代表宿主已有实现。 */

export type Json =
  null | boolean | number | string | Json[] | { [key: string]: Json };

export type IdParams = { id: string };

export type PageKind = 'list' | 'gallery' | 'reader';

declare const reference: unique symbol;

export interface PageRef<
  P = IdParams,
  I extends ListItem = ListItem,
  K extends PageKind = PageKind,
> {
  readonly kind: K;
  // 同时记录参数输入和输出，防止不同参数的页面引用互相赋值或在联合类型中合并。
  readonly [reference]: { params: (value: P) => P; item: I };
}

export interface Params<P> {
  readonly value: P;
}

export function defineParams<P extends object>(): Params<P>;

export const self: unique symbol;

type AnyPage = {
  readonly kind: PageKind;
  readonly [reference]: { params: (value: never) => unknown; item: ListItem };
};
type Ref = AnyPage | typeof self;

type ParamsOf<T, P> = T extends typeof self
  ? P
  : T extends PageRef<infer R>
    ? R
    : never;

// 保留 page 的推导位置，并按目标分别校验返回的 page 与 params。
export type Navigation<T extends Ref, P = IdParams> = {
  page: T;
  initial?: Pick<GalleryData, 'title' | 'cover'>;
  passPages?: boolean;
} & (T extends Ref ? { page: T; params: NoInfer<ParamsOf<T, P>> } : never);

export interface Image {
  url: string;
  width?: number;
  height?: number;
  crop?: { x: number; y: number; width: number; height: number };
}

export interface Badge {
  text: string;
  category?: string;
  display?: string;
  color?: string;
  darkColor?: string;
}

export interface Comment {
  username: string;
  content: string;
  time?: string;
  score?: number;
  avatar?: string;
}

export interface ListItem<C extends object = object> {
  id: string;
  title?: string;
  subtitle?: string;
  cover?: Image;
  image?: Image;
  largerImage?: Image;
  rawImage?: Image;
  source?: string;
  language?: string;
  rating?: number;
  uploadTime?: string;
  imageCount?: number;
  badges?: Badge[];
  tags?: Badge[];
  favorite?: boolean;
  context?: C;
}

export interface GalleryData {
  title?: string;
  subtitle?: string;
  cover?: Image;
  description?: string;
  language?: string;
  uploadTime?: string;
  rating?: number;
  imageCount?: number;
  tags?: Badge[];
  badges?: Badge[];
  comments?: Comment[];
  thumbnails?: ListItem[];
  chapters?: { id: string; title: string }[];
  recommendations?: ListItem[];
  favorite?: boolean;
  favoriteIndex?: number;
  favoriteName?: string;
}

export interface Query {
  keyword?: string;
  [key: string]: Json | undefined;
}

export interface LoadContext<P> {
  params: P;
  cursor: number;
  query: Query;
}

export interface ListResult<I extends ListItem> {
  items: I[];
  pagination?: {
    nextUrl?: string | null;
    totalCount?: number;
    pageCount?: number;
    pageSize?: number;
  };
  categories?: { title: string; value?: string | number }[];
}

export interface ReadonlyQueries {
  querySelector(selector: string): Element | null;
  querySelectorAll(selector: string): Element[];
  xpath(expression: string): ReadonlyNode | null;
  xpathAll(expression: string): ReadonlyNode[];
  xpathString(expression: string): string;
  xpathNumber(expression: string): number | undefined;
  xpathBoolean(expression: string): boolean;
}

export interface Element extends ReadonlyQueries {
  readonly nodeType: 1;
  readonly textContent: string;
  getAttribute(name: string): string | null;
  url(name: string): string | null;
}

export type ReadonlyNode =
  Element | { readonly nodeType: 2 | 3; readonly textContent: string };

export type Document = ReadonlyQueries;

export const Node: {
  readonly ELEMENT_NODE: 1;
  readonly ATTRIBUTE_NODE: 2;
  readonly TEXT_NODE: 3;
};

export const html: {
  parse(text: string, options?: { baseURL: string }): Document;
};

export const xml: typeof html;

export interface Request {
  url: string;
  method?: 'GET' | 'POST';
  query?: Record<string, Json | undefined>;
  headers?: Record<string, string>;
  body?: Json;
  format?: 'html' | 'xml' | 'json' | 'text';
  cache?: number;
  cacheKey?: string;
  context?: Record<string, Json>;
}

export interface Provider<R, O, P = IdParams> {
  url: string | ((ctx: LoadContext<P>) => string);
  format?: 'html' | 'xml' | 'json' | 'text';
  query?:
    | Record<string, Json | undefined>
    | ((ctx: LoadContext<P>) => Record<string, Json | undefined>);
  cache?: number;
  pagination?:
    | { type: 'fixed'; start: number; step?: number; pageSize?: number }
    | { type: 'nextUrl' };
  parse: (response: R, ctx: LoadContext<P>) => O | Promise<O>;
  load?: (ctx: LoadContext<P>) => Promise<O>;
}

export interface Source<O> {
  load(): Promise<O>;
  readonly data?: O;
}

export interface PageInstance<
  P,
  I extends ListItem = ListItem,
  K extends PageKind = PageKind,
> extends PageRef<P, I, K> {
  readonly params: P;
  page: GalleryData;
  main: { pages: Map<number, I[]>; load(): Promise<void> };
  source<R, O>(
    provider: Provider<R, O, P> & { apply(data: O): void },
  ): Source<O>;
  on(
    event: 'load' | 'dispose' | 'show' | 'hide',
    callback: () => void | Promise<void>,
  ): void;
}

// 联合目标必须每一项都能仅凭 id 跳转。
type NeedsParams<T extends Ref, P, I extends ListItem> = T extends Ref
  ? { id: I['id'] } extends ParamsOf<T, P>
    ? never
    : T
  : never;

type DirectTarget<T extends Ref, P, I extends ListItem> = (
  T | { page: T; passPages?: boolean }
) &
  ([NeedsParams<T, P, I>] extends [never]
    ? unknown
    : { readonly __missingNavigationParams: never });

type MappedTarget<T extends Ref, P, I extends ListItem> = (
  item: I,
) => Navigation<T, P>;

type ListConfig<R, I extends ListItem, P> = Provider<R, ListResult<I>, P> & {
  actions?: { title: string; run(): Promise<void> }[];
  params?: Params<P>;
  layout?: 'waterfall' | 'grid' | 'list';
  search?: boolean;
  suggest?: (
    keyword: string,
  ) => Promise<{ title: string; subtitle?: string }[]>;
  categories?: { title: string; value?: string | number }[];
  filters?: Record<string, { title: string; default: boolean }>;
};

export function defineList<
  R,
  I extends ListItem,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
>(
  config: ListConfig<R, I, P> & { target: MappedTarget<T, NoInfer<P>, I> },
): PageInstance<P, I, 'list'>;
export function defineList<
  R,
  I extends ListItem,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
>(
  config: ListConfig<R, I, P> & { target: DirectTarget<T, NoInfer<P>, I> },
): PageInstance<P, I, 'list'>;

type GalleryConfig<R, P> = Provider<R, { page: GalleryData }, P> & {
  params?: Params<P>;
  actions?: { title: string; run(): Promise<void> }[];
  events?: { badge?(badge: Badge): void; user?(name: string): void };
};

export function defineGallery<
  R,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
  const U extends Ref = PageRef<IdParams>,
>(
  config: GalleryConfig<R, P> & {
    target?: {
      recommendation?: MappedTarget<T, NoInfer<P>, ListItem>;
      reader?: MappedTarget<U, NoInfer<P>, ListItem>;
    };
  },
): PageInstance<P, ListItem, 'gallery'>;
export function defineGallery<
  R,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
  const U extends Ref = PageRef<IdParams>,
>(
  config: GalleryConfig<R, P> & {
    target?: {
      recommendation?: MappedTarget<T, NoInfer<P>, ListItem>;
      reader?: DirectTarget<U, NoInfer<P>, ListItem>;
    };
  },
): PageInstance<P, ListItem, 'gallery'>;
export function defineGallery<
  R,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
  const U extends Ref = PageRef<IdParams>,
>(
  config: GalleryConfig<R, P> & {
    target?: {
      recommendation?: DirectTarget<T, NoInfer<P>, ListItem>;
      reader?: MappedTarget<U, NoInfer<P>, ListItem>;
    };
  },
): PageInstance<P, ListItem, 'gallery'>;
export function defineGallery<
  R,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
  const U extends Ref = PageRef<IdParams>,
>(
  config: GalleryConfig<R, P> & {
    target?: {
      recommendation?: DirectTarget<T, NoInfer<P>, ListItem>;
      reader?: DirectTarget<U, NoInfer<P>, ListItem>;
    };
  },
): PageInstance<P, ListItem, 'gallery'>;

export function defineReader<
  R,
  I extends ListItem,
  P extends object = IdParams,
>(config: {
  params?: Params<P>;
  list: Provider<R, ListResult<I>, P>;
  image?: {
    url(item: I): string;
    parse(response: Document): Partial<ListItem>;
  };
  transform?: (image: {
    url: string;
    width: number;
    height: number;
    context: NonNullable<I['context']>;
  }) => Rect[] | null;
}): PageInstance<P, I, 'reader'>;

export interface Rect {
  sx: number;
  sy: number;
  width: number;
  height: number;
  dx: number;
  dy: number;
}

export interface Meta {
  namespace: string;
  id: string;
  name: string;
  version: string;
  api: number;
  author?: string;
  description?: string;
  supportURL?: string;
  icon?: string;
  connect: string[];
  grant?: ('cookies' | 'insecureTLS')[];
  downloadURL?: string;
  updateURL?: string;
}

export function defineMeta<const M extends Meta>(meta: M): Readonly<M>;

export type Setting =
  | { title: string; default: boolean; type: 'switch' }
  | {
      title: string;
      default: string;
      type: 'select';
      options: readonly { title: string; value: string }[];
    };

export function defineSite(config: {
  meta: Meta;
  settings?: Record<string, Setting>;
  entries: { title: string; page: AnyPage; visible?: boolean }[];
  http: {
    baseURL: string;
    headers?: Record<string, string>;
    imageHeaders?: Record<string, string>;
    cookies?: { domain: string; value: string }[];
    mirrors?: Record<string, string[]>;
    beforeRequest?: (request: Request) => Request | Promise<Request>;
    afterResponse?: (value: unknown, request: Request) => unknown;
  };
}): unknown;

export const http: {
  document(request: Request): Promise<Document>;
  json<T>(request: Request): Promise<T>;
  text(request: Request): Promise<string>;
};

export function mirrorURL(group: string, path: string): string;

export const crypto: {
  md5(text: string): string;
  aesDecrypt(
    data: Uint8Array,
    options: { key: Uint8Array; mode: 'ecb'; padding: 'pkcs7' },
  ): Uint8Array;
};

export const bytes: {
  utf8Encode(text: string): Uint8Array;
  utf8Decode(data: Uint8Array): string;
  base64Decode(text: string): Uint8Array;
};

export const cookies: {
  has(names: string[], domain: string): Promise<boolean>;
};

export const ui: {
  select(
    title: string,
    items: { title: string; value: string }[],
  ): Promise<string | null>;
  toast(text: string): void;
};

export const dict: {
  search(table: string, key: string): { display: string }[];
};

export function search(page: AnyPage, keyword: string): void;

export function getSettings<T extends object>(): Readonly<T>;
