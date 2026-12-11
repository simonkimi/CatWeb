import 'dart:io';

import 'package:catweb/data/controller/settings.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'image_save_types.dart';

/// Infrastructure interface; permission prompts are called only by settings UI.
abstract interface class ImageSaveBackend {
  TargetPlatform get platform;
  Future<ImageSaveReadiness> check(
    ImageSaveMode mode,
    ImageSaveDirectory? directory,
  );
  Future<ImageSaveResult> save(
    ImageSaveMode mode,
    ImageSaveDirectory? directory,
    Uint8List bytes,
    String fileName,
    String mimeType,
  );
  Future<ImageSaveDirectory?> selectDirectory();
  Future<void> releaseDirectory(ImageSaveDirectory directory);
  Future<void> requestAlbumAuthorization();
}

ImageSaveBackend createImageSaveBackend() =>
    PlatformImageSaveBackend(defaultTargetPlatform);

final class PlatformImageSaveBackend implements ImageSaveBackend {
  PlatformImageSaveBackend(this.platform);
  @override
  final TargetPlatform platform;
  static const _channel = MethodChannel('ink.z31.catweb/image_save');
  bool get _desktop =>
      platform == TargetPlatform.windows || platform == TargetPlatform.linux;

  @override
  Future<ImageSaveReadiness> check(
    ImageSaveMode mode,
    ImageSaveDirectory? directory,
  ) async {
    if (_desktop) {
      try {
        final dir = Directory(directory!.credential);
        if (!await dir.exists()) {
          return const ImageSaveReadiness(
            configured: true,
            authorized: false,
            reason: ImageSaveReason.targetUnavailable,
          );
        }
        final probe = File(
          p.join(dir.path, '.catweb-write-check-${const Uuid().v4()}'),
        );
        var created = false;
        try {
          await probe.create(exclusive: true);
          created = true;
          await probe.writeAsBytes([0], flush: true);
        } finally {
          if (created) await probe.delete();
        }
        return const ImageSaveReadiness(
          configured: true,
          authorized: true,
          reason: ImageSaveReason.ready,
        );
      } on FileSystemException catch (error) {
        return ImageSaveReadiness(
          configured: true,
          authorized: false,
          reason: imageSaveErrorReason(error),
          diagnostic: error,
        );
      }
    }
    final response = await _channel.invokeMapMethod<String, dynamic>('check', {
      'mode': mode.name,
      'credential': directory?.credential,
    });
    return ImageSaveReadiness(
      configured: true,
      authorized: response?['authorized'] == true,
      reason: _reason(response?['reason']),
    );
  }

  @override
  Future<ImageSaveDirectory?> selectDirectory() async {
    if (_desktop) {
      final uri = await FilePicker.pickDirectory();
      if (uri == null) return null;
      final path = uri.toFilePath();
      return ImageSaveDirectory(
        platform: platform,
        credential: path,
        displayName: path,
      );
    }
    final response = await _channel.invokeMapMethod<String, dynamic>(
      'selectDirectory',
    );
    if (response == null) return null;
    return ImageSaveDirectory(
      platform: platform,
      credential: response['credential'] as String,
      displayName: response['displayName'] as String,
    );
  }

  @override
  Future<void> releaseDirectory(ImageSaveDirectory directory) async {
    if (!_desktop) {
      await _channel.invokeMethod<void>('releaseDirectory', {
        'credential': directory.credential,
      });
    }
  }

  @override
  Future<void> requestAlbumAuthorization() =>
      _channel.invokeMethod<void>('requestAlbumAuthorization');

  @override
  Future<ImageSaveResult> save(
    ImageSaveMode mode,
    ImageSaveDirectory? directory,
    Uint8List bytes,
    String fileName,
    String mimeType,
  ) async {
    if (_desktop) {
      final extension = p.extension(fileName);
      final stem = p.basenameWithoutExtension(fileName);
      for (var suffix = 0; suffix < 10000; suffix++) {
        final name = suffix == 0 ? fileName : '$stem ($suffix)$extension';
        final file = File(p.join(directory!.credential, name));
        try {
          await file.create(exclusive: true);
        } on FileSystemException {
          if (await FileSystemEntity.type(file.path, followLinks: false) !=
              FileSystemEntityType.notFound) {
            continue;
          }
          rethrow;
        }
        try {
          await file.writeAsBytes(bytes, flush: true);
          return ImageSaveResult.success(
            fileName: name,
            identifier: file.uri.toString(),
          );
        } catch (_) {
          try {
            await file.delete();
          } catch (_) {
            /* Preserve the write error. */
          }
          rethrow;
        }
      }
      return const ImageSaveResult.failure(
        ImageSaveReason.io,
        diagnostic: 'Too many filename collisions',
      );
    }
    final response = await _channel.invokeMapMethod<String, dynamic>('save', {
      'mode': mode.name,
      'credential': directory?.credential,
      'bytes': bytes,
      'fileName': fileName,
      'mimeType': mimeType,
    });
    if (response?['fileName'] is! String) {
      return const ImageSaveResult.failure(ImageSaveReason.io);
    }
    return ImageSaveResult.success(
      fileName: response!['fileName'] as String,
      identifier: response['identifier'] as String?,
    );
  }
}

ImageSaveReason _reason(Object? value) =>
    ImageSaveReason.values.asNameMap()[value] ?? ImageSaveReason.checkFailed;

ImageSaveReason imageSaveErrorReason(Object error) {
  if (error is PlatformException) {
    return _reason(error.code) == ImageSaveReason.checkFailed
        ? ImageSaveReason.io
        : _reason(error.code);
  }
  if (error is FileSystemException) {
    if (Platform.isWindows) {
      return switch (error.osError?.errorCode) {
        5 || 19 || 32 => ImageSaveReason.denied,
        2 || 3 || 15 || 21 || 53 => ImageSaveReason.targetUnavailable,
        39 || 112 => ImageSaveReason.noSpace,
        _ => ImageSaveReason.io,
      };
    }
    return switch (error.osError?.errorCode) {
      13 || 1 || 30 => ImageSaveReason.denied,
      2 || 19 || 20 => ImageSaveReason.targetUnavailable,
      28 || 122 => ImageSaveReason.noSpace,
      _ => ImageSaveReason.io,
    };
  }
  return ImageSaveReason.io;
}
