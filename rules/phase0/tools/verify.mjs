import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import sync from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { runInNewContext } from 'node:vm';
import ts from 'typescript';
import * as esbuild from 'esbuild';
import { TraceMap, originalPositionFor } from '@jridgewell/trace-mapping';
import { root, generate, check, bundle, parse, pageInfo, siteInfo } from './cli.mjs';

const evidence = { versions: { node: process.version, typescript: ts.version, esbuild: esbuild.version }, checks: [] };
function passed(name, details) { evidence.checks.push({ name, details }); console.log(`通过: ${name}`); }
await generate();
const program = await check();
passed('三站严格类型检查与导航反例', 'fixtures/navigation.ts 中每条 @ts-expect-error 均须命中；未命中会使验证失败');

// 证明原生 declaration emit 会保留实例，覆盖直接导出和局部变量导出。
const outputs = new Map();
const emission = ts.createProgram(program.getRootFileNames(), { ...program.getCompilerOptions(), noEmit: false, declaration: true, emitDeclarationOnly: true });
emission.emit(undefined, (file, text) => outputs.set(file, text));
for (const file of ['sites/eh/album.gallery.d.ts','sites/eh/gallery.reader.d.ts']) {
  const text = outputs.get(path.join(root, file));
  assert.match(text, /PageInstance/);
}
passed('原生声明生成不能自动隔离实例', '默认直接导出和局部变量默认导出均保留 PageInstance；需要额外公开类型投影');

const invalidType = "const count: number = 'wrong';";
const transpiled = ts.transpileModule(invalidType, { compilerOptions: { target: ts.ScriptTarget.ES2022 }, reportDiagnostics: true });
assert.equal(transpiled.diagnostics.length, 0);
const stripped = await esbuild.transform(invalidType, { loader: 'ts' });
assert.match(stripped.code, /wrong/);
await assert.rejects(() => esbuild.transform('await Promise.resolve();', { format: 'iife', target: 'es2022', logLevel: 'silent' }), /Top-level await/);
passed('IIFE 不支持普通模块顶层 await', '页面在 CLI 阶段定位拒绝；普通模块由 esbuild 拒绝；异步函数内 await 可保留');
passed('转译和打包不承担类型检查', 'transpileModule 和 esbuild 均接受 number=string；必须先运行完整 tsc/Compiler API 检查');

// CLI 的 AST 检查承担 TS 无法保证的页面结构和静态元数据约束。
const page = `import {defineGallery,defineParams} from 'catweb';\nconst params=defineParams<{id:string;token:string}>();\nexport default defineGallery({params,url:'/',parse:()=>({page:{}})});`;
for (const extra of ["export const leaked = 1;", "export function leaked() {}", "export { leaked } from './shared';", "export * from './shared';", "await Promise.resolve();"]) {
  assert.throws(() => pageInfo(parse('probe.gallery.ts', page + '\n' + extra)), /运行时导出|顶层 await/);
}
pageInfo(parse('probe.gallery.ts', page + '\nexport interface Named { id: string }\nexport type Alias = string;'));
const site = `import { defineMeta as declareMeta, defineSite } from 'catweb';\nconst meta = declareMeta({namespace:'test',id:'test',name:NAME,version:'1.0.0',api:1,connect:[]});\nexport default defineSite({meta});`;
for (const dynamic of ["'x' + 'y'", 'getName()', 'dynamicName', '`name${value}`', "({...obj}).name"]) {
  assert.throws(() => siteInfo(parse('site.ts', site.replace('NAME', dynamic))), /静态声明/);
}
const staticSite = site.replace('NAME', "'static'");
assert.equal(siteInfo(parse('site.ts', staticSite)).meta.name, 'static');
assert.equal(siteInfo(parse('site.ts', staticSite.replace('const meta', 'const info').replace('{meta}', '{meta: info}'))).meta.name, 'static');
for (const config of ['{}', '{meta: other}', "{meta: {...meta, name: getName()}}", '{meta, ...other}', "{meta, ['meta']: other}", '{meta, meta: other}']) {
  assert.throws(() => siteInfo(parse('site.ts', staticSite.replace('{meta}', config))), /defineSite.*meta/);
}
assert.throws(() => siteInfo(parse('site.ts', staticSite.replace('const meta', 'let meta'))), /顶层 const/);
assert.throws(() => siteInfo(parse('site.ts', staticSite.replace('export default defineSite({meta})', 'export default ((meta) => defineSite({meta}))(other)'))), /export default defineSite/);
passed('文件头与站点引用同一份元数据', '同名简写和显式绑定通过，拒绝替换、动态覆盖、遮蔽和可重新赋值的声明');
passed('静态元数据与页面结构', '动态计算、函数调用、标识符、模板插值、额外值导出和页面顶层 await 均在原文件位置拒绝；具名类型导出允许');

