import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { auditRun, cases } from './audit.mjs';

const checks = [
  '4.1-A',
  '4.1-B',
  '4.1-C',
  '4.2-A',
  '4.2-B',
  '4.2-C',
  '4.3-A',
  '4.3-B',
  '4.3-C',
  '4.3-D',
  '4.3-E',
  '4.4-A',
  '4.4-B',
  '4.4-C',
  '4.5-A',
  '4.5-B',
];
const sum = (events, key) => events.reduce((a, e) => a + e[key], 0);
const digest = (buf) => createHash('sha256').update(buf).digest('hex');
const read = (f) =>
  fs
    .readFileSync(f, 'utf8')
    .trim()
    .split('\n')
    .map((line) => JSON.parse(line));
function resources(e) {
  assert.equal(e.requests, 0);
  assert.equal(e.waiters, 0);
  assert.equal(e.images, 0);
}
function special(events, transport) {
  const tests = events.filter((e) => e.type === 'check');
  assert.deepEqual(tests.map((t) => t.id).sort(), checks);
  assert(tests.every((t) => t.passed === true && Number.isFinite(t.elapsedUs)));
  const stats = events.filter((e) => e.type === 'resources');
  assert.equal(stats.length, 3);
  stats.forEach(resources);
  const requests = events.filter((e) => e.type === 'server');
  const at = (path) => requests.filter((e) => e.path === '/' + path);
  for (const [path, count] of Object.entries({
    seed: 1,
    picture: 2,
    pixels: 2,
    verify: 4,
    slow: 1,
    fast: 1,
    never: 0,
    external: 2,
    'failed-image': 1,
    'mirror-image': 2,
    off: 2,
    get: 3,
    uncached: 2,
    cached: 1,
    refresh: 2,
    same: 1,
    cancel: 2,
    mirror: 3,
    limit: 1,
    fixed: 1,
    post: 2,
    page2: 2,
    echo: 2,
    xml: 1,
    json: 1,
    bom: 1,
    gb: 2,
    redirect: 1,
    'folder/doc': 1,
    form: 1,
  })) {
    assert.equal(at(path).length, count, path);
  }
  assert.deepEqual(
    at('mirror').map((r) => [r.server, r.status]),
    [
      [1, 503],
      [2, 200],
      [2, 200],
    ],
  );
  assert.deepEqual(
    at('page2').map((r) => r.status),
    [503, 200],
  );
  assert.deepEqual(
    at('post').map((r) => [r.server, r.method, r.status]),
    [
      [1, 'POST', 503],
      [2, 'POST', 200],
    ],
  );
  assert(at('fixed')[0].method === 'POST' && at('fixed')[0].status === 503);
  assert.deepEqual(
    events.filter((e) => e.type === 'imageBytes').map((e) => e.source),
    [transport, 'disk', transport, transport],
  );
  for (const state of ['hit', 'joined', 'cancelled'])
    assert(
      events.some((e) => e.type === 'requestTrace' && e.state === state),
      state,
    );
  assert(events.some((e) => e.type === 'read' && e.reason === 'mirror'));
  assert(events.some((e) => e.type === 'read' && e.reason === 'redirect'));
  assert(events.some((e) => e.type === 'dictionaryUnavailable'));
  assert(
    events.some((e) => e.type === 'asyncDone' && e.outcome === 'cancelled'),
  );
  assert(
    events.filter((e) => e.type === 'asyncStart' && e.op === 'lookup').length >=
      4,
  );
  return { tests, requests: requests.length };
}
function http(events, id, transport) {
  const of = (type) => events.filter((e) => e.type === type);
  const only = (type) => {
    const list = of(type);
    assert.equal(list.length, 1, id + ' ' + type);
    return list[0];
  };
  const stats = only('sessionStats');
  resources(stats);
  const closed = only('runtimeClosed');
  for (const name of ['environments', 'documents', 'nodes', 'queued'])
    assert.equal(closed[name], 0, name);
  const server = of('server'),
    images = of('imageBytes'),
    sent = of('imageSend'),
    docs = of('read');
  assert(sent.length > 0 && docs.length > 0);
  assert.equal(of('imageFailure').length, 0);
  assert(
    server.every(
      (e) =>
        new URL(e.url).hostname === '127.0.0.1' &&
        e.method === 'GET' &&
        e.bytes > 0,
    ),
  );
  const routes = (list) =>
    list.map((e) => e.url + ' ' + (e.status ?? 200)).sort();
  assert.deepEqual(routes(server), routes([...sent, ...docs]), id);
  const downloaded = images.filter((e) => e.source === transport);
  assert.equal(
    sent.length,
    transport === 'dio'
      ? downloaded.length
      : new Set(downloaded.map((e) => e.flight)).size,
  );
  if (transport === 'reqwest')
    for (const image of images)
      assert.equal(image.bridgeBytes, image.file ? 0 : image.bytes);
  for (const image of images) {
    assert(['disk', transport].includes(image.source));
    assert(
      server.some(
        (r) =>
          image.url === r.url &&
          image.sha256 === r.sha256 &&
          image.bytes === r.bytes,
      ),
    );
  }
  if (!['2.1', '2.6-append', '2.6-favorite'].includes(id))
    assert(of('picture').length > 0);
  for (const e of of('picture'))
    assert(
      images.some(
        (i) => i.url === e.url && i.sha256 === e.sha256 && i.bytes === e.bytes,
      ),
    );
  const starts = of('asyncStart'),
    done = of('asyncDone');
  assert.equal(starts.length, done.length);
  assert.equal(
    starts.length,
    of('requestTrace').filter((r) => r.state === 'pending').length,
  );
  assert.equal(new Set(starts.map((e) => e.task)).size, starts.length);
  for (const e of starts) {
    const d = done.filter(
      (x) => x.task === e.task && x.actionId === e.actionId,
    );
    assert.equal(d.length, 1);
    assert(events.indexOf(d[0]) > events.indexOf(e));
    assert(
      of('requestTrace').some(
        (r) =>
          r.instanceId === e.instanceId &&
          r.operationId === e.operationId &&
          r.requestId === e.requestId,
      ),
    );
  }
  assert.equal(
    done.filter((e) => e.outcome === 'failed').length,
    id === '2.4-fail' ? 1 : 0,
  );
  if (id === '2.4-cancel')
    assert(
      of('discarded').some(
        (e) =>
          e.reason === 'cancelled' &&
          e.status === 200 &&
          docs.some((d) => d.readId === e.readId),
      ),
    );
  if (id === '2.3') {
    assert.equal(docs.filter((d) => d.url.endsWith('?p=0')).length, 1);
    assert.equal(of('requestTrace').filter((r) => r.state === 'hit').length, 1);
    const until = of('ui').find((e) => e.step === 'thumb-3').actionId;
    assert(
      server.every(
        (e) => e.actionId >= until || !/(\/s\/|\/full\/)/.test(e.url),
      ),
    );
    assert.deepEqual(
      server
        .filter((e) => e.url.includes('/full/'))
        .map((e) => new URL(e.url).pathname),
      ['/full/102-4.png'],
    );
  }
  const elapsed = of('ui').map((e) => ({
    step: e.step,
    us: e.at - of('command').find((c) => c.actionId === e.actionId).at,
  }));
  assert(elapsed.every((x) => Number.isFinite(x.us) && x.us >= 0));
  return {
    id,
    bootUs: only('httpBoot').elapsedUs,
    requests: starts.length,
    http: docs.length,
    [transport]: sent.length,
    server: server.length,
    parses: of('parse').length,
    parseUs: sum(of('parseTime'), 'parseUs'),
    batches: of('sent').length,
    bytes: sum(of('sent'), 'bytes'),
    rss: stats.rss,
    peak: stats.peak,
    elapsed,
  };
}
function round(dir, prefix, transport) {
  const source = (id) => read(path.join(dir, prefix + id + '.jsonl'));
  return {
    checks: special(source('checks'), transport),
    scenarios: cases.map((id) => http(source(id), id, transport)),
    operations: auditRun(dir, prefix),
  };
}
function series(values) {
  const s = values.toSorted((a, b) => a - b);
  assert(s.length === 5 && s.every((x) => Number.isFinite(x)));
  return { min: s[0], median: s[2], max: s[4] };
}
export function audit4(out, profile) {
  const log = fs.readFileSync(path.join(out, 'tests.log'), 'utf8');
  for (const name of [
    'url_host_only',
    'protected_cookies_and_installation_partition',
    'route_guards',
    'mirror_rotation',
    'persistent_storage',
    'restart_process',
    'tls_and_expiry',
  ])
    assert(log.includes('installation::tests::' + name + ' ... ok'), name);
  assert.match(log, /0 failed; 0 ignored/);
  const env = JSON.parse(fs.readFileSync(path.join(out, 'environment.json')));
  for (const k of ['flutter', 'rust', 'device', 'system', 'arch', 'node'])
    assert(env[k]);
  const transport = env.imageTransport ?? 'dio';
  assert(['dio', 'reqwest'].includes(transport));
  const result = {
    mode: profile ? 'profile' : 'debug',
    env,
    debug: round(path.join(out, 'debug'), '', transport),
  };
  if (profile) {
    const dir = path.join(out, 'profile');
    result.warmup = round(dir, '0-', transport);
    result.runs = [1, 2, 3, 4, 5].map((n) => round(dir, n + '-', transport));
    result.medians = cases.map((id, i) => {
      const group = result.runs.map((r) => r.scenarios[i]);
      return {
        id,
        ...Object.fromEntries(
          [
            'bootUs',
            'requests',
            'http',
            transport,
            'server',
            'parses',
            'parseUs',
            'batches',
            'bytes',
            'rss',
            'peak',
          ].map((k) => [k, series(group.map((row) => row[k]))]),
        ),
        elapsed: group[0].elapsed.map(({ step }, j) => ({
          step,
          us: series(group.map((row) => row.elapsed[j].us)),
        })),
      };
    });
    result.screenshots = {};
    for (const shot of [
      'initial',
      '2.1',
      '2.2',
      'preview',
      '2.3',
      '2.4-first',
      '2.4-cancel',
      '2.4-held',
      'before-error',
      '2.5',
      '2.6-append',
      '2.6-favorite',
      '2.6-comments',
    ]) {
      const bytes = fs.readFileSync(path.join(dir, shot + '.png'));
      assert(
        bytes.length > 1000 &&
          bytes.subarray(0, 8).toString('hex') === '89504e470d0a1a0a',
      );
      result.screenshots[shot] = digest(bytes);
    }
  }
  result.files = {};
  for (const name of fs.readdirSync(out, { recursive: true }).sort()) {
    if (name !== 'summary.json' && /\.(jsonl|log|json|png)$/.test(name))
      result.files[name] = digest(fs.readFileSync(path.join(out, name)));
  }
  return result;
}
