import { generate, check, bundle, root, pagePlugin } from './cli.mjs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { build } from 'esbuild';
import { deflateSync, crc32 } from 'node:zlib';
import { spawnSync } from 'node:child_process';

await generate();
await check();
const dir = 'dist/phase1';
await bundle('eh', dir + '/eh', true);
await bundle('eh', dir + '/full');
for (const name of ['jm', 'safebooru']) await bundle(name, dir + '/' + name);
await build({
  entryPoints: ['runtime/index.js'],
  outfile: dir + '/catweb.runtime.js',
  format: 'iife',
  globalName: 'CatRuntime',
  banner: { js: '(()=>{' },
  footer: { js: 'return CatRuntime.default;})();' },
  bundle: true,
  platform: 'browser',
  define: { 'process.env.NODE_ENV': '"production"' },
  target: 'es2022',
  sourcemap: true,
});
const folder = path.resolve(root, '../../test/fixtures/js_runtime/eh');
const routes = JSON.parse(
  await fs.readFile(path.join(folder, 'routes.json'), 'utf8'),
);
const fixtures = {};
for (const [url, file] of Object.entries(routes))
  fixtures[url] = await fs.readFile(path.join(folder, file), 'utf8');
await fs.writeFile(dir + '/fixtures.json', JSON.stringify(fixtures));

// Deterministic local RGB cards. The sprite contains two side-by-side tiles.
function u32(n) {
  const b = Buffer.alloc(4);
  b.writeUInt32BE(n);
  return b;
}
function chunk(tag, data) {
  const bytes = Buffer.concat([Buffer.from(tag), data]);
  return Buffer.concat([u32(data.length), bytes, u32(crc32(bytes))]);
}
function png(seed, sprite, scramble = false) {
  const w = sprite ? 240 : 120,
    h = 160,
    stride = 1 + w * 3;
  const raw = Buffer.alloc(stride * h);
  for (let y = 0; y < h; y++)
    for (let x = 0; x < w; x++) {
      // JM's sample chapter uses ten equal strips. Write source rows in
      // reverse strip order, retaining row order inside each strip.
      const dest = scramble ? (9 - Math.floor(y / 16)) * 16 + (y % 16) : y;
      const i = dest * stride + 1 + x * 3,
        tile = seed + Math.floor(x / 120);
      const light =
        ((x % 120) - 38) ** 2 + (y - 52) ** 2 < 440 ||
        (y > 124 && y < 134 && x % 120 < ((tile % 7) + 1) * 14);
      for (let c = 0; c < 3; c++)
        raw[i + c] = light
          ? 246
          : 35 +
            ((tile * (c + 3) * 37 +
              c * 59 +
              (y > 90 + Math.sin(x / 22) * 10 ? 36 : 0)) %
              160);
    }
  return Buffer.concat([
    Buffer.from('89504e470d0a1a0a', 'hex'),
    chunk(
      'IHDR',
      Buffer.concat([u32(w), u32(h), Buffer.from([8, 2, 0, 0, 0])]),
    ),
    chunk('IDAT', deflateSync(raw)),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}
const images = {};
for (const match of Object.values(fixtures)
  .join('')
  .matchAll(/\/img\/[\w-]+\.png/g)) {
  const key = 'https://fixture.invalid' + match[0];
  if (!images[key])
    images[key] = png(
      Object.keys(images).length + 1,
      key.endsWith('sprite.png'),
    ).toString('base64');
}
images['https://fixture.invalid/jm-scrambled.png'] = png(
  1,
  false,
  true,
).toString('base64');
await fs.writeFile(dir + '/images.json', JSON.stringify(images));
// Exercise the real JM and Safebooru parsers against local, sanitized responses.
await build({
  stdin: {
    contents:
      "export { parsePosts } from './sites/safebooru/posts';export { parseListing } from './sites/jm/api';export { parseItems } from './sites/eh/parser';",
    resolveDir: root,
    loader: 'ts',
  },
  bundle: true,
  format: 'iife',
  globalName: 'samples',
  outfile: dir + '/samples.js',
  plugins: [
    {
      name: 'enable-translation-sample',
      setup(build) {
        build.onLoad({ filter: /settings\.generated\.ts$/ }, () => ({
          contents: 'export const settings={translateTags:true}',
          loader: 'ts',
        }));
      },
    },
    pagePlugin,
  ],
  target: 'es2022',
});
const sampleArg = (await fs.readFile(dir + '/samples.js')).toString('base64');
const parts = await Promise.all(
  ['catweb.runtime.js', 'eh.site.js', 'fixtures.json', 'images.json'].map((f) =>
    fs.readFile(dir + '/' + f),
  ),
);
const additional = (
  await Promise.all(
    ['safebooru', 'jm'].map(
      async (name) =>
        ",utf8.decode(base64Decode('" +
        (await fs.readFile(dir + '/' + name + '.site.js')).toString('base64') +
        "'))",
    ),
  )
).join('');
const args = parts
  .map((b) => "utf8.decode(base64Decode('" + b.toString('base64') + "'))")
  .join(',\n');
await fs.writeFile(
  dir + '/main.dart',
  "import 'dart:convert';\nimport 'package:catweb/ui/js_prototype/demo.dart';\nFuture<void> main() => launchDemo(" +
    args.replace(
      parts[1].toString('base64'),
      (await fs.readFile(dir + '/full.site.js')).toString('base64'),
    ) +
    additional +
    ');\n',
);
await fs.writeFile(
  dir + '/profile.dart',
  "import 'dart:convert';\nimport 'package:catweb/ui/js_prototype/acceptance.dart';\nFuture<void> main()=>runDesktop(" +
    args +
    ",utf8.decode(base64Decode('" +
    sampleArg +
    "')),utf8.decode(base64Decode('" +
    (await fs.readFile(dir + '/full.site.js')).toString('base64') +
    "'))" +
    additional +
    ');\n',
);
if (process.argv.includes('--verify')) {
  const repo = path.resolve(root, '../..');
  function verify(bin, args) {
    const r = spawnSync(bin, args, { cwd: repo, stdio: 'inherit' });
    if (r.error) throw r.error;
    if (r.status !== 0) process.exit(r.status ?? 1);
  }
  verify('cargo', [
    'build',
    '--locked',
    '--manifest-path',
    'rust/Cargo.toml',
    '--lib',
  ]);
  const lib = path.join(
    repo,
    'rust/target/debug/librust_lib_catweb.' +
      (process.platform === 'darwin' ? 'dylib' : 'so'),
  );
  await fs.access(lib);
  verify('flutter', [
    'test',
    '--no-pub',
    '--reporter=expanded',
    '--dart-define=CATWEB_TEST_RUST_LIBRARY=' + lib,
    'test/integration/js_runtime_ffi_test.dart',
  ]);
}
