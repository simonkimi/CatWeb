import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/src/rust/api/parser.dart' show TranslationDictionary;
import 'package:catweb/src/rust/api/translation.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

typedef TranslationDictionaryLoader = Future<TranslationDictionary> Function({
  required String path,
});

/// A binding remains removable even when its file or metadata is damaged.
final class SiteTranslationInfo {
  const SiteTranslationInfo({this.entryCount, this.error});

  final int? entryCount;
  final String? error;
}

/// Owns persistent JSON dictionaries and their native handles, independently of caches.
final class SiteTranslationService {
  SiteTranslationService({
    required this.directory,
    this.openDictionary = openTranslationDictionary,
    this.onError,
  });

  final String directory;
  final TranslationDictionaryLoader openDictionary;
  final ValueChanged<String>? onError;
  final Map<String, Lock> _locks = {};
  final Map<String, _OpenDictionary> _opened = {};
  final Map<String, String> _reportedErrors = {};
  Future<void>? _disposeFuture;

  Directory _siteDirectory(String uuid) {
    if (uuid.isEmpty ||
        uuid == '.' ||
        uuid == '..' ||
        uuid.contains('/') ||
        uuid.contains(r'\')) {
      throw ArgumentError.value(uuid, 'uuid', 'Invalid site UUID');
    }
    return Directory(p.join(directory, uuid));
  }

  File _metadata(String uuid) =>
      File(p.join(_siteDirectory(uuid).path, 'metadata.json'));

  File _dictionaryFile(String uuid) =>
      File(p.join(_siteDirectory(uuid).path, 'dictionary.json'));

  Future<T> _synchronized<T>(String uuid, Future<T> Function() action) {
    if (_disposeFuture != null) {
      throw StateError('Translation service disposed');
    }
    _siteDirectory(uuid);
    return _locks.putIfAbsent(uuid, Lock.new).synchronized(() {
      if (_disposeFuture != null) {
        throw StateError('Translation service disposed');
      }
      return action();
    });
  }

  Future<SiteTranslationInfo?> info(String uuid) =>
      _synchronized(uuid, () async {
        if (!await _metadata(uuid).exists()) return null;
        try {
          final opened = await _load(uuid);
          return SiteTranslationInfo(entryCount: opened!.entryCount);
        } catch (error) {
          return SiteTranslationInfo(error: '无法读取词典：$error');
        }
      });

  /// Streams into private storage before validating and committing the binding.
  Future<void> importDictionary(String uuid, Stream<List<int>> bytes) =>
      _synchronized(uuid, () async {
        final metadata = _metadata(uuid);
        if (await metadata.exists()) throw StateError('请先移除已导入的词典');
        final siteDirectory = _siteDirectory(uuid);
        await siteDirectory.create(recursive: true);
        final temporary = File(p.join(siteDirectory.path, 'import.json'));
        final temporaryMetadata = File(
          p.join(siteDirectory.path, 'metadata.tmp'),
        );
        final target = _dictionaryFile(uuid);
        TranslationDictionary? dictionary;
        var committed = false;
        try {
          final sink = temporary.openWrite();
          try {
            await sink.addStream(bytes);
            await sink.flush();
          } finally {
            await sink.close();
          }
          dictionary = await openDictionary(path: temporary.path);
          final count = await translationDictionaryEntryCount(
            dictionary: dictionary,
          );
          dictionary.dispose();
          dictionary = null;
          // A prior interrupted import may have left an unbound file behind.
          if (await target.exists()) await target.delete();
          await temporary.rename(target.path);
          await temporaryMetadata.writeAsString(
            jsonEncode({'entryCount': count}),
            flush: true,
          );
          await temporaryMetadata.rename(metadata.path);
          committed = true;
          _reportedErrors.remove(uuid);
        } finally {
          dictionary?.dispose();
          for (final file in [
            temporary,
            temporaryMetadata,
            if (!committed) target,
          ]) {
            if (await file.exists()) await file.delete();
          }
        }
      });

  /// Blocks new parses while existing users finish, then closes and deletes the dictionary.
  Future<void> remove(String uuid) => _synchronized(uuid, () async {
    final opened = _opened.remove(uuid);
    await opened?.close();
    final siteDirectory = _siteDirectory(uuid);
    if (await siteDirectory.exists()) {
      await siteDirectory.delete(recursive: true);
    }
    _reportedErrors.remove(uuid);
  });

  /// Pins a handle until the entire native parse finishes, including failures.
  Future<T> withDictionary<T>(
    String uuid,
    Future<T> Function(TranslationDictionary? dictionary) parse,
  ) async {
    final opened = await _synchronized(uuid, () async {
      try {
        final opened = await _load(uuid);
        opened?.acquire();
        return opened;
      } catch (error) {
        final message = '词典加载失败，已使用原文：$error';
        if (_reportedErrors[uuid] != message) {
          _reportedErrors[uuid] = message;
          onError?.call(message);
        }
        return null;
      }
    });
    try {
      return await parse(opened?.dictionary);
    } finally {
      opened?.release();
    }
  }

  Future<_OpenDictionary?> _load(String uuid) async {
    if (_opened[uuid] case final opened?) return opened;
    final metadata = _metadata(uuid);
    if (!await metadata.exists()) return null;
    final json = jsonDecode(await metadata.readAsString());
    if (json is! Map || json['entryCount'] is! int || json['entryCount'] < 0) {
      throw const FormatException('词典元数据无效');
    }
    final dictionary = await openDictionary(path: _dictionaryFile(uuid).path);
    try {
      final count = await translationDictionaryEntryCount(
        dictionary: dictionary,
      );
      return _opened[uuid] = _OpenDictionary(dictionary, count);
    } catch (_) {
      dictionary.dispose();
      rethrow;
    }
  }

  /// Call after site sessions have been drained. Files remain for the next run.
  Future<void> dispose() => _disposeFuture ??= _close();

  Future<void> _close() async {
    // Drain imports, removals, and handle acquisitions already in progress.
    await Future.wait(_locks.values.map((lock) => lock.synchronized(() {})));
    await Future.wait(_opened.values.map((opened) => opened.close()));
    _opened.clear();
  }
}

final class _OpenDictionary {
  _OpenDictionary(this.dictionary, this.entryCount);

  final TranslationDictionary dictionary;
  final int entryCount;
  int _users = 0;
  Completer<void>? _idle;

  void acquire() {
    if (_users++ == 0) _idle = Completer<void>();
  }

  void release() {
    if (--_users == 0) _idle!.complete();
  }

  Future<void> close() async {
    if (_users != 0) await _idle!.future;
    dictionary.dispose();
  }
}
