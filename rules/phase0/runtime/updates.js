import { snapshot } from './data';
import { watch, effectScope } from '@vue/reactivity';
import { actionId, globalSend, emit, runtimeId, clock } from './transport';
let batchId = 0;
export function observe(p) {
  const dirty = new Map();
  const structural = new Map();
  let scheduled = false;
  function flush() {
    scheduled = false;
    if (!p.alive) return;
    try {
      for (const reconcile of structural.values()) reconcile();
      if (!dirty.size) return;
      const before = clock();
      const changes = Array.from(dirty.values(), (read) => read());
      const start = clock(),
        id = ++batchId;
      const bytes = JSON.stringify({
        type: 'updateBatch',
        actionId,
        operationIds: [...p.operations],
        runtimeId,
        instanceId: p.id,
        batchId: id,
        changes,
      });
      emit('generated', {
        instanceId: p.id,
        batchId: id,
        at: start,
        snapshotUs: start - before,
        serializationUs: clock() - start,
      });
      globalSend(bytes);
    } catch (e) {
      emit('diagnostic', {
        instanceId: p.id,
        source: 'updateBatch',
        operationIds: [...p.operations],
        message: String(e),
      });
    } finally {
      structural.clear();
      dirty.clear();
      p.operations.clear();
    }
  }
  function mark(key, read) {
    if (read) dirty.set(key, read);
    if (!scheduled) {
      scheduled = true;
      Promise.resolve().then(flush);
    }
  }
  function display(value, path) {
    const copy = snapshot(value, path);
    // Validate before removing private business context from native display data.
    function strip(data) {
      if (!data || typeof data !== 'object') return;
      if (Array.isArray(data)) {
        for (const child of data) strip(child);
        return;
      }
      delete data.context;
      for (const child of Object.values(data)) strip(child);
    }
    strip(copy);
    return copy;
  }
  function field(obj, key, type, itemKey) {
    const id = type + ':' + (itemKey ?? '') + ':' + key;
    mark(id, () => ({
      type,
      itemKey,
      fields: {
        [key]: display(
          obj[key],
          (itemKey ? 'items[' + itemKey + ']' : type) + '.' + key,
        ),
      },
    }));
  }
  function track(obj, type, itemKey, immediate, scope = p.scope) {
    const known = new Set();
    const add = (key) => {
      known.add(key);
      watch(
        () => obj[key],
        () => field(obj, key, type, itemKey),
        { deep: true },
      );
    };
    for (const k of Object.keys(obj)) {
      if (k === 'context') continue;
      add(k);
      if (immediate) field(obj, k, type, itemKey);
    }
    watch(
      () => Object.keys(obj),
      (keys) =>
        scope.run(() => {
          for (const k of keys)
            if (k !== 'context' && !known.has(k)) {
              add(k);
              field(obj, k, type, itemKey);
            }
        }),
    );
  }
  mark('init', () => ({ type: 'pageInit' }));
  track(p.page, 'pageFields', null, true);
  track(p.config, 'configFields', null, true);
  track(p.status, 'sourceState', null, true);
  const scopes = new Map();
  function row(item, i) {
    const copy = display(item, 'page.items[' + i + ']');
    if (p.provider.transform)
      for (const k of ['image', 'largerImage', 'rawImage']) {
        if (!copy[k]) continue;
        if (typeof copy[k] === 'string') copy[k] = { url: copy[k] };
        copy[k].transform = {
          id: p.provider.transform.id,
          context: snapshot(item.context ?? {}, 'transform.context'),
        };
      }
    return copy;
  }
  function attach(record, item) {
    const scope = effectScope();
    item.itemKey =
      item.key != null
        ? String(p.id) + ':' + record.page + ':' + String(item.key)
        : String(p.id) + '-' + ++p.itemSeq;
    record.rows.set(item, scope);
    scope.run(() => track(item, 'itemFields', item.itemKey, false, scope));
  }
  function reconcile(page, record) {
    const { items, rows, scope } = record;
    const current = new Set(items),
      added = [];
    for (const [item, sub] of rows)
      if (!current.has(item)) {
        sub.stop();
        rows.delete(item);
        for (const k of dirty.keys())
          if (k.startsWith('itemFields:' + item.itemKey + ':')) dirty.delete(k);
      }
    scope.run(() =>
      items.forEach((item) => {
        if (!rows.has(item)) {
          attach(record, item);
          added.push(item);
        }
      }),
    );
    mark('page' + page, () => ({
      type: 'pageOrder',
      page,
      order: items.map((i) => i.itemKey),
      items: added.map(row),
    }));
  }
  watch(
    () => Array.from(p.pages.entries()),
    (entries) => {
      for (const [page, record] of scopes)
        if (!p.pages.has(page)) {
          record.scope.stop();
          scopes.delete(page);
          structural.delete(page);
          mark('page' + page, () => ({ type: 'removePage', page }));
        }
      for (const [page, items] of entries) {
        const prior = scopes.get(page);
        if (prior?.items === items) continue;
        prior?.scope.stop();
        structural.delete(page);
        p.scope.run(() => {
          const scope = effectScope(),
            record = { page, items, scope, rows: new Map() };
          scopes.set(page, record);
          scope.run(() => {
            for (const item of items) attach(record, item);
            watch(
              () => items.slice(),
              () => {
                structural.set(page, () => reconcile(page, record));
                mark();
              },
            );
          });
        });
        mark('page' + page, () => ({
          type: prior ? 'replacePage' : 'appendPage',
          page,
          items: items.map(row),
        }));
      }
    },
  );
}
