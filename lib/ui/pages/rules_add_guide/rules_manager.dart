import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/ui/pages/offline/offline_library.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_flow.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/pages/setting_page/setting_page.dart';
import 'package:catweb/ui/pages/site_config/site_details_page.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/cupertino_list_tile.dart';
import 'package:catweb/ui/widgets/site_icon.dart';
import 'package:catweb/utils/widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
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
    final dbService = context.read<DbService>();
    return CupertinoPageScaffold(
      navigationBar: _buildAppbar(),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: StreamBuilder<List<WebTableData>>(
                  initialData: const [],
                  stream: dbService.webDao.getAllStream(),
                  builder: (context, snapshot) =>
                      _buildListView(snapshot.data ?? const [], context),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => parentNavigator.to(const RulesEditPage()),
                  child: const Icon(CupertinoIcons.add),
                ),
                CupertinoButton(
                  onPressed: () => showRuleImportSheet(context),
                  child: const Icon(CupertinoIcons.square_arrow_down),
                ),
                CupertinoButton(
                  onPressed: () => parentNavigator.to(const OfflineLibrary()),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(CupertinoIcons.tray_full),
                      SizedBox(width: 4),
                      Text('离线缓存', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
                CupertinoButton(
                  onPressed: () => context.to(const SettingsPage()),
                  child: const Icon(CupertinoIcons.settings),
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
    final siteService = context.read<SiteService>();
    return siteService.currentSiteNotifier.obx((site) {
      return CupertinoCardTile(
        selected: site?.id == db.id,
        leading: blueprint != null && blueprint.options.icon.trim().isNotEmpty
            ? Center(child: SiteIcon(source: blueprint.options.icon))
            : null,
        title: Text(blueprint?.meta.name ?? 'Invalid site'),
        subtitle: Text(
          blueprint?.meta.baseUrl ??
              '无效规则，仅支持 schemaVersion ${SiteDefinition.currentSchemaVersion}，请手动升级旧规则',
        ),
        trailing: const Icon(Icons.more_horiz, semanticLabel: '站点详情'),
        onTrailingTap: () => context.to(
          SiteDetailsPage(site: db, parentNavigator: parentNavigator),
        ),
        onTap: () async {
          await siteService.setNewSite(siteService.id == db.id ? null : db);
          final failure = siteService.loadFailureNotifier.value;
          if (failure != null) BotToast.showText(text: failure.displayMessage);
        },
      );
    });
  }

  Widget _buildListView(List<WebTableData> sites, BuildContext context) {
    if (sites.isEmpty) {
      return Center(
        child: Text(
          '没有找到站点',
          style: TextStyle(color: CupertinoColors.label.resolveFrom(context)),
        ),
      );
    }
    return ListView(
      physics: const ClampingScrollPhysics(),
      children: sites.map((site) => _buildSiteItem(context, site)).toList(),
    );
  }

  CupertinoNavigationBar _buildAppbar() => CupertinoNavigationBar(
    padding: const EdgeInsetsDirectional.only(start: 10),
    leading: CupertinoBackLeading(onPressed: () => parentNavigator.pop()),
    middle: const Text('站点管理'),
    transitionBetweenRoutes: false,
  );
}
