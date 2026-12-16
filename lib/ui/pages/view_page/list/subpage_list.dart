import 'dart:math' as math;

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/constant.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/view_page/list/subpage_notifier.dart';
import 'package:catweb/ui/pages/view_page/viewer_subpage_scaffold.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/cupertino_divider.dart';
import 'package:catweb/ui/widgets/list_extended_card.dart';
import 'package:catweb/ui/widgets/load_more_footer.dart';
import 'package:catweb/ui/widgets/simple_sliver.dart';
import 'package:catweb/ui/widgets/waterfall_card.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

import '../image/image_reader.dart';
import '../page_actions.dart';

class SubPageListFragment extends HookWidget {
  const SubPageListFragment({
    super.key,
    required this.hasTabBar,
    required this.hasToolBar,
    this.tabBarHeight,
  });

  final bool hasTabBar;
  final bool hasToolBar;
  final double? tabBarHeight;

  @override
  Widget build(BuildContext context) {
    useAutomaticKeepAlive(wantKeepAlive: true);
    final SubListNotifier notifier = context.read();
    useEffect(() {
      if (!_isDesktopPlatform) return null;
      notifier.autoLoadMore = true;
      void onScroll() => notifier.loadMoreIfAtEnd();
      void onData() {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifier.loadMoreIfAtEnd();
        });
      }

      notifier.scrollController.addListener(onScroll);
      notifier.addListener(onData);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.loadMoreIfAtEnd();
      });
      return () {
        notifier.autoLoadMore = false;
        notifier.scrollController.removeListener(onScroll);
        notifier.removeListener(onData);
      };
    }, [notifier]);
    final appending = context.select(
      (SubListNotifier n) => n.pageSnapshot.activity == PagedActivity.append,
    );
    final loadMoreFailed = context.select((SubListNotifier n) {
      final snapshot = n.pageSnapshot;
      return snapshot.failure != null && snapshot.loadedCount > 0;
    });
    useEffect(() {
      if (!appending && !loadMoreFailed) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final controller = notifier.scrollController;
        if (!controller.hasClients) return;
        final position = controller.position;
        if (!position.hasContentDimensions) return;
        final footerExtent = LoadMoreFooter.extent(hasToolBar: hasToolBar);
        if (position.extentAfter > footerExtent + 200) return;
        final target = (position.maxScrollExtent - footerExtent).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        );
        if ((target - position.pixels).abs() < 8) return;
        controller.jumpTo(target);
      });
      return null;
    }, [appending, loadMoreFailed, hasToolBar]);
    return AppBarScrollNotifier(
      child: CupertinoScrollbar(
        controller: notifier.scrollController,
        child: SmartRefresher(
          controller: notifier.refreshController,
          enablePullDown: false,
          enablePullUp: true,
          onLoading: notifier.loadNextPage,
          footer: LoadMoreFooter(hasToolBar: hasToolBar, showStatus: false),
          child:
              Selector<
                SubListNotifier,
                ({
                  PagedSnapshot<ListItemModel> state,
                  List<ListItemModel> items,
                })
              >(
                selector: (_, notifier) => (
                  state: notifier.pageSnapshot,
                  items: notifier.loadedItems.toList(),
                ),
                builder: (_, value, _) {
                  return CustomScrollView(
                    controller: notifier.scrollController,
                    scrollCacheExtent: const ScrollCacheExtent.pixels(300),
                    physics: (value.state.isLoading && value.items.isEmpty)
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    slivers: [
                      SliverPullToRefresh(
                        onRefresh: () => notifier.refresh(),
                        extraHeight: hasTabBar
                            ? tabBarHeight ?? kCupertinoTabBarHeight
                            : 0,
                      ),
                      _buildBody(context),
                      if (value.state.activity == PagedActivity.append)
                        const SliverToBoxAdapter(child: LoadMoreProgress())
                      else if (value.items.isNotEmpty &&
                          value.state.failure != null)
                        SliverToBoxAdapter(
                          child: LoadMoreFailure(
                            message: value.state.failure?.displayMessage,
                            onRetry: notifier.retryLoadMore,
                          ),
                        ),
                    ],
                  );
                },
              ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Selector<
      SubListNotifier,
      ({PagedSnapshot<ListItemModel> state, List<ListItemModel> items})
    >(
      selector: (_, n) =>
          (state: n.pageSnapshot, items: n.loadedItems.toList()),
      builder: (_, value, _) {
        if (value.items.isEmpty && value.state.isLoading) {
          return const LoadingSliver();
        }
        if (value.items.isEmpty) {
          final failure = value.state.failure;
          if (failure != null) {
            return ExceptionSliver(errMsg: failure.displayMessage);
          }
        }
        return _buildSliverList(context);
      },
    );
  }

  Widget _buildSliverList(BuildContext context) {
    final SubListNotifier notifier = context.read();
    final style = switch (notifier.endpoint.config) {
      ListEndpointConfig(:final displayStyle) => displayStyle,
      _ => ListDisplayStyle.normal,
    };
    final entries = notifier.pageSnapshot.orderedEntries;
    if (style == ListDisplayStyle.waterfall) {
      return _buildWaterfall(notifier, entries);
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index.isOdd) {
          return const ImageListDivider();
        }
        final entry = entries[index ~/ 2];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
          child: _actions(
            notifier,
            entry,
            ListExtendedCard(
              model: entry.value.previewModel,
              repository: notifier.previewRepository,
              defaultAspectRatio: notifier.endpoint.defaultAspectRatio,
              onTap: () => _openItem(context, notifier, entry.value, entry.key),
            ),
          ),
        );
      }, childCount: math.max(0, entries.length * 2 - 1)),
    );
  }

  Widget _buildWaterfall(
    SubListNotifier notifier,
    List<MapEntry<int, ListItemModel>> entries,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          const spacing = 8.0;
          final maxExtent = math.min(
            180.0,
            math.max(1.0, (constraints.crossAxisExtent - spacing) / 2),
          );
          return SliverWaterfallFlow(
            gridDelegate: SliverWaterfallFlowDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: maxExtent,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final entry = entries[index];
              return _actions(
                notifier,
                entry,
                WaterfallCard(
                  model: entry.value.previewModel,
                  repository: notifier.previewRepository,
                  defaultAspectRatio: notifier.endpoint.defaultAspectRatio,
                  onTap: () =>
                      _openItem(context, notifier, entry.value, entry.key),
                ),
              );
            }, childCount: entries.length),
          );
        },
      ),
    );
  }

  Widget _actions(
    SubListNotifier list,
    MapEntry<int, ListItemModel> entry,
    Widget child,
  ) {
    if (!list.endpoint.actionBindings.any(
      (b) => b.trigger == ActionTrigger.listItem,
    )) {
      return child;
    }
    final item = entry.value;
    return PageActions(
      target: item,
      website: list.website,
      endpoint: list.endpoint,
      trigger: ActionTrigger.listItem,
      index: entry.key,
      item: item.previewModel.toJson,
      page: item.page?.toJson,
      refresh: list.refresh,
      requestContext: (item.requestContext ?? list.requestContext).forItem(
        item.idCode,
        item.parentData,
      ),
      child: child,
    );
  }

  void _openItem(
    BuildContext context,
    SubListNotifier notifier,
    ListItemModel model,
    int index,
  ) {
    final idCode = model.idCode;
    final targetId = switch (notifier.endpoint.config) {
      ListEndpointConfig(:final item) => item,
      _ => null,
    };
    if (targetId == null) {
      BotToast.showText(text: '列表端点未配置条目打开页面');
      return;
    }
    final target = notifier.website.endpoint(targetId);
    if (target.kind == EndpointKind.reader) {
      final site = notifier.website.session;
      try {
        final session = ReaderSessionFactory(site.executor, site.images).open(
          parent: notifier.pageLoader,
          endpoint: target,
          context: notifier.requestContext,
          index: index,
        );
        context.to(
          ImageReader(
            session: session,
            bookTitle: [
              notifier.endpoint.name,
              if (notifier.searchKeywords.isNotEmpty) notifier.searchKeywords,
            ].join(' · '),
          ),
        );
      } on SiteRuntimeException catch (error) {
        BotToast.showText(text: error.message);
      }
      return;
    }
    final itemContext = (model.requestContext ?? notifier.requestContext)
        .forItem(idCode, model.parentData);
    if (target.source is! ParentEndpointSource &&
        (idCode == null || idCode.isEmpty) &&
        itemContext.parent.isEmpty) {
      BotToast.showText(text: '跳转目标为空');
      return;
    }
    context.to(
      ViewerPage(
        endpoint: target,
        website: notifier.website,
        requestContext: itemContext,
        seed: model.previewModel,
      ),
    );
  }
}

bool get _isDesktopPlatform {
  return switch (defaultTargetPlatform) {
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => true,
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => false,
  };
}
