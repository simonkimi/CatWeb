import { scope, emit, parents } from './transport';
import { snapshot } from './data';

export const active = new Map();
let operation = 0,
  dialog = 0;
const dialogs = new Map();
export function startOperation(p, kind, user = false) {
  const id = ++operation;
  scope(p.id, id);
  active.set(id, { owner: p.id, p, kind, user, epoch: p.epoch });
  return id;
}
export function within(kind, fn) {
  const prev = scope(),
    p = active.get(prev[1])?.p;
  if (!p) return fn();
  const id = startOperation(p, kind);
  parents.set(id, parents.get(prev[1]) ?? prev[1]);
  try {
    const value = fn();
    if (value?.then)
      return Promise.resolve(value).finally(() => {
        parents.delete(id);
        active.delete(id);
      });
    parents.delete(id);
    active.delete(id);
    return value;
  } catch (e) {
    parents.delete(id);
    active.delete(id);
    throw e;
  } finally {
    scope(...prev);
  }
}
export const cancelled = Error('interaction cancelled');
export function cancelDialogs(p) {
  p.epoch++;
  for (const [id, d] of dialogs)
    if (d.p === p) {
      dialogs.delete(id);
      d.reject(cancelled);
      emit('dismiss', { dialogId: id, instanceId: p.id });
    }
}
export function answer(c) {
  const d = dialogs.get(c.dialogId);
  if (!d || d.p.id !== c.instanceId || !d.p.visible) return;
  dialogs.delete(c.dialogId);
  d.resolve(d.kind === 'alert' ? undefined : c.value);
}
function current(api) {
  const [, id] = scope(),
    op = active.get(id);
  if (!op?.user)
    throw Error(
      'ui.' + api + '() cannot be called during ' + (op?.kind ?? 'setup'),
    );
  if (!op.p.visible || op.epoch !== op.p.epoch || !op.p.alive) throw cancelled;
  return op.p;
}
export function interactions(open, search) {
  const ui = {
    toast(text) {
      const op = active.get(scope()[1]);
      if (op?.p.visible && op.epoch === op.p.epoch)
        emit('toast', { instanceId: op.owner, text: String(text) });
    },
    open(nav) {
      current('open');
      open(nav);
    },
    search(keyword = '') {
      current('search');
      open({ page: search() }, { keyword });
    },
  };
  for (const kind of ['alert', 'confirm', 'select', 'prompt']) {
    ui[kind] = (options) => {
      const p = current(kind),
        dialogId = ++dialog;
      const data = snapshot(
        typeof options === 'string' ? { title: options } : options,
        'ui.' + kind,
      );
      return new Promise((resolve, reject) => {
        dialogs.set(dialogId, { p, kind, resolve, reject });
        emit('dialog', { kind, instanceId: p.id, dialogId, data });
      });
    };
  }
  return Object.freeze(ui);
}
