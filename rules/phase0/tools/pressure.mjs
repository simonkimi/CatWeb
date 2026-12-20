import { spawn, spawnSync, execFileSync } from 'node:child_process';
import assert from 'node:assert/strict';
import path from 'node:path';
import fs from 'node:fs';
import { root } from './cli.mjs';
export const probes = [
  'loop',
  'nested',
  'recursion',
  'mutual',
  'stack',
  'promise',
  'chain',
  'cancel',
  'close',
  'sync',
  'dom',
  'memory',
];
export async function pressure(dir) {
  const lines = execFileSync(
    'cargo',
    [
      'test',
      '--locked',
      '--manifest-path',
      'rust/Cargo.toml',
      '--lib',
      '--no-run',
      '--message-format=json',
    ],
    {
      cwd: path.resolve(root, '../..'),
      encoding: 'utf8',
      maxBuffer: 32 * 1024 * 1024,
    },
  )
    .trim()
    .split('\n');
  const bin = lines
    .map((s) => JSON.parse(s))
    .find(
      (v) => v.executable && v.target?.name === 'rust_lib_catweb',
    )?.executable;
  assert(bin, 'missing runtime test binary');
  const results = [];
  for (const name of probes) {
    const child = spawn(
      bin,
      ['--exact', 'js_runtime::tests::isolated_probe', '--nocapture'],
      {
        env: { ...process.env, CATWEB_PROBE: name, RUST_MIN_STACK: '16777216' },
        stdio: ['ignore', 'pipe', 'inherit'],
        timeout: 30000,
        killSignal: 'SIGKILL',
      },
    );
    let log = '',
      peak = 0;
    child.stdout.on('data', (d) => (log += d));
    const guard = setInterval(() => {
      const m = spawnSync('ps', ['-o', 'rss=', '-p', String(child.pid)], {
        encoding: 'utf8',
      });
      if (m.status === 0) peak = Math.max(peak, Number(m.stdout.trim()) * 1024);
      if (peak > 512 * 1024 * 1024) child.kill('SIGKILL');
    }, 25);
    const status = await new Promise((resolve, reject) => {
      child.on('error', reject);
      child.on('close', resolve);
    }).finally(() => clearInterval(guard));
    assert.equal(status, 0, name + ' failed or interrupted by watchdog ' + log);
    const row = JSON.parse(/^PROBE (.*)$/m.exec(log)?.[1] ?? 'null');
    assert.equal(row?.name, name);
    row.samplePeak = Math.max(peak, ...row.rss);
    results.push(row);
    console.log(
      name,
      row.elapsedUs,
      'µs',
      row.error?.split('\n')[0] ?? 'completed',
    );
  }
  fs.writeFileSync(
    path.join(dir, 'pressure.jsonl'),
    results.map((r) => JSON.stringify(r)).join('\n') + '\n',
  );
}
