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
export const dom = (...args) => JSON.parse(native(JSON.stringify(args)));
export const nodes = new WeakSet();
export function documentFor(owner, html, url, format = 'html') {
  const doc = dom(
    format === 'xml' ? 'xml' : 'parse',
    owner,
    html,
    url || 'about:blank',
  );
  const lease = native(doc);
  function wrap([node, nodeType, text]) {
    const call = (op, arg = '') =>
      JSON.parse(native(JSON.stringify([op, doc, node, arg]), lease));
    const value = {
      nodeType,
      get textContent() {
        if (text != null) {
          call('text');
          return text;
        }
        return call('text');
      },
      ...(nodeType === 1 && {
        getAttribute: (s) => call('attr', s),
        url: (s) => call('url', s),
      }),
      ...((nodeType === 1 || nodeType === 9) && {
        querySelectorAll: (s) => call('css', s).map(wrap),
        querySelector: (s) => call('css', s).map(wrap)[0] ?? null,
        xpathAll: (s) => call('nodes', s).map(wrap),
        xpath: (s) => call('nodes', s).map(wrap)[0] ?? null,
        xpathString: (s) => call('string', s),
        xpathBoolean: (s) => call('boolean', s),
        xpathNumber: (s) => call('number', s) ?? undefined,
      }),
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
// Only fixture pagination values are needed in transport diagnostics.
function traceURL(url) {
  if (typeof url !== 'string') return traceURL(url.path);
  return url
    .replace(/(https?:\/\/)[^/?#]*@/gi, '$1')
    .replace(
      /([?&])([^&=#]+)=([^&#]*)/g,
      (_, sep, key, v) =>
        sep +
        key +
        '=' +
        (/^(p|next|favcat)$/.test(key) && /^\d+$/.test(v) ? v : '[redacted]'),
    );
}
function trace(r, state) {
  emit('requestTrace', {
    instanceId: r.owner,
    operationId: r.operationId,
    origin: r.origin,
    requestId: r.id,
    readId: r.readId,
    kind: r.kind,
    url: r.network ? traceURL(r.url) : r.url,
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
  if (r.network) {
    r.release(action === 'fail');
    return;
  }
  if (action === 'fail') {
    finish(r, null, '模拟请求失败');
    if (!r.group.waiters.size && r.group.seconds) shared.delete(r.url);
  } else release(r);
}
export function respond(cmd) {
  if (late && late.requestId === cmd.requestId) {
    const { owner, operationId, raw } = late;
    late = null;
    if (!pending.has(cmd.requestId) || !owners.has(owner)) {
      emit('discarded', {
        requestId: cmd.requestId,
        instanceId: owner,
        operationId,
        readId: raw.readId,
        status: raw.status,
        reason: 'cancelled',
      });
      return;
    }
  }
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
export function cancel(owner, operation) {
  if (operation == null) owners.delete(owner);
  for (const [task, job] of jobs)
    if (
      job.owner === owner &&
      (operation == null || job.operationId === operation)
    ) {
      jobs.delete(task);
      emit('hostCancel', { task });
      job.reject(new Error('cancelled'));
    }
  for (const r of pending.values())
    if (
      r.owner === owner &&
      (operation == null || r.operationId === operation)
    ) {
      r.stash?.();
      pending.delete(r.id);
      r.group?.waiters.delete(r.id);
      if (r.group && !r.group.waiters.size && r.group.seconds)
        shared.delete(r.url);
      trace(r, 'cancelled');
      r.reject(new Error('cancelled'));
    }
  if (operation == null) dom('release', owner);
}

const jobs = new Map(),
  owners = new Set();
export function activate(owner) {
  owners.add(owner);
}
let late;
let taskId = 0;
export const scope = (...args) => dom('scope', ...args);
export const parents = new Map();
export function bindingForScope() {
  const [owner, id] = scope();
  return [owner, parents.get(id) ?? id];
}
export function hostCall(request, binding = bindingForScope()) {
  const [owner, operationId] = binding;
  if (!owners.has(owner)) throw Error('cancelled');
  if (!owner) throw Error('host call outside page');
  return new Promise((resolve, reject) => {
    const task = ++taskId;
    if (request.body instanceof Uint8Array) {
      native(request.body, task);
      delete request.body;
    }
    jobs.set(task, { owner, operationId, resolve, reject, op: request.op });
    emit('hostTask', { task, instanceId: owner, operationId, request });
  });
}
export function hostResult(c) {
  const job = jobs.get(c.task);
  if (!job || job.owner !== c.instanceId || job.operationId !== c.operationId) {
    emit('discarded', { reason: 'cancelled' });
    return;
  }
  jobs.delete(c.task);
  scope(job.owner, job.operationId);
  if (c.error) job.reject(Error(c.error));
  else {
    if (job.op === 'http' && c.result?.format === 'bytes')
      c.result.body = native(true);
    job.resolve(c.result);
  }
}
export function enableNetwork(audit) {
  if (!audit) held.clear();
}
// In audit mode a gate holds the actual response until the driver releases it.
export function network(request, kind, binding) {
  const [owner, operationId] = binding;
  if (!owners.has(owner)) throw Error('cancelled');
  return new Promise((resolve, reject) => {
    const id = ++next;
    const r = {
      network: true,
      owner,
      operationId,
      kind,
      id,
      url: request.url,
      resolve,
      reject,
      origin: actionId,
      readId: id,
    };
    pending.set(id, r);
    trace(r, 'pending');
    let paused = held.has(kind) || held.has('*'),
      raw,
      error;
    function deliver() {
      if (paused || (!raw && !error) || !pending.delete(id)) return;
      scope(owner, operationId);
      trace(r, error || raw.status >= 400 ? 'failed' : 'completed');
      if (error)
        reject(
          Error(
            'request ' + id + ' ' + (request.format ?? 'auto') + ': ' + error,
          ),
        );
      else resolve({ ...raw, requestId: id });
    }
    r.stash = () => {
      if (raw && paused) late = { requestId: id, owner, operationId, raw };
    };
    r.release = (fail) => {
      paused = false;
      if (fail && !raw) error = '模拟请求失败';
      deliver();
    };
    hostCall({ ...request, requestId: id }, binding).then(
      (value) => {
        if (!pending.has(id)) return;
        raw = value;
        r.readId = raw.readId;
        if (raw.state === 'network') {
          for (const attempt of raw.attempts)
            emit('read', {
              ...attempt,
              url: traceURL(attempt.url),
              requestId: id,
              readId: r.readId,
              instanceId: owner,
              operationId,
              origin: r.origin,
            });
        } else trace(r, raw.state);
        deliver();
      },
      (e) => {
        error = String(e);
        deliver();
      },
    );
  });
}
