import { watch, effectScope } from '@vue/reactivity';
import { globalSend, emit, nodes, runtimeId, clock } from './transport';
let batchId = 0;
function snapshot(value, path, seen = new Set()) {
  if (
    value === null ||
    typeof value === 'string' ||
    typeof value === 'boolean' ||
    Number.isFinite(value)
  )
    return value;
  if (
    typeof value !== 'object' ||
    nodes.has(value) ||
    seen.has(value) ||
    (!Array.isArray(value) && Object.getPrototypeOf(value) !== Object.prototype)
  )
    throw new Error('无法传递 ' + path);
  seen.add(value);
  const result = Array.isArray(value) ? [] : Object.create(null);
  for (const key of Object.keys(value))
    result[key] = snapshot(value[key], path + '.' + key, seen);
  seen.delete(value);
  return result;
}
export function observe(p) {
  const dirty = new Map();
  let scheduled = false;
  function flush() {
    scheduled = false;
    if (!p.alive || !dirty.size) return;
    try {
      const changes = Array.from(dirty.values(), (read) => read());
      const start = clock(),
        id = ++batchId;
      const bytes = JSON.stringify({
        type: 'updateBatch',
        runtimeId,
        instanceId: p.id,
        batchId: id,
        changes,
      });
      emit('generated', {
        instanceId: p.id,
        batchId: id,
        at: start,
        serializationUs: clock() - start,
      });
      globalSend(bytes);
    } catch (e) {
      emit('diagnostic', { instanceId: p.id, message: String(e) });
    } finally {
      dirty.clear();
    }
  }
  function mark(key, read) {
    dirty.set(key, read);
    if (!scheduled) {
      scheduled = true;
      Promise.resolve().then(flush);
    }
  }
  function field(obj, key, type, itemKey) {
    const id = type + ':' + (itemKey ?? '') + ':' + key;
    mark(id, () => ({
      type,
      itemKey,
      fields: { [key]: snapshot(obj[key], key) },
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
  watch(
    () => Array.from(p.pages.entries()),
    (entries) => {
      for (const [page, items] of entries) {
        const prior = scopes.get(page);
        if (prior?.items === items) continue;
        prior?.scope.stop();
        p.scope.run(() => {
          const scope = effectScope();
          scopes.set(page, { scope, items });
          scope.run(() => {
            for (const item of items) {
              item.itemKey = String(p.id) + '-' + ++p.itemSeq;
              track(item, 'itemFields', item.itemKey, false, scope);
            }
          });
        });
        mark('page' + page, () => ({
          type: prior ? 'replacePage' : 'appendPage',
          page,
          items: items.map(({ context, ...rest }) => snapshot(rest, 'items')),
        }));
      }
    },
  );
}
