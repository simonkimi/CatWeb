import 'dart:convert';

import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/demo_sites/ehentai_debug_definition.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter/foundation.dart';

class RulesEditorController extends ChangeNotifier {
  RulesEditorController._(this.definition, {required this.replacedInvalidRule});

  factory RulesEditorController.fromDefinition(SiteDefinition definition) {
    return RulesEditorController._(definition, replacedInvalidRule: false);
  }

  factory RulesEditorController.fromDatabase(WebTableData? database) {
    if (database != null) {
      try {
        final decoded = jsonDecode(database.blueprint);
        if (decoded is! Map) throw const FormatException();
        final json = decoded.map<String, Object?>(
          (key, value) => MapEntry(key.toString(), value),
        );
        final definition = const SiteCompiler().compileJson(json).definition;
        return RulesEditorController._(definition, replacedInvalidRule: false);
      } catch (_) {
        return RulesEditorController._(
          buildEmptySiteDefinition(database.uuid),
          replacedInvalidRule: true,
        );
      }
    }

    final id = 'ehentai-debug-${DateTime.now().microsecondsSinceEpoch}';
    return RulesEditorController._(
      buildEhentaiDebugDefinition(id),
      replacedInvalidRule: false,
    );
  }

  SiteDefinition definition;
  final bool replacedInvalidRule;

  void updateBasic({
    String? id,
    String? name,
    String? namespace,
    String? baseUrl,
    String? version,
    String? description,
    String? author,
    String? supportUrl,
  }) {
    final meta = definition.meta;
    definition = definition.copyWith(
      meta: meta.copyWith(
        id: id ?? meta.id,
        name: name ?? meta.name,
        namespace: namespace ?? meta.namespace,
        baseUrl: baseUrl ?? meta.baseUrl,
        version: version ?? meta.version,
        description: description ?? meta.description,
        author: author ?? meta.author,
        supportUrl: supportUrl ?? meta.supportUrl,
      ),
    );
    notifyListeners();
  }

  void updateSource({String? downloadURL, String? updateURL}) {
    final current = definition.update;
    definition = definition.copyWith(
      update: current.copyWith(
        downloadURL: downloadURL ?? current.downloadURL,
        updateURL: updateURL ?? current.updateURL,
      ),
    );
    notifyListeners();
  }

  void updateOptions(SiteOptions options) {
    definition = definition.copyWith(options: options);
    notifyListeners();
  }

  void upsertParser(ParserRule parser, {String? previousId}) {
    final parsers = [...definition.parsers];
    final index = previousId == null
        ? -1
        : parsers.indexWhere((item) => item.id == previousId);
    if (index < 0) {
      parsers.add(parser);
    } else {
      parsers[index] = parser;
    }

    var endpoints = definition.endpoints;
    if (previousId != null && previousId != parser.id) {
      endpoints = endpoints.map((endpoint) {
        final source = endpoint.source;
        return switch (source) {
          FetchEndpointSource(:final parserId) when parserId == previousId =>
            endpoint.copyWith(source: source.copyWith(parserId: parser.id)),
          ParentEndpointSource(:final parserId) when parserId == previousId =>
            endpoint.copyWith(source: source.copyWith(parserId: parser.id)),
          _ => endpoint,
        };
      }).toList();
    }
    definition = definition.copyWith(parsers: parsers, endpoints: endpoints);
    notifyListeners();
  }

  bool removeParser(ParserRule parser) {
    if (definition.endpoints.any(
      (item) => switch (item.source) {
        FetchEndpointSource(:final parserId) ||
        ParentEndpointSource(:final parserId) => parserId == parser.id,
        ScriptEndpointSource() => false,
      },
    )) {
      return false;
    }
    definition = definition.copyWith(
      parsers: definition.parsers
          .where((item) => item.id != parser.id)
          .toList(),
    );
    notifyListeners();
    return true;
  }

  void upsertEndpoint(EndpointRule endpoint, {String? previousId}) {
    final endpoints = [...definition.endpoints];
    final index = previousId == null
        ? -1
        : endpoints.indexWhere((item) => item.id == previousId);
    if (index < 0) {
      endpoints.add(endpoint);
    } else {
      endpoints[index] = endpoint;
    }

    if (previousId != null && previousId != endpoint.id) {
      for (var i = 0; i < endpoints.length; i++) {
        endpoints[i] = endpoints[i].retarget(previousId, endpoint.id);
      }
    }

    definition = definition.copyWith(endpoints: endpoints);
    notifyListeners();
  }

  void removeEndpoint(EndpointRule endpoint) {
    final endpoints = definition.endpoints
        .where((item) => item.id != endpoint.id)
        .map((item) => item.retarget(endpoint.id, null))
        .toList();
    definition = definition.copyWith(endpoints: endpoints);
    notifyListeners();
  }
}

/// 新建或导入时使用的空白站点。名称和地址留空，保存前需要补上。
SiteDefinition buildEmptySiteDefinition(String id) => SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: SiteMeta(id: id),
);
