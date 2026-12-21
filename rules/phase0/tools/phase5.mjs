import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { replay } from './replay.mjs';
import { audit4 } from './audit4.mjs';
import { cases } from './audit.mjs';
import { checkTransformBuild } from './transform-checks.mjs';
import { audit6 } from './audit6.mjs';
const phase6 = process.argv.includes('--phase6');
const audit = process.argv.includes('--audit');
if (!audit) fs.mkdirSync('dist', { recursive: true });
const out = audit
  ? path.resolve(process.argv.at(-1))
  : fs.mkdtempSync(path.resolve(phase6 ? 'dist/phase6-' : 'dist/phase5-'));
const file = path.join(out, 'summary.json');
const prior = audit ? JSON.parse(fs.readFileSync(file)) : null;
const profile = audit
  ? prior.mode === 'profile'
  : process.argv.includes('--profile');
console.log((phase6 ? 'PHASE6_OUTPUT=' : 'PHASE5_OUTPUT=') + out);
if (!audit) {
  if (phase6)
    fs.writeFileSync(
      path.join(out, 'transform-build.json'),
      JSON.stringify(await checkTransformBuild()),
    );
  const log = execFileSync(
    'cargo',
    ['test', '--locked', '--manifest-path', '../../rust/Cargo.toml', '--lib'],
    { encoding: 'utf8' },
  );
  fs.writeFileSync(path.join(out, 'tests.log'), log);
  replay(out, profile, true, true, phase6);
  for (const name of ['eh', 'full']) {
    const bundle = fs.readFileSync('dist/phase1/' + name + '.site.js', 'utf8');
    assert(
      bundle.includes('sites/eh/album.gallery.ts') &&
        bundle.includes('/gallerypopups.php'),
    );
    assert.equal(bundle.includes('PHASE2_AFTER_COMMENTS'), name === 'eh');
    if (name === 'full')
      assert(!/fixture\.invalid|prototype\/comments|收藏首项/.test(bundle));
  }
}
const result = audit4(out, profile);
result.widget = JSON.parse(
  fs.readFileSync(path.join(out, 'debug/widget.json')),
);
assert.deepEqual(result.widget, {
  favoriteIndex: 0,
  readerIndex: 2,
  translateTags: false,
  stack: 1,
});
const expected =
  'entries entry-1 entry-2 entry-3 entry-0 lock cancel zero same move missing-note remove write-failure hide translated badge suggest uploader similar settings home-retry untranslated logged-out login-reload after delayed empty order splice copy delete jump prev-failed previous replace no-entry forbidden stack confirm fifo dismiss cursor quality chapter failure first-success permission prompt-empty'.split(
    ' ',
  );
function pageFields(rows, name) {
  return rows
    .filter((e) => e.type === 'wire')
    .flatMap((e) => JSON.parse(e.raw).changes)
    .filter((c) => c.type === 'pageFields' && Object.hasOwn(c.fields, name))
    .map((c) => c.fields[name]);
}
function check(dir, prefix) {
  const rows = fs
    .readFileSync(path.join(out, dir, prefix + 'front.jsonl'), 'utf8')
    .trim()
    .split('\n')
    .map(JSON.parse);
  const checks = rows.filter((e) => e.type === 'check');
  assert.deepEqual(
    checks.map((e) => e.id),
    expected,
  );
  const writes = rows.filter(
    (e) =>
      e.type === 'server' &&
      e.method === 'POST' &&
      e.path === '/gallerypopups.php',
  );
  assert.deepEqual(
    writes.map((e) => e.status),
    [200, 200, 200, 503],
  );
  assert.equal(writes[1].preserved, true);
  assert.equal(rows.filter((e) => e.type === 'dialog').length, 8);
  for (const e of rows.filter((e) => e.type === 'wire')) {
    assert.equal(Buffer.byteLength(e.raw), e.bytes);
    assert(JSON.parse(e.raw).changes.length);
  }
  assert.deepEqual(pageFields(rows, 'favoriteIndex'), [-1, 0, 2, -1, -1]);
  assert.deepEqual(
    pageFields(rows, 'badges').map((tags) => [tags[0].text, tags[0].display]),
    [
      ['chinese', '中文'],
      ['chinese', undefined],
    ],
  );
  assert(
    rows.some(
      (e) => e.type === 'server' && e.keyword === 'language:"chinese$"',
    ),
  );
  for (const id of cases) {
    const records = fs.readFileSync(
      path.join(out, dir, prefix + id + '.jsonl'),
      'utf8',
    );
    assert(
      records.includes('sites/eh/favorites.list.ts') &&
        !records.includes('eh-prototype'),
    );
  }
  return { checks, writes };
}
result.front = [check('debug', '')];
if (profile)
  for (let i = 0; i <= 5; i++) result.front.push(check('profile', i + '-'));
if (profile) {
  assert(
    fs.statSync(path.join(out, 'profile/favorite-dialog.png')).size > 1000,
  );
  for (let n = 0; n <= 5; n++) {
    const rows = fs
      .readFileSync(path.join(out, 'profile', n + '-favorite.jsonl'), 'utf8')
      .trim()
      .split('\n')
      .map(JSON.parse);
    assert.equal(
      rows.filter((e) => e.type === 'server' && e.method === 'POST').length,
      1,
    );
    assert.deepEqual(pageFields(rows, 'favoriteIndex'), [-1, 0]);
    assert(rows.some((e) => e.type === 'ui' && e.step === 'choose-zero'));
    assert(rows.some((e) => e.type === 'dialog' && e.kind === 'select'));
  }
}
if (phase6) {
  assert.equal(result.env.imageTransport, 'reqwest');
  result.offline = audit6(out, profile);
}
if (audit) assert.deepEqual(result, prior);
else fs.writeFileSync(file, JSON.stringify(result, null, 2) + '\n');
console.log('Verified ' + out);
