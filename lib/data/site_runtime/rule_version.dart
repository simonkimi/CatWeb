/// 仅支持三段十进制数字。空版本与 0.0.0 等价。
final class RuleVersion implements Comparable<RuleVersion> {
  RuleVersion._(this._parts);
  final List<String> _parts;
  static final _pattern = RegExp(
    r'^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$',
  );

  static RuleVersion? tryParse(String value) {
    if (value.isEmpty) value = '0.0.0';
    if (!_pattern.hasMatch(value)) return null;
    return RuleVersion._(value.split('.'));
  }

  @override
  int compareTo(RuleVersion other) {
    // 无前导零，先比较位数再比较数字字符，避免整数溢出。
    for (var i = 0; i < 3; i++) {
      final a = _parts[i], b = other._parts[i];
      if (a.length != b.length) return a.length.compareTo(b.length);
      if (a != b) return a.compareTo(b);
    }
    return 0;
  }

  @override
  String toString() => _parts.join('.');
}
