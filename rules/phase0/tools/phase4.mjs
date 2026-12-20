import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { root } from './cli.mjs';
import { replay } from './replay.mjs';
const verifyOnly = process.argv.includes('--audit'),
  profile = process.argv.includes('--profile');
if (!verifyOnly) fs.mkdirSync('dist', { recursive: true });
const out = verifyOnly
  ? path.resolve(process.argv.at(-1))
  : fs.mkdtempSync(path.join(root, 'dist/phase4-'));
if (!verifyOnly) {
  const rust = execFileSync(
    'cargo',
    [
      'test',
      '--locked',
      '--manifest-path',
      '../../rust/Cargo.toml',
      '--lib',
      'installation::',
    ],
    { encoding: 'utf8' },
  );
  fs.writeFileSync(path.join(out, 'tests.log'), rust);
  replay(out, profile, true);
}
const { audit4 } = await import('./audit4.mjs');
const file = path.join(out, 'summary.json');
const saved = verifyOnly ? JSON.parse(fs.readFileSync(file)) : null;
const result = audit4(out, profile || saved?.mode === 'profile');
if (verifyOnly) assert.deepEqual(result, saved);
else fs.writeFileSync(file, JSON.stringify(result, null, 2) + '\n');
console.log('Verified ' + out);
