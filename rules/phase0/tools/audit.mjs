import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
export const cases = [
  '2.1',
  '2.2',
  '2.3',
  '2.3-direct',
  '2.4-first',
  '2.4-hidden',
  '2.4-fail',
  '2.4-cancel',
  '2.4-held',
  '2.5',
  '2.6-append',
  '2.6-favorite',
  '2.6-comments',
];
const key = (e) => [e.runtimeId, e.instanceId, e.batchId].join('/');
const only = (list, label) => {
  assert.equal(list.length, 1, label);
  return list[0];
};
const keys = (value, ...expected) =>
  assert.deepEqual(Object.keys(value).sort(), expected.sort());
function delta(id, changes, old) {
  if (id === '2.6-append') {
    const page = only(
      changes.filter((c) => c.type === 'appendPage'),
      'missing or repeated append',
    );
    keys(page, 'type', 'page', 'items');
    assert.equal(page.page, 2);
    assert.equal(page.items.length, 50);
    const known = new Set(old.map((x) => x.itemKey));
    for (const [i, item] of page.items.entries()) {
      assert(!known.has(item.itemKey), 'resent row');
      assert.equal(typeof item.itemKey, 'string');
      known.add(item.itemKey);
      assert.deepEqual(item, {
        ...old[0],
        id: String(i + 1001),
        itemKey: item.itemKey,
        title: '作品 ' + (1001 + i),
      });
    }
    assert.deepEqual(
      changes.filter((c) => c !== page),
      [
        { type: 'sourceState', fields: { main: 'loading' } },
        { type: 'configFields', fields: { hasNext: false } },
        { type: 'sourceState', fields: { main: 'ready' } },
      ].map((c) => ({ ...c, itemKey: null })),
    );
  } else if (id === '2.6-favorite') {
    assert.deepEqual(changes, [
      {
        type: 'itemFields',
        itemKey: old[0].itemKey,
        fields: { favorite: true },
      },
    ]);
  } else if (id === '2.6-comments') {
    assert.deepEqual(changes, [
      {
        type: 'pageFields',
        itemKey: null,
        fields: {
          comments: [{ username: '访客 102', content: '星河的独立评论' }],
        },
      },
      { type: 'sourceState', itemKey: null, fields: { comments: 'ready' } },
    ]);
  }
}
export function audit(file, id) {
  const events = fs
    .readFileSync(file, 'utf8')
    .trim()
    .split('\n')
    .map((s) => JSON.parse(s));
  const of = (t) => events.filter((e) => e.type === t);
  const raw = of('wire').map((e) => {
    assert.equal(e.bytes, Buffer.byteLength(e.raw));
    const b = JSON.parse(e.raw);
    keys(
      b,
      'type',
      'actionId',
      'operationIds',
      'runtimeId',
      'instanceId',
      'batchId',
      'changes',
    );
    assert.equal(b.type, 'updateBatch');
    assert(b.changes.length > 0);
    return { ...b, bytes: e.bytes };
  });
  const commands = of('command');
  assert.equal(of('actionDone').length, commands.length);
  assert.equal(of('runtimeReady').length, 1);
  assert.equal(
    of('diagnostic').length,
    ['2.5', '2.4-fail'].includes(id) ? 1 : 0,
  );
  const final = of('ui').at(-1);
  assert(final && raw.length >= 2);
  const ends = {
    2.1: 'next',
    2.2: 'release-gallery',
    2.3: 'resume',
    '2.3-direct': 'thumb-1',
    '2.4-first': 'release-gallery',
    '2.4-hidden': 'back',
    '2.4-fail': 'read',
    '2.4-cancel': 'deliver-old-response',
    '2.4-held': 'deliver-old-batch',
    2.5: 'release-comments',
    '2.6-append': 'scroll-1050',
    '2.6-favorite': 'favorite',
    '2.6-comments': 'release-comments',
  };
  assert.equal(final.step, ends[id]);
  const expectedDrop = id === '2.4-held' ? 1 : 0;
  for (const t of ['generated', 'received', 'sent'])
    assert.equal(of(t).length, raw.length, t);
  assert.equal(of('applied').length, raw.length - expectedDrop);
  assert.equal(new Set(raw.map(key)).size, raw.length);
  const requests = of('requestTrace').filter((e) => e.state === 'pending');
  for (const b of raw) {
    const get = (t) =>
      only(
        of(t).filter((e) => key(e) === key(b)),
        id + ' ' + key(b) + ' ' + t,
      );
    const sent = get('sent'),
      received = get('received'),
      gen = get('generated');
    assert.equal(sent.bytes, b.bytes);
    assert.equal(received.bytes, b.bytes);
    assert.equal(gen.actionId, b.actionId);
    assert.equal(sent.origin, b.actionId);
    assert.equal(b.runtimeId, of('runtimeReady')[0].runtimeId);
    for (const op of b.operationIds)
      assert(
        requests.some(
          (r) => r.instanceId === b.instanceId && r.operationId === op,
        ),
      );
    const applied = only(
      events.filter(
        (e) => ['applied', 'discarded'].includes(e.type) && key(e) === key(b),
      ),
      'terminal',
    );
    if (applied.type === 'discarded') {
      assert.equal(applied.reason, 'disposed');
      assert.equal(id, '2.4-held');
      assert.notEqual(sent.actionId, b.actionId);
    } else if (applied.visible) get('frame');
  }
  const old = raw
    .flatMap((b) => b.changes)
    .find((c) => c.type === 'appendPage').items;
  if (['2.6-append', '2.6-favorite'].includes(id)) {
    assert.equal(old.length, 1000);
    assert.equal(new Set(old.map((x) => x.itemKey)).size, 1000);
    assert(old.every((x, i) => x.title === '作品 ' + (i + 1) && !x.favorite));
  }
  const target = raw
    .filter((b) => b.actionId === final.actionId)
    .flatMap((b) => b.changes);
  if (id.startsWith('2.6-')) {
    delta(id, target, old);
    // Mutate copies of the actual observations to exercise rejection paths.
    assert.throws(() => delta(id, [...target, { type: 'pageInit' }], old));
    assert.throws(() =>
      delta(
        id,
        [...target, { type: 'pageFields', fields: { title: 'extra' } }],
        old,
      ),
    );
    if (id === '2.6-append') {
      const bad = structuredClone(target);
      bad.find((c) => c.items).items[0] = old[0];
      assert.throws(() => delta(id, bad, old));
    }
  }
  if (id === '2.5') {
    const a = of('ui').find((e) => e.step === 'batch').actionId;
    const update = only(
      raw.filter((b) => b.actionId === a),
      'split synchronous update',
    );
    assert.deepEqual(
      update.changes.map((c) => Object.keys(c.fields)[0]).sort(),
      ['cover', 'title'],
    );
    assert(target.every((c) => !('title' in c.fields || 'cover' in c.fields)));
  }
  if (id === '2.4-cancel') {
    assert(of('discarded').some((e) => e.reason === 'cancelled'));
    assert.equal(target.length, 0);
  }
  if (id === '2.1') {
    for (const actionId of [2, 3, 4]) {
      const batch = only(
        raw.filter(
          (b) => b.actionId === actionId && b.changes.some((c) => c.items),
        ),
        'one response',
      );
      assert(batch.changes.some((c) => c.fields?.tabs));
      assert.equal(
        of('parse').filter((e) => e.actionId === actionId).length,
        1,
      );
    }
  }
  return commands.map(({ command, actionId: a }, i) => {
    assert.equal(a, i + 1);
    const done = only(
      of('actionDone').filter((e) => e.actionId === a),
      'command marker',
    );
    const count = (t) => of(t).filter((x) => x.actionId === a);
    const batches = count('sent'),
      times = count('generated').map((e) => e.serializationUs);
    const changes = raw
      .filter((b) => b.actionId === a)
      .flatMap((b) => b.changes);
    const duplicates = changes
      .flatMap((c) => (c.page > 1 && c.items ? c.items : []))
      .filter((row) => old.some((x) => x.itemKey === row.itemKey)).length;
    assert.equal(duplicates, 0);
    return {
      id,
      actionId: a,
      step: count('ui')[0]?.step ?? command,
      requests: requests.filter((r) => r.actionId === a).length,
      reads: count('read').length,
      hits: count('requestTrace').filter((e) => e.state === 'hit').length,
      parses: count('parse').length,
      batches: batches.length,
      bytes: batches.reduce((s, e) => s + e.bytes, 0),
      serializationUs: times.reduce((s, t) => s + t, 0),
      duplicates,
      pending: done.pending,
      held: done.held,
      fields: changes.map((c) =>
        c.fields ? Object.keys(c.fields).join(',') : c.type,
      ),
      applied: count('applied').length,
      discarded: count('discarded').length,
    };
  });
}
export function auditRun(folder, prefix = '') {
  return cases.flatMap((id) => {
    try {
      return audit(path.join(folder, prefix + id + '.jsonl'), id);
    } catch (e) {
      console.error('Failed ' + prefix + id);
      throw e;
    }
  });
}