for (const name of ['eh','jm','safebooru']) {
  const result = await bundle(name);
  const jsFile = path.join(root, `dist/${name}.site.js`), js = await fs.readFile(jsFile, 'utf8');
  assert.equal(Object.keys(result.metafile.outputs).filter(f => f.endsWith('.js')).length, 1);
  assert.equal(Object.keys(result.metafile.inputs).filter(f => f.endsWith('.public.ts')).length, 0);
  const ast = parse(jsFile, js), registers = [], topLevelDefines = [];
  function visit(n, insideFunction = false) {
    if (ts.isCallExpression(n) && ts.isIdentifier(n.expression)) {
      if (n.expression.text === 'registerPage') registers.push(n);
      if (/^define(List|Gallery|Reader)$/.test(n.expression.text) && !insideFunction) topLevelDefines.push(n);
    }
    // IIFE 是包入口，不算页面 setup；registerPage 第二参单独判断。
    ts.forEachChild(n, c => visit(c, insideFunction || (ts.isArrowFunction(n) && registers.some(r => r.arguments[1] === n))));
  }
  visit(ast);
  assert.ok(registers.length >= 2);
  assert.equal(topLevelDefines.length, 0);
  const metaFile = await fs.readFile(path.join(root, `dist/${name}.meta.js`), 'utf8');
  assert.ok(js.startsWith(metaFile.trimEnd()));
  JSON.parse(metaFile.split('\n')[1].slice(3));
  passed(`${name} 单文件构建`, { bytes: Buffer.byteLength(js), pageSetups: registers.length, sharedModules: Object.keys(result.metafile.inputs).filter(f => /parser\.ts$|api\.ts$|posts\.ts$/.test(f)) });
}
const js = await fs.readFile(path.join(root, 'dist/eh.site.js'), 'utf8');
// 只运行仓库的 EH 样本，用最小替身取得真实的导航回调与 Reader 解析器。
const setups = new Map();
const current = { id: '123', token: 'gallery-token' };
const identity = value => value;
const sdk = {
  registerPage(id, setup) { setups.set(id, setup); return id; },
  http:{configure:identity}, defineSite: identity, defineMeta: identity, defineReader: identity,
  defineParams: () => ({ value: current }),
  defineGallery: config => ({ ...config, params: current, on() {} }),
  getSettings: () => ({}), self: Symbol('self'),
};
runInNewContext(js, { __catweb: sdk }, { timeout: 2000 });
const gallery = setups.get('sites/eh/album.gallery.ts')();
const preview = { id: 'key/123-7', context: { url: '/s/key/123-7' } };
const navigation = gallery.target.preview(preview);
assert.equal(navigation.page, 'sites/eh/gallery.reader.ts');
assert.deepEqual({ ...navigation.params }, current);
assert.deepEqual({ ...gallery.target.read().params }, current);
const recommendation = gallery.target.recommendation({ id: '456', context: { token: 'other' } });
assert.equal(recommendation.page, sdk.self);
assert.deepEqual({ ...recommendation.params }, { id: '456', token: 'other' });
passed('EH 画廊进入 Reader', '点击缩略图及阅读均沿用当前作品参数，推荐作品使用自身参数');

