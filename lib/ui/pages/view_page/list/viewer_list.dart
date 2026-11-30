import 'dart:async';

import 'package:catweb/app.dart';
import 'package:catweb/data/constant.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_manager.dart';
import 'package:catweb/ui/pages/view_page/list/search_list.dart';
import 'package:catweb/ui/pages/view_page/list/subpage_list.dart';
import 'package:catweb/ui/pages/view_page/viewer_provider.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/side_navigation.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:cupertino_modal_sheet/cupertino_modal_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'subpage_notifier.dart';

class ViewerListFragment extends StatefulWidget {
  const ViewerListFragment({super.key});

  @override
  State<ViewerListFragment> createState() => _ViewerListFragmentState();
}

class _ViewerListFragmentState extends State<ViewerListFragment>
    with AutomaticKeepAliveClientMixin {
  late final SubListNotifier notifier;
  late final SiteService _siteService;

  @override
  void initState() {
    super.initState();
    _siteService = context.read<SiteService>();
    final page = pageConfig;
    notifier = SubListNotifier(
      endpoint: page.endpoint,
      website: viewerConfig.website,
      requestContext: page.context,
    );
    _siteService.pageReloadNotifier.addListener(_reloadCurrentPage);
    notifier.requireFirstLoad();
  }

  void _reloadCurrentPage() {
    unawaited(notifier.refresh());
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider.value(
      value: notifier,
      child: CupertinoPageScaffold(
        child: Selector<SubListNotifier, bool>(
          selector: (_, state) => state.pageSnapshot.loadedCount > 0,
          builder: (context, hasItem, _) {
            final subpages = endpoint.presentation.subpages;
            final useMenu = subpages.length > kMaxSegmentedChoices;
            final useSegment = subpages.length > 1 && !useMenu;
            final siteManagerInSidebar = SiteManagerInSidebar.of(context);
            return CupertinoAppBar(
              canHide: hasItem,
              title: useMenu ? null : endpoint.name,
              titleWidget: useMenu
                  ? _ListSubpageMenu(title: endpoint.name)
                  : null,
              leading: siteManagerInSidebar ? null : _buildLeading(context),
              automaticallyImplyLeading: !siteManagerInSidebar,
              actions: _buildActions(context),
              tabBar: useSegment
                  ? _ListSubpageSegments(
                      labels: [for (final page in subpages) page.name],
                    )
                  : null,
              tabBarHeight: useSegment ? kCupertinoTabBarHeight : null,
              child: SubPageListFragment(
                hasTabBar: useSegment,
                hasToolBar: viewerConfig.hasToolBar,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeading(BuildContext context) => CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: () {
      showCupertinoModalSheet(
        context: context,
        builder: (_) => const SiteManager(),
      );
    },
    minimumSize: Size.zero,
    child: const Icon(CupertinoIcons.layers_alt),
  );

  List<Widget> _buildActions(BuildContext context) {
    if (!_supportsSearch(endpoint)) return const [];
    return [
      CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () async {
          final query = await context.to<String>(const SearchPage(), [
            Provider.value(value: pageConfig),
            Provider.value(value: viewerConfig),
            ChangeNotifierProvider.value(value: notifier),
          ]);
          if (query != null) await notifier.onNewSearch(query);
        },
        minimumSize: Size.zero,
        child: const Icon(CupertinoIcons.search),
      ),
    ];
  }

  bool _supportsSearch(EndpointRule rule) {
    if (rule.links.autocomplete != null ||
        rule.request.url.contains('{search}')) {
      return true;
    }
    return rule.request.query.values.any(
      (value) => value is String && value.contains('{search}'),
    );
  }

  EndpointRule get endpoint => pageConfig.endpoint;
  PageConfigProvider get pageConfig => context.read();
  ViewerConfigProvider get viewerConfig => context.read();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _siteService.pageReloadNotifier.removeListener(_reloadCurrentPage);
    notifier.dispose();
    super.dispose();
  }
}

class _ListSubpageMenu extends StatelessWidget {
  const _ListSubpageMenu({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<SubListNotifier>();
    final index = context.select((SubListNotifier n) => n.subpageIndex);
    return CupertinoTitleMenu(
      title: title,
      labels: [
        for (final page in notifier.endpoint.presentation.subpages) page.name,
      ],
      selectedIndex: index,
      onSelected: (value) => notifier.selectSubpage(value),
    );
  }
}

class _ListSubpageSegments extends StatelessWidget {
  const _ListSubpageSegments({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<SubListNotifier>();
    final index = context.select((SubListNotifier n) => n.subpageIndex);
    return SizedBox(
      height: kCupertinoTabBarHeight,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: CupertinoSegmentedTabs(
          labels: labels,
          selectedIndex: index,
          onChanged: (value) => notifier.selectSubpage(value),
        ),
      ),
    );
  }
}
