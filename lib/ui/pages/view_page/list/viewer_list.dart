import 'package:catweb/data/site_runtime/request_resolver.dart';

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
import 'package:catweb/ui/widgets/site_icon.dart';
import 'package:catweb/ui/widgets/side_navigation.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../page_actions.dart';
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
            final subpages = switch (endpoint.config) {
              ListEndpointConfig(:final subpages) => subpages,
              _ => const <EndpointSubpage>[],
            };
            final useMenu = subpages.length > kMaxSegmentedChoices;
            final useSegment = subpages.length > 1 && !useMenu;
            final siteManagerInSidebar = SiteManagerInSidebar.of(context);
            final icon = viewerConfig.website.definition.options.icon;
            return CupertinoAppBar(
              canHide: hasItem,
              titleLeading: icon.trim().isEmpty ? null : SiteIcon(source: icon),
              title: useMenu ? null : endpoint.name,
              titleWidget: useMenu
                  ? _ListSubpageMenu(title: endpoint.name)
                  : null,
              leading: viewerConfig.pushed
                  ? const CupertinoBackLeading()
                  : siteManagerInSidebar
                  ? null
                  : _buildLeading(context),
              automaticallyImplyLeading: !siteManagerInSidebar,
              actions: _buildActions(context),
              tabBar: useSegment ? const _ListSubpageSegments() : null,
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
    final search = _supportsSearch(endpoint);
    return [
      if (endpoint.actionBindings.any(
        (b) => b.trigger == ActionTrigger.listToolbar,
      ))
        Consumer<SubListNotifier>(
          builder: (_, list, _) {
            final toolbar = list.toolbar;
            if (toolbar == null) return const SizedBox.shrink();
            return PageActions(
              target: toolbar.page,
              website: list.website,
              endpoint: endpoint,
              trigger: ActionTrigger.listToolbar,
              requestContext: toolbar.context,
              page: toolbar.page.toJson,
              refresh: list.refresh,
            );
          },
        ),
      if (_isDesktop) const _DesktopRefreshButton(),
      if (_isDesktop && search) const SizedBox(width: 8),
      if (search)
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

  bool get _isDesktop {
    return switch (defaultTargetPlatform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => false,
    };
  }

  bool _supportsSearch(EndpointRule rule) =>
      RequestResolver.supportsSearch(rule);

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

class _DesktopRefreshButton extends StatelessWidget {
  const _DesktopRefreshButton();

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<SubListNotifier>();
    final refreshing = context.select(
      (SubListNotifier n) => n.isFullScreenLoading,
    );
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: () {
        if (refreshing) return;
        final controller = notifier.scrollController;
        if (controller.hasClients) controller.jumpTo(0);
        unawaited(notifier.refresh());
      },
      child: SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: refreshing
              ? const CupertinoActivityIndicator(radius: 8)
              : const Icon(CupertinoIcons.refresh),
        ),
      ),
    );
  }
}

class _ListSubpageMenu extends StatelessWidget {
  const _ListSubpageMenu({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<SubListNotifier>();
    final index = context.select((SubListNotifier n) => n.subpageIndex);
    final labels = context.select((SubListNotifier n) => n.subpageLabels);
    return CupertinoTitleMenu(
      title: title,
      labels: labels,
      selectedIndex: index,
      onSelected: (value) => notifier.selectSubpage(value),
    );
  }
}

class _ListSubpageSegments extends StatelessWidget {
  const _ListSubpageSegments();

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<SubListNotifier>();
    final index = context.select((SubListNotifier n) => n.subpageIndex);
    final labels = context.select((SubListNotifier n) => n.subpageLabels);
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
