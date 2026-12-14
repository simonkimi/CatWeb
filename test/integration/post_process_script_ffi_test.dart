import 'dart:convert';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group(
    'Result script FFI',
    skip: library.isEmpty
        ? 'Set CATWEB_TEST_RUST_LIBRARY after cargo build'
        : false,
    () {
      setUpAll(
        () => RustLib.init(externalLibrary: ExternalLibrary.open(library)),
      );
      tearDownAll(RustLib.dispose);

      DefaultSiteExecutor executor(
        String source,
        SiteVariableStore variables,
        EnvironmentStore environment, {
        bool fixed = false,
      }) {
        final definition = SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: const SiteMeta(
            id: 'test',
            name: 'Test',
            baseUrl: 'https://example.com/',
          ),
          endpoints: [
            EndpointRule(
              name: 'List',
              id: 'list',
              source: const EndpointSource.fetch(
                parserId: 'list',
                main: PageRequestRule(
                  format: DocumentFormat.json,
                  request: RequestRule(method: RequestMethod.get, url: '/'),
                ),
              ),
              config: EndpointConfig.list(
                pagination: fixed
                    ? const PaginationRule.fixed(
                        variable: 'page',
                        initial: 1,
                        step: 1,
                      )
                    : const PaginationRule.continuation(
                        target: ContinuationTarget.variable,
                        variable: 'cursor',
                      ),
              ),
            ),
          ],
          parsers: [
            ParserRule(
              id: 'list',
              kind: EndpointKind.list,
              config: ParserConfig(
                selectors: const {
                  'item': SelectorRule(
                    queryType: SelectorQueryType.jsonPath,
                    selector: r'$.items[*]',
                  ),
                  'title': SelectorRule(
                    queryType: SelectorQueryType.jsonPath,
                    selector: r'$.title',
                    script: SelectorScript.javaScript(
                      source:
                          r"$var.set('field', 'new', 'global'); return $arg;",
                    ),
                  ),
                },
                extras: const [
                  ExtraSelectorRule(
                    id: 'token',
                    lifetime: VariableLifetime.global,
                    selector: SelectorRule(
                      queryType: SelectorQueryType.jsonPath,
                      selector: r'$.token',
                    ),
                  ),
                ],
                postProcessScript: source,
              ),
            ),
          ],
        );
        return DefaultSiteExecutor(
          site: const SiteCompiler().compile(definition),
          transport: _Transport(),
          parser: RustParserEngine(),
          environment: environment,
          variables: variables,
        );
      }

      test(
        'returned data, cursor and extras reach Dart and commit together',
        () async {
          final environment = InMemoryEnvironmentStore();
          final variables = SiteVariableStore(environment);
          final result =
              await executor(
                r'''
          if ($root.token !== 'original' || $arg.items.length !== 2) throw Error('bad input');
          $arg.items = [$arg.items[1]];
          $arg.items[0].title = {rawValue:'changed', displayValue:'shown'};
          $arg.nextPage = 'adjusted-cursor';
          $arg.envs[0].value = 'adjusted-token';
          $var.set('script', true, 'scope');
          return $arg;
        ''',
                variables,
                environment,
              ).execute<ListParserResult>(
                SiteOperation(endpointId: 'list'),
                CancellationScope(),
              );
          expect(result.data.items!.single.title!.raw(), 'changed');
          expect(result.data.items!.single.title!.display(), 'shown');
          expect(result.itemCount, 1);
          expect(result.nextCursor, const PageCursor.token('adjusted-cursor'));
          expect(result.isLast, isFalse);
          expect(result.data.envs.single.value, 'adjusted-token');
          expect(environment.current['extra:token'], 'adjusted-token');
          expect(environment.current['js:field'], 'new');
          expect(variables.current['js:script'], true);
        },
      );

      test(
        'script errors and bad results do not commit any parse writes',
        () async {
          for (final source in [
            r"$var.set('script', true, 'scope'); throw Error('broken');",
            r"$var.set('script', true, 'scope'); $arg.items = 'bad'; return $arg;",
            r"$var.set('script', true, 'scope'); $arg.items = [];",
          ]) {
            final environment = InMemoryEnvironmentStore({'js:field': 'old'});
            final variables = SiteVariableStore(environment);
            await expectLater(
              executor(
                source,
                variables,
                environment,
              ).execute<ListParserResult>(
                SiteOperation(endpointId: 'list'),
                CancellationScope(),
              ),
              throwsA(
                isA<ParserException>().having(
                  (error) => error.toString(),
                  'message',
                  contains('postProcessScript:'),
                ),
              ),
            );
            expect(environment.current, {'js:field': 'old'});
            expect(variables.current, {'js:field': 'old'});
          }
        },
      );

      test('returned failure status is checked before committing', () async {
        final environment = InMemoryEnvironmentStore({'js:field': 'old'});
        final variables = SiteVariableStore(environment);
        await expectLater(
          executor(
            r'$arg.isSuccess = false; return $arg;',
            variables,
            environment,
          ).execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          ),
          throwsA(isA<ParserException>()),
        );
        expect(variables.current, {'js:field': 'old'});
      });

      test('pagination uses adjusted counts and rejects invalid metadata before commit', () async {
        final environment = InMemoryEnvironmentStore();
        final variables = SiteVariableStore(environment);
        final result =
            await executor(
              r'''
          $arg.countPerPage = 2; $arg.totalCount = 4; $arg.pageCount = 2;
          return $arg;
        ''',
              variables,
              environment,
              fixed: true,
            ).execute<ListParserResult>(
              SiteOperation(endpointId: 'list'),
              CancellationScope(),
            );
        expect(result.totalCount, 4);
        expect(result.countPerPage, 2);
        expect(result.pageCount, 2);
        expect(result.isLast, isFalse);
        final badEnvironment = InMemoryEnvironmentStore();
        final badVariables = SiteVariableStore(badEnvironment);
        await expectLater(
          executor(
            r'$arg.countPerPage = 0; return $arg;',
            badVariables,
            badEnvironment,
            fixed: true,
          ).execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          ),
          throwsA(isA<SiteRuntimeException>()),
        );
        expect(badVariables.current, isEmpty);
      });
    },
  );
}

final class _Transport implements HttpTransport {
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    return RawResponse(
      statusCode: 200,
      body: Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'token': 'original',
            'items': [
              {'title': 'A'},
              {'title': 'B'},
            ],
          }),
        ),
      ),
    );
  }
}
