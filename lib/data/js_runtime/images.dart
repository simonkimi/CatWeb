import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/src/rust/api/js_runtime.dart' as native;

typedef ImageDataMap = Map<String, dynamic>;

/// Presentation ownership only. Native leases pin the exact file generation.
class ImageLease {
  ImageLease(this.owner, this.image, this.large, this.priority, bool refresh) {
    owner.active.add(this);
    ready = owner.zone.run(() => _load(refresh));
  }
  final InstallationImages owner;
  final ImageDataMap image;
  final bool large;
  int priority;
  final _registered = Completer<void>();
  Future<void> get registered => _registered.future;
  int? id;
  bool released = false;
  String? path;
  Uint8List? bytes;
  Object? failure;
  late final Future<void> ready;

  Future<void> _load(bool refresh) async {
    try {
      final lease = await owner.command({
        'op': 'acquire',
        'priority': priority,
        'refresh': refresh,
        'image': {
          ...image,
          'headers': {
            for (final group in [
              owner.defaults,
              image['headers'] as ImageDataMap? ?? {},
            ])
              for (final e in group.entries) e.key.toLowerCase(): e.value,
          },
        },
      }) as int;
      id = lease;
      _registered.complete();
      if (released) {
        await owner.command({'op': 'release', 'lease': lease});
        return;
      }
      final data =
          await owner.command({'op': 'wait', 'lease': lease}) as ImageDataMap;
      if (released) return;
      if (large) {
        path = data['path'];
      } else {
        bytes = await native.thumbnailBytes(
          installation: owner.installation,
          lease: lease,
        );
      }
      if (owner.audit) {
        if (owner.logged.add(data['flight'])) {
          for (final attempt in data['attempts']) {
            owner.records.add({
              'type': 'imageSend',
              ...attempt as ImageDataMap,
              'task': data['flight'],
            });
          }
        }
        owner.records.add({
          'type': 'imageBytes',
          'url': image['url'],
          'source': data['source'],
          'bytes': data['bytes'],
          'sha256': data['sha256'],
          'flight': data['flight'],
          'bridgeBytes': bytes?.length ?? 0,
          'file': large,
        });
      }
    } catch (e) {
      if (!_registered.isCompleted) _registered.complete();
      if (!released) failure = e;
    }
  }

  Future<void> reprioritize(int value) async {
    priority = value;
    await registered;
    if (!released && id != null) {
      await owner.command({'op': 'priority', 'lease': id, 'priority': value});
    }
  }

  Future<void> release() async {
    if (released) return;
    released = true;
    if (id != null) await owner.command({'op': 'release', 'lease': id});
    await ready;
    owner.active.remove(this);
  }
}

class InstallationImages {
  InstallationImages(this.installation);
  final native.InstallationSession installation;
  final defaults = <String, dynamic>{};
  final records = <ImageDataMap>[];
  final logged = <int>{};
  bool audit = true;
  final zone = Zone.current;
  final active = <ImageLease>{};
  bool closed = false;
  Future<dynamic> command(ImageDataMap data) async => jsonDecode(
    await native.imageCommand(
      installation: installation,
      request: jsonEncode(data),
    ),
  );
  ImageLease acquire(
    ImageDataMap image, {
    bool large = false,
    int priority = 1,
    bool refresh = false,
  }) {
    if (closed) throw StateError('image session closed');
    return ImageLease(this, image, large, priority, refresh);
  }

  Future<Uint8List> read(ImageDataMap image, {bool refresh = false}) async {
    final lease = acquire(image, refresh: refresh);
    try {
      await lease.ready;
      if (lease.failure != null) throw lease.failure!;
      return lease.bytes!;
    } finally {
      await lease.release();
    }
  }

  Future<void> close() async {
    closed = true;
    final pending = active.toList();
    await Future.wait(pending.map((l) => l.release()));
    await Future.wait(pending.map((l) => l.ready));
  }
}
