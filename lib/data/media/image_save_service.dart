import 'dart:convert';

import 'package:catweb/data/controller/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'image_save_backend.dart';
import 'image_save_types.dart';
export 'image_save_types.dart';

/// Saves already downloaded image bytes. Neither API opens UI or requests access.
final class ImageSaveService {
  ImageSaveService({required this._settings, required this._backend});

  final SettingService _settings;
  final ImageSaveBackend _backend;

  ImageSaveDirectory? _directory() {
    try {
      return ImageSaveDirectory.fromJson(
        jsonDecode(_settings.imageSaveDirectory.value),
        _backend.platform,
      );
    } catch (_) {
      return null;
    }
  }

  Future<ImageSaveReadiness> check() =>
      _check(_settings.imageSaveMode.value, _directory());

  Future<ImageSaveReadiness> _check(
    ImageSaveMode mode,
    ImageSaveDirectory? directory,
  ) async {
    if (kIsWeb ||
        mode == ImageSaveMode.unselected ||
        (mode == ImageSaveMode.album &&
            !imageAlbumSupported(_backend.platform)) ||
        _backend.platform == TargetPlatform.fuchsia) {
      return const ImageSaveReadiness(
        configured: false,
        authorized: false,
        reason: ImageSaveReason.notConfigured,
      );
    }
    if (mode == ImageSaveMode.directory && directory == null) {
      return const ImageSaveReadiness(
        configured: false,
        authorized: false,
        reason: ImageSaveReason.directoryNotSelected,
      );
    }
    try {
      return await _backend.check(mode, directory);
    } catch (error) {
      return ImageSaveReadiness(
        configured: true,
        authorized: false,
        reason: error is PlatformException
            ? imageSaveErrorReason(error)
            : ImageSaveReason.checkFailed,
        diagnostic: error,
      );
    }
  }

  Future<ImageSaveResult> saveImage({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    if (bytes.isEmpty ||
        !_validName(fileName) ||
        !RegExp(r'^image/[a-zA-Z0-9.+-]+$').hasMatch(mimeType)) {
      return const ImageSaveResult.failure(ImageSaveReason.invalidInput);
    }
    // Use one configuration snapshot throughout this operation.
    final mode = _settings.imageSaveMode.value;
    final directory = _directory();
    final readiness = await _check(mode, directory);
    if (!readiness.ready) {
      return ImageSaveResult.failure(
        readiness.reason,
        diagnostic: readiness.diagnostic,
      );
    }
    try {
      return await _backend.save(mode, directory, bytes, fileName, mimeType);
    } catch (error) {
      return ImageSaveResult.failure(
        imageSaveErrorReason(error),
        diagnostic: error,
      );
    }
  }

  static bool _validName(String name) =>
      name.isNotEmpty &&
      name.trim() == name &&
      name != '.' &&
      name != '..' &&
      !name.endsWith('.') &&
      !RegExp(r'[\x00-\x1f\x7f/\\:*?"<>|]').hasMatch(name) &&
      !RegExp(
        r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\.|$)',
        caseSensitive: false,
      ).hasMatch(name);
}
