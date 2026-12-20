import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { root } from './cli.mjs';
import { auditRun } from './audit.mjs';

const repo = path.resolve(root, '../..');
const verifyOnly = process.argv.includes('--audit');
const desktop = process.argv.includes('--profile');
if (!verifyOnly) fs.mkdirSync(path.join(root, 'dist'), { recursive: true });
const out = verifyOnly
  ? path.resolve(process.argv.at(-1))
  : fs.mkdtempSync(path.join(root, 'dist/phase2-'));
function run(bin, args, options = {}) {
  const r = spawnSync(bin, args, {
    cwd: repo,
    encoding: 'utf8',
    stdio: 'inherit',
    ...options,
  });
  if (r.error) throw r.error;
  if (r.status !== 0) {
    if (r.stderr) console.error(r.stderr.slice(-1500));
    throw Error(bin + ' failed ' + r.status);
  }
  return r.stdout;
}
const capture = (bin, args) => run(bin, args, { stdio: 'pipe' }).trim();
const debug = path.join(out, 'debug'),
  profile = path.join(out, 'profile');
if (!verifyOnly) {
  fs.mkdirSync(debug);
  console.log('PHASE2_OUTPUT=' + out);
  run(process.execPath, ['tools/phase1.mjs'], { cwd: root });
  run('cargo', [
    'build',
    '--manifest-path',
    'rust/Cargo.toml',
    '--lib',
    '--locked',
  ]);
  const lib = path.join(
    repo,
    'rust/target/debug/librust_lib_catweb.' +
      (os.platform() === 'darwin' ? 'dylib' : 'so'),
  );
  fs.accessSync(lib);
  run('flutter', [
    'test',
    '--no-pub',
    '--reporter=expanded',
    '--dart-define=CATWEB_TEST_RUST_LIBRARY=' + lib,
    '--dart-define=PHASE2_DIR=' + debug,
    'test/integration/phase2_test.dart',
  ]);
  fs.writeFileSync(
    path.join(out, 'environment.json'),
    JSON.stringify(
      {
        device: os.cpus()[0].model,
        arch: os.arch(),
        system: os.version(),
        flutter: capture('flutter', ['--version']),
        rust: capture('rustc', ['--version']),
        node: process.version,
      },
      null,
      2,
    ),
  );
}
const data = { debug: auditRun(debug) };
if (desktop && !verifyOnly) {
  assert.equal(os.platform(), 'darwin');
  const env = { ...process.env };
  if (os.arch() === 'arm64') {
    env.XCODE_XCCONFIG_FILE = path.join(out, 'arm64.xcconfig');
    fs.writeFileSync(
      env.XCODE_XCCONFIG_FILE,
      'ARCHS = arm64\nEXCLUDED_ARCHS = x86_64\nONLY_ACTIVE_ARCH = YES\n',
    );
  }
  run(
    'flutter',
    [
      'build',
      'macos',
      '--profile',
      '--no-pub',
      '-t',
      'rules/phase0/dist/phase1/profile.dart',
    ],
    { env },
  );
  const log = run(
    'build/macos/Build/Products/Profile/catweb.app/Contents/MacOS/catweb',
    [],
    { stdio: ['ignore', 'pipe', 'inherit'], timeout: 300000 },
  );
  assert(log.includes('PHASE2_OK'));
  const dir = /^PHASE2_DIR=(.+)$/m.exec(log)[1];
  fs.mkdirSync(profile);
  for (const name of fs.readdirSync(dir))
    if (/^[\w.-]+\.(png|jsonl)$/.test(name))
      fs.copyFileSync(path.join(dir, name), path.join(profile, name));
}
if (desktop || (verifyOnly && fs.existsSync(profile))) {
  for (let n = 0; n <= 3; n++) data['profile' + n] = auditRun(profile, n + '-');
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
  ]) {
    assert(fs.statSync(path.join(profile, shot + '.png')).size > 1000);
  }
}
function series(values) {
  const s = values.toSorted((a, b) => a - b);
  return { median: s[1], min: s[0], max: s[2] };
}
if (data.profile1)
  data.profile = data.profile1.map((row, i) => {
    const rows = [data.profile1[i], data.profile2[i], data.profile3[i]];
    for (const r of rows)
      for (const field of [
        'id',
        'actionId',
        'step',
        'requests',
        'reads',
        'hits',
        'parses',
        'batches',
        'duplicates',
      ])
        assert.equal(r[field], row[field]);
    return {
      ...row,
      bytes: series(rows.map((r) => r.bytes)),
      serializationUs: series(rows.map((r) => r.serializationUs)),
    };
  });
fs.writeFileSync(path.join(out, 'summary.json'), JSON.stringify(data, null, 2));
const fmt = (x) =>
  typeof x === 'number' ? x : x.median + ' (' + x.min + '–' + x.max + ')';
const lines = [
  '# EH 逐操作测量',
  '',
  'Profile 为三轮中位数（最小–最大）。请求列依次为逻辑请求、底层读取、命中、解析。每次更新计入实际发送操作，序列化计入生成操作。字段和暂停请求见 [JSON](summary.json)。',
];
for (const mode of ['debug', 'profile'])
  if (data[mode]) {
    lines.push(
      '',
      '## ' + mode,
      '',
      '|场景|序号|操作|请求 / 读取 / 命中 / 解析|批次|字节|JS µs|旧条目|',
      '|---|---:|---|---|---:|---:|---:|---:|',
    );
    for (const r of data[mode])
      lines.push(
        '|' +
          [
            r.id,
            r.actionId,
            r.step,
            [r.requests, r.reads, r.hits, r.parses].join(' / '),
            r.batches,
            fmt(r.bytes),
            fmt(r.serializationUs),
            r.duplicates,
          ].join('|') +
          '|',
      );
  }
fs.writeFileSync(path.join(out, 'operations.md'), lines.join('\n') + '\n');
console.log('Verified ' + out);
