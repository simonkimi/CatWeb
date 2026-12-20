import { snapshot, localOnly, packPages, unpackPages } from './data';
import { reactive, effectScope } from '@vue/reactivity';
import {
  globalSend,
  scope,
  activate,
  hostResult,
  begin,
  cancel,
  resourceCounts,
  clock,
  emit,
  respond,
  control,
} from './transport';
import {
  http,
  html,
  xml,
  json,
  Node,
  defineMirror,
  storage,
  dict,
  cookies,
  configureRuntime,
  join,
  send,
} from './services';
import { observe } from './updates';

const active = new Map(),
  references = new Map();
function startOperation(p, kind) {
  const id = ++operation;
  scope(p.id, id);
  active.set(id, { owner: p.id, kind });
  return id;
}
async function callback(p, kind, fn) {
  const id = startOperation(p, kind);
  try {
    await fn();
  } catch (e) {
    if (p.alive || kind === 'dispose') diagnostic(p, e, kind, id);
  } finally {
    active.delete(id);
  }
}
function release(p) {
  p.scope.stop();
  cancel(p.id);
  for (const [id, op] of active) if (op.owner === p.id) active.delete(id);
}
const definitions = new WeakMap(),
  stack = [];
let benchmark = false;
let site,
  building,
  instance = 0,
  operation = 0;
