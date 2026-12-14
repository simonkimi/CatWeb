import '../controller/settings.dart';
import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';

final class ReaderQualitySelector {
  ReaderQualitySelector(this.result, this.selected);
  final ImageReaderResult result;
  ImageQuality selected;

  bool canLoad(ImageQuality target) {
    if (target == ImageQuality.defaultQ) return false;
    final candidate = target == ImageQuality.original
        ? result.rawImage
        : result.largerImage;
    if (candidate?.url?.trim().isNotEmpty != true) return false;
    final current = image;
    // A URL shared by multiple slots already has the highest of their qualities.
    final currentRank = [
      result.image,
      result.largerImage,
      result.rawImage,
    ].lastIndexWhere((image) => image?.url == current.url);
    return target.index > currentRank && candidate!.url != current.url;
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
