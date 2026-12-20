import path from 'node:path';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { auditRun } from './audit.mjs';
import { probes } from './pressure.mjs';

const read = (dir, name) => fs.readFileSync(path.join(dir, name), 'utf8');
const lines = (dir, name) =>
  read(dir, name + '.jsonl')
    .trim()
    .split('\n')
    .map((s) => JSON.parse(s));
function aggregate(values) {
  assert(
    values.length && values.every(Number.isFinite),
    'missing numeric measurement',
  );
  const a = values.toSorted((a, b) => a - b),
    mid = Math.floor(a.length / 2);
  return {
    median: (a[mid] + a[a.length - 1 - mid]) / 2,
    min: a[0],
    max: a.at(-1),
  };
}
function zero(row, keys) {
  for (const key of keys)
    assert.equal(row[key], 0, (row.name ?? row.label) + ' ' + key);
}
function resources(dir, before) {
  const rows = lines(dir, 'resources');
  assert.equal(rows.length, 55);
  const base = rows[0];
  assert.equal(base.pages, 1);
  assert(base.subscriptions > 0);
  for (let i = 1; i <= 50; i++) {
    const row = rows[i];
    assert.equal(row.label, 'repeat.' + i);
    assert.equal(row.subscriptions, base.subscriptions);
    zero(row, ['queued', 'active', 'pending', 'shared']);
  }
  if (!before) {
    zero(rows[51], ['documents', 'nodes']);
    assert(
      rows.slice(1, 51).some((r, i) => r.documents <= i + 1),
      'no natural collection',
    );
  }
  assert.equal(rows[52].pending, 1);
  assert.equal(rows[52].active, 1);
  assert.equal(rows[53].active, 0);
  zero(rows[54], [
    'documents',
    'nodes',
    'subscriptions',
    'pending',
    'active',
    'pages',
    'queued',
  ]);
  return [base, rows[50], rows[51], rows[54]];
}
function boundaries(dir) {
  const tests = read(dir, 'tests.log');
  assert.match(tests, /\+6: All tests passed!/);
  assert.match(tests, /3 passed; 0 failed; 0 ignored/);
  const errors = lines(dir, 'invalid');
  assert.equal(new Set(errors.map((e) => e.input)).size, 16);
  for (const e of errors) {
    assert(
      e.source === 'main' &&
        e.operationId > 0 &&
        e.message.includes('page.items[0].context.node'),
    );
  }
  assert(errors.some((e) => e.message.includes('DOM Element')));
  assert(
    errors.some((e) =>
      e.message.includes('cycle → page.items[0].context.node'),
    ),
  );
  for (const [name, type] of [
    ['live', 'diagnostic'],
    ['binary', 'binaryVerified'],
    ['handoff', 'navigation'],
    ['sparse', 'navigation'],
    ['generation', 'discarded'],
    ['recovery', 'diagnostic'],
  ]) {
    const rows = lines(dir, name);
    const done = rows.filter((e) => e.type === 'actionDone');
    assert.deepEqual(
      done.map((e) => e.actionId),
      rows.filter((e) => e.type === 'command').map((e) => e.actionId),
    );
    if (name === 'handoff') {
      assert(
        rows.some(
          (e) => e.command === 'importPages' && e.args.data.pages.length === 2,
        ),
      );
      assert(rows.some((e) => e.kind === 'gallery' && e.action === 'show'));
    } else
      assert(
        rows.some((e) => e.type === type),
        name,
      );
    if (name === 'sparse')
      assert.deepEqual(
        rows.find((e) => e.command === 'importPages').args.data.pages.at(-1),
        [7, []],
      );
    if (name === 'generation')
      assert.deepEqual(
        rows.filter((e) => e.type === 'discarded').map((e) => e.reason),
        ['disposed', 'generation', 'inactive'],
      );
    if (name === 'recovery')
      assert(
        rows.some((e) => e.fatal && e.message.includes('microtask budget')),
      );
  }
  const samples = lines(dir, 'pressure');
  assert.deepEqual(
    samples.map((r) => r.name),
    probes,
  );
  for (const r of samples) {
    assert(
      r.recovered &&
        r.elapsedUs > 0 &&
        r.samplePeak > 0 &&
        r.samplePeak <= 512 * 1024 * 1024,
    );
    const pattern = {
      loop: /RuntimeLimitError: .*iteration/,
      nested: /RuntimeLimitError: .*iteration/,
      recursion: /RuntimeLimitError: .*recursive/,
      mutual: /RuntimeLimitError: .*recursive/,
      stack: /RuntimeLimitError: .*stack size/,
      promise: /jobs: RuntimeLimitError: .*iteration/,
      chain: /microtask budget exhausted/,
      close: /interrupted microtasks/,
      cancel: /interrupted microtasks/,
    }[r.name];
    if (pattern) assert.match(r.error, pattern);
    else assert.equal(r.error, null);
    if (['sync', 'dom', 'close', 'cancel'].includes(r.name))
      assert(r.signalUs > 0 && r.elapsedUs >= r.signalUs);
    if (r.name === 'dom') assert.equal(r.nodes, 20001);
    if (r.name === 'memory') assert.equal(r.rss.length, 5);
  }
  return samples.map((r) => ({ ...r, error: r.error?.split('\n')[0] ?? null }));
}
function round(dir, i, before) {
  const rows = lines(path.join(dir, 'bench'), String(i));
  assert.equal(rows.length, 435, 'incomplete desktop round');
  const m = Object.fromEntries(rows.map((r) => [r.name, r]));
  assert.equal(
    Object.keys(m).length,
    435,
    'missing or repeated desktop measurement',
  );
  for (const r of rows) {
    assert(r.rss > 0 && r.peak > 0 && r.atUs > 0);
    if ('visibleUs' in r) assert(r.visibleUs > 0 && r.frame >= 0);
  }
  assert(m['small.open'].coldUs > 0);
  assert.equal(m['small.category-0'].count, 2);
  assert.equal(m['small.next'].count, 5);
  assert.equal(m['small.list'].count, 5);
  for (const [name, count, batches] of [
    ['long.open', 1000, 2],
    ['long.next', 1050, 2],
    ['long.favorite', 1050, 1],
    ['comments.release', 0, 1],
  ]) {
    assert.equal(m[name].count, count);
    assert.equal(m[name].batches, batches);
    assert(m[name].bytes > 0);
  }
  for (const id of ['small', 'long', 'comments', 'cycles', 'repeat']) {
    const natural = m[id + '.natural'],
      gc = m[id + '.gc'];
    assert.equal(gc.subscriptions, natural.subscriptions);
    if (!before) zero(gc, ['documents', 'nodes']);
    const disposed = m[id + '.disposed'];
    zero(disposed, ['pending', 'active', 'shared', 'queued']);
    if (id === 'comments') {
      // Closing the gallery resumes its list parent.
      assert.equal(disposed.pages, 1);
      assert.equal(disposed.subscriptions, m['comments.initial'].subscriptions);
      if (!before) zero(disposed, ['documents', 'nodes']);
    } else zero(disposed, ['pages', 'subscriptions', 'documents', 'nodes']);
  }
  for (let n = 1; n <= 50; n++) {
    for (const id of ['cycles', 'repeat']) {
      const row = m[id + '.' + n];
      assert.equal(row.pages, 1);
      assert.equal(row.subscriptions, m[id + '.initial'].subscriptions);
      zero(row, ['pending', 'active', 'queued', 'shared']);
      if (!before) {
        const initial = m[id + '.initial'];
        if (id === 'cycles')
          assert(
            row.documents <= initial.documents && row.nodes <= initial.nodes,
          );
        if (row.documents === 0) assert.equal(row.nodes, 0);
        else if (initial.nodes)
          assert(row.nodes <= initial.nodes * row.documents);
      }
    }
    assert.equal(m['cycles.reader' + n].count, 3);
    assert.equal(m['cycles.list' + n].count, 3);
    assert.equal(m['repeat.parse' + n].count, 3);
  }
  if (!before) {
    const repeats = rows.filter((r) => /^repeat\.\d+$/.test(r.name));
    assert.equal(repeats.length, 50);
    assert(
      repeats.some((r, i) => r.documents <= i + 1),
      'all repeated documents retained',
    );
  }
  const closed = rows.filter((r) => 'closeUs' in r);
  assert.equal(new Set(closed.map((r) => r.runtimeId)).size, 27);
  if (!before)
    for (const r of closed)
      zero(r, ['environments', 'nodes', 'documents', 'queued']);
  for (let n = 1; n <= 20; n++)
    assert.equal(m['new.' + n].runtimeId, m['close.' + n].runtimeId);
  assert.notEqual(m['dual.a'].runtimeId, m['dual.b'].runtimeId);
  const { hz, timings } = m.frames;
  assert(hz > 0 && timings.length > 200);
  const frames = {
    count: timings.length,
    hz,
    over: timings.filter((t) => t[3] > 1e6 / hz).length,
    buildUs: aggregate(timings.map((t) => t[1])).median,
    rasterUs: aggregate(timings.map((t) => t[2])).median,
    peak: m.frames.peak,
  };
  const summary = { frames };
  for (const id of [
    'small.open',
    'small.next',
    'long.open',
    'long.next',
    'long.favorite',
    'long.scroll',
    'comments.release',
    'cycles.natural',
    'cycles.gc',
    'cycles.closed',
    'repeat.natural',
    'repeat.gc',
    'repeat.closed',
    'dual.b',
  ]) {
    const { name, runtimeId, type, frame, actionId, atUs, ...r } = m[id];
    summary[id] = r;
  }
  summary.rebuild = {
    initUs: aggregate(rows.filter((r) => 'initUs' in r).map((r) => r.initUs))
      .median,
    closeUs: aggregate(
      rows.filter((r) => r.name.startsWith('close.')).map((r) => r.closeUs),
    ).median,
  };
  return summary;
}
function desktop(dir, before) {
  const business = JSON.parse(read(dir, 'summary.json'));
  for (let i = 0; i <= 3; i++)
    assert.deepEqual(
      business['profile' + i],
      auditRun(path.join(dir, 'profile'), i + '-'),
    );
  for (const shot of [
    'initial',
    '2.2',
    'preview',
    '2.3',
    '2.4-held',
    'before-error',
    '2.5',
    '2.6-append',
    '2.6-favorite',
    '2.6-comments',
  ])
    assert(fs.statSync(path.join(dir, 'profile', shot + '.png')).size > 1000);
  round(dir, 0, before);
  const runs = [1, 2, 3, 4, 5].map((i) => round(dir, i, before));
  const result = {};
  for (const [name, row] of Object.entries(runs[0])) {
    result[name] = {};
    for (const k of Object.keys(row))
      result[name][k] = aggregate(runs.map((r) => r[name][k]));
  }
  return result;
}
export function auditPhase3(out, profile) {
  assert.equal(typeof profile, 'boolean');
  const result = { engine: 'boa_engine 0.22.0', profile };
  const compare = profile && fs.existsSync(path.join(out, 'before'));
  for (const name of compare ? ['before', 'after'] : ['after']) {
    const dir = path.join(out, name);
    const debug = auditRun(path.join(dir, 'debug'));
    const business = JSON.parse(read(dir, 'summary.json'));
    assert.deepEqual(business.debug, debug);
    assert(read(dir, 'operations.md').includes('2.6-append'));
    const environment = JSON.parse(read(dir, 'environment.json'));
    const before = name === 'before';
    result[name] = {
      environment,
      debug: debug.filter((r) => r.id.startsWith('2.6')),
      resources: resources(dir, before),
    };
    if (!before) result.pressure = boundaries(dir);
    if (profile) result[name].desktop = desktop(dir, before);
  }
  if (compare)
    assert.deepEqual(result.before.environment, result.after.environment);
  return result;
}
