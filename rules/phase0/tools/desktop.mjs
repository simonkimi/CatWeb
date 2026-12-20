import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import { root } from './cli.mjs';

export async function benchmark(out) {
  const bin = path.resolve(
    root,
    '../../build/macos/Build/Products/Profile/catweb.app/Contents/MacOS/catweb',
  );
  fs.mkdirSync(out, { recursive: true });
  for (let i = 0; i <= 5; i++) {
    console.log('macOS Profile', i);
    const start = process.hrtime.bigint();
    const proc = spawn(bin, [], {
      env: { ...process.env, CATWEB_BENCH: '1' },
      stdio: ['ignore', 'pipe', 'inherit'],
      timeout: 180000,
    });
    const exit = new Promise((resolve, reject) => {
      proc.on('error', reject);
      proc.on('close', resolve);
    });
    const lines = createInterface({ input: proc.stdout });
    const rows = [];
    let ok = false;
    for await (const line of lines) {
      if (line.startsWith('SAMPLE ')) {
        const row = JSON.parse(line.substring(7));
        if (row.name === 'small.open')
          row.coldUs = Number((process.hrtime.bigint() - start) / 1000n);
        if (
          ['small.open', 'long.open', 'cycles.gc', 'repeat.gc'].includes(
            row.name,
          )
        )
          console.log(row);
        rows.push(row);
      }
      if (line === 'PHASE3_OK') ok = true;
    }
    assert.equal(await exit, 0);
    assert(ok);
    fs.writeFileSync(
      path.join(out, i + '.jsonl'),
      rows.map((r) => JSON.stringify(r)).join('\n') + '\n',
    );
  }
}
