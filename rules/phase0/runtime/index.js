import { reactive, effectScope } from '@vue/reactivity';
import { request, cancel, emit, respond, control } from './transport';
import { observe } from './updates';

const definitions = new WeakMap(),
  stack = [];
let site,
  building,
  instance = 0,
  operation = 0;
const self = Symbol('self');
function registerPage(id, setup) {
  const kind = id.split('.').at(-2);
  const ref = Object.freeze({ kind });
  definitions.set(ref, { id, setup });
  return ref;
}
function define(config) {
  const p = building;
  if (!p || p.provider) throw new Error('页面只能在 setup 中定义一次');
  p.provider = config;
  return {
    page: p.page,
    params: p.params,
    main: {
      pages: p.pages,
      load: () => load(p, 'main', p.provider.list ?? p.provider, 1),
    },
    on(name, fn) {
      (p.handlers[name] ??= []).push(fn);
    },
    source(provider) {
      const src = { load: () => load(p, 'comments', provider, 1, src) };
      p.sources.push(src);
      return src;
    },
  };
}
globalThis.__catweb = Object.freeze({
  registerPage,
  defineParams: () => ({ value: building.params }),
  defineMeta: (m) => Object.freeze(m),
  defineSite: (s) => {
    site = s;
    return s;
  },
  defineGallery: define,
  defineList: define,
  defineReader: define,
  self,
  getSettings: () => Object.freeze({ translateTags: false }),
  dict: { search: () => [] },
  search: (page) => {
    if (stack.at(-1)?.visible) open({ page });
  },
});
function diagnostic(p, e) {
  emit('diagnostic', {
    instanceId: p?.id,
    message: String(e),
    stack: e?.stack,
  });
}
function lifecycle(p, event) {
  if (!p) return;
  if (event === 'show' || event === 'hide') p.visible = event === 'show';
  emit('navigation', {
    action: event,
    pageId: p.definition.id,
    instanceId: p.id,
    kind: p.ref.kind,
  });
  for (const fn of p.handlers[event] ?? [])
    try {
      Promise.resolve(fn()).catch((e) => diagnostic(p, e));
    } catch (e) {
      diagnostic(p, e);
    }
}
function dispose(resume = true) {
  const p = stack.pop();
  if (!p) return;
  p.alive = false;
  lifecycle(p, 'dispose');
  p.scope.stop();
  cancel(p.id);
  if (resume) lifecycle(stack.at(-1), 'show');
}
function open(nav, query = {}, position = null) {
  const ref = nav.page === self ? stack.at(-1).ref : nav.page;
  const definition = definitions.get(ref);
  if (!definition) throw new Error('无效页面引用');
  const p = {
    id: ++instance,
    ref,
    definition,
    params: Object.freeze({ ...nav.params }),
    query,
    scope: effectScope(true),
    alive: true,
    visible: false,
    page: reactive({ ...nav.initial }),
    config: reactive({}),
    status: reactive({}),
    pages: reactive(new Map()),
    itemSeq: 0,
    sources: [],
    handlers: {},
    loading: new Set(),
    position,
  };
  building = p;
  try {
    p.scope.run(() => {
      definition.setup();
      observe(p);
    });
  } catch (e) {
    p.alive = false;
    p.scope.stop();
    throw e;
  } finally {
    building = null;
  }
  lifecycle(stack.at(-1), 'hide');
  stack.push(p);
  lifecycle(p, 'load');
  lifecycle(p, 'show');
  load(p, 'main', p.provider.list ?? p.provider, 1);
  for (const src of p.sources) src.load();
}
function urlFor(p, provider, page, ctx) {
  if (provider.pagination?.type === 'nextUrl' && page > 1) return p.next;
  const url = provider.url.replace(/\{(\w+)\}/g, (_, key) => {
    if (p.params[key] == null) throw new Error('缺少 ' + key);
    return encodeURIComponent(p.params[key]);
  });
  const query =
    typeof provider.query === 'function' ? provider.query(ctx) : provider.query;
  const pairs = Object.entries(query ?? {})
    .filter(([, v]) => v !== undefined)
    .sort()
    .map(([k, v]) => encodeURIComponent(k) + '=' + encodeURIComponent(v));
  return (
    site.http.baseURL.replace(/\/$/, '') +
    url +
    (pairs.length ? '?' + pairs.join('&') : '')
  );
}
async function load(p, kind, provider, page, source, item) {
  if (!p.alive || p.loading.has(kind)) return;
  const operationId = ++operation;
  p.loading.add(kind);
  p.status[kind] = 'loading';
  try {
    const pagination = provider.pagination;
    const ctx = {
      params: p.params,
      query: p.query,
      page,
      isFirst: page === 1,
      cursor: (pagination?.start ?? 1) + (page - 1) * (pagination?.step ?? 1),
    };
    const url = item ? provider.url(item) : urlFor(p, provider, page, ctx);
    const doc = await request(
      p.id,
      operationId,
      kind === 'main' ? p.ref.kind : kind.startsWith('image:') ? 'image' : kind,
      url,
      provider.cache,
    );
    if (!p.alive) return;
    emit('parse', { instanceId: p.id, operationId, kind });
    const result = await provider.parse(doc, ctx);
    if (!p.alive) return;
    if (item) Object.assign(item, result);
    else if (source) {
      source.data = result;
      provider.apply(result);
    } else if (result.items) {
      const { items, pagination: info = {}, categories } = result;
      p.pages.set(page, items);
      if (categories) p.config.tabs = categories;
      if (p.ref.kind === 'list') p.config.category = p.query.favcat ?? null;
      p.next = info.nextUrl;
      p.config.hasNext =
        provider.pagination?.type === 'nextUrl'
          ? !!p.next
          : page < (info.pageCount ?? page);
      if (p.position !== null && p.ref.kind === 'reader') {
        select(p, p.position);
        p.position = null;
      }
    } else Object.assign(p.page, result.page);
    p.status[kind] = 'ready';
  } catch (e) {
    if (p.alive) {
      p.status[kind] = String(e);
      diagnostic(p, e);
    }
  } finally {
    p.loading.delete(kind);
  }
}
function items(p) {
  return Array.from(p.pages.values()).flat();
}
function select(p, index) {
  const item = items(p)[index];
  if (!item) return;
  p.config.selected = index;
  if (!item.image && p.provider.image)
    load(p, 'image:' + item.itemKey, p.provider.image, 1, null, item);
}
export default function dispatch(raw) {
  const c = JSON.parse(raw),
    p = stack.at(-1);
  try {
    switch (c.type) {
      case 'start':
        if (!site || !definitions.has(site.entries[0]?.page))
          throw new Error('缺少入口');
        emit('runtimeReady');
        return;
      case 'openEntry':
        open(site.entries[0]);
        return;
      case 'respond':
        respond(c);
        return;
      case 'fixtureControl':
        control(c);
        return;
      case 'shutdown':
        while (stack.length) dispose(false);
        return;
    }
    if (
      !p ||
      p.id !== c.instanceId ||
      (!p.visible && c.type !== 'show' && c.type !== 'dispose')
    ) {
      emit('discarded', { instanceId: c.instanceId, reason: 'inactive' });
      return;
    }
    switch (c.type) {
      case 'show':
      case 'hide':
        lifecycle(p, c.type);
        break;
      case 'dispose':
        dispose();
        break;
      case 'selectCategory':
        if (p.ref.kind === 'list') {
          dispose(false);
          open(site.entries[0], { favcat: c.value ?? undefined });
        }
        break;
      case 'loadNextPage':
        if (p.config.hasNext)
          load(p, 'main', p.provider.list ?? p.provider, p.pages.size + 1);
        break;
      case 'retry':
        if (c.kind === 'comments') p.sources[0].load();
        else load(p, 'main', p.provider.list ?? p.provider, p.pages.size + 1);
        break;
      case 'tapItem': {
        const item = items(p).find((i) => i.itemKey === c.itemKey);
        if (item) open(p.provider.target(item));
        break;
      }
      case 'openReader':
        open(p.provider.target.reader(), {}, c.index ?? null);
        break;
      case 'selectImage':
        if (c.index === null) p.config.selected = null;
        else select(p, c.index);
        break;
      default:
        throw new Error('未知操作 ' + c.type);
    }
  } catch (e) {
    diagnostic(p, e);
  }
}
