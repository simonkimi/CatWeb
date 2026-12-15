import 'dart:ui';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/env.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DarkImage extends StatelessWidget {
  const DarkImage({
    super.key,
    required this.image,
    this.fit,
    this.loadingBuilder,
  });

  final ImageProvider image;
  final BoxFit? fit;
  final ImageLoadingBuilder? loadingBuilder;

  @override
  Widget build(BuildContext context) {
    return _ImageDarkMask(
      child: Image(image: image, fit: fit, loadingBuilder: loadingBuilder),
    );
  }
}

class DarkWidget extends StatelessWidget {
  const DarkWidget({super.key, required this.child, this.width, this.height});

  final Widget child;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return _ImageDarkMask(child: child);
  }
}

class _ImageDarkMask extends StatelessWidget {
  const _ImageDarkMask({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingService>();
    final siteSettings =
        context.read<ValueNotifier<SiteSettings>?>() ??
        context.read<SiteService>().siteSettings;
    return ListenableBuilder(
      listenable: Listenable.merge([
        settings.imageMaskInDarkMode,
        siteSettings,
      ]),
      builder: (context, child) {
        final displayed = _blurPreview(child!);
        final enabled = siteSettings.value.imageMask(settings);
        if (!enabled || !context.isDarkMode) return displayed;
        return ColorFiltered(
          colorFilter: const ColorFilter.mode(Colors.black26, BlendMode.dstOut),
          child: displayed,
        );
      },
      child: child,
    );
  }
}

const _previewBlurSigma = 60.0;

Widget _blurPreview(Widget child) {
  if (!debugBlurImageEnabled) return child;
  return ClipRect(
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: _previewBlurSigma,
        sigmaY: _previewBlurSigma,
      ),
      child: child,
    ),
  );
}
