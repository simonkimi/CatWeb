import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../media/image_save_backend.dart';
import '../media/image_save_service.dart';
import 'settings.dart';

/// Owns interactive setup. ImageSaveService itself never presents UI.
final class ImageSaveSettingsController extends ChangeNotifier {
  ImageSaveSettingsController({
    required this.settings,
    required this._backend,
    required this._service,
  }) {
    settings.imageSaveMode.addListener(refresh);
    settings.imageSaveDirectory.addListener(refresh);
    refresh();
  }

  final SettingService settings;
  final ImageSaveBackend _backend;
  final ImageSaveService _service;
  bool get supportsAlbum => imageAlbumSupported(_backend.platform);
  ImageSaveReadiness? readiness;
  bool busy = false;
  Object? error;
  bool _disposed = false;
  int _revision = 0;

  ImageSaveDirectory? get directory {
    try {
      return ImageSaveDirectory.fromJson(
        jsonDecode(settings.imageSaveDirectory.value),
        _backend.platform,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() async {
    final revision = ++_revision;
    final result = await _service.check();
    if (_disposed || revision != _revision) return;
    readiness = result;
    notifyListeners();
  }

  Future<void> selectDirectory() => _run(() async {
    final selected = await _backend.selectDirectory();
    if (selected == null) return;
    final previous = directory;
    try {
      final status = await _backend.check(ImageSaveMode.directory, selected);
      if (!status.ready) throw StateError(status.reason.name);
      await settings.imageSaveDirectory.setAndPersist(
        jsonEncode(selected.toJson()),
      );
    } catch (_) {
      if (selected.credential != previous?.credential) {
        try {
          await _backend.releaseDirectory(selected);
        } catch (_) {
          /* Preserve setup failure. */
        }
      }
      rethrow;
    }
    if (previous != null && previous.credential != selected.credential) {
      await _backend.releaseDirectory(previous);
    }
  });

  Future<void> requestAlbumAuthorization() =>
      _run(_backend.requestAlbumAuthorization);

  Future<void> _run(Future<void> Function() operation) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (e) {
      error = e;
    } finally {
      if (!_disposed) {
        busy = false;
        await refresh();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    settings.imageSaveMode.removeListener(refresh);
    settings.imageSaveDirectory.removeListener(refresh);
    super.dispose();
  }
}
