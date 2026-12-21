/** CatWeb 前台脚本接口。像素转换器由后续离线阶段接入。 */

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
  url: TargetURL;
  headers?: Record<string, string>;
  cacheKey?: string;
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
  key?: string;
  uploader?: string;
  comments?: Comment[];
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
  uploader?: string;
  info?: Record<string, string>;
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
  previews?: ListItem[];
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
  readonly page: number;
  readonly isFirst: boolean;
  readonly signal: { readonly aborted: boolean };
  params: P;
  cursor: string | number;
  query: Query;
}

export interface ListResult<I extends ListItem> {
  items: I[];
  pagination?: {
    nextUrl?: string | null;
    totalCount?: number;
    prevUrl?: string | null;
    nextCursor?: Json;
    prevCursor?: Json;
    totalPages?: number;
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

export type Document = ReadonlyQueries & {
  readonly nodeType: 9;
  readonly textContent: string;
};
export type XMLDocument = Document;

export const Node: {
  readonly ELEMENT_NODE: 1;
  readonly ATTRIBUTE_NODE: 2;
  readonly TEXT_NODE: 3;
};

export const html: {
  parse(text: string, options?: { baseURL: string }): Document;
};

export const xml: {
  parse(text: string, options?: { baseURL: string }): XMLDocument;
};

declare const mirrorBrand: unique symbol;
export interface MirrorURL {
  readonly [mirrorBrand]: true;
  readonly path: string;
  readonly mirrors: readonly string[];
}
export type TargetURL = string | MirrorURL;
export type Format = 'auto' | 'html' | 'xml' | 'json' | 'text' | 'bytes';
export interface ResponseInfo {
  readonly status: number;
  readonly url: string;
  readonly headers: Readonly<Record<string, string>>;
  readonly cancelled: boolean;
  readonly requestId: number;
}
export interface Request {
  url: TargetURL;
  method?: 'GET' | 'POST' | 'HEAD' | 'PUT' | 'DELETE' | 'PATCH' | 'OPTIONS';
  timeout?: number;
  refresh?: boolean;

  query?: Record<string, Json | undefined>;
  headers?: Record<string, string>;
  body?: Json | Uint8Array;
  format?: Format;
  cache?: number;
  cacheKey?: string;
  context?: Record<string, Json>;
}

export interface Result<T = Partial<GalleryData>, C = Json> {
  page?: T;
  config?: Record<string, Json>;
  context?: C;
}
export interface Provider<R, O, P = IdParams> {
  immediate?: boolean;
  name?: string;
  url: TargetURL | ((ctx: LoadContext<P>) => TargetURL);
  cacheKey?: string;
  headers?: Request['headers'];
  body?: Request['body'];
  method?: Request['method'];
  timeout?: number;
  format?: Format;
  query?:
    | Record<string, Json | undefined>
    | ((ctx: LoadContext<P>) => Record<string, Json | undefined>);
  cache?: number;
  pagination?:
    | { type: 'fixed'; start?: number; step?: number; pageSize?: number }
    | { type: 'nextUrl' }
    | { type: 'cursor'; start?: string | number };
  parse: (
    response: R,
    ctx: LoadContext<P> &
      ResponseInfo & {
        readonly response: ResponseInfo;
        readonly context: Request['context'];
      },
  ) => O | Promise<O>;
  load?: (ctx: LoadContext<P>) => Promise<O>;
}

export interface Source<O> {
  load(): Promise<O | undefined>;
  readonly loading: boolean;
  readonly error: unknown;
  readonly context: O extends Result<unknown, infer C>
    ? C | undefined
    : undefined;
}

export interface PageInstance<
  P,
  I extends ListItem = ListItem,
  K extends PageKind = PageKind,
> extends PageRef<P, I, K> {
  readonly params: P;
  page: GalleryData;
  config: Record<string, Json>;
  main: Source<Result> &
    (K extends 'gallery'
      ? {}
      : {
          pages: Map<number, I[]>;
          page: number;
          hasMore: boolean;
          loadMore(): Promise<void>;
        });
  source: {
    <R, O extends Result>(provider: Provider<R, O, P>): Source<O>;
    after<R, O extends Result, U>(
      upstream: Source<U>,
      factory: (result: U) => Provider<R, O, P> | null,
    ): Source<O>;
  };
  on: {
    items: {
      tap(fn: (event: { item: I; page: number }) => void | Promise<void>): void;
    };
    (
      event: 'load' | 'dispose' | 'show' | 'hide',
      callback: () => void | Promise<void>,
    ): void;
  };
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

type ListConfig<R, I extends ListItem, P> = Provider<
  R,
  Result<ListResult<I>>,
  P
> & {
  actions?: {
    title: string;
    position?: 'primary' | 'toolbar';
    run(): void | Promise<void>;
  }[];
  params?: Params<P>;
  layout?: 'waterfall' | 'grid' | 'list';
  events?: { badge?(badge: Badge): void; user?(name: string): void };
  categoryKey?: string;
  config?: Record<string, Json>;
  sort?: { title: string; value: string }[];
  search?: boolean;
  suggest?: (
    keyword: string,
  ) => Promise<{ title: string; subtitle?: string }[]>;
  categories?: { title: string; value?: string | number }[];
  filters?: Record<string, Setting>;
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

type GalleryConfig<R, P> = Provider<R, Result<GalleryData>, P> & {
  params?: Params<P>;
  actions?: {
    title: string;
    position?: 'primary' | 'toolbar';
    run(): void | Promise<void>;
  }[];
  events?: {
    submit?(text: string): void | Promise<void>;
    badge?(badge: Badge): void;
    user?(name: string): void;
  };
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
      read?: MappedTarget<U, NoInfer<P>, ListItem>;
      preview?: MappedTarget<U, NoInfer<P>, ListItem>;
      chapter?: MappedTarget<U, NoInfer<P>, ListItem>;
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
      read?: DirectTarget<U, NoInfer<P>, ListItem>;
      preview?: DirectTarget<U, NoInfer<P>, ListItem>;
      chapter?: DirectTarget<U, NoInfer<P>, ListItem>;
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
      read?: MappedTarget<U, NoInfer<P>, ListItem>;
      preview?: MappedTarget<U, NoInfer<P>, ListItem>;
      chapter?: MappedTarget<U, NoInfer<P>, ListItem>;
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
      read?: DirectTarget<U, NoInfer<P>, ListItem>;
      preview?: DirectTarget<U, NoInfer<P>, ListItem>;
      chapter?: DirectTarget<U, NoInfer<P>, ListItem>;
    };
  },
): PageInstance<P, ListItem, 'gallery'>;

export function defineReader<
  R,
  I extends ListItem,
  P extends object = IdParams,
>(config: {
  params?: Params<P>;
  direction?: 'ltr' | 'rtl' | 'ttb';
  fit?: 'contain' | 'cover' | 'width';
  list: Provider<R, Result<ListResult<I>>, P>;
  image?: {
    url(item: I): string;
    parse(response: Document): Partial<ListItem>;
  };
  transform?: ImageTransformer<NonNullable<I['context']>>;
}): PageInstance<P, I, 'reader'>;

declare const transformBrand: unique symbol;
export interface ImageTransformer<C> {
  readonly id: string;
  readonly [transformBrand]: (context: C) => void;
}
export interface TransformInput<C> {
  readonly width: number;
  readonly height: number;
  readonly url: string;
  readonly format: string;
  readonly quality: 'image' | 'largerImage' | 'rawImage';
  readonly context: Readonly<C>;
}
export function defineImageTransform<C>(
  id: string,
  calculate: (input: TransformInput<C>) => Rect[] | null,
): ImageTransformer<C>;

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
  grant?: 'cookies'[];
  downloadURL?: string;
  updateURL?: string;
}

export function defineMeta<const M extends Meta>(meta: M): Readonly<M>;

export type Setting = {
  title: string;
  description?: string;
  group?: string;
} & (
  | { type: 'text'; default: string }
  | { type: 'number'; default: number; min?: number; max?: number }
  | {
      type: 'range';
      default: readonly [number, number];
      min: number;
      max: number;
    }
  | {
      type: 'multi';
      default: readonly string[];
      options: readonly { title: string; value: string }[];
    }
  | { title: string; default: boolean; type: 'switch' }
  | {
      title: string;
      default: string;
      type: 'select';
      options: readonly { title: string; value: string }[];
    }
);

export function defineSite(config: {
  meta: Meta;
  login?: { cookies: string[] };
  search?: AnyPage;
  settings?: Record<string, Setting>;
  entries: {
    title: string;
    page: AnyPage;
    params?: Record<string, Json>;
    visible?: boolean;
  }[];
}): unknown;
export function defineMirror(bases: readonly string[]): {
  url(path: string): MirrorURL;
};
export const http: {
  configure(options: {
    baseURL?: string;
    headers?: Record<string, string>;
    image?: { headers?: Record<string, string> };
    beforeRequest?: (request: Request) => Request | Promise<Request>;
    afterResponse?: (
      value: unknown,
      request: Request & { response: ResponseInfo },
    ) => unknown | Promise<unknown>;
  }): void;
  request<T = unknown>(request: Request): Promise<T>;
  get<T = unknown>(
    url: TargetURL,
    options?: Omit<Request, 'url' | 'method'>,
  ): Promise<T>;
  post<T = unknown>(
    url: TargetURL,
    options?: Omit<Request, 'url' | 'method'>,
  ): Promise<T>;
};
export const json: { query(data: Json, path: string): Json[] };
export const storage: {
  get<T = Json>(key: string): Promise<T | undefined>;
  get<T = Json>(key: string, fallback: T): Promise<T>;
  set(key: string, value: Json): Promise<void>;
  has(key: string): Promise<boolean>;
  keys(): Promise<string[]>;
  remove(key: string): Promise<void>;
  clear(): Promise<void>;
};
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
  has(names: string[], url: string): Promise<boolean>;
  get(name: string, url: string): Promise<string | null>;
  set(name: string, value: string, url: string, path?: string): Promise<void>;
  remove(name: string, url: string, path?: string): Promise<void>;
};

export const ui: {
  alert(text: string): Promise<void>;
  confirm(text: string): Promise<boolean>;
  prompt(config: {
    title: string;
    placeholder?: string;
  }): Promise<string | null>;
  select<T extends Json>(config: {
    title: string;
    options: readonly { label: string; value: T }[];
  }): Promise<T | null>;
  search(keyword?: string): void;
  open<T extends AnyPage>(target: Navigation<T>): void;
  toast(text: string): void;
};

export const dict: {
  get(name: string, key: string): Promise<string | null>;
  getMany(name: string, keys: string[]): Promise<(string | null)[]>;
  search(
    name: string,
    text: string,
    options?: {
      field?: 'raw' | 'display' | 'any';
      mode?: 'exact' | 'prefix' | 'contains';
      limit?: number;
    },
  ): Promise<{ raw: string; display: string }[]>;
};

export const loggedIn: boolean;
export function useAction(action: {
  title: string;
  position?: 'primary' | 'toolbar';
  onTap: (item?: ListItem) => void | Promise<void>;
}): void;
export { ref, reactive, computed, watch } from '@vue/reactivity';

export function getSettings<T extends object>(): Readonly<T>;
