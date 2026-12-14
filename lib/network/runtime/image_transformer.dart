import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/site_runtime/processor_fingerprint.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/errors.dart' as native_error;
import 'package:synchronized/synchronized.dart';

const imageTransformKey = 'catweb.imageTransform';

/// One immutable copy of the rule per session. Image metadata stays independent
/// of headers and of any context rewritten by the network processors.
final class ImageTransformer {
  ImageTransformer(ImageTransformerRule rule)
    : script = rule.script,
      fingerprint = processorFingerprint(['rect-v1', rule.id, rule.script]);

  final String script;
  final String fingerprint;
}

final class ImageTransformRequest {
  const ImageTransformRequest(
    this.transformer,
    this.url,
    this.variant,
    this.context,
  );
  final ImageTransformer transformer;
  final String url;
  final String variant;
  final Map<String, Object?> context;

  // Serialize decode work, not downloads. An abandoned request waiting for
  // this lock must not allocate a decoded image.
  static final _decode = Lock();

  Future<Uint8List?> apply(List<int> bytes, void Function() check) =>
      _decode.synchronized(() async {
        check();
        try {
          return await native.runImageTransformer(
            source: transformer.script,
            bytes: bytes,
            url: url,
            variant: variant,
            contextJson: jsonEncode(context),
          );
        } on native_error.ParseError catch (error) {
          throw ImageTransformException(error.message);
        }
      });
}

final class ImageTransformException implements Exception {
  const ImageTransformException(this.message);
  final String message;

  @override
  String toString() => message;
}
