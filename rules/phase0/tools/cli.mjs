import {transformEntries} from './transforms.mjs';
const exportsForHost=['defineImageTransform','registerPage','defineParams','defineList','defineGallery','defineReader','defineSite','defineMeta','self','Node','html','xml','http','defineMirror','json','storage','crypto','bytes','cookies','ui','dict','loggedIn','useAction','ref','reactive','computed','watch','getSettings'];
import ts from 'typescript';
import MagicString from 'magic-string';
import * as esbuild from 'esbuild';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const printer = ts.createPrinter();
const pagePattern = /\.(list|gallery|reader)\.ts$/;
export async function walk(dir) {
  const entries = await fs.readdir(dir, { withFileTypes: true });
  return (await Promise.all(entries.map(e => e.isDirectory() ? walk(path.join(dir, e.name)) : path.join(dir, e.name)))).flat();
}
export function parse(file, text) { return ts.createSourceFile(file, text, ts.ScriptTarget.Latest, true, ts.ScriptKind.TS); }
function fail(node, source, message) {
  const pos = source.getLineAndCharacterOfPosition(node.getStart(source));
  throw new Error(`${path.relative(root, source.fileName)}:${pos.line + 1}:${pos.character + 1}: ${message}`);
}
function imported(source, name) {
  for (const s of source.statements) {
    if (!ts.isImportDeclaration(s) || s.moduleSpecifier.text !== 'catweb') continue;
    const bindings = s.importClause?.namedBindings;
    if (bindings && ts.isNamedImports(bindings)) {
      const match = bindings.elements.find(e => (e.propertyName?.text ?? e.name.text) === name);
      if (match) return match.name.text;
    }
  }
}
function calls(source, name) {
  const local = imported(source, name), found = [];
  function visit(n) { if (ts.isCallExpression(n) && ts.isIdentifier(n.expression) && n.expression.text === local) found.push(n); ts.forEachChild(n, visit); }
  visit(source); return found;
}
function initializer(source, identifier) {
  for (const s of source.statements) if (ts.isVariableStatement(s)) {
    for (const d of s.declarationList.declarations) if (ts.isIdentifier(d.name) && d.name.text === identifier) return d.initializer;
  }
}
function property(object, name) {
  return object.properties.find(p => p.name && (ts.isIdentifier(p.name) || ts.isStringLiteral(p.name)) && p.name.text === name);
}
export function pageInfo(source) {
  for (const s of source.statements) {
    if (ts.isExportAssignment(s)) { if (s.isExportEquals) fail(s, source, '只支持 export default'); continue; }
    if (ts.isExportDeclaration(s)) {
      if (!s.isTypeOnly && !(s.exportClause && ts.isNamedExports(s.exportClause) && s.exportClause.elements.every(e => e.isTypeOnly))) fail(s, source, '页面禁止额外运行时导出；共享值放普通模块');
      continue;
    }
    if (s.modifiers?.some(m => m.kind === ts.SyntaxKind.ExportKeyword) && !ts.isInterfaceDeclaration(s) && !ts.isTypeAliasDeclaration(s)) fail(s, source, '页面只允许默认运行时导出和具名类型导出');
  }
  const defaults = source.statements.filter(ts.isExportAssignment);
  if (defaults.length !== 1) fail(source, source, '页面必须有一个默认导出');
  const exported = defaults[0].expression;
  const call = ts.isIdentifier(exported) ? initializer(source, exported.text) : exported;
  const kind = ['list', 'gallery', 'reader'].find(k => call && ts.isCallExpression(call) && ts.isIdentifier(call.expression) && call.expression.text === imported(source, `define${k[0].toUpperCase()}${k.slice(1)}`));
  if (!kind) fail(defaults[0], source, '原型仅支持默认导出 defineList/Gallery/Reader 调用或其顶层局部变量');
  const config = call.arguments[0];
  if (!config || !ts.isObjectLiteralExpression(config)) fail(call, source, '页面配置必须为对象字面量');
  const paramProperty = property(config, 'params');
  let params = '{ id: string }';
  if (paramProperty) {
    let expr = ts.isShorthandPropertyAssignment(paramProperty) ? paramProperty.name : paramProperty.initializer;
    if (expr && ts.isIdentifier(expr)) expr = initializer(source, expr.text);
    if (!expr || !ts.isCallExpression(expr) || expr.expression.getText(source) !== imported(source, 'defineParams') || expr.typeArguments?.length !== 1) fail(paramProperty, source, 'params 必须显式来自 defineParams<T>()');
    params = expr.typeArguments[0].getText(source);
  }
  let asynchronous=false;
  function checkAwait(n) {
    if (ts.isFunctionLike(n)) return;
    if (ts.isAwaitExpression(n) || (ts.isForOfStatement(n) && n.awaitModifier)) {if(kind!=='reader')fail(n,source,'仅 Reader 支持顶层 await');asynchronous=true;}
    ts.forEachChild(n, checkAwait);
  }
  checkAwait(source);
  return { kind, params, exported, asynchronous };
}
export function staticValue(node, source) {
  if (!node) fail(source, source, '缺少静态声明');
  if (ts.isStringLiteral(node) || ts.isNoSubstitutionTemplateLiteral(node)) return node.text;
  if (ts.isNumericLiteral(node)) {
    const value = Number(node.text);
    if (!Number.isFinite(value)) fail(node, source, '静态声明数值必须有限');
    return value;
  }
  if (node.kind === ts.SyntaxKind.TrueKeyword) return true;
  if (node.kind === ts.SyntaxKind.FalseKeyword) return false;
  if (node.kind === ts.SyntaxKind.NullKeyword) return null;
  if (ts.isArrayLiteralExpression(node)) return node.elements.map(e => staticValue(e, source));
  if (ts.isObjectLiteralExpression(node)) {
    const result = Object.create(null);
    for (const p of node.properties) {
      if (!ts.isPropertyAssignment(p) || !(ts.isIdentifier(p.name) || ts.isStringLiteral(p.name))) fail(p, source, '静态声明禁止展开、简写、方法和计算字段');
      if (Object.hasOwn(result, p.name.text)) fail(p, source, '静态声明字段重复');
      result[p.name.text] = staticValue(p.initializer, source);
    }
    return result;
  }
  fail(node, source, '静态声明仅接受字面量，禁止标识符、函数调用和动态计算');
}
export function siteInfo(source) {
  const metas = calls(source, 'defineMeta');
  if (metas.length !== 1) fail(source, source, 'site.ts 必须有一个 defineMeta 静态声明');
  const meta = staticValue(metas[0].arguments[0], source);
  for (const key of ['namespace', 'id', 'name', 'version']) if (typeof meta[key] !== 'string' || !meta[key]) fail(metas[0], source, `meta.${key} 必须为非空字符串`);
  if (!/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/.test(meta.version) || meta.api !== 1 || !Array.isArray(meta.connect) || !meta.connect.every(s => typeof s === 'string')) fail(metas[0], source, 'meta 的 version/api/connect 无效');
  const sites = calls(source, 'defineSite');
  if (sites.length !== 1 || !sites[0].arguments[0] || !ts.isObjectLiteralExpression(sites[0].arguments[0])) fail(source, source, '需要 defineSite({...})');
  // 两个调用都限定在模块作用域，避免同名局部变量遮蔽被提取的声明。
  const declaration = metas[0].parent;
  if (!ts.isVariableDeclaration(declaration) || !ts.isIdentifier(declaration.name) ||
      !ts.isVariableDeclarationList(declaration.parent) || !(declaration.parent.flags & ts.NodeFlags.Const) ||
      !ts.isVariableStatement(declaration.parent.parent) || declaration.parent.parent.parent !== source) {
    fail(metas[0], source, 'defineMeta 必须赋给顶层 const');
  }
  const site = sites[0];
  if (!ts.isExportAssignment(site.parent) || site.parent.isExportEquals || site.parent.parent !== source) {
    fail(site, source, '需要 export default defineSite({...})');
  }
  const config = site.arguments[0];
  let metaProp;
  for (const prop of config.properties) {
    if (ts.isSpreadAssignment(prop) || ts.isComputedPropertyName(prop.name)) {
      fail(prop, source, 'defineSite 顶层禁止展开或计算字段，以免覆盖 meta 和 settings');
    }
    if (prop.name.text !== 'meta') continue;
    if (metaProp) fail(prop, source, 'defineSite.meta 重复');
    metaProp = prop;
  }
  const binding = metaProp && (ts.isShorthandPropertyAssignment(metaProp) ? metaProp.name : metaProp.initializer);
  if (!binding || !ts.isIdentifier(binding) || binding.text !== declaration.name.text) {
    fail(metaProp ?? config, source, 'defineSite.meta 必须直接引用 defineMeta 声明的常量');
  }
  const settingsProp = property(config, 'settings');
  const settings = settingsProp ? staticValue(settingsProp.initializer, source) : {};
  const fields = Object.entries(settings).map(([key, s]) => {
    let type;
    if (s.type === 'switch' && typeof s.default === 'boolean') type = 'boolean';
    else if(s.type==='text' && typeof s.default==='string')type='string';
    else if(s.type==='number'&&Number.isFinite(s.default)&&s.default>=(s.min??-Infinity)&&s.default<=(s.max??Infinity))type='number';
    else if(s.type==='range'&&Array.isArray(s.default)&&s.default.length===2&&s.default.every(Number.isFinite)&&s.min<=s.default[0]&&s.default[0]<=s.default[1]&&s.default[1]<=s.max)type='readonly [number,number]';
    else if(s.type==='multi'&&Array.isArray(s.default)&&s.options?.length&&s.options.every(o=>typeof o.value==='string')&&s.default.every(v=>s.options.some(o=>o.value===v)))type='ReadonlyArray<'+s.options.map(o=>JSON.stringify(o.value)).join(' | ')+'>';
    else if (s.type === 'select' && Array.isArray(s.options) && s.options.every(o => typeof o.value === 'string') && s.options.some(o => o.value === s.default)) type = s.options.map(o => JSON.stringify(o.value)).join(' | ');
    else fail(settingsProp, source, `不支持或无效的设置 ${key}`);
    return `  readonly ${JSON.stringify(key)}: ${type};`;
  });
  const login=property(config,'login');
  return { meta, bootstrap:{settings,login:login?staticValue(login.initializer,source):null}, settings: `// 自动生成；修改 site.ts 后运行 npm run generate\nimport { getSettings } from 'catweb';\nexport const settings = getSettings<{\n${fields.join('\n')}\n}>();\n` };
}
async function writeChanged(file, text) {
  if (await fs.readFile(file, 'utf8').catch(() => null) !== text) await fs.writeFile(file, text);
}
export async function generate() {
  const files = await walk(path.join(root, 'sites'));
  const expected = new Set();
  for (const file of files.filter(f => pagePattern.test(f))) {
    const source = parse(file, await fs.readFile(file, 'utf8'));
    const info = pageInfo(source);
    // 保留作者类型及其导入，公开面只输出 PageRef。无须先求解循环的实例推导。
    const types = source.statements.filter(s => ts.isImportDeclaration(s) || ts.isInterfaceDeclaration(s) || ts.isTypeAliasDeclaration(s) || ts.isExportDeclaration(s));
    const text = types.map(s => printer.printNode(ts.EmitHint.Unspecified, s, source)).join('\n') +
      `\ndeclare const _page: import('catweb').PageRef<${info.params}, import('catweb').ListItem, '${info.kind}'>;\nexport default _page;\n`;
    const out = file.replace(/\.ts$/, '.public.ts'); expected.add(out);
    await writeChanged(out, '// 自动生成；不要编辑\n' + text);
  }
  for (const file of files.filter(f => path.basename(f) === 'site.ts')) {
    const { settings } = siteInfo(parse(file, await fs.readFile(file, 'utf8')));
    await writeChanged(path.join(path.dirname(file), 'settings.generated.ts'), settings);
  }
  for (const file of files.filter(f => f.endsWith('.public.ts'))) if (!expected.has(file)) await fs.unlink(file);
}
export async function check() {
  const config = ts.readConfigFile(path.join(root, 'tsconfig.json'), ts.sys.readFile);
  const parsed = ts.parseJsonConfigFileContent(config.config, ts.sys, root);
  const program = ts.createProgram(parsed.fileNames, parsed.options);
  const diagnostics = [...parsed.errors, ...ts.getPreEmitDiagnostics(program)];
  if (diagnostics.length) throw new Error(ts.formatDiagnosticsWithColorAndContext(diagnostics, { getCurrentDirectory: () => root, getCanonicalFileName: f => f, getNewLine: () => '\n' }));
  const checker = program.getTypeChecker();
  function defaultParams(file) {
    const source = program.getSourceFile(file);
    const symbol = source && checker.getSymbolAtLocation(source);
    const exported = symbol && checker.getExportsOfModule(symbol).find(s => s.name === 'default');
    const type = exported && checker.getTypeOfSymbolAtLocation(exported, source);
    return type && checker.getTypeArguments(type)[0];
  }
  for (const file of parsed.fileNames.filter(f => pagePattern.test(f))) {
    const actual = defaultParams(file), projected = defaultParams(file.replace(/\.ts$/, '.public.ts'));
    if (!actual || !projected || !checker.isTypeAssignableTo(actual, projected) || !checker.isTypeAssignableTo(projected, actual)) {
      throw new Error(`${path.relative(root, file)}: 公开参数与源码推导不一致；使用显式 defineParams<T>()，不要从共享配置隐式注入参数`);
    }
  }
  return program;
}
export const pagePlugin = {
  name: 'catweb-page-setup',
  setup(build) {
    build.onLoad({ filter: /\.(list|gallery|reader)\.ts$/ }, async ({ path: file }) => {
      const text = await fs.readFile(file, 'utf8'), source = parse(file, text), info = pageInfo(source);
      // import 提升到模块顶层；MagicString 将 setup 的位置映射回原始 TS。
      const importNodes = source.statements.filter(ts.isImportDeclaration);
      const body = new MagicString(text);
      for (const s of importNodes) body.overwrite(s.getStart(source), s.end, s.getText(source).replace(/[^\r\n]/g, ' '));
      const exported = source.statements.find(ts.isExportAssignment);
      let defaultName = '__catweb_default';
      while (text.includes(defaultName)) defaultName += '_';
      body.overwrite(exported.getStart(source), exported.expression.getStart(source), `const ${defaultName} = `);
      for (const s of source.statements) {
        if (ts.isExportDeclaration(s)) body.remove(s.getStart(source), s.end);
        else if (ts.isTypeAliasDeclaration(s) || ts.isInterfaceDeclaration(s)) {
          for (const m of s.modifiers ?? []) if (m.kind === ts.SyntaxKind.ExportKeyword) body.overwrite(m.getStart(source), m.end, '      ');
        }
      }
      const imports = importNodes.map(s => s.getText(source)).join('\n');
      body.prepend(`${imports}\nimport { registerPage as __register } from 'catweb';\nexport default __register(${JSON.stringify(path.relative(root, file))}, ${info.asynchronous?'async ':''}() => {\n`);
      body.append(`\nreturn ${defaultName};\n});`);
      const map = body.generateMap({ source: file, includeContent: true, hires: true });
      return { contents: body.toString() + '\n//# sourceMappingURL=' + map.toUrl(), loader: 'ts' };
    });
    build.onResolve({ filter: /^catweb$/ }, () => ({ path: 'catweb', namespace: 'host' }));
    build.onLoad({ filter: /.*/, namespace: 'host' }, () => ({ contents:
      `const sdk = globalThis.__catweb;\n` +
      exportsForHost.map(n => `export const ${n} = sdk.${n};`).join('\n'), loader: 'js' }));
  }
};
export async function bundle(site, output = `dist/${site}`, acceptance=false) {
  const file = path.join(root, 'sites', site, 'site.ts');
  const { meta,bootstrap } = siteInfo(parse(file, await fs.readFile(file, 'utf8')));
  const transforms=await transformEntries(root,await walk(path.dirname(file)));
  // 单行 JSON 注释，防止静态字符串包含换行或 */ 提前结束文件头。
  const header = '// ==CatWeb==\n// ' + JSON.stringify(meta).replaceAll('\u2028', '\\u2028').replaceAll('\u2029', '\\u2029') + '\n// ==/CatWeb==';
  return esbuild.build({ absWorkingDir: root, entryPoints: [file], bundle: true,
    outfile: `${output}.site.js`, format: 'iife', globalName: 'CatWebSite', platform: 'neutral',
    target: 'es2022', sourcemap: true, sourcesContent: true, metafile: true,
    // 声明 sidecar 仅供 TS；打包器必须解析真正的 .ts。
    tsconfigRaw: { compilerOptions: { target: 'ES2022' } }, plugins: [...(acceptance ? [{name:'eh-acceptance',setup(build){
      build.onLoad({filter:/^catweb$/,namespace:'host'},()=>({
        contents:"export const loggedIn=true;export {defineList,defineGallery,http} from './tools/eh-acceptance.js'; const sdk=globalThis.__catweb;"+exportsForHost.filter(n=>!['defineList','defineGallery','http','loggedIn'].includes(n)).map(n=>'export const '+n+'=sdk.'+n+';').join(''),
        resolveDir:root,loader:'js'
      }));
    }}] : []),pagePlugin],
    banner: { js: header+'\n// bootstrap '+JSON.stringify(bootstrap)+'\n// transforms '+JSON.stringify(transforms) }, write: true,
  }).then(async result => {
    await fs.writeFile(path.join(root, `${output}.meta.js`), header + '\n');
    return result;
  });
}
async function build() { await generate(); await check(); for (const site of ['eh','jm','safebooru']) await bundle(site); }
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const command = process.argv[2] ?? 'build';
  try {
    if (command === 'generate') await generate();
    else if (command === 'check') { await generate(); await check(); }
    else if (command === 'build') await build();
    else if (command === 'watch') {
      await build();
      const { watch } = await import('node:fs');
      let timer, running = false, dirty = false;
      async function rebuild() {
        if (running) { dirty = true; return; }
        running = true;
        try { await build(); console.log('类型和构建已更新'); } catch (e) { console.error(e.message); }
        finally { running = false; if (dirty) { dirty = false; await rebuild(); } }
      }
      watch(path.join(root, 'sites'), { recursive: true }, (_, name) => {
        if (!name?.endsWith('.ts') || name.endsWith('.public.ts') || name.endsWith('.generated.ts')) return;
        clearTimeout(timer); timer = setTimeout(rebuild, 100);
      });
      console.log('正在监听 sites/**/*.ts；SDK/tsconfig 改动后需重启');
    } else throw new Error(`未知命令 ${command}`);
  } catch (e) { console.error(e.message); process.exitCode = 1; }
}
