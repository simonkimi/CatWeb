import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart' as model;
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/src/rust/api/dictionary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/native_library.dart';

void main() {
  setUpAll(initializeNativeLibrary);

  test('StringResult JSON round trip and conversions use raw values', () {
    const value = model.StringResult(rawValue: '42', displayValue: '四十二');
    expect(value.display(), '四十二');
    expect(value.raw(), '42');
    expect(value.toInt(), 42);
    expect(value.toDouble(), 42.0);
    expect(value.toJson(), {'rawValue': '42', 'displayValue': '四十二'});
    expect(model.StringResult.fromJson(value.toJson()), value);
    expect(value.copyWith(displayValue: ' \n').display(), '42');
    expect(
      const model.StringResult(rawValue: 'true', displayValue: '否').toBool(),
      true,
    );
  });

  for (final kind in [
    EndpointKind.list,
    EndpointKind.gallery,
    EndpointKind.reader,
  ]) {
    test(
      '${kind.name} maps display values through native bridge and business models',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'catweb_dict_parser_',
        );
        addTearDown(() => directory.delete(recursive: true));
        final sqlitePath = p.join(directory.path, 'dictionary.sqlite');
        expect(
          await importDictionary(
            jsonPath: 'test/fixtures/dictionary/one.json',
            sqlitePath: sqlitePath,
          ),
          6,
        );
        final dictionary = await openDictionary(path: sqlitePath);
        addTearDown(dictionary.dispose);
        final selectors = <String, SelectorRule>{
          'item': const SelectorRule(queryType: SelectorQueryType.self),
          'comment': const SelectorRule(selector: 'p'),
          'image.url': const SelectorRule(
            selector: '.missing',
            defaultValue: 'https://example.test/image.jpg',
          ),
          'idCode': const SelectorRule(
            queryType: SelectorQueryType.self,
            script: SelectorScript.javaScript(
              source: r"$setDisplay('discard'); $setResult('/id')",
            ),
          ),
          for (final key in [
            'title',
            'subtitle',
            'uploadTime',
            'paper',
            'language',
            'description',
            'source',
            if (kind == EndpointKind.reader) 'rating',
            'comment.username',
            'comment.content',
            'comment.time',
            'comment.score',
          ])
            key: const SelectorRule(
              queryType: SelectorQueryType.self,
              script: SelectorScript.javaScript(
                source: r"$setDisplay($dict.search('rows','ENGLISH',{field:'key',mode:'exact'})[0].display); $setResult('english')",
              ),
            ),
        };
        final result = await RustParserEngine(dictionary: dictionary)
            .parse<Object>(
              ParseJob(
                endpoint: EndpointRule(
                  id: 'page',
                  name: 'Page',
                  kind: kind,
                  parserId: 'html',
                  request: const RequestRule(
                    method: RequestMethod.get,
                    url: '/',
                  ),
                  pagination: const PaginationRule.none(),
                ),
                parser: ParserRule(
                  id: 'html',
                  kind: kind,
                  config: ParserConfig(selectors: selectors),
                ),
                response: RawResponse(
                  statusCode: 200,
                  body: utf8.encode('<p>original</p>'),
                ),
              ),
              CancellationScope(),
            );
        void check(model.StringResult? value) {
          expect(value?.raw(), 'english');
          expect(value?.display(), '英语');
          expect(model.StringResult.fromJson(value!.toJson()), value);
        }

        switch (result.data) {
          case model.ListParserResult(:final items):
            final item = items!.single;
            for (final value in [
              item.title,
              item.subtitle,
              item.uploadTime,
              item.paper,
              item.language,
            ]) {
              check(value);
            }
            expect(item.idCode, '/id');
            expect(model.ListParserResultItem.fromJson(item.toJson()), item);
          case model.DetailParserResult data:
            for (final value in [
              data.title,
              data.subtitle,
              data.uploadTime,
              data.description,
              data.language,
              data.comments!.single.username,
              data.comments!.single.content,
              data.comments!.single.time,
              data.comments!.single.score,
            ]) {
              check(value);
            }
            expect(model.DetailParserResult.fromJson(data.toJson()), data);
          case model.ImageReaderResult data:
            for (final value in [
              data.uploadTime,
              data.source,
              data.rating,
              data.comments!.single.username,
              data.comments!.single.content,
              data.comments!.single.time,
              data.comments!.single.score,
            ]) {
              check(value);
            }
            expect(data.image?.url, 'https://example.test/image.jpg');
            expect(model.ImageReaderResult.fromJson(data.toJson()), data);
          default:
            fail('Unexpected result ${result.data}');
        }
      },
    );
  }
}
