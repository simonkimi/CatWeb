import 'package:cupertino_ui/cupertino_ui.dart';

/// 规则中的站点图标，支持 ICO 等 Flutter 可解码的图片格式。
/// 空值不占位，解码或下载失败时显示默认图标。
class SiteIcon extends StatelessWidget {
  const SiteIcon({super.key, required this.source, this.size = 20});

  final String source;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = source.trim();
    if (value.isEmpty) return const SizedBox.shrink();

    final fallback = Icon(CupertinoIcons.globe, size: size);
    ImageProvider? provider;
    try {
      final uri = Uri.parse(value);
      if (uri.scheme == 'data') {
        final data = uri.data;
        if (data != null &&
            data.mimeType.startsWith('image/') &&
            data.isBase64) {
          provider = MemoryImage(data.contentAsBytes());
        }
      } else if ((uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        provider = NetworkImage(uri.toString());
      }
    } on FormatException {
      // 无效的 data URL 不影响规则启用和标题显示。
    }

    return SizedBox.square(
      dimension: size,
      child: provider == null
          ? fallback
          : Image(
              image: provider,
              width: size,
              height: size,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
