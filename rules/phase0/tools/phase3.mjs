import path from 'node:path';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { root } from './cli.mjs';
import { pressure } from './pressure.mjs';
import { benchmark } from './desktop.mjs';

const repo = path.resolve(root, '../..');
const profile = process.argv.includes('--profile');
const audit = process.argv.includes('--audit');
if (!audit) fs.mkdirSync(path.join(root, 'dist'), { recursive: true });
const out = audit
  ? path.resolve(process.argv.at(-1))
  : fs.mkdtempSync(path.join(root, 'dist/phase3-'));
function run(bin, args) {
  const r = spawnSync(bin, args, {
    cwd: repo,
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'inherit'],
    maxBuffer: 16 * 1024 * 1024,
  });
  process.stdout.write(r.stdout ?? '');
  if (r.error) throw r.error;
  assert.equal(r.status, 0, bin);
  return r.stdout;
}
if (!audit) {
  console.log('PHASE3_OUTPUT=' + out);
  const phase2 = run(process.execPath, [
    'rules/phase0/tools/phase2.mjs',
    ...(profile ? ['--profile'] : []),
  ]);
  const evidence = /^PHASE2_OUTPUT=(.+)$/m.exec(phase2)[1];
  const after = path.join(out, 'after');
  fs.renameSync(evidence, after);
  const lib = path.join(repo, 'rust/target/debug/librust_lib_catweb.dylib');
  fs.accessSync(lib);
  const flutter = run('flutter', [
    'test',
    '--no-pub',
    '--reporter=expanded',
    '--dart-define=CATWEB_TEST_RUST_LIBRARY=' + lib,
    '--dart-define=PHASE3_DIR=' + after,
    'test/integration/phase3_test.dart',
  ]);
  const rust = run('cargo', [
    'test',
    '--locked',
    '--manifest-path',
    'rust/Cargo.toml',
    '--lib',
    'js_runtime::',
  ]);
  assert.match(flutter, /\+6: All tests passed!/);
  assert.match(rust, /3 passed; 0 failed; 0 ignored/);
  fs.writeFileSync(path.join(after, 'tests.log'), flutter + rust);
  await pressure(after);
  if (profile) {
    const baseline = path.join(root, 'validation/phase3/before');
    if (fs.existsSync(baseline)) {
      fs.cpSync(baseline, path.join(out, 'before'), { recursive: true });
    } else {
      console.log('未找到本地历史基线，本轮仅测量当前版本。');
    }
    await benchmark(path.join(after, 'bench'));
  }
}
const { auditPhase3 } = await import('./audit3.mjs');
const summary = path.join(out, 'summary.json');
const saved = audit ? JSON.parse(fs.readFileSync(summary)) : null;
const result = auditPhase3(out, audit ? saved.profile : profile);
if (audit) assert.deepEqual(saved, result);
else fs.writeFileSync(summary, JSON.stringify(result, null, 2) + '\n');
console.log('Verified ' + out);
