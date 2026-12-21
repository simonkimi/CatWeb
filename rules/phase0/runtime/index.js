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

import {
  active,
  startOperation,
  within,
  interactions,
  answer,
  cancelDialogs,
  cancelled,
} from './interactions';
import { sources, more, commitPage } from './pager';
import { ref, computed, watch, readonly } from '@vue/reactivity';
const references = new Map();
const settings = reactive(globalThis.__preferences ?? { translateTags: false });
const ui = interactions(open, () => site.search);
async function callback(p, kind, fn, user = false) {
  const prev = scope(),
    id = startOperation(p, kind, user);
  if (kind === 'suggest') p.suggestion = id;
  try {
    const value = fn();
    scope(...prev);
    await value;
  } catch (e) {
    if (e !== cancelled && (p.alive || kind === 'dispose')) {
      diagnostic(p, e, kind, id);
      if (user && p.visible && active.get(id)?.epoch === p.epoch)
        emit('toast', { instanceId: p.id, text: String(e) });
    }
  } finally {
    active.delete(id);
    scope(...prev);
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
  instance = 0;
const initializing = new Map();
const owner = () => building ?? initializing.get(scope()[0]);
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
  const p = owner();
  if (!p || p.provider) throw new Error('页面只能在 setup 中定义一次');
  p.provider = config;
  const { main, source } = sources(p, load);
  p.main = main;
  Object.assign(p.config, config.config ?? {});
  for (const k of ['filters', 'sort', 'search', 'layout', 'direction', 'fit'])
    if (config[k] != null) p.config[k] = config[k];
  if (config.search || config.filters) {
    p.config.query = p.query;
    p.config.keyword = p.query.keyword ?? '';
  }
  if (config.categories) p.config.tabs = config.categories;
  if (p.ref.kind === 'list')
    p.config.category = p.query[config.categoryKey ?? 'tab'] ?? null;
  const on = (name, fn) => {
    (p.handlers[name] ??= []).push(fn);
  };
  on.items = { tap: (fn) => on('item', fn) };
  return localOnly(
    { page: p.page, config: p.config, params: p.params, main, source, on },
    'PageInstance',
  );
}
globalThis.__catweb = Object.freeze({
  registerPage,
  crypto: globalThis.$crypto,
  bytes: globalThis.$bytes,
  defineImageTransform(id) {
    return Object.freeze({ id });
  },
  defineParams: () => ({ value: owner().params }),
  defineMeta: (m) => Object.freeze(m),
  defineSite: (s) => {
    site = s;
    return s;
  },
  defineGallery: define,
  defineList: define,
  defineReader: define,
  self,
  getSettings: () => readonly(settings),
  loggedIn: globalThis.__loggedIn ?? false,
  ui,
  ref,
  reactive,
  computed,
  watch: (getter, fn, options) =>
    watch(getter, (...args) => within('watch', () => fn(...args)), options),
  useAction(action) {
    (owner().provider.actions ??= []).push({ ...action, run: action.onTap });
  },
  http,
  html,
  xml,
  json,
  Node,
  defineMirror,
  storage,
  dict,
  cookies,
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
  if (event === 'hide' || event === 'dispose') cancelDialogs(p);
  if (event === 'show' || event === 'hide') p.visible = event === 'show';
  emit('navigation', {
    action: event,
    pageId: p.definition.id,
    ...(p.ref.kind === 'reader' && event === 'load'
      ? {
          offlineSource: {
            readerId: p.definition.id,
            params: p.params,
            query: p.query,
          },
        }
      : {}),
    instanceId: p.id,
    kind: p.ref.kind,
  });
  for (const fn of p.handlers[event] ?? []) callback(p, event, fn);
}
function cancelSetup() {
  for (const p of initializing.values()) {
    if (p.background || stack.includes(p)) continue;
    initializing.delete(p.id);
    p.alive = false;
    release(p);
  }
}
function dispose(resume = true) {
  cancelSetup();
  const p = stack.pop();
  if (!p) return;
  p.alive = false;
  lifecycle(p, 'dispose');
  release(p);
  if (resume) lifecycle(stack.at(-1), 'show');
}
function open(nav, query = {}, position = null, imported, background = false) {
  if (!background) cancelSetup();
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
    background,
    visible: false,
    page: localOnly(
      reactive(snapshot('initial' in nav ? nav.initial : {}, 'initial')),
      'PageInstance',
    ),
    config: reactive({}),
    status: reactive({}),
    pages: reactive(new Map()),
    itemSeq: 0,
    sources: new Map(),
    epoch: 0,
    suggestSeq: 0,
    links: new Map(),
    visited: new Map(),
    failures: new Map(),
    running: new Map(),
    busy: new Set(),
    handlers: {},
    loading: new Set(),
    operations: new Set(),
    refresh: nav.refresh,
    position,
  };
  activate(p.id);
  scope(p.id, 0);
  building = p;
  initializing.set(p.id, p);
  try {
    p.scope.run(() => {
      const started = clock();
      const setup = definition.setup();
      if (background) {
        p.ready = Promise.resolve(setup).finally(() =>
          initializing.delete(p.id),
        );
        return;
      }
      if (setup?.then) {
        p.ready = setup
          .then(() => {
            if (p.alive) p.scope.run(() => mount(p, imported, position));
          })
          .catch((e) => {
            if (p.alive) {
              p.alive = false;
              diagnostic(p, e, 'setup');
              release(p);
            }
          })
          .finally(() => initializing.delete(p.id));
        return;
      }
      initializing.delete(p.id);
      if (benchmark) emit('setupTime', { setupUs: clock() - started });
      mount(p, imported, position);
    });
  } catch (e) {
    initializing.delete(p.id);
    p.alive = false;
    release(p);
    throw e;
  } finally {
    building = null;
  }
  return p;
}
function mount(p, imported, position) {
  if (p.provider.actions?.length)
    p.config.actions = p.provider.actions.map(({ title, position }) => ({
      title: title ?? '',
      position: position ?? 'primary',
    }));
  if (p.provider.events?.submit) p.config.submit = true;
  if (p.provider.target?.read || definitions.has(p.provider.target))
    p.config.readable = true;
  observe(p);
  if (stack.at(-1)?.visible) lifecycle(stack.at(-1), 'hide');
  stack.push(p);
  lifecycle(p, 'load');
  lifecycle(p, 'show');
  if (imported) {
    for (const [number, rows] of imported) p.pages.set(number, rows);
    p.status.main = 'ready';
    if (position != null) select(p, position);
  }
  for (const [kind, record] of p.sources)
    if (record.immediate && (!imported || kind !== 'main')) record.src.load();
  p.refresh = false;
  return p;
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
  const values = { ...p.params, ...p.query, page, cursor: ctx.cursor };
  const expand = (value) => {
    if (typeof value === 'string') {
      const match = /^\{(\w+)(\??)\}$/.exec(value);
      if (match) {
        if (values[match[1]] === undefined && !match[2])
          throw Error('缺少 ' + match[1]);
        return values[match[1]];
      }
      return value.replace(/\{(\w+)\}/g, (_, key) => {
        if (values[key] == null) throw Error('缺少 ' + key);
        return encodeURIComponent(values[key]);
      });
    }
    if (Array.isArray(value)) return value.map(expand);
    if (value && typeof value === 'object' && !(value instanceof Uint8Array))
      return Object.fromEntries(
        Object.entries(value).map(([k, v]) => [k, expand(v)]),
      );
    return value;
  };
  const url =
    typeof provider.url === 'function'
      ? provider.url(ctx)
      : provider.url.replace(/\{(\w+)\}/g, (_, key) => {
          if (values[key] == null) throw Error('缺少 ' + key);
          return encodeURIComponent(values[key]);
        });
  const query =
    typeof provider.query === 'function'
      ? provider.query(ctx)
      : expand(provider.query);
  return {
    url,
    body:
      typeof provider.body === 'function'
        ? provider.body(ctx)
        : expand(provider.body),
    query: snapshot(queryFields(query), 'query'),
  };
}
async function load(
  p,
  kind,
  provider,
  page,
  src,
  item,
  dir = 1,
  explicit = false,
) {
  if (!p.alive) return;
  const record = p.sources.get(kind);
  src ??= record?.src;
  const slot = kind === 'main' ? kind + page : kind;
  if (p.running.has(slot) && !explicit) return;
  if (p.running.has(slot)) cancel(p.id, p.running.get(slot));
  const before = scope(),
    operationId = startOperation(p, kind);
  p.running.set(slot, operationId);
  const valid = () => p.alive && p.running.get(slot) === operationId;
  p.operations.add(operationId);
  p.status[kind] = 'loading';
  if (src) {
    src.loading = true;
    src.error = null;
  }
  let follow = false,
    parsedResult;
  try {
    const pagination = provider.pagination;
    const link = page === 1 ? undefined : p.links.get(page - dir)?.[dir];
    const cursor =
      pagination?.type === 'cursor'
        ? (link ?? pagination.start ?? null)
        : (pagination?.start ?? 1) + (page - 1) * (pagination?.step ?? 1);
    const ctx = Object.freeze({
      params: p.params,
      query: readonly(p.query),
      page,
      isFirst: page === 1,
      cursor,
      signal: Object.freeze({
        get aborted() {
          return !valid();
        },
      }),
    });
    let doc,
      meta = {};
    if (!provider.load) {
      const target = item
        ? { url: provider.url(item) }
        : pagination?.type === 'nextUrl' && link != null
          ? { url: link }
          : urlFor(p, provider, page, ctx);
      const response = send(
        {
          ...target,
          cache: provider.cache,
          format: provider.format,
          headers: provider.headers,
          cacheKey: provider.cacheKey,
          method: provider.method,
          body: target.body ?? provider.body,
          timeout: provider.timeout,
          refresh: p.refresh,
        },
        kind === 'main' ? p.ref.kind : item ? 'image' : kind,
        [p.id, operationId],
      );
      const result = await response;
      doc = result.data;
      meta = result.meta;
    }
    if (!valid()) return;
    p.operations.add(operationId);
    emit('parse', { instanceId: p.id, operationId, kind });
    const started = clock();
    const parsed = await within('parse', () =>
      provider.load
        ? provider.load(ctx)
        : provider.parse(
            doc,
            Object.freeze({ ...ctx, ...meta, response: meta }),
          ),
    );
    emit('parseTime', {
      instanceId: p.id,
      operationId,
      kind,
      parseUs: clock() - started,
    });
    if (!valid()) return;
    if (item) {
      if (items(p).includes(item))
        Object.assign(item, snapshot(parsed, 'image'));
    } else {
      const result = {};
      for (const key of Object.keys(parsed)) {
        if (!['page', 'config', 'context'].includes(key))
          throw TypeError('invalid Source field ' + key);
        result[key] = snapshot(parsed[key], key);
      }
      const {
        items: rows,
        pagination: info = {},
        ...fields
      } = result.page ?? {};
      if (rows) {
        if (kind !== 'main' || p.ref.kind === 'gallery' || !Array.isArray(rows))
          throw TypeError('分页仅用于列表');
        if (p.jump === page) {
          p.jump = null;
          emit('jumpTarget', { instanceId: p.id, page });
        }
        if (pagination?.type === 'nextUrl')
          p.visited.set(JSON.stringify(meta.url), page);
        if (pagination?.type === 'cursor')
          p.visited.set(JSON.stringify(cursor), page);
        follow = commitPage(p, provider, page, rows, info, meta.url, dir);
        if (p.position != null && p.ref.kind === 'reader') {
          select(p, p.position);
          p.position = null;
        }
      }
      Object.assign(p.page, fields);
      Object.assign(p.config, result.config);
      src.context = result.context;
      if (record && !record.done) {
        record.done = true;
        for (const fn of record.after.splice(0)) fn(result);
      }
      parsedResult = result;
    }
    p.failures.delete(kind);
    p.status[kind] = 'ready';
    return parsedResult;
  } catch (e) {
    if (valid()) {
      p.failures.set(kind, () => load(p, kind, provider, page, src, item, dir));
      p.operations.add(operationId);
      if (src) src.error = String(e);
      p.status[kind] = String(e);
      diagnostic(p, e, kind, operationId);
    }
  } finally {
    active.delete(operationId);
    if (valid()) {
      p.running.delete(slot);
      if (src)
        src.loading = [...p.running.keys()].some((k) =>
          kind === 'main' ? k.startsWith('main') : k === kind,
        );
      if (follow && !p.background)
        load(p, kind, provider, page + dir, src, null, dir);
    }
    scope(...before);
  }
}
function items(p) {
  return [...p.pages.keys()]
    .sort((a, b) => a - b)
    .flatMap((n) => p.pages.get(n));
}
function navigate(p, target, item, position = null) {
  if (!target) return;
  const nav =
    typeof target === 'function'
      ? target(item)
      : definitions.has(target) || target === self
        ? { page: target, params: { id: item.id } }
        : { ...target };
  if (nav.params === undefined && item.id !== undefined)
    nav.params = { id: item.id };
  const imported = nav.passPages ? unpackPages(packPages(p.pages)) : undefined;
  const child = open(
    nav,
    p.ref.kind === 'list' && nav.page?.kind === 'reader' ? p.query : {},
    nav.passPages ? items(p).indexOf(item) : position,
    imported,
  );
  if (child.ref.kind === 'reader' && p.page.chapters?.includes(item)) {
    child.chapter = p.page.chapters.indexOf(item);
    child.config.chapters = p.page.chapters.map(({ title }) => title);
    child.config.chapter = child.chapter;
  }
  if (imported) {
    child.links = new Map(snapshot([...p.links], 'pagination'));
    child.visited = new Map(p.visited);
    child.total = p.total;
    child.main.page = p.main.page;
    child.main.hasMore = p.main.hasMore;
    for (const key of ['hasNext', 'hasPrev', 'totalPages'])
      if (key in p.config) child.config[key] = p.config[key];
  }
}
function select(p, index) {
  const item = items(p)[index];
  if (!item) return;
  p.config.selected = index;
  p.config.lastPosition = index;
  if (!item.image && p.provider.image)
    load(p, 'image:' + item.itemKey, p.provider.image, 1, null, item);
}
// Collection runs in a dedicated worker. No view is mounted and no UI diffs are observed.
async function collect(c) {
  const ref = references.get(c.readerId);
  if (ref?.kind !== 'reader') throw Error('unknown Reader');
  const p = open({ page: ref, params: c.params }, c.query, null, null, true);
  try {
    await p.ready;
    emit('offlineHook', { name: 'load' });
    for (const fn of p.handlers.load ?? []) await fn();
    for (const [kind, s] of p.sources)
      if (kind !== 'main' && s.immediate) s.src.load();
    const provider = p.provider.list;
    const choices = {
      image: ['image', 'largerImage', 'rawImage'],
      largerImage: ['largerImage', 'image', 'rawImage'],
      rawImage: ['rawImage', 'largerImage', 'image'],
    }[c.quality];
    if (!choices) throw Error('unknown quality');
    let page = 1;
    do {
      if (page > 10000) throw Error('offline page limit');
      await load(p, 'main', provider, page);
      if (!p.pages.has(page)) throw Error(p.status.main);
      for (const item of p.pages.get(page)) {
        if (p.provider.image && !item.image) {
          const kind = 'image:' + page;
          await load(p, kind, p.provider.image, 1, null, item);
          if (p.status[kind] !== 'ready') throw Error(p.status[kind]);
        }
        const quality = choices.find((k) =>
          typeof item[k] === 'string' ? item[k] : item[k]?.url,
        );
        if (!quality) throw Error('no available image on page ' + page);
        const data =
          typeof item[quality] === 'string'
            ? { url: item[quality] }
            : item[quality];
        const image = { ...data, quality };
        if (p.provider.transform)
          image.transform = {
            id: p.provider.transform.id,
            context: item.context ?? {},
          };
        emit('offlineItem', { image: snapshot(image, 'image') });
      }
      if (p.repeated) throw Error('pagination did not advance');
      page++;
    } while (p.config.hasNext);
  } finally {
    try {
      for (const fn of p.handlers.dispose ?? []) await fn();
    } finally {
      p.alive = false;
      release(p);
      emit('offlineHook', { name: 'dispose' });
    }
  }
  emit('manifestReady');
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
        site.entries = site.entries.filter((e) => e.visible !== false);
        emit('runtimeReady', {
          entries: site.entries.map((e) => e.title ?? ''),
          settings: site.settings ?? {},
          loggedIn: globalThis.__loggedIn ?? false,
        });
        return;
      case 'collect':
        collect(c).catch((e) => emit('offlineError', { message: String(e) }));
        return;
      case 'openEntry': {
        const entry = site.entries[c.index ?? 0];
        if (entry) {
          while (stack.length) dispose(false);
          open(entry);
        }
        return;
      }
      case 'dialogResult':
        answer(c);
        return;
      case 'respond':
        respond(c);
        return;
      case 'fixtureControl':
        control(c);
        return;
      case 'shutdown':
        cancelSetup();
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
      case 'query':
      case 'selectCategory': {
        const query = {
          ...p.query,
          ...(c.type === 'query'
            ? c.query
            : { [p.provider.categoryKey ?? 'tab']: c.value }),
        };
        for (const key in query) if (query[key] === null) delete query[key];
        dispose(false);
        open({ page: p.ref, params: p.params }, query);
        break;
      }
      case 'cancelSuggest':
        p.suggestSeq++;
        if (p.suggestion) cancel(p.id, p.suggestion);
        break;
      case 'suggest': {
        if (p.suggestion) cancel(p.id, p.suggestion);
        const seq = ++p.suggestSeq;
        callback(p, 'suggest', async () => {
          let results = [];
          try {
            results = (await p.provider.suggest?.(c.keyword)) ?? [];
          } catch {}
          if (p.visible && p.suggestSeq === seq)
            emit('suggestions', {
              instanceId: p.id,
              keyword: c.keyword,
              results: snapshot(results, 'suggest'),
            });
        });
        break;
      }
      case 'loadNextPage':
        more(p, 1, load);
        break;
      case 'loadPrevPage':
        more(p, -1, load);
        break;
      case 'jump': {
        const spec = p.provider.list ?? p.provider;
        if (
          spec.pagination?.type === 'fixed' &&
          Number.isSafeInteger(c.page) &&
          c.page >= 1 &&
          (p.total == null || c.page <= p.total)
        ) {
          p.jump = c.page;
          load(p, 'main', spec, c.page);
        }
        break;
      }
      case 'repeatParse':
        if (benchmark) p.main.load();
        break;
      case 'retry':
        p.failures.get(c.kind ?? 'main')?.();
        break;
      case 'submit':
      case 'ruleAction': {
        const key = c.type === 'submit' ? 'submit' : (c.index ?? 0);
        const run =
          key === 'submit'
            ? p.provider.events?.submit
            : p.provider.actions?.[key]?.run;
        if (!run || p.busy.has(key)) break;
        p.busy.add(key);
        const arg =
          key === 'submit'
            ? c.text
            : p.ref.kind === 'reader' && p.config.selected != null
              ? snapshot(items(p)[p.config.selected], 'image')
              : undefined;
        const signal = (busy, ok) =>
          emit('actionState', { instanceId: p.id, key, busy, ok });
        signal(true, false);
        callback(
          p,
          c.type,
          async () => {
            let ok = false;
            try {
              await run(arg);
              ok = true;
            } finally {
              p.busy.delete(key);
              if (p.alive) signal(false, ok);
            }
          },
          true,
        );
        break;
      }
      case 'tapItem': {
        for (const [page, rows] of p.pages) {
          const item = rows.find((x) => x.itemKey === c.itemKey);
          if (!item || (c.page != null && c.page !== page)) continue;
          if (p.handlers.item)
            for (const fn of p.handlers.item)
              callback(p, 'tap', () => fn({ item, page }), true);
          else
            navigate(
              p,
              p.provider.target,
              item,
              p.provider.target?.passPages ? items(p).indexOf(item) : null,
            );
          break;
        }
        break;
      }
      case 'user':
      case 'badge': {
        const owner = c.itemKey
          ? items(p).find((i) => i.itemKey === c.itemKey)
          : p.page;
        const value =
          c.type === 'badge'
            ? owner?.badges?.[c.index]
            : (owner?.uploader ?? owner?.subtitle);
        const fn = p.provider.events?.[c.type];
        if (fn && value != null) callback(p, c.type, () => fn(value), true);
        break;
      }
      case 'chapter':
      case 'recommendation':
      case 'openReader': {
        const kind =
          c.type === 'openReader'
            ? c.index == null || c.preview
              ? 'preview'
              : 'read'
            : c.type;
        const item = p.page[kind + 's']?.[c.index] ?? p.params;
        const t = p.provider.target;
        navigate(
          p,
          definitions.has(t) ? t : t?.[kind],
          item,
          c.type === 'openReader' ? (c.index ?? null) : 0,
        );
        break;
      }
      case 'switchChapter': {
        const parent = stack.at(-2);
        const row = parent?.page.chapters?.[c.index];
        if (p.ref.kind !== 'reader' || !row || p.chapter === c.index) break;
        dispose(false);
        const t = parent.provider.target;
        navigate(parent, definitions.has(t) ? t : t.chapter, row, 0);
        break;
      }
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
