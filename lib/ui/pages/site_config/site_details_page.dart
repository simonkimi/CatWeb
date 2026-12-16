import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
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
import 'package:catweb/ui/pages/site_config/site_cookies_page.dart';
import 'package:catweb/ui/pages/site_config/site_dictionary_section.dart';
import 'package:catweb/ui/pages/site_config/site_settings_section.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:catweb/utils/netscape_cookies.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SiteDetailsPage extends StatefulWidget {
  const SiteDetailsPage({
    super.key,
    required this.site,
    required this.parentNavigator,
  });

  final WebTableData site;

  /// Navigator that presented the site manager sheet. Rule editing closes that
  /// sheet and continues on this navigator so the editor is fullscreen.
  final NavigatorState parentNavigator;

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
  bool _importing = false;
  bool _dictionaryBusy = false;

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
          final blueprint = tryCompileSiteBlueprint(site.blueprint);
          return CupertinoTabBarView(
            tabs: const [
              CupertinoTab('基础'),
              CupertinoTab('设置'),
              CupertinoTab('缓存'),
            ],
            onChanged: (index) {
              if (index == _cacheTab && !_clearing) _refreshCacheSize();
            },
            children: [
              _buildBasicInfo(site, blueprint),
              SiteSettingsSection(site: site, definition: blueprint),
              _buildCache(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBasicInfo(WebTableData site, SiteDefinition? blueprint) {
    final siteService = context.read<SiteService>();
    return ListView(
      children: [
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          header: const SettingGroupTitle('规则'),
          footer: _descriptionFooter(blueprint?.meta.description),
          children: [
            if (blueprint case final definition?) ...[
              _valueTile(I.of(context).name, definition.meta.name),
              _valueTile(I.of(context).base_url, definition.meta.baseUrl),
              if (definition.meta.version.trim().isNotEmpty)
                _valueTile('版本', definition.meta.version),
              if (definition.meta.author.trim().isNotEmpty)
                _valueTile('作者', definition.meta.author),
            ] else
              const CupertinoListTile(
                title: Text(
                  '无效规则，仅支持 schemaVersion ${SiteDefinition.currentSchemaVersion}',
                ),
                subtitle: Text('请手动升级旧版本规则'),
              ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            if (blueprint case final definition?) ...[
              if (definition.meta.supportUrl.trim().isNotEmpty)
                CupertinoListTile(
                  title: const Text('打开反馈网站'),
                  trailing: Icon(
                    CupertinoIcons.arrow_up_right_square,
                    size: 18,
                    color: CupertinoColors.systemGrey2.resolveFrom(context),
                  ),
                  onTap: () => _openSupportSite(definition.meta.supportUrl),
                ),
            ],
            CupertinoListTile(
              title: const Text('编辑规则'),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _editRules(site),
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
              trailing: Icon(
                CupertinoIcons.share,
                size: 18,
                color: CupertinoColors.systemGrey2.resolveFrom(context),
              ),
              onTap: blueprint == null
                  ? null
                  : () => _shareBlueprint(blueprint),
            ),
          ],
        ),
        SiteDictionarySection(
          key: ValueKey(site.uuid),
          uuid: site.uuid,
          dictionaries: context.read<GlobalService>().dictionaries,
          enabled: !_deleting,
          onBusyChanged: (busy) => setState(() => _dictionaryBusy = busy),
          onChanged: () {
            if (siteService.currentSite?.dbEntity.uuid == site.uuid) {
              siteService.reloadCurrentPages();
            }
          },
        ),
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          header: const SettingGroupTitle('Cookies'),
          children: [
            CupertinoListTile(
              title: const Text('查看 Cookies'),
              trailing: const CupertinoListTileChevron(),
              onTap: () => context.to(SiteCookiesPage(site: site)),
            ),
            CupertinoListTile(
              title: const Text('导入 Cookies.txt'),
              trailing: _importing
                  ? const CupertinoActivityIndicator()
                  : const CupertinoListTileChevron(),
              onTap: _importing ? null : () => _importCookies(site),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            CupertinoListTile(
              title: Text(
                '删除站点',
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),
              onTap: _deleting || _dictionaryBusy
                  ? null
                  : () => _deleteSite(site, blueprint?.meta.name ?? '无效站点'),
            ),
          ],
        ),
      ],
    );
  }

  void _editRules(WebTableData site) {
    final navigator = widget.parentNavigator;
    navigator.pop();
    navigator.to(RulesEditPage(db: site));
  }

  Widget _valueTile(String label, String value) {
    return CupertinoListTile(
      title: Row(
        children: [
          Text(label),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.trim(),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _descriptionFooter(String? description) {
    final text = description?.trim() ?? '';
    if (text.isEmpty) return null;
    return Text(
      text,
      style: TextStyle(
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
        fontSize: 13,
        fontWeight: FontWeight.normal,
      ),
    );
  }

  Future<void> _openSupportSite(String raw) async {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      BotToast.showText(text: '反馈地址无效');
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) BotToast.showText(text: '无法打开反馈网站');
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

  Future<void> _importCookies(WebTableData site) async {
    setState(() => _importing = true);
    try {
      final file = await FilePicker.pickFile(dialogTitle: '导入 Cookies.txt');
      if (file == null || !mounted) return;
      final content = decodeCookieFile(await file.readAsBytes());
      if (!mounted) return;
      final storage = CookieJarStorage(
        site.uuid,
        context.read<DbService>().cookieJarDao,
      );
      final siteService = context.read<SiteService>();
      final current = siteService.currentSite;
      final count = await saveNetscapeCookies(
        current?.id == site.id
            ? current!.session.cookieJar
            : PersistCookieJar(storage: storage),
        content,
      );
      if (count != 0 && siteService.id == site.id) {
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
      final dictionaries = context.read<GlobalService>().dictionaries;
      await context.read<OfflineCacheService>().stopSite(site.uuid);
      await dictionaries.remove(site.uuid);
      if (!mounted) return;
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
      content: '清除本站点的图片和文档缓存？已保存的离线缓存会保留。',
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

SiteDefinition? tryCompileSiteBlueprint(String source) {
  try {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) return null;
    return const SiteCompiler().compileJson(decoded).definition;
  } catch (_) {
    return null;
  }
}
