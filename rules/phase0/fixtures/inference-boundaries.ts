/** 保留失败方案：这些无效导航会被此联合签名放过，不可用于 SDK。 */

import {
  self,
  type ListItem,
  type Provider,
  type ListResult,
  type IdParams,
  type Params,
  type Document,
} from 'catweb';
import type { GalleryParams } from '../sites/eh/parser';

// 独立保留旧版协变引用，避免正式 SDK 的变更影响失败复现。
declare const oldRef: unique symbol;
interface PageRef<P = IdParams, I extends ListItem = ListItem> {
  readonly [oldRef]: { params: P; item: I };
}
type Ref = PageRef<unknown> | typeof self;
declare const Gallery: PageRef<GalleryParams>;

type ParamsOf<T, P> = T extends PageRef<infer R> ? R : P;

type BadTarget<T extends Ref, P, I extends ListItem> =
  | ({ id: I['id'] } extends ParamsOf<T, P>
      ? T | { page: T; passPages?: boolean }
      : never)
  | ((item: I) => { page: T; params: NoInfer<ParamsOf<T, P>> });

declare function badDefine<
  R,
  I extends ListItem,
  P extends object = IdParams,
  const T extends Ref = PageRef<IdParams>,
>(
  config: Provider<R, ListResult<I>, P> & {
    params?: Params<P>;
    target: BadTarget<T, NoInfer<P>, I>;
  },
): PageRef<P, I>;

const parse = (_: Document) => ({
  items: [{ id: '1', context: { token: 'abc' } }],
});

// 预期应拒绝，实测 T 退化为 Ref；正式 SDK 的对应反例会检查它们必须报错。
badDefine({
  url: '/',
  parse,
  target: (item) => ({ page: Gallery, params: { id: item.id } }),
});

badDefine({
  url: '/',
  parse,
  target: (item) => ({ page: Gallery, params: { id: item.id, token: 123 } }),
});
