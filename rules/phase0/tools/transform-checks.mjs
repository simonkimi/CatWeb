import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';
import os from 'node:os';
import { transformEntries } from './transforms.mjs';

export async function checkTransformBuild() {
  const dir = await fs.mkdtemp(path.join(os.tmpdir(), 'catweb-transform-'));
  try {
    const file = path.join(dir, 'test.ts');
    const header = "import {defineImageTransform} from 'catweb';";
    const valid = "export const first=defineImageTransform('fixed',()=>null)";
    const build = async (source) => {
      await fs.writeFile(file, header + source);
      return transformEntries(dir, [file]);
    };
    const entry = (await build(valid)).fixed;
    assert(
      entry.includes('sourceMappingURL=') && entry.includes('entry.transform'),
    );
    await assert.rejects(
      build(
        valid + ";export const second=defineImageTransform('fixed',()=>null)",
      ),
      /重复/,
    );
    await assert.rejects(build(valid.replace("'fixed'", 'String(42)')), /无效/);
    await assert.rejects(
      build("import {http} from 'catweb';" + valid),
      /宿主接口/,
    );
    await fs.writeFile(path.join(dir, 'posts.reader.ts'), 'export const x=1');
    await assert.rejects(
      build(
        "import {x} from './posts.reader';" + valid.replace('=>null', '=>x'),
      ),
      /依赖页面/,
    );
    return ['entry', 'duplicate', 'dynamic', 'http', 'page'];
  } finally {
    await fs.rm(dir, { recursive: true, force: true });
  }
}
