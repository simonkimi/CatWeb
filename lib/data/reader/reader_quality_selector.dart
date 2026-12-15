import 'package:collection/collection.dart';

import '../controller/settings.dart';
import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';
import '../site_runtime/runtime_contracts.dart';

final class ReaderQualitySelector {
  ReaderQualitySelector(this.result, this.selected, {this.context});
  final RequestContext? context;
  final ImageReaderResult result;
  ImageQuality selected;

  bool canLoad(ImageQuality target) {
    if (target == ImageQuality.defaultQ) return false;
    final candidate = target == ImageQuality.original
        ? result.rawImage
        : result.largerImage;
    if (candidate?.url?.trim().isNotEmpty != true) return false;
    final current = image;
    bool sameImage(ImageResult? other) =>
        other != null &&
        other.url == current.url &&
        other.transformerId == current.transformerId &&
        const DeepCollectionEquality().equals(
          other.processingContext,
          current.processingContext,
        );
    final currentRank = [
      result.image,
      result.largerImage,
      result.rawImage,
    ].lastIndexWhere(sameImage);
    return target.index > currentRank && !sameImage(candidate);
  }

  ImageResult get image {
    final candidates = switch (selected) {
      ImageQuality.original => [
        result.rawImage,
        result.largerImage,
        result.image,
      ],
      ImageQuality.larger => [
        result.largerImage,
        result.image,
        result.rawImage,
      ],
      ImageQuality.defaultQ => [
        result.image,
        result.largerImage,
        result.rawImage,
      ],
    };
    for (final image in candidates) {
      if (image?.url?.trim().isNotEmpty == true) return image!;
    }
    return const ImageResult();
  }
}
