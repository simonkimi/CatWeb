import '../gallery_library.dart';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/offline/offline_library.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_flow.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/pages/setting_page/setting_page.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:catweb/ui/pages/site_config/site_details_page.dart';
import 'package:catweb/ui/widgets/site_icon.dart';
import 'package:catweb/utils/widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class SiteManager extends StatefulWidget {
  const SiteManager({super.key});

  static const routeName = 'SiteManager';

  @override
  State<SiteManager> createState() => _SiteManagerState();
}

class _SiteManagerState extends State<SiteManager> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final parentNavigator = Navigator.of(context);
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
      child: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (settings) => CupertinoPageRoute<void>(
          settings: settings,
          builder: (_) => _SiteManagerList(parentNavigator: parentNavigator),
        ),
      ),
    );
  }
}

class _SiteManagerList extends StatelessWidget {
  const _SiteManagerList({required this.parentNavigator});

  final NavigatorState parentNavigator;

  @override
  Widget build(BuildContext context) {
    final strings = I.of(context);
    const margin = EdgeInsets.symmetric(horizontal: 16);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
        transitionBetweenRoutes: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => parentNavigator.pop(),
          child: Text(strings.close),
        ),
        middle: const Text('站点管理'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => showRuleImportSheet(context),
              child: Text(strings.import),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => parentNavigator.to(const RulesEditPage()),
              child: Icon(CupertinoIcons.add, semanticLabel: strings.add_site),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            StreamBuilder<List<WebTableData>>(
              stream: context.read<DbService>().webDao.getAllStream(),
              builder: (context, snapshot) {
                final sites = snapshot.data;
                return CupertinoListSection.insetGrouped(
                  margin: margin,
                  header: const Text('我的站点'),
                  children: [
                    if (snapshot.hasError)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('无法读取站点信息')),
                      )
                    else if (sites == null)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CupertinoActivityIndicator()),
                      )
                    else if (sites.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 8),
                        child: Center(
                          child: Column(
                            children: [
                              Text(
                                '暂无站点',
                                style: TextStyle(
                                  color: CupertinoColors.secondaryLabel
                                      .resolveFrom(context),
                                ),
                              ),
                              CupertinoButton(
                                onPressed: () => showRuleImportSheet(context),
                                child: Text(strings.add_site),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (final site in sites) _buildSiteItem(context, site),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            CupertinoListSection.insetGrouped(
              margin: margin,
              children: [
                SettingTile(
                  icon: CupertinoIcons.bookmark_fill,
                  color: CupertinoColors.systemOrange.resolveFrom(context),
                  title: '本地收藏',
                  onTap: () =>
                      parentNavigator.to(const GalleryLibrary(favorites: true)),
                ),
                SettingTile(
                  icon: CupertinoIcons.clock,
                  color: CupertinoColors.systemIndigo.resolveFrom(context),
                  title: '浏览历史',
                  onTap: () => parentNavigator.to(
                    const GalleryLibrary(favorites: false),
                  ),
                ),
                SettingTile(
                  icon: CupertinoIcons.tray_full,
                  color: CupertinoColors.systemBlue.resolveFrom(context),
                  title: '离线缓存',
                  onTap: () => parentNavigator.to(const OfflineLibrary()),
                ),
                SettingTile(
                  icon: CupertinoIcons.settings,
                  color: CupertinoColors.systemGrey.resolveFrom(context),
                  title: strings.setting,
                  onTap: () => context.to(const SettingsPage()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteItem(BuildContext context, WebTableData db) {
    final blueprint = tryCompileSiteBlueprint(db.blueprint);
    final icon = blueprint?.options.icon.trim() ?? '';
    final siteService = context.read<SiteService>();
    return siteService.currentSiteNotifier.obx((site) {
      final selected = site?.id == db.id;
      return Semantics(
        selected: selected,
        child: CupertinoListTile.notched(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
          leading: icon.isEmpty
              ? const Icon(CupertinoIcons.globe, size: 24)
              : SiteIcon(source: icon, size: 28),
          title: blueprint == null
              ? const Text('无效站点')
              : _SiteTitle(
                  name: blueprint.meta.name,
                  version: blueprint.meta.version,
                ),
          subtitle: Text(
            blueprint?.meta.baseUrl ??
                '无效规则，仅支持 schemaVersion ${SiteDefinition.currentSchemaVersion}，请手动升级旧规则',
            style: const TextStyle(fontSize: 13),
            maxLines: blueprint == null ? 4 : 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                const Icon(
                  CupertinoIcons.check_mark,
                  size: 20,
                  color: CupertinoColors.systemBlue,
                ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => context.to(
                  SiteDetailsPage(site: db, parentNavigator: parentNavigator),
                ),
                child: const Icon(
                  CupertinoIcons.info,
                  size: 22,
                  semanticLabel: '站点详情',
                ),
              ),
            ],
          ),
          onTap: () async {
            await siteService.setNewSite(siteService.id == db.id ? null : db);
            final failure = siteService.loadFailureNotifier.value;
            if (failure != null) {
              BotToast.showText(text: failure.displayMessage);
            }
          },
        ),
      );
    });
  }
}

class _SiteTitle extends StatelessWidget {
  const _SiteTitle({required this.name, required this.version});

  final String name;
  final String version;

  @override
  Widget build(BuildContext context) {
    final title = Text(name, style: const TextStyle(fontSize: 17));
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        version.isEmpty ? '未标注' : 'v$version',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = MediaQuery.textScalerOf(context).scale(17);
        if (constraints.maxWidth < fontSize * 9) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 4), badge],
          );
        }
        return Row(
          children: [
            Flexible(child: title),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.55,
              ),
              child: badge,
            ),
          ],
        );
      },
    );
  }
}
