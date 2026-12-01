import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/site_details_page.dart';
import 'package:catweb/ui/pages/setting_page/setting_page.dart';
import 'package:catweb/ui/widgets/adaptive_glass_sheet.dart';
import 'package:catweb/utils/widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

class SiteManager extends StatefulWidget {
  const SiteManager({super.key});

  static const routeName = 'SiteManager';

  static Future<void> show(BuildContext context) {
    return showAdaptiveGlassSheet<void>(
      context: context,
      builder: (context) => const SiteManager(),
    );
  }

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
    return SafeArea(
      child: Column(
        children: [
          GlassAppBar(
            title: const Text('站点管理'),
            leading: GlassIconButton(
              icon: const Icon(CupertinoIcons.back),
              useOwnLayer: true,
              onPressed: () => parentNavigator.pop(),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<WebTableData>>(
              initialData: const [],
              stream: dbService.webDao.getAllStream(),
              builder: (context, snapshot) =>
                  _buildListView(snapshot.data ?? const [], context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => parentNavigator.to(const RulesEditPage()),
                  child: const Icon(CupertinoIcons.add),
                ),
                const CupertinoButton(
                  onPressed: null,
                  child: Icon(CupertinoIcons.qrcode_viewfinder),
                ),
                CupertinoButton(
                  onPressed: () => context.to(const SettingsPage()),
                  child: const Icon(CupertinoIcons.settings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiteItem(BuildContext context, WebTableData db) {
    final blueprint = tryCompileSiteBlueprint(db.blueprint);
    final siteService = context.read<SiteService>();
    final name = blueprint?.name ?? 'Invalid site';
    final url = blueprint?.baseUrl ?? '无效规则，仅支持 schemaVersion 2';
    return siteService.currentSiteNotifier.obx((site) {
      final selected = site?.id == db.id;
      final accent = CupertinoColors.activeBlue.resolveFrom(context);
      return GlassListTile(
        title: Text(name, style: selected ? TextStyle(color: accent) : null),
        subtitle: Text(url),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              Icon(CupertinoIcons.checkmark, size: 18, color: accent),
            CupertinoButton(
              padding: const EdgeInsets.only(left: 8),
              minimumSize: Size.zero,
              onPressed: () => context.to(SiteDetailsPage(site: db)),
              child: const Icon(CupertinoIcons.ellipsis, semanticLabel: '站点详情'),
            ),
          ],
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
      children: [
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          children: sites.map((site) => _buildSiteItem(context, site)).toList(),
        ),
      ],
    );
  }
}
