import 'package:collection/collection.dart';

import 'rule_version.dart';
import 'site_definition.dart';

/// 比较已经编译过的规则。只提取适合在预览中显示的信息。
class RuleChanges {
  RuleChanges(this.before, this.after)
    : current = RuleVersion.tryParse(before.meta.version)!,
      incoming = RuleVersion.tryParse(after.meta.version)!;

  final SiteDefinition before, after;
  final RuleVersion current, incoming;

  String get action => switch (incoming.compareTo(current)) {
    > 0 => '升级',
    < 0 => '降级',
    _ => '覆盖',
  };

  late final groups = _summarize();

  Map<String, List<String>> _summarize() {
    final result = <String, List<String>>{};
    void add(String group, String text) => (result[group] ??= []).add(text);
    String display(String value) => value.isEmpty ? '无' : value;
    void basic(String field, String old, String next) {
      if (old != next) {
        add('基础信息', '$field  ${display(old)} → ${display(next)}');
      }
    }

    final a = before.meta, b = after.meta;
    final x = before.options, y = after.options;
    basic('名称', a.name, b.name);
    basic('站点地址', a.baseUrl, b.baseUrl);
    basic('作者', a.author, b.author);
    basic('简介', a.description, b.description);
    basic('支持地址', a.supportUrl, b.supportUrl);
    basic('下载地址', before.update.downloadURL, after.update.downloadURL);
    basic('更新地址', before.update.updateURL, after.update.updateURL);
    if (x.icon != y.icon) add('基础信息', '图标已修改');

    void items<T>(
      String group,
      List<T> old,
      List<T> next,
      String Function(T) id,
      String Function(T) name,
    ) {
      final left = {for (final item in old) id(item): item};
      final right = {for (final item in next) id(item): item};
      String label(T item) => name(item).isEmpty ? id(item) : name(item);
      for (final item in old) {
        if (!right.containsKey(id(item))) add(group, '删除 · ${label(item)}');
      }
      for (final item in next) {
        final previous = left[id(item)];
        if (previous == null) {
          add(group, '新增 · ${label(item)}');
        } else if (previous != item) {
          final from = label(previous), to = label(item);
          add(group, '修改 · ${from == to ? to : '$from → $to'}');
        }
      }
      if (!const IterableEquality<String>().equals(
        left.keys.where(right.containsKey),
        right.keys.where(left.containsKey),
      )) {
        add(group, '顺序已调整');
      }
    }

    items('页面', before.endpoints, after.endpoints, (e) => e.id, (e) => e.name);
    items('解析器', before.parsers, after.parsers, (e) => e.id, (e) => e.name);
    items('自定义动作', before.actions, after.actions, (e) => e.id, (e) => e.title);
    items(
      '图片转换器',
      before.imageTransformers,
      after.imageTransformers,
      (e) => e.id,
      (e) => e.name,
    );
    items('镜像组', x.mirrorGroups, y.mirrorGroups, (e) => e.id, (e) => e.id);
    void domains(String group, List<String> old, List<String> next) {
      for (final host in next.toSet().difference(old.toSet())) {
        add(group, '新增 · $host');
      }
      for (final host in old.toSet().difference(next.toSet())) {
        add(group, '删除 · $host');
      }
    }

    domains('允许访问的域名', x.activeDomains, y.activeDomains);
    final oldGroups = {for (final g in x.mirrorGroups) g.id: g.origins};
    final newGroups = {for (final g in y.mirrorGroups) g.id: g.origins};
    for (final id in {...oldGroups.keys, ...newGroups.keys}) {
      domains(
        '镜像地址 · $id',
        oldGroups[id] ?? const [],
        newGroups[id] ?? const [],
      );
    }
    if (x.ignoreCertificate != y.ignoreCertificate) {
      add('安全选项', y.ignoreCertificate ? '开启忽略证书错误' : '关闭忽略证书错误');
    }
    if (x.disableSafeMode != y.disableSafeMode) {
      add('安全选项', y.disableSafeMode ? '新建配置默认关闭安全模式' : '新建配置默认跟随全局安全设置');
    }
    if (!const ListEquality<DomainValueRule>().equals(x.headers, y.headers)) {
      add('网络配置', '请求头已修改');
    }
    if (!const ListEquality<DomainValueRule>().equals(x.cookies, y.cookies)) {
      add('网络配置', 'Cookie 已修改');
    }
    if (x.cacheMode != y.cacheMode || x.cacheDays != y.cacheDays) {
      add('网络配置', '缓存策略已修改');
    }
    if (x.requestProcessor != y.requestProcessor) add('网络配置', '请求处理器已修改');
    if (x.responseProcessor != y.responseProcessor) add('网络配置', '响应处理器已修改');
    return result;
  }
}
