import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:catweb/utils/netscape_cookies.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class SiteDetailsPage extends StatefulWidget {
  const SiteDetailsPage({super.key, required this.site});

  final WebTableData site;

  @override
  State<SiteDetailsPage> createState() => _SiteDetailsPageState();
}

class _SiteDetailsPageState extends State<SiteDetailsPage> {
  static const _cacheTab = 2;

  late final Stream<WebTableData?> _site = context
      .read<DbService>()
      .webDao
      .watch(widget.site.id);
  Future<SiteCacheSize>? _cacheSize;
  bool _clearing = false;
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('站点详情'),
        transitionBetweenRoutes: false,
      ),
      child: StreamBuilder<WebTableData?>(
        stream: _site,
        initialData: widget.site,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('无法读取站点信息'));
          }
          final site = snapshot.data;
          if (site == null) {
            return const Center(child: Text('站点已删除'));
          }
          return CupertinoTabBarView(
            tabs: const [
              CupertinoTab('基础信息'),
              CupertinoTab('Cookies'),
              CupertinoTab('缓存'),
            ],
            onChanged: (index) {
              if (index == _cacheTab && !_clearing) _refreshCacheSize();
            },
            children: [
              _buildBasicInfo(site),
              _SiteCookiesTab(site: site),
              _buildCache(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBasicInfo(WebTableData site) {
    final blueprint = tryCompileSiteBlueprint(site.blueprint);
    return ListView(
      children: [
        CupertinoListSection.insetGrouped(
          children: [
            if (blueprint case final definition?) ...[
              CupertinoListTile(
                title: Text(definition.name),
                subtitle: Text(definition.baseUrl),
              ),
            ] else
              const CupertinoListTile(title: Text('无效规则，仅支持 schemaVersion 2')),
            CupertinoListTile(
              title: const Text('编辑规则'),
              trailing: const CupertinoListTileChevron(),
              onTap: () => context.to(RulesEditPage(db: site)),
            ),
            CupertinoListTile(
              title: Text(
                '分享规则',
                style: blueprint == null
                    ? TextStyle(
                        color: CupertinoColors.inactiveGray.resolveFrom(
                          context,
                        ),
                      )
                    : null,
              ),
              trailing: const Icon(CupertinoIcons.share, size: 20),
              onTap: blueprint == null
                  ? null
                  : () => _shareBlueprint(blueprint),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          children: [
            CupertinoListTile(
              title: Text(
                '删除站点',
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),
              onTap: _deleting
                  ? null
                  : () => _deleteSite(site, blueprint?.name ?? '无效站点'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _shareBlueprint(SiteDefinition blueprint) async {
    try {
      final output = const JsonEncoder.withIndent('  ')
          .convert(blueprint.toJson());
      await Clipboard.setData(ClipboardData(text: output));
      if (mounted) BotToast.showText(text: '蓝图 JSON 已复制到剪贴板');
    } catch (_) {
      if (mounted) BotToast.showText(text: '无法复制蓝图 JSON');
    }
  }

  Future<void> _deleteSite(WebTableData site, String name) async {
    setState(() => _deleting = true);
    try {
      final confirmed = await showCupertinoConfirmDialog(
        context: context,
        title: '删除站点',
        content: I.of(context).delete_confirm(name),
        confineText: I.of(context).delete,
        confineTextColor: CupertinoColors.systemRed.resolveFrom(context),
      );
      if (confirmed != true || !mounted) return;
      await context.read<DbService>().webDao.remove(site);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) context.pop();
    } catch (_) {
      if (mounted) BotToast.showText(text: '删除站点失败');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _refreshCacheSize() {
    setState(() {
      _cacheSize = _readCacheSize();
    });
  }

  Future<SiteCacheSize> _readCacheSize() {
    final result = context.read<GlobalService>().getCacheSize(widget.site.uuid);
    // FutureBuilder can subscribe on the next frame after a fast failure.
    result.ignore();
    return result;
  }

  Widget _buildCache() {
    return FutureBuilder<SiteCacheSize>(
      future: _cacheSize,
      builder: (context, snapshot) {
        final loading =
            _clearing || snapshot.connectionState != ConnectionState.done;
        final size = loading ? null : snapshot.data;
        return ListView(
          children: [
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: const Text('图片缓存'),
                  additionalInfo: size == null
                      ? null
                      : Text(_formatSize(size.imageBytes)),
                ),
                CupertinoListTile(
                  title: const Text('文档缓存'),
                  additionalInfo: size == null
                      ? null
                      : Text(_formatSize(size.documentBytes)),
                ),
                if (loading)
                  const CupertinoListTile(
                    title: Text('正在读取缓存大小'),
                    trailing: CupertinoActivityIndicator(),
                  )
                else if (snapshot.hasError)
                  CupertinoListTile(
                    title: const Text('无法读取缓存大小'),
                    trailing: const Text('重试'),
                    onTap: _refreshCacheSize,
                  ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: Text(
                    _clearing ? '正在清除缓存' : '清除所有缓存',
                    style: TextStyle(
                      color: CupertinoColors.systemRed.resolveFrom(context),
                    ),
                  ),
                  onTap: _clearing ? null : _clearCache,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearCache() async {
    final confirmed = await showCupertinoConfirmDialog(
      context: context,
      title: '清除所有缓存',
      content: '清除本站点的图片和文档缓存？',
      confineText: '清除',
      confineTextColor: CupertinoColors.systemRed.resolveFrom(context),
    );
    if (confirmed != true || !mounted || _clearing) return;
    final global = context.read<GlobalService>();
    setState(() => _clearing = true);
    try {
      await global.clearCache(widget.site.uuid);
    } catch (_) {
      if (mounted) BotToast.showText(text: '无法清除缓存，请重试');
    } finally {
      if (mounted) {
        setState(() {
          _clearing = false;
          _cacheSize = _readCacheSize();
        });
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const units = ['B', 'KB', 'MB', 'GB'];
    var size = bytes.toDouble();
    var unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(1)} ${units[unit]}';
  }
}

class _SiteCookiesTab extends StatefulWidget {
  const _SiteCookiesTab({required this.site});

  final WebTableData site;

  @override
  State<_SiteCookiesTab> createState() => _SiteCookiesTabState();
}

class _SiteCookiesTabState extends State<_SiteCookiesTab> {
  late final CookieJarStorage _storage = CookieJarStorage(
    widget.site.uuid,
    context.read<DbService>().cookieJarDao,
  );
  late final Stream<List<SavedSiteCookie>> _cookies = _storage.watchCookies();
  bool _importing = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedSiteCookie>>(
      stream: _cookies,
      builder: (context, snapshot) {
        final cookies = snapshot.data ?? const [];
        return ListView.builder(
          itemCount: cookies.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _buildImportSection(snapshot);
            final cookie = cookies[index - 1];
            final domain = cookie.hostOnly
                ? cookie.domain
                : '.${cookie.domain}';
            return CupertinoListTile.notched(
              title: Text(cookie.name),
              subtitle: Text('$domain${cookie.path}'),
              additionalInfo: const Text('••••••'),
              trailing: const CupertinoListTileChevron(),
              onTap: () => showCupertinoConfirmDialog(
                context: context,
                title: cookie.name,
                content: cookie.value,
                showCancel: false,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildImportSection(AsyncSnapshot<List<SavedSiteCookie>> snapshot) {
    return CupertinoListSection.insetGrouped(
      children: [
        CupertinoListTile(
          title: const Text('导入 Cookies.txt'),
          trailing: _importing
              ? const CupertinoActivityIndicator()
              : const CupertinoListTileChevron(),
          onTap: _importing ? null : _importCookies,
        ),
        if (snapshot.hasError)
          const CupertinoListTile(title: Text('无法读取已保存的 Cookie'))
        else if (!snapshot.hasData)
          const CupertinoListTile(
            title: Text('正在读取 Cookie'),
            trailing: CupertinoActivityIndicator(),
          )
        else if (snapshot.data!.isEmpty)
          const CupertinoListTile(title: Text('没有已保存的 Cookie')),
      ],
    );
  }

  Future<void> _importCookies() async {
    setState(() => _importing = true);
    try {
      final file = await FilePicker.pickFile(dialogTitle: '导入 Cookies.txt');
      if (file == null || !mounted) return;
      final content = decodeCookieFile(await file.readAsBytes());
      if (!mounted) return;
      final siteService = context.read<SiteService>();
      final current = siteService.currentSite;
      final count = await saveNetscapeCookies(
        current?.id == widget.site.id
            ? current!.session.cookieJar
            : PersistCookieJar(storage: _storage),
        content,
      );
      if (count != 0 && siteService.id == widget.site.id) {
        siteService.reloadCurrentPages();
      }
      if (mounted) {
        BotToast.showText(text: count == 0 ? '没有可导入的 Cookie' : '导入完成');
      }
    } catch (_) {
      if (mounted) BotToast.showText(text: 'Cookie 导入失败');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }
}

SiteDefinition? tryCompileSiteBlueprint(String source) {
  try {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) return null;
    return const SiteCompiler().compileJson(decoded).definition;
  } catch (_) {
    return null;
  }
}
