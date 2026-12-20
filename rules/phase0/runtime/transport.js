// Only the SDK holds the native callback and document handles.
const native = globalThis.__native;
export const globalSend = native;
delete globalThis.__native;
export const clock = () => native();
export const runtimeId = globalThis.__session;
export let actionId;
export function begin(id) {
  actionId = id;
}
export function emit(type, data = {}) {
  native(JSON.stringify({ type, runtimeId, actionId, ...data }));
}
const dom = (...args) => JSON.parse(native(JSON.stringify(args)));
export const nodes = new WeakSet();
function documentFor(owner, html, url) {
  const doc = dom('parse', owner, html, url);
  const lease = native(doc);
  function wrap([node, nodeType, text]) {
    const call = (op, arg = '') =>
      JSON.parse(native(JSON.stringify([op, doc, node, arg]), lease));
    const value = {
      nodeType,
      get textContent() {
        return text ?? call('text');
      },
      getAttribute: (s) => call('attr', s),
      url: (s) => call('url', s),
      querySelectorAll: (s) => call('css', s).map(wrap),
      querySelector: (s) => call('css', s).map(wrap)[0] ?? null,
      xpathAll: (s) => call('nodes', s).map(wrap),
      xpath: (s) => call('nodes', s).map(wrap)[0] ?? null,
      xpathString: (s) => call('string', s),
      xpathBoolean: (s) => call('boolean', s),
      xpathNumber: (s) => call('number', s) ?? undefined,
    };
    nodes.add(value);
    return Object.freeze(value);
  }
  return wrap([0, 9]);
}

const held = new Set(['comments']),
  pending = new Map(),
  shared = new Map(),
  cache = new Map();
let next = 0;
export function resourceCounts() {
  return { pending: pending.size, shared: shared.size, cache: cache.size };
}
function trace(r, state) {
  emit('requestTrace', {
    instanceId: r.owner,
    operationId: r.operationId,
    origin: r.origin,
    requestId: r.id,
    readId: r.readId,
    kind: r.kind,
    url: r.url,
    state,
  });
}
function finish(r, body, error) {
  pending.delete(r.id);
  r.group.waiters.delete(r.id);
  trace(r, error ? 'failed' : 'completed');
  if (error) r.reject(new Error(error));
  else {
    try {
      r.resolve(documentFor(r.owner, body, r.url));
    } catch (e) {
      r.reject(e);
    }
  }
}
export function request(owner, operationId, kind, url, seconds) {
  return new Promise((resolve, reject) => {
    const id = ++next;
    const existing = seconds && shared.get(url);
    const group = existing || { id, seconds, url, waiters: new Map() };
    const cached = seconds && cache.get(url);
    const hit = cached && cached.until > clock();
    const r = {
      owner,
      operationId,
      kind,
      id,
      url,
      group,
      resolve,
      reject,
      origin: actionId,
      readId: hit ? cached.readId : group.id,
    };
    group.waiters.set(id, r);
    pending.set(id, r);
    trace(r, 'pending');
    if (hit) {
      trace(r, 'hit');
      finish(r, cached.body);
      return;
    }
    if (existing) {
      trace(r, 'joined');
      return;
    }
    if (seconds) shared.set(url, group);
    if (!held.has(kind) && !held.has('*')) release(r);
  });
}
function release(r) {
  if (!r || r.group.sent) return;
  r.group.sent = true;
  emit('read', {
    url: r.url,
    requestId: r.group.id,
    readId: r.group.id,
    instanceId: r.owner,
    operationId: r.operationId,
    origin: r.origin,
  });
}
export function control(cmd) {
  const { kind, action, requestId } = cmd;
  if (action === 'hold') {
    held.add(kind);
    return;
  }
  if (action === 'auto') {
    held.delete(kind);
    return;
  }
  const r = pending.get(requestId);
  if (!r) {
    emit('discarded', { requestId, reason: 'expired' });
    return;
  }
  if (action === 'fail') {
    finish(r, null, '模拟请求失败');
    if (!r.group.waiters.size && r.group.seconds) shared.delete(r.url);
  } else release(r);
}
export function respond(cmd) {
  const group = pending.get(cmd.requestId)?.group ?? shared.get(cmd.url);
  if (!group || group.id !== cmd.requestId) {
    emit('discarded', { requestId: cmd.requestId, reason: 'cancelled' });
    return;
  }
  if (group.seconds) {
    shared.delete(group.url);
    if (!cmd.error)
      cache.set(group.url, {
        body: cmd.body,
        readId: group.id,
        until: clock() + group.seconds * 1e6,
      });
  }
  for (const r of group.waiters.values()) finish(r, cmd.body, cmd.error);
}
export function cancel(owner) {
  for (const r of pending.values())
    if (r.owner === owner) {
      pending.delete(r.id);
      r.group.waiters.delete(r.id);
      if (!r.group.waiters.size && r.group.seconds) shared.delete(r.url);
      trace(r, 'cancelled');
      r.reject(new Error('cancelled'));
    }
  dom('release', owner);
}
