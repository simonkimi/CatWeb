import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
const names =
  'shared detach pinned disk quality cancel html expired missing-transform released context-copy empty-page no-transfer eh.open eh.file eh.paused failed-address reuse-files eh.complete scan-addresses eh.offline eh.deleted safebooru.open three-pages position reader-fourth list-unchanged safebooru.file switch-site safebooru.paused safebooru.complete scan-query safebooru.offline safebooru.deleted jm.open ranking redirect single comments chapter jm.file transformed jm.paused jm.complete scan-chapter jm.offline jm.deleted'.split(
    ' ',
  );
export function audit6(out, profile) {
  assert.deepEqual(
    JSON.parse(fs.readFileSync(path.join(out, 'transform-build.json'))),
    ['entry', 'duplicate', 'dynamic', 'http', 'page'],
  );
  const tests = fs.readFileSync(path.join(out, 'tests.log'), 'utf8');
  for (const name of [
    'codecs_and_uneven_bands',
    'no_op_and_animation_bypass',
    'unsafe_or_invalid_plans_fail_before_copying',
  ])
    assert(tests.includes('::' + name + ' ... ok'));
  const read = (file) =>
    fs
      .readFileSync(path.join(out, file), 'utf8')
      .trim()
      .split('\n')
      .map(JSON.parse);
  function check(file) {
    const rows = read(file);
    const checks = rows.filter((e) => e.type === 'check').map((e) => e.name);
    assert.deepEqual(checks, names);
    const [pixels] = rows.filter((e) => e.type === 'pixels');
    assert.match(pixels.original, /^[a-f0-9]{64}$/);
    assert.notEqual(pixels.original, pixels.input);
    assert.equal(pixels.original, pixels.restored);
    const tasks = rows.filter((e) => e.type === 'task');
    assert.deepEqual(
      tasks.map((t) => t.completed),
      [5, 152, 3],
    );
    for (const t of tasks) {
      assert.equal(t.status, 'complete');
      assert(t.bytes > 0 && t.total === t.completed);
      assert.deepEqual(t.hooks, ['load', 'dispose']);
    }
    const bytes = rows.filter((e) => e.type === 'imageBytes');
    assert.equal(bytes.length, 3);
    for (const b of bytes)
      assert(b.file && b.bridgeBytes === 0 && b.source === 'reqwest');
    if (file.startsWith('profile/')) {
      const frames = rows.filter((e) => e.type === 'render');
      assert.deepEqual(
        frames.map((f) => f.site),
        ['eh', 'safebooru', 'jm'],
      );
      assert.deepEqual(
        frames.map((f) => f.sha256),
        bytes.map((b) => b.sha256),
      );
      for (const { site } of frames)
        assert(
          fs.statSync(path.join(out, 'profile', 'offline-' + site + '.png'))
            .size > 1000,
        );
    }
    const server = rows.filter((e) => e.type === 'server');
    assert.deepEqual(
      server
        .filter((e) => e.site === 'safebooru' && e.pid != null)
        .map((e) => e.pid),
      ['0', '0', '1', '2', '3', '0', '1', '2', '3'],
    );
    assert.equal(server.filter((e) => e.path === '/original/120').length, 1);
    assert.equal(server.filter((e) => e.path === '/img/102-1.png').length, 1);
    assert.equal(
      server.filter((e) => e.path === '/media/photos/230003/a.png').length,
      1,
    );
    assert.deepEqual(
      server.filter((r) => r.path === '/img/102-3.png').map((r) => r.status),
      [410, 200],
    );
    assert.equal(
      server.filter((r) => r.site === 'eh' && r.path.startsWith('/s/')).length,
      11,
    );
    const paths = new Set(
      server.filter((r) => r.site === 'safebooru').map((r) => r.path),
    );
    for (let i = 1; i <= 152; i++) assert(paths.has('/original/' + i));
    for (const name of ['a', 'b', 'c'])
      assert(
        server.some(
          (r) =>
            r.site === 'jm' &&
            r.path === '/media/photos/230003/' + name + '.png',
        ),
      );
    assert(tasks.every((t) => t.elapsedUs > 0 && !t.source));
    return { tasks, checks, requests: server.length };
  }
  function restart(dir) {
    const [a, b] = read(dir + '/restart.jsonl');
    assert(
      a.blocked &&
        a.completed === 1 &&
        b.completed === 2 &&
        b.interrupted === 'failed' &&
        a.pid !== b.pid,
    );
    assert.deepEqual(b.requests, ['/cookie', 'mirror/two', '/two']);
    return [a, b];
  }
  return {
    debug: check('debug/offline.jsonl'),
    restart: restart('debug'),
    ...(profile
      ? {
          profile: Array.from({ length: 6 }, (_, i) =>
            check('profile/' + i + '-offline.jsonl'),
          ),
          desktopRestart: restart('profile'),
        }
      : {}),
  };
}
