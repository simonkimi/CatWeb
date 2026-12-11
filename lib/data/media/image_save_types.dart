import 'package:flutter/foundation.dart';

/// The value is deliberately independent of UI text and platform error codes.
enum ImageSaveReason {
  ready,
  notConfigured,
  directoryNotSelected,
  notRequested,
  denied,
  restricted,
  authorizationExpired,
  targetUnavailable,
  checkFailed,
  invalidInput,
  unsupportedFormat,
  noSpace,
  io,
}

final class ImageSaveReadiness {
  const ImageSaveReadiness({
    required this.configured,
    required this.authorized,
    required this.reason,
    this.diagnostic,
  });

  final bool configured;
  final bool authorized;
  final ImageSaveReason reason;
  final Object? diagnostic;
  bool get ready => configured && authorized && reason == ImageSaveReason.ready;
}

final class ImageSaveResult {
  const ImageSaveResult.success({required this.fileName, this.identifier})
    : reason = ImageSaveReason.ready,
      diagnostic = null;
  const ImageSaveResult.failure(this.reason, {this.diagnostic})
    : fileName = null,
      identifier = null;

  bool get success => reason == ImageSaveReason.ready;
  final ImageSaveReason reason;
  final String? fileName;

  /// An opaque platform identifier, not necessarily a filesystem path.
  final String? identifier;
  final Object? diagnostic;
}

final class ImageSaveDirectory {
  const ImageSaveDirectory({
    required this.platform,
    required this.credential,
    required this.displayName,
  });

  final TargetPlatform platform;

  /// Android tree URI, Apple base64 bookmark, or desktop absolute path.
  final String credential;
  final String displayName;

  Map<String, Object> toJson() => {
    'platform': platform.name,
    'credential': credential,
    'displayName': displayName,
  };

  static ImageSaveDirectory? fromJson(Object? json, TargetPlatform platform) {
    if (json is! Map ||
        json['platform'] != platform.name ||
        json['credential'] is! String ||
        (json['credential'] as String).isEmpty ||
        json['displayName'] is! String) {
      return null;
    }
    return ImageSaveDirectory(
      platform: platform,
      credential: json['credential'] as String,
      displayName: json['displayName'] as String,
    );
  }
}

bool imageAlbumSupported(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
