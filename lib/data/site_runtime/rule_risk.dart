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

/// 没有白名单时为低风险。白名单里只要有主机和站点地址不是同一注册域，就是中风险。
/// 高风险留给以后的规则。
RuleRisk assessRuleRisk(SiteDefinition definition) {
  if (definition.options.activeDomains.isEmpty) return RuleRisk.low;
  final base = normalizeActiveDomain(
    Uri.tryParse(definition.meta.baseUrl)?.host ?? '',
  );
  if (base == null) return RuleRisk.medium;
  for (final extra in definition.options.activeDomains) {
    final host = normalizeActiveDomain(extra);
    if (host == null || !sameRegistrableDomain(base, host)) {
      return RuleRisk.medium;
    }
  }
  return RuleRisk.low;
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
