import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'demo.dart';

/// Test-only controls. Task progress and file ownership live in the native session.
class OfflinePanel extends StatefulWidget {
  const OfflinePanel(this.demo, this.switchTo, {super.key});
  final DemoSession demo;
  final Future<void> Function(String) switchTo;
  @override
  State<OfflinePanel> createState() => _PanelState();
}

class _PanelState extends State<OfflinePanel> {
  late final client = widget.demo.current!;
  late final service = client.downloads!;
  late String quality = client.display['quality'] ?? 'image';
  List tasks = [];
  String? error;
  final watching = <String>{};
  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final list = await service.command({'op': 'list'}) as List;
    if (!mounted) return;
    setState(() => tasks = list);
    for (final t in tasks) {
      if (['queued', 'collecting', 'downloading'].contains(t['status']) &&
          watching.add(t['id'])) {
        watch(t);
      }
    }
  }

  Future<void> watch(dynamic task) async {
    final id = task['id'];
    try {
      while (mounted &&
          ['queued', 'collecting', 'downloading'].contains(task['status'])) {
        task = await service.command({
          'op': 'watch',
          'id': id,
          'revision': task['revision'],
        });
        if (mounted) {
          setState(
            () =>
                tasks = [for (final row in tasks) row['id'] == id ? task : row],
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      watching.remove(id);
    }
  }

  Future<void> execute(String op, [String? id]) async {
    try {
      await service.command({
        'op': op,
        'id': ?id,
        if (op == 'submit')
          'source': {...client.current!.offlineSource!, 'quality': quality},
      });
      await reload();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  void read(dynamic task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('离线阅读')),
          body: PageView.builder(
            itemCount: task['total'],
            itemBuilder: (_, index) => FutureBuilder(
              future: service.command({
                'op': 'page',
                'id': task['id'],
                'index': index,
              }),
              builder: (_, snap) => snap.hasData
                  ? OfflinePicture(snap.data['path'])
                  : Center(
                      child: Text(snap.hasError ? '此图片尚未缓存或文件缺失' : '加载中…'),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('离线测试')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          children: [
            for (final site in ['EH', 'Safebooru', 'JM'])
              OutlinedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await widget.switchTo(site);
                },
                child: Text(site),
              ),
          ],
        ),
        if (client.current?.offlineSource != null)
          Wrap(
            spacing: 16,
            children: [
              DropdownButton<String>(
                value: quality,
                items: [
                  for (final opt in {
                    'image': '默认',
                    'largerImage': '高清',
                    'rawImage': '原图',
                  }.entries)
                    DropdownMenuItem(value: opt.key, child: Text(opt.value)),
                ],
                onChanged: (v) => setState(() => quality = v!),
              ),
              FilledButton(
                onPressed: () => execute('submit'),
                child: const Text('缓存当前 Reader'),
              ),
            ],
          )
        else
          const Text('进入阅读器后可提交缓存任务'),
        TextButton(
          onPressed: () => execute('clear'),
          child: const Text('清理在线缓存'),
        ),
        if (error != null) Text(error!),
        for (final t in tasks)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${t['source']['readerId']} · ${t['source']['quality']}",
                  ),
                  Text(
                    "${t['status']}   ${t['completed']} / ${t['total']}   ${t['bytes']} B",
                  ),
                  if (t['error'] != null) Text(t['error']),
                  Wrap(
                    children: [
                      if (t['completed'] > 0)
                        TextButton(
                          onPressed: () => read(t),
                          child: const Text('阅读'),
                        ),
                      for (final e in {
                        'downloading': 'pause',
                        'paused': 'resume',
                        'queued': 'cancel',
                        'collecting': 'cancel',
                      }.entries)
                        if (e.key == t['status'])
                          TextButton(
                            onPressed: () => execute(e.value, t['id']),
                            child: Text(
                              {
                                'pause': '暂停',
                                'resume': '继续',
                                'cancel': '取消',
                              }[e.value]!,
                            ),
                          ),
                      if ([
                        'failed',
                        'complete',
                        'paused',
                      ].contains(t['status']))
                        TextButton(
                          onPressed: () => execute('delete', t['id']),
                          child: const Text('删除'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class OfflinePicture extends StatelessWidget {
  const OfflinePicture(this.path, {super.key, this.onDecoded});
  final String path;
  final VoidCallback? onDecoded;

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    child: Image.file(
      File(path),
      frameBuilder: (_, child, frame, _) {
        if (frame != null) onDecoded?.call();
        return child;
      },
    ),
  );
}