const self = Symbol('self');
function registerPage(id, setup) {
  const kind = id.split('.').at(-2);
  const ref = Object.freeze({ kind });
  localOnly(ref, 'PageRef');
  references.set(id, ref);
  definitions.set(ref, { id, setup });
  return ref;
}
function define(config) {
  const p = building;
  if (!p || p.provider) throw new Error('页面只能在 setup 中定义一次');
  p.provider = config;
  return localOnly(
    {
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
    },
    'PageInstance',
  );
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
  http,
  html,
  xml,
  json,
  Node,
  defineMirror,
  storage,
  dict,
  cookies,
  search: (page) => {
    if (stack.at(-1)?.visible) open({ page });
  },
});
function diagnostic(p, e, source = 'dispatch', operationId) {
  emit('diagnostic', {
    source,
    operationId,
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
  for (const fn of p.handlers[event] ?? []) callback(p, event, fn);
}
function dispose(resume = true) {
  const p = stack.pop();
  if (!p) return;
  p.alive = false;
  lifecycle(p, 'dispose');
  release(p);
  if (resume) lifecycle(stack.at(-1), 'show');
}
function open(nav, query = {}, position = null, imported) {
  const ref = nav.page === self ? stack.at(-1).ref : nav.page;
  const definition = definitions.get(ref);
  if (!definition) throw new Error('无效页面引用');
  const p = {
    id: ++instance,
    ref,
    definition,
    params: Object.freeze(
      snapshot('params' in nav ? nav.params : {}, 'navigation.params'),
    ),
    query: snapshot(query, 'query'),
    scope: effectScope(true),
    alive: true,
    visible: false,
    page: localOnly(
      reactive(snapshot('initial' in nav ? nav.initial : {}, 'initial')),
      'PageInstance',
    ),
    config: reactive({}),
    status: reactive({}),
    pages: reactive(new Map()),
    itemSeq: 0,
    sources: [],
    handlers: {},
    loading: new Set(),
    operations: new Set(),
    refresh: nav.refresh,
    position,
  };
  activate(p.id);
  scope(p.id, 0);
  building = p;
  try {
    p.scope.run(() => {
      const started = clock();
      definition.setup();
      if (benchmark) emit('setupTime', { setupUs: clock() - started });
      observe(p);
    });
  } catch (e) {
    p.alive = false;
    release(p);
    throw e;
  } finally {
    building = null;
  }
  lifecycle(stack.at(-1), 'hide');
  stack.push(p);
  lifecycle(p, 'load');
  lifecycle(p, 'show');
  if (imported) {
    for (const [number, rows] of imported) p.pages.set(number, rows);
    p.status.main = 'ready';
  } else load(p, 'main', p.provider.list ?? p.provider, 1);
  for (const src of p.sources) src.load();
  p.refresh = false;
}
// Only the query builder may omit an explicitly undefined value.
function queryFields(query) {
  if (query == null) return {};
  const proto = Object.getPrototypeOf(query);
  if (
    typeof query !== 'object' ||
    (proto !== null && proto !== Object.prototype)
  )
    throw new TypeError(
      '无法传递 query (' + (proto?.constructor?.name ?? typeof query) + ')',
    );
  const fields = Object.create(null);
  for (const key of Reflect.ownKeys(query)) {
    const value = query[key];
    if (value !== undefined) fields[key] = value;
  }
  return fields;
}
function urlFor(p, provider, page, ctx) {
  if (provider.pagination?.type === 'nextUrl' && page > 1)
    return { url: p.next };
  const url =
    typeof provider.url === 'function'
      ? provider.url(ctx)
      : provider.url.replace(/\{(\w+)\}/g, (_, key) => {
          if (p.params[key] == null) throw Error('缺少 ' + key);
          return encodeURIComponent(p.params[key]);
        });
  const query =
    typeof provider.query === 'function' ? provider.query(ctx) : provider.query;
  return { url, query: snapshot(queryFields(query), 'query') };
}
async function load(p, kind, provider, page, source, item) {
  if (!p.alive || p.loading.has(kind)) return;
  const operationId = startOperation(p, kind);
  p.operations.add(operationId);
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
    const target = item
      ? { url: provider.url(item) }
      : urlFor(p, provider, page, ctx);
    const { data: doc, meta } = await send(
      {
        ...target,
        cache: provider.cache,
        format: provider.format,
        headers: provider.headers,
        cacheKey: provider.cacheKey,
        method: provider.method,
        body: provider.body,
        timeout: provider.timeout,
        refresh: p.refresh,
      },
      kind === 'main' ? p.ref.kind : kind.startsWith('image:') ? 'image' : kind,
      [p.id, operationId],
    );
    if (!p.alive) return;
    p.operations.add(operationId);
    emit('parse', { instanceId: p.id, operationId, kind });
    const started = clock();
    const parsed = await provider.parse(
      doc,
      Object.freeze({ ...ctx, ...meta, response: meta }),
    );
    emit('parseTime', {
      instanceId: p.id,
      operationId,
      kind,
      parseUs: clock() - started,
    });
    if (!p.alive) return;
    const result = snapshot(
      parsed,
      source ? 'comments' : item ? 'image' : 'page',
    );
    if (item) Object.assign(item, result);
    else if (source) {
      source.data = result;
      provider.apply(result);
    } else if (result.items) {
      const { items, pagination: info = {}, categories } = result;
      p.pages.set(page, items);
      if (categories) p.config.tabs = categories;
      if (p.ref.kind === 'list') p.config.category = p.query.favcat ?? null;
      p.next = info.nextUrl ? join(info.nextUrl, meta.url) : null;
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
      p.operations.add(operationId);
      p.status[kind] = String(e);
      diagnostic(p, e, kind, operationId);
    }
  } finally {
    active.delete(operationId);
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
  p.config.lastPosition = index;
  if (!item.image && p.provider.image)
    load(p, 'image:' + item.itemKey, p.provider.image, 1, null, item);
}
export default function dispatch(raw) {
  const c = JSON.parse(raw),
    p = stack.at(-1);
  begin(c.actionId);
  try {
    switch (c.type) {
      case 'importPages': {
        if (!benchmark) return;
        const page = references.get(c.data.pageId);
        if (!page) throw new TypeError('invalid pageId');
        open(
          { page, params: c.data.params },
          {},
          null,
          unpackPages(c.data.pages),
        );
        return;
      }
      case 'resources': {
        if (!benchmark) return;
        const count = (s) =>
          s.effects.length + (s.scopes ?? []).reduce((n, t) => n + count(t), 0);
        emit('resources', {
          ...resourceCounts(),
          pages: stack.length,
          subscriptions: stack.reduce((n, x) => n + count(x.scope), 0),
          active: active.size,
        });
        return;
      }
      case 'hostResult':
        hostResult(c);
        return;
      case 'start':
        configureRuntime(c);
        benchmark = !!c.performance;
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
      case 'exportPages':
        if (benchmark)
          emit('handoff', {
            data: {
              pageId: p.definition.id,
              params: snapshot(p.params, 'params'),
              pages: packPages(p.pages),
            },
          });
        break;
      case 'binary':
        if (benchmark) {
          for (const bytes of [[], [0, 255, 128, 0, 195, 40]]) {
            const original = new Uint8Array(bytes),
              copy = globalSend(original);
            if (
              copy.buffer === original.buffer ||
              copy.length !== original.length ||
              copy.some((b, i) => b !== bytes[i])
            )
              throw Error('binary mismatch');
          }
          emit('binaryVerified');
        }
        break;
      case 'refresh': {
        const nav = { page: p.ref, params: p.params, refresh: true };
        dispose(false);
        open(nav, p.query);
        break;
      }
      case 'selectCategory':
        if (p.ref.kind === 'list') {
          dispose(false);
          open(site.entries[0], c.value == null ? {} : { favcat: c.value });
        }
        break;
      case 'loadNextPage':
        if (p.config.hasNext)
          load(p, 'main', p.provider.list ?? p.provider, p.pages.size + 1);
        break;
      case 'repeatParse':
        if (benchmark) load(p, 'main', p.provider.list ?? p.provider, 1);
        break;
      case 'retry':
        if (c.kind === 'comments') p.sources[0].load();
        else load(p, 'main', p.provider.list ?? p.provider, p.pages.size + 1);
        break;
      case 'ruleAction': {
        const action = p.provider.actions?.[0];
        if (action) callback(p, 'ruleAction', () => action.run());
        break;
      }
      case 'tapItem': {
        const item = items(p).find((i) => i.itemKey === c.itemKey);
        if (item) open(p.provider.target(snapshot(item, 'event.item')));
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
    diagnostic(p, e, c.type);
  }
}
