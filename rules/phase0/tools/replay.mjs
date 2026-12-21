import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { root } from './cli.mjs';

const repo = path.resolve(root, '../..');
function run(bin, args, options = {}) {
  const r = spawnSync(bin, args, {
    cwd: repo,
    encoding: 'utf8',
    stdio: 'inherit',
    ...options,
  });
  if (r.error) throw r.error;
  if (r.status !== 0) {
    if (r.stdout) console.error(r.stdout.slice(-2000));
    if (r.stderr) console.error(r.stderr.slice(-1500));
    throw Error(bin + ' failed ' + r.status);
  }
  return r.stdout;
}
const capture = (bin, args) => run(bin, args, { stdio: 'pipe' }).trim();
export function replay(
  out,
  desktop,
  http = false,
  front = false,
  phase6 = false,
) {
  const debug = path.join(out, 'debug'),
    profile = path.join(out, 'profile');
  fs.mkdirSync(debug);
  console.log((http ? 'PHASE4_OUTPUT=' : 'PHASE2_OUTPUT=') + out);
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
    '--dart-define=CATWEB_HTTP=' + http,
    'test/integration/phase2_test.dart',
  ]);
  if (front)
    run('flutter', [
      'test',
      '--no-pub',
      '--reporter=expanded',
      '--dart-define=CATWEB_TEST_RUST_LIBRARY=' + lib,
      '--dart-define=PHASE5_DIR=' + debug,
      'test/integration/phase5_test.dart',
    ]);
  if (phase6) {
    const flags = [
      'test',
      '--no-pub',
      '--reporter=expanded',
      '--dart-define=CATWEB_TEST_RUST_LIBRARY=' + lib,
    ];
    run('flutter', [
      ...flags,
      '--dart-define=PHASE6_DIR=' + debug,
      'test/integration/phase6_test.dart',
    ]);
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'catweb-restart-'));
    const rows = [false, true].map((recover) => {
      const log = run(
        'flutter',
        [
          ...flags,
          '--dart-define=PHASE6_RESTART=' + root,
          '--dart-define=RECOVER=' + recover,
          'test/integration/phase6_restart_test.dart',
        ],
        { stdio: 'pipe', timeout: 90000 },
      );
      assert(log.includes('All tests passed!'));
      return /^RESTART_RESULT=(.+)$/m.exec(log)[1];
    });
    fs.writeFileSync(path.join(debug, 'restart.jsonl'), rows.join('\n'));
    fs.rmSync(root, { recursive: true });
  }
  fs.writeFileSync(
    path.join(out, 'environment.json'),
    JSON.stringify(
      {
        ...(http ? { imageTransport: 'reqwest' } : {}),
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
  if (desktop) {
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
      {
        stdio: ['ignore', 'pipe', 'inherit'],
        timeout: 480000,
        env: {
          ...process.env,
          CATWEB_PHASE6: phase6 ? '1' : '0',
          CATWEB_HTTP: http ? '1' : '0',
          CATWEB_FRONT: front ? '1' : '0',
        },
      },
    );
    assert(log.includes('PHASE2_OK'));
    const dir = /^PHASE2_DIR=(.+)$/m.exec(log)[1];
    fs.mkdirSync(profile);
    if (phase6) {
      let restart = 'start';
      const rows = [0, 1].map(() => {
        const log = run(
          'build/macos/Build/Products/Profile/catweb.app/Contents/MacOS/catweb',
          [],
          {
            stdio: ['ignore', 'pipe', 'inherit'],
            timeout: 90000,
            env: { ...process.env, CATWEB_RESTART: restart },
          },
        );
        restart = /^PHASE2_DIR=(.+)$/m.exec(log)[1];
        return /^RESTART_RESULT=(.+)$/m.exec(log)[1];
      });
      fs.writeFileSync(path.join(profile, 'restart.jsonl'), rows.join('\n'));
    }
    for (const name of fs.readdirSync(dir))
      if (/^[\w.-]+\.(png|jsonl|json)$/.test(name))
        fs.copyFileSync(path.join(dir, name), path.join(profile, name));
  }
}
