import { isProxy, toRaw, reactive } from '@vue/reactivity';
import { nodes } from './transport';

const local = new WeakMap();
export function localOnly(value, type) {
  local.set(toRaw(value), type);
  return value;
}

// Only objects on the current path form a cycle. Aliased siblings copy independently.
export function snapshot(input, path, ancestors = new Map()) {
  if (
    input === null ||
    typeof input === 'string' ||
    typeof input === 'boolean' ||
    Number.isFinite(input)
  )
    return input;
  function reject(type) {
    throw new TypeError('无法传递 ' + path + ' (' + type + ')');
  }
  if (typeof input !== 'object') {
    reject(typeof input === 'number' ? String(input) : typeof input);
  }
  const value = isProxy(input) ? toRaw(input) : input;
  if (nodes.has(value))
    reject(
      'DOM ' + ({ 1: 'Element', 9: 'Document' }[value.nodeType] ?? 'Node'),
    );
  if (local.has(value)) reject(local.get(value));
  if (ancestors.has(value)) reject('cycle → ' + ancestors.get(value));
  const array = Array.isArray(value);
  const proto = Object.getPrototypeOf(value);
  if (!array && proto !== Object.prototype && proto !== null)
    reject(proto.constructor?.name || 'non-plain object');
  ancestors.set(value, path);
  const copy = array ? [] : Object.create(null);
  if (array) {
    for (let i = 0; i < value.length; i++) {
      copy.push(
        snapshot(
          Object.hasOwn(value, i) ? value[i] : undefined,
          path + '[' + i + ']',
          ancestors,
        ),
      );
    }
  }
  for (const key of Reflect.ownKeys(value)) {
    if (typeof key !== 'string') reject('symbol key');
    if (array) {
      if (
        key === 'length' ||
        (String(+key) === key &&
          Number.isInteger(+key) &&
          +key >= 0 &&
          +key < value.length)
      )
        continue;
      reject('array property ' + key);
    }
    copy[key] = snapshot(value[key], path + '.' + key, ancestors);
  }
  ancestors.delete(value);
  return copy;
}

export function packPages(pages) {
  return Array.from(pages, ([number, items]) => {
    const rows = snapshot(items, 'pages[' + number + ']');
    for (const row of rows) delete row.itemKey;
    return [number, rows];
  });
}

export function unpackPages(entries) {
  const pages = reactive(new Map());
  for (const [number, items] of snapshot(entries, 'pages')) {
    if (
      !Number.isSafeInteger(number) ||
      pages.has(number) ||
      !Array.isArray(items)
    )
      throw new TypeError('invalid pages[' + number + ']');
    pages.set(number, items);
  }
  return pages;
}
