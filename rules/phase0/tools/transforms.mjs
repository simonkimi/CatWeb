import * as esbuild from 'esbuild';
import ts from 'typescript';
import fs from 'node:fs/promises';
import path from 'node:path';

// A second, pure entry point is embedded as data. Loading it never evaluates a page.
export async function transformEntries(root, files) {
  const entries = Object.create(null);
  for (const file of files) {
    if (!file.endsWith('.ts') || file.endsWith('.public.ts')) continue;
    const source = ts.createSourceFile(
      file,
      await fs.readFile(file, 'utf8'),
      ts.ScriptTarget.Latest,
      true,
    );
    for (const stmt of source.statements) {
      if (!ts.isVariableStatement(stmt)) continue;
      for (const decl of stmt.declarationList.declarations) {
        const call = decl.initializer;
        if (
          !call ||
          !ts.isCallExpression(call) ||
          call.expression.getText(source) !== 'defineImageTransform'
        )
          continue;
        const literal = call.arguments[0];
        if (
          !literal ||
          !ts.isStringLiteral(literal) ||
          !literal.text.trim() ||
          entries[literal.text] ||
          !ts.isIdentifier(decl.name)
        )
          throw Error(file + ': 无效或重复的转换器 ID');
        const name = decl.name.text;
        const build = await esbuild.build({
          stdin: {
            resolveDir: root,
            contents:
              'export { ' +
              name +
              ' as transform } from ' +
              JSON.stringify('./' + path.relative(root, file)),
          },
          platform: 'neutral',
          format: 'iife',
          globalName: 'entry',
          logLevel: 'silent',
          write: false,
          bundle: true,
          target: 'es2022',
          sourcemap: 'inline',
          plugins: [
            {
              name: 'pure-transform',
              setup(b) {
                b.onResolve({ filter: /^catweb$/ }, () => ({
                  path: 'pure',
                  namespace: 'pure',
                }));
                b.onLoad({ filter: /.*/, namespace: 'pure' }, () => ({
                  contents:
                    'export const crypto=globalThis.$crypto,defineImageTransform=(_,f)=>f;',
                }));
                b.onLoad({ filter: /\.ts$/ }, async ({ path: file }) => {
                  if (/\.(list|gallery|reader)\.ts$/.test(file))
                    throw Error('转换器不能依赖页面');
                  const contents = await fs.readFile(file, 'utf8');
                  const ast = ts.createSourceFile(
                    file,
                    contents,
                    ts.ScriptTarget.Latest,
                    true,
                  );
                  for (const n of ast.statements)
                    if (
                      ts.isImportDeclaration(n) &&
                      n.moduleSpecifier.text === 'catweb' &&
                      !n.importClause?.isTypeOnly
                    ) {
                      const bindings = n.importClause?.namedBindings;
                      if (
                        !bindings ||
                        !ts.isNamedImports(bindings) ||
                        bindings.elements.some(
                          (e) =>
                            !e.isTypeOnly &&
                            !['crypto', 'defineImageTransform'].includes(
                              (e.propertyName ?? e.name).text,
                            ),
                        )
                      )
                        throw Error(file + ': 转换器依赖不允许的宿主接口');
                    }
                  return { loader: 'ts', contents };
                });
              },
            },
          ],
        });
        entries[literal.text] =
          build.outputFiles[0].text + '\nreturn entry.transform($image);';
      }
    }
  }
  return entries;
}
