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

  void upsertAction(ActionRule rule) {
    final actions = {
      for (final action in definition.actions) action.id: action,
    };
    actions[rule.id] = rule;
    definition = definition.copyWith(actions: actions.values.toList());
    notifyListeners();
  }

  bool removeAction(String id) {
    if (definition.endpoints.any(
      (page) => page.actionBindings.any((binding) => binding.actionId == id),
    )) {
      return false;
    }
    definition = definition.copyWith(
      actions: [
        for (final action in definition.actions)
          if (action.id != id) action,
      ],
    );
    notifyListeners();
    return true;
  }

  void upsertTransformer(ImageTransformerRule rule) {
    final rules = {
      for (final r in definition.imageTransformers) r.id: r,
      rule.id: rule,
    };
    definition = definition.copyWith(imageTransformers: rules.values.toList());
    notifyListeners();
  }

  void removeTransformer(String id) {
    if (definition.parsers.any(
      (p) => p.config.imageTransforms.containsValue(id),
    )) {
      return;
    }
    definition = definition.copyWith(
      imageTransformers: [
        for (final rule in definition.imageTransformers)
          if (rule.id != id) rule,
      ],
    );
    notifyListeners();
  }

  void upsertParser(
    ParserRule parser, {
    String? previousId,
    List<ImageTransformerRule>? transformers,
  }) {
    final parsers = [...definition.parsers];
    final index = previousId == null
        ? -1
        : parsers.indexWhere((item) => item.id == previousId);
    if (index < 0) {
      parsers.add(parser);
    } else {
      parsers[index] = parser;
    }

    definition = definition.copyWith(
      parsers: parsers,
      imageTransformers: transformers ?? definition.imageTransformers,
    );
    notifyListeners();
  }

  void removeParser(ParserRule parser) {
    definition = definition.copyWith(
      parsers: definition.parsers
          .where((item) => item.id != parser.id)
          .toList(),
    );
    notifyListeners();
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

    definition = definition.copyWith(endpoints: endpoints);
    notifyListeners();
  }

  void removeEndpoint(EndpointRule endpoint) {
    final endpoints = definition.endpoints
        .where((item) => item.id != endpoint.id)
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