const reader = setups.get(navigation.page)();
function previewPageCount(xml) {
  const parsed = reader.list.parse({
    xpathBoolean: () => false, xpathAll: () => [], xpathString: () => '',
    xpathNumber(expression) {
      const result = spawnSync('xmllint', ['--xpath', `number(${expression})`, '-'], { input: xml, encoding: 'utf8' });
      if (result.error?.code === 'ENOENT') throw new Error('EH 分页验证需要 xmllint，请安装 libxml2 命令行工具');
      if (result.error) throw result.error;
      assert.equal(result.status, 0, result.stderr);
      const value = Number(result.stdout.trim());
      return Number.isFinite(value) ? value : undefined;
    },
  });
  return parsed.page.pagination.totalPages;
}
assert.equal(previewPageCount('<table class="ptt"><tr><td><a>1</a></td><td><a>2</a></td><td><a>3</a></td><td><a>&gt;</a></td></tr></table>'), 3);
assert.equal(previewPageCount('<div id="gdt"/>'), 1);
passed('EH 预览分页 XPath', '独立单元格中的页码取最后一个数字链接，无分页栏时返回 1');

const lines = js.split('\n'), generatedLine = lines.findIndex(l => l.includes('gallery.page.title = gallery.page.title?.trim()'));
assert.ok(generatedLine >= 0);
const map = new TraceMap(JSON.parse(await fs.readFile(path.join(root, 'dist/eh.site.js.map'), 'utf8')));
const position = originalPositionFor(map, { line: generatedLine + 1, column: lines[generatedLine].indexOf('gallery.page.title') });
const original = await fs.readFile(path.join(root, 'sites/eh/album.gallery.ts'), 'utf8');
assert.ok(position.source.endsWith('sites/eh/album.gallery.ts'));
assert.equal(position.line, original.split('\n').findIndex(l => l.includes("gallery.page.title = gallery.page.title?.trim()")) + 1);
passed('setup 转换后 source map', position);

