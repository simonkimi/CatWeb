import { join } from './services';
import { snapshot } from './data';
import { reactive } from '@vue/reactivity';
export function sources(p, load) {
  function create(provider, kind, immediate) {
    const src = reactive({
      loading: false,
      error: null,
      context: undefined,
      load: () => load(p, kind, provider, 1, src, null, 1, true),
    });
    const record = { src, provider, immediate, after: [], done: false };
    p.sources.set(kind, record);
    return src;
  }
  const provider = p.provider.list ?? p.provider;
  const main = create(provider, 'main', provider.immediate !== false);
  if (p.ref.kind !== 'gallery')
    Object.assign(main, {
      pages: p.pages,
      page: 1,
      hasMore: false,
      loadMore: () => more(p, 1, load),
    });
  function source(spec) {
    if (spec.pagination) throw TypeError('附加 Source 不支持分页');
    const kind = spec.name ?? 'source' + p.sources.size;
    if (p.sources.has(kind)) throw Error('重复 Source ' + kind);
    return create(spec, kind, spec.immediate !== false);
  }
  source.after = (upstream, factory) => {
    const record = [...p.sources.values()].find((r) => r.src === upstream);
    if (!record) throw TypeError('无效上游');
    const spec = { immediate: false },
      src = source(spec);
    record.after.push((result) => {
      try {
        const next = factory(snapshot(result, 'after'));
        if (next) {
          Object.assign(spec, next);
          src.load();
        }
      } catch (e) {
        src.error = String(e);
      }
    });
    return src;
  };
  return { main, source };
}
export function more(p, dir, load) {
  let page =
    dir > 0
      ? Math.max(0, ...p.pages.keys()) + 1
      : Math.min(...p.pages.keys()) - 1;
  if ((p.provider.list ?? p.provider).pagination?.type === 'fixed') {
    page = p.main.page + dir;
    while (p.pages.has(page)) page += dir;
  }
  if (dir > 0 ? p.config.hasNext : p.config.hasPrev)
    return load(
      p,
      'main',
      p.provider.list ?? p.provider,
      page,
      p.main,
      null,
      dir,
    );
}
export function commitPage(p, provider, page, rows, info, url, dir) {
  const mode = provider.pagination?.type;
  const size = provider.pagination?.pageSize ?? info.pageSize;
  p.total =
    info.totalPages ??
    (info.totalCount != null && size > 0
      ? Math.ceil(info.totalCount / size)
      : p.total);
  const fixed = mode === 'fixed';
  const links = {};
  for (const d of [1, -1]) {
    const prefix = d > 0 ? 'next' : 'prev';
    const value =
      mode === 'nextUrl' ? info[prefix + 'Url'] : info[prefix + 'Cursor'];
    if (value != null && rows.length) {
      const next = mode === 'nextUrl' ? join(value, url) : value;
      const key = JSON.stringify(next);
      if (!p.visited.has(key) || p.visited.get(key) === page + d)
        links[d] = next;
      else if (d > 0 && p.background) p.repeated = true;
    }
  }
  p.links.set(page, links);
  p.pages.set(page, rows);
  p.main.page = page;
  let hi = Math.max(...p.pages.keys()),
    lo = Math.min(...p.pages.keys());
  if (fixed) {
    hi = lo = page;
    while (p.pages.has(hi + 1)) hi++;
    while (p.pages.has(lo - 1)) lo--;
  }
  p.config.hasNext = fixed
    ? p.total != null
      ? hi < p.total
      : p.pages.get(hi).length > 0
    : p.links.get(hi)?.[1] != null;
  if (lo > 1 || p.config.hasPrev || p.links.get(lo)?.[-1] != null)
    p.config.hasPrev = fixed ? lo > 1 : p.links.get(lo)?.[-1] != null;
  p.main.hasMore = p.config.hasNext;
  if (fixed && p.total != null) p.config.totalPages = p.total;
  return (
    fixed &&
    p.total != null &&
    !rows.length &&
    (dir > 0 ? page < p.total : page > 1)
  );
}
