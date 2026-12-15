import 'package:flutter/services.dart';
import 'package:public_suffix/public_suffix.dart';

import 'active_request_hosts.dart';
import 'site_definition.dart';

const publicSuffixListAsset = 'assets/public_suffix_list.dat';

enum RuleRisk {
  low('低风险'),
  medium('中风险'),
  high('高风险');

  const RuleRisk(this.label);

  final String label;
}

Future<void>? _loadingSuffixes;

/// 从 assets 载入公共后缀列表。重复调用会复用同一次加载。
Future<void> loadBundledPublicSuffixList() {
  if (DefaultSuffixRules.hasInitialised()) return Future<void>.value();
  return _loadingSuffixes ??= _readBundledPublicSuffixList();
}

Future<void> _readBundledPublicSuffixList() async {
  final rules = await rootBundle.loadString(publicSuffixListAsset);
  if (!DefaultSuffixRules.hasInitialised()) {
    DefaultSuffixRules.initFromString(rules);
  }
}

class RuleRiskReason {
  const RuleRiskReason(this.level, this.message);

  final RuleRisk level;
  final String message;
}

class RuleRiskReport {
  const RuleRiskReport(this.reasons);

  final List<RuleRiskReason> reasons;

  RuleRisk get level {
    var highest = RuleRisk.low;
    for (final reason in reasons) {
      if (reason.level.index > highest.index) highest = reason.level;
    }
    return highest;
  }
}

/// 汇总规则风险。禁用安全模式为高风险，忽略证书和跨注册域白名单为中风险。
RuleRiskReport assessRuleRisk(SiteDefinition definition) {
  final options = definition.options;
  final reasons = <RuleRiskReason>[
    if (options.disableSafeMode)
      const RuleRiskReason(RuleRisk.high, '已开启禁用安全模式，导入后默认关闭安全模式'),
    if (options.ignoreCertificate)
      const RuleRiskReason(RuleRisk.medium, '已开启忽略证书错误'),
    if (options.mirrorGroups.isNotEmpty)
      const RuleRiskReason(RuleRisk.medium, '当前规则配置了多个镜像站点, 请确认这些镜像站点是否属于主站点'),
    ..._domainReasons(definition),
  ];
  return RuleRiskReport(reasons);
}

List<RuleRiskReason> _domainReasons(SiteDefinition definition) {
  final domains = definition.options.activeDomains;
  if (domains.isEmpty) return const [];
  final base = normalizeActiveDomain(
    Uri.tryParse(definition.meta.baseUrl)?.host ?? '',
  );
  if (base == null) {
    return const [RuleRiskReason(RuleRisk.medium, '站点地址无法识别，无法核对白名单')];
  }
  final reasons = <RuleRiskReason>[];
  for (final extra in domains) {
    final shown = extra.trim();
    final host = normalizeActiveDomain(extra);
    if (host == null) {
      reasons.add(
        RuleRiskReason(
          RuleRisk.medium,
          shown.isEmpty ? '白名单为空，无法识别' : '白名单 $shown 无法识别',
        ),
      );
      continue;
    }
    if (!sameRegistrableDomain(base, host)) {
      reasons.add(RuleRiskReason(RuleRisk.medium, '白名单 $host 与主域名 $base 不匹配'));
    }
  }
  return reasons;
}

/// 与原先的域名判断相同：注册域相同，或两边都没有注册域时主机名相同。IP 只做精确比较。
bool sameRegistrableDomain(String left, String right) {
  if (!DefaultSuffixRules.hasInitialised()) {
    throw StateError('Public suffix list is not loaded');
  }
  final leftHost = normalizeActiveDomain(left) ?? '';
  final rightHost = normalizeActiveDomain(right) ?? '';
  if (leftHost.isEmpty || rightHost.isEmpty) return false;
  if (_isIp(leftHost) || _isIp(rightHost)) return leftHost == rightHost;
  final leftDomain = _registrable(leftHost);
  final rightDomain = _registrable(rightHost);
  if (leftDomain == null && rightDomain == null) {
    return leftHost == rightHost;
  }
  return leftDomain != null && leftDomain == rightDomain;
}

String? _registrable(String host) {
  try {
    return PublicSuffix(urlString: 'https://$host').domain;
  } on ArgumentError {
    return null;
  } on FormatException {
    return null;
  }
}

bool _isIp(String host) {
  if (host.contains(':')) return true;
  final parts = host.split('.');
  if (parts.length != 4) return false;
  for (final part in parts) {
    if (part.isEmpty || part.length > 3) return false;
    if (part.length > 1 && part.startsWith('0')) return false;
    final value = int.tryParse(part);
    if (value == null || value > 255) return false;
  }
  return true;
}