// 干净的临时作者工程：无生成物开始，所有破坏性探针都只改这个副本。
const temp = await fs.mkdtemp(path.join(os.tmpdir(), 'catweb-phase0-'));
try {
  await fs.cp(root, temp, { recursive: true, filter: file => !['node_modules','dist','.verify'].includes(path.basename(file)) && !file.endsWith('.public.ts') && !file.endsWith('.generated.ts') });
  await fs.symlink(path.join(root, 'node_modules'), path.join(temp, 'node_modules'), 'dir');
  function cli(...args) {
    const result = spawnSync(process.execPath, args, { cwd: temp, encoding: 'utf8' });
    if (result.error) throw result.error;
    return result;
  }
  let result = cli('tools/cli.mjs', 'generate');
  assert.equal(result.status, 0, result.stderr);
  result = cli('node_modules/typescript/bin/tsc', '--noEmit');
  assert.equal(result.status, 0, result.stdout + result.stderr);
  passed('干净工程首次生成', '无 sidecar/settings 产物的副本 generate 后，普通 tsc --noEmit 通过');
  const editorFile = path.join(temp, 'fixtures/editor.ts');
  await fs.writeFile(editorFile, '');
  const config = ts.readConfigFile(path.join(temp, 'tsconfig.json'), ts.sys.readFile);
  const cfg = ts.parseJsonConfigFileContent(config.config, ts.sys, temp);
  let projectVersion = 0;
  const host = {
    getCompilationSettings: () => cfg.options,
    getScriptFileNames: () => cfg.fileNames,
    getScriptVersion: f => sync.existsSync(f) ? createHash('sha1').update(sync.readFileSync(f)).digest('hex') : 'missing',
    getScriptSnapshot: f => sync.existsSync(f) ? ts.ScriptSnapshot.fromString(sync.readFileSync(f, 'utf8')) : undefined,
    getProjectVersion: () => String(projectVersion),
    getCurrentDirectory: () => temp,
    getDefaultLibFileName: o => ts.getDefaultLibFilePath(o),
    fileExists: ts.sys.fileExists, readFile: ts.sys.readFile, readDirectory: ts.sys.readDirectory,
  };
  const service = ts.createLanguageService(host);
  const prefix = `import Gallery from '../sites/eh/album.gallery';\nimport {defineList, type Document} from 'catweb';\n`;
  async function setFile(file, text) { await fs.writeFile(file, text); projectVersion++; }
  async function completions(text, file = editorFile) {
    const pos = text.indexOf('/*cursor*/'); assert.ok(pos >= 0);
    await setFile(file, text.replace('/*cursor*/',''));
    return service.getCompletionsAtPosition(file, pos, {})?.entries.map(e => e.name) ?? [];
  }
  const publicMembers = await completions(prefix + 'Gallery./*cursor*/');
  assert.ok(publicMembers.includes('kind'));
  for (const member of ['page','main','source','on','params']) assert.ok(!publicMembers.includes(member), member);
  passed('编辑器公开引用补全', publicMembers);
  const params = await completions(prefix + `defineList({url:'/',parse: (_:Document)=>({page:{items:[{id:'1'}]}}),target:item=>({page:Gallery,params:{ /*cursor*/ }})});`);
  passed('未注解导航回调的补全边界', params);
  const annotatedParams = await completions(prefix + `import type {Navigation} from 'catweb';\ndefineList({url:'/',parse: (_:Document)=>({page:{items:[{id:'1'}]}}),target:(item):Navigation<typeof Gallery>=>({page:Gallery,params:{ /*cursor*/ }})});`);
  assert.ok(annotatedParams.includes('id') && annotatedParams.includes('token'), annotatedParams.join(','));
  passed('显式返回类型后的导航参数补全', annotatedParams);
  const sdkNames = await completions(`import { /*cursor*/ } from 'catweb';`);
  assert.ok(sdkNames.includes('defineList') && sdkNames.includes('defineReader'));
  passed('catweb 导入补全', sdkNames.filter(n => n.startsWith('define')));
  const galleryFile = path.join(temp, 'sites/eh/album.gallery.ts');
  const galleryText = await fs.readFile(galleryFile, 'utf8');
  const internalMembers = await completions(galleryText + '\ngallery./*cursor*/', galleryFile);
  assert.ok(['page','main','source','on'].every(n => internalMembers.includes(n)));
  await setFile(galleryFile, galleryText);
  passed('页面内部实例补全', internalMembers.filter(n => !n.startsWith('__')));
  await setFile(editorFile, prefix + 'Gallery; defineList;');
  const definitions = service.getDefinitionAtPosition(editorFile, prefix.length + 1);
  assert.ok(definitions.some(d => d.fileName.endsWith('album.gallery.public.ts')));
  const sdkDefinitions = service.getDefinitionAtPosition(editorFile, prefix.length + 'Gallery; '.length + 2);
  assert.ok(sdkDefinitions.some(d => d.fileName.endsWith('sdk/catweb.d.ts')));
  passed('编辑器跳转', { page: 'album.gallery.public.ts（公开面）', sdk: 'sdk/catweb.d.ts' });
  await setFile(editorFile, prefix + 'Gallery.page;');
  const editorErrors = service.getSemanticDiagnostics(editorFile);
  result = cli('node_modules/typescript/bin/tsc', '--noEmit');
  assert.ok(editorErrors.some(d => d.code === 2339)); assert.notEqual(result.status, 0); assert.match(result.stdout, /editor.ts.*TS2339/);
  passed('编辑器与 CLI 实例访问报错一致', 'TS2339，定位 fixtures/editor.ts 调用处');

  // 修改页面本身的参数声明，验证 generate 后同一个 Language Service 增量跟进。
  const changed = galleryText.replace('defineParams<GalleryParams>()', 'defineParams<{ id: string; token: number }>()');
  await setFile(editorFile, prefix + `defineList({url:'/',parse: (_:Document)=>({page:{items:[{id:'1'}]}}),target:item=>({page:Gallery,params:{id:item.id,token:'abc'}})});`);
  assert.equal(service.getSemanticDiagnostics(editorFile).length, 0);
  await setFile(galleryFile, changed);
  result = cli('tools/cli.mjs','generate'); assert.equal(result.status, 0, result.stderr); projectVersion++;
  const changedErrors = service.getSemanticDiagnostics(editorFile);
  assert.ok(changedErrors.length > 0);
  result = cli('node_modules/typescript/bin/tsc','--noEmit');
  assert.notEqual(result.status, 0); assert.match(result.stdout, /editor.ts/);
  await setFile(editorFile, `import type {PageRef} from 'catweb';\nimport Gallery from '../sites/eh/album.gallery';\ntype P = typeof Gallery extends PageRef<infer T> ? T : never;\ndeclare const params:P;\nparams.token;`);
  const info = service.getQuickInfoAtPosition(editorFile, (await fs.readFile(editorFile,'utf8')).lastIndexOf('token') + 1);
  assert.match(ts.displayPartsToString(info.displayParts), /number/);
  passed('token 类型变更的增量更新', { cli: '非零退出且错误包含调用文件', editorCodes: changedErrors.map(d => d.code), quickInfo: ts.displayPartsToString(info.displayParts) });
  await setFile(galleryFile, galleryText);
  cli('tools/cli.mjs','generate'); projectVersion++;
  await setFile(editorFile, '');

  // 实测 watch 的保存触发；监听器完成首次构建后再修改源码。
  const watcher = spawn(process.execPath, ['tools/cli.mjs','watch'], { cwd: temp, stdio: ['ignore','pipe','pipe'] });
  let watchOutput = '', watchCursor = 0;
  const watchWaiters = new Set();
  function receive(data) {
    watchOutput += data.toString();
    for (const wake of watchWaiters) wake();
  }
  watcher.stdout.on('data', receive); watcher.stderr.on('data', receive);
  function watchUntil(pattern) {
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { watchWaiters.delete(wake); reject(new Error(`watch 超时 ${pattern}: ${watchOutput}`)); }, 15000);
      function wake() {
        const chunk = watchOutput.slice(watchCursor);
        if (pattern.test(chunk)) { watchCursor = watchOutput.length; clearTimeout(timer); watchWaiters.delete(wake); resolve(); }
      }
      watchWaiters.add(wake); wake();
    });
  }
  try {
    await watchUntil(/正在监听/);
    const rejected = watchUntil(/TS\d+/);
    await fs.writeFile(galleryFile, changed);
    await rejected;
    const recovered = watchUntil(/类型和构建已更新/);
    await fs.writeFile(galleryFile, galleryText);
    await recovered;
    passed('watch 保存触发与错误恢复', '保存 token:number 自动再生成并报类型错误；恢复源码后自动通过检查并重建');
  } finally {
    const exited = new Promise(resolve => watcher.once('exit', resolve));
    watcher.kill('SIGTERM'); await exited;
  }
  // 保留 moduleSuffixes + .d.ts 失败机制的自动最小复现。
  const publicFile = galleryFile.replace(/\.ts$/, '.public.ts');
  await fs.rename(publicFile, publicFile.replace(/\.ts$/, '.d.ts'));
  await setFile(editorFile, prefix + 'Gallery.page.title = "leaked";');
  projectVersion++;
  service.cleanupSemanticCache();
  assert.equal(service.getSemanticDiagnostics(editorFile).length, 0);
  passed('.public.d.ts 失败最小复现', '有同名 .ts 时，TS 先试全部 .ts 后才试 .d.ts，因此导入方重新暴露 page；最终使用 .public.ts');
  service.dispose();
} finally { await fs.rm(temp, { recursive: true, force: true }); }
await fs.mkdir(path.join(root, 'dist'), { recursive: true });
await fs.writeFile(path.join(root, 'dist/verification.json'), JSON.stringify(evidence, null, 2) + '\n');
console.log(`全部通过（${evidence.checks.length} 组）；证据 dist/verification.json`);
