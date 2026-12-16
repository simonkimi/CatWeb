import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/gallery_store.dart';
import 'package:catweb/data/models/ffi/result/result.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/layout/window_size.dart';
import 'package:catweb/ui/pages/view_page/image/image_reader.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/theme/themes.dart';
import 'package:catweb/ui/widgets/badge.dart';
import 'package:catweb/ui/widgets/comment_item.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/cupertino_divider.dart';
import 'package:catweb/ui/widgets/description.dart';
import 'package:catweb/ui/widgets/icon_text.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:catweb/ui/widgets/simple_sliver.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../page_actions.dart';
import 'comment_list.dart';
import 'viewer_gallery_notifier.dart';

class ViewerGalleryFragment extends StatefulWidget {
  const ViewerGalleryFragment({
    super.key,
    required this.endpoint,
    required this.website,
    this.seed,
    required this.requestContext,
  });

  final ListParserResultItem? seed;
  final EndpointRule endpoint;
  final SiteRenderConfigModel website;
  final RequestContext requestContext;

  @override
  State<ViewerGalleryFragment> createState() => _ViewerGalleryFragmentState();
}

class _ViewerGalleryFragmentState extends State<ViewerGalleryFragment> {
  late final ViewerGalleryNotifier notifier;
  late final SiteService _siteService;

  @override
  void initState() {
    super.initState();
    _siteService = context.read<SiteService>();
    notifier = ViewerGalleryNotifier(
      endpoint: widget.endpoint,
      website: widget.website,
      requestContext: widget.requestContext,
    );
    _siteService.pageReloadNotifier.addListener(_reloadCurrentPage);
    store = context.read<DbService>().galleries;
    final uuid = widget.website.dbEntity.uuid;
    identity = galleryKey(uuid, widget.endpoint.id, widget.requestContext);
    saved = store.saved(identity);
    unawaited(
      persist(
        store.visit(
          uuid,
          widget.website.name,
          widget.endpoint.id,
          widget.requestContext,
          widget.seed,
        ),
      ),
    );
    notifier.addListener(updateDetails);
    unawaited(notifier.loadInitial());
  }

  late final GalleryStore store;
  late final String identity;
  late final Stream<bool> saved;
  GalleryPageModel? enriched;
  Future<void> persist(Future<void> task) async {
    try {
      await task;
    } catch (_) {
      if (mounted) BotToast.showText(text: '无法保存本地记录');
    }
  }

  void updateDetails() {
    final page = notifier.firstPage;
    if (page != null && page != enriched) {
      enriched = page;
      unawaited(persist(store.enrich(identity, page.pageData)));
    }
  }

  void _reloadCurrentPage() {
    unawaited(notifier.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: notifier,
      builder: (context, _) {
        return CupertinoPageScaffold(
          child: CupertinoAppBar(
            title: '',
            leading: const CupertinoBackLeading(),
            actions: [
              StreamBuilder<bool>(
                stream: saved,
                builder: (context, s) {
                  final active = s.data ?? false;
                  return CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: s.hasData
                        ? () => persist(store.favorite(identity, !active))
                        : null,
                    child: Icon(
                      active
                          ? CupertinoIcons.bookmark_fill
                          : CupertinoIcons.bookmark,
                      semanticLabel: active ? '取消本地收藏' : '本地收藏',
                    ),
                  );
                },
              ),
            ],
            child: _buildBody(context),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _siteService.pageReloadNotifier.removeListener(_reloadCurrentPage);
    notifier.dispose();
    super.dispose();
  }

  Widget _buildBody(BuildContext context) {
    ViewerGalleryNotifier notifier = context.read();
    final firstPage = context.select((ViewerGalleryNotifier n) => n.firstPage);
    final fillRemaining = context.select(
      (ViewerGalleryNotifier n) => n.fillRemaining,
    );
    final showsGroups = context.select(
      (ViewerGalleryNotifier n) => n.showsGroups,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = math.max(
          10.0,
          (constraints.maxWidth - WindowSize.expanded) / 2,
        );
        return CustomScrollView(
          physics: firstPage == null
              ? const NeverScrollableScrollPhysics()
              : null,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverPullToRefresh(onRefresh: notifier.refresh),
                  _buildHeader(context),
                  if (firstPage != null) ...[
                    if (widget.endpoint.actionBindings.any(
                      (b) => b.trigger == ActionTrigger.galleryButton,
                    ))
                      SliverToBoxAdapter(
                        child: PageActions(
                          target: firstPage,
                          endpoint: widget.endpoint,
                          website: widget.website,
                          trigger: ActionTrigger.galleryButton,
                          page: firstPage.pageData.toJson,
                          requestContext: notifier.firstContext!,
                          refresh: notifier.refresh,
                        ),
                      ),
                    SliverToBoxAdapter(child: _buildDescription(context)),
                    if (showsGroups) ...[
                      SliverToBoxAdapter(child: _buildTagList(context)),
                      ..._buildChapterSlivers(context),
                    ] else ...[
                      SliverToBoxAdapter(child: _buildPreviewList(context)),
                      SliverToBoxAdapter(child: _buildTagList(context)),
                    ],
                    SliverToBoxAdapter(child: _buildCommentList(context)),
                    const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
                  ],
                  if (fillRemaining) _buildRemaining(context),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildChapterSlivers(BuildContext context) {
    final notifier = context.read<ViewerGalleryNotifier>();
    final chapters = context
        .select((ViewerGalleryNotifier n) => n.successiveItems)
        .toList();
    final imageCount = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.imageCount,
    );
    final indices = notifier.loadedPreviewIndices;
    return [
      SliverToBoxAdapter(
        child: _sectionHeader(
          context,
          '章节',
          trailing: _buildImageCount(context, imageCount),
        ),
      ),
      if (chapters.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('没有章节')),
          ),
        )
      else
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final chapter = chapters[index];
            return CupertinoListTile(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              title: Text(
                _chapterLabel(chapter as GalleryGroupModel, indices[index]),
                style: TextStyle(color: FixColor.title.resolveFrom(context)),
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => _openReadPage(indices[index]),
            );
          }, childCount: chapters.length),
        ),
      const SliverToBoxAdapter(child: CupertinoDivider()),
    ];
  }

  Widget _buildPreviewList(BuildContext context) {
    final notifier = context.read<ViewerGalleryNotifier>();
    final successiveItems = context
        .select((ViewerGalleryNotifier n) => n.successiveItems)
        .toList();
    final imageCount = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.imageCount,
    );
    final indices = notifier.loadedPreviewIndices;

    return Column(
      children: [
        const SizedBox(height: 5),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: math.min(successiveItems.length, 60),
            itemBuilder: (context, index) {
              final item = successiveItems[index];
              return GestureDetector(
                onTap: () => _openReadPage(indices[index]),
                child: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: ImageCover(
                    repository: notifier.imageRepository,
                    model: item.previewImage,
                    defaultAspectRatio: notifier.endpoint.defaultAspectRatio,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (imageCount != null) _buildImageCount(context, imageCount),
            const Expanded(child: SizedBox()),
            _buildShowMore(context, () => _openReadPage(0, ReaderMode.preview)),
          ],
        ),
        const SizedBox(height: 3),
        const CupertinoDivider(),
      ],
    );
  }

  Widget _sectionHeader(
    BuildContext context,
    String title, {
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: FixColor.title.resolveFrom(context),
            ),
          ),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildImageCount(BuildContext context, int? imageCount) {
    if (imageCount == null) return const SizedBox.shrink();
    return IconText(
      icon: Icons.image_outlined,
      text: '$imageCount',
      iconColor: CupertinoColors.secondaryLabel.resolveFrom(context),
      style: TextStyle(
        fontSize: 13,
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
  }

  String _chapterLabel(GalleryGroupModel item, int index) {
    final title = item.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return '第${index + 1}章';
  }

  Widget _buildShowMore(BuildContext context, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: const Text(
        '显示全部',
        style: TextStyle(color: CupertinoColors.activeBlue, fontSize: 14),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 150),
            child: IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [_buildLeftImage(context), _buildRightInfo(context)],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const CupertinoDivider(),
        ],
      ),
    );
  }

  Widget _buildTagList(BuildContext context) {
    final tags = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.tags,
    );
    final badges = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.badges,
    );
    final items = [
      for (final tag in tags ?? const <TagResult>[]) (tag: tag, source: 'tags'),
      for (final tag in badges ?? const <TagResult>[])
        (tag: tag, source: 'badges'),
    ];
    if (items.isEmpty) return const SizedBox();

    final clickable = widget.endpoint.actionBindings.any(
      (binding) => binding.trigger == ActionTrigger.tagTap,
    );
    final tagMaps = <String, List<({TagResult tag, String source})>>{};

    for (final tag in items) {
      final category = tag.tag.category?.raw();
      final key = category == null || category.trim().isEmpty ? '_' : category;
      (tagMaps[key] ??= []).add(tag);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in tagMaps.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (e.key != '_') ...[
                  SlimBadge(
                    text: e.value.first.tag.category?.display() ?? e.key,
                    color: cupertinoLightColors(
                      context,
                      tagMaps.keys.toList().indexOf(e.key),
                    ).withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: e.value.map((e) {
                      final badge = SlimBadge(
                        text: e.tag.text?.display() ?? '',
                        color: FixColor.groupedColor.resolveFrom(context),
                      );
                      if (!clickable) return badge;
                      return PageActions(
                        target: e.tag,
                        website: widget.website,
                        endpoint: widget.endpoint,
                        trigger: ActionTrigger.tagTap,
                        tag: () => {...e.tag.toJson(), 'source': e.source},
                        page: notifier.firstPage!.pageData.toJson,
                        requestContext: notifier.firstContext!,
                        refresh: notifier.refresh,
                        child: badge,
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        const CupertinoDivider(),
      ],
    );
  }

  Widget _buildLeftImage(BuildContext context) {
    final coverImage = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.coverImage,
    );
    final notifier = context.read<ViewerGalleryNotifier>();

    if (coverImage?.url?.trim().isNotEmpty != true) {
      return const SizedBox();
    }
    return Padding(
      padding: const EdgeInsets.only(right: 15),
      child: SizedBox(
        width: 140,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.opaqueSeparator.withValues(alpha: 0.2),
                offset: const Offset(2, 2),
                blurRadius: 2,
                spreadRadius: 0,
              ),
            ],
          ),
          child: ImageCover(
            repository: notifier.imageRepository,
            model: coverImage,
            defaultAspectRatio: notifier.endpoint.defaultAspectRatio,
          ),
        ),
      ),
    );
  }

  Widget _buildRightInfo(BuildContext context) {
    final comments = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.comments,
    );

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitle(context),
              const SizedBox(height: 5),
              _buildSubtitle(context),
              if (comments?.isEmpty ?? true) ...[
                const SizedBox(height: 5),
                _buildStarBar(context),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _buildReadButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRemaining(BuildContext context) {
    final errMsg = context.select(
      (ViewerGalleryNotifier n) => n.pageSnapshot.failure?.displayMessage,
    );
    if (errMsg != null) {
      return ExceptionSliver(
        errMsg: errMsg,
        onRetry: () {
          unawaited(context.read<ViewerGalleryNotifier>().pageLoader.retry());
        },
      );
    }

    return const SliverFillRemaining(
      child: Center(child: CupertinoActivityIndicator()),
    );
  }

  Widget _buildLanguage(BuildContext context) {
    final language = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.language?.display(),
    );

    if (language == null) return const SizedBox();
    return Text(
      language,
      style: TextStyle(
        fontSize: 10,
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
  }

  Widget _buildStarBar(BuildContext context) {
    final star = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.star,
    );

    if (star == null) return const SizedBox();
    return Row(
      children: [
        RatingBar.builder(
          initialRating: star,
          itemSize: 14,
          maxRating: 5,
          allowHalfRating: true,
          itemBuilder: (context, _) => Icon(
            CupertinoIcons.star_fill,
            color: CupertinoColors.systemYellow.resolveFrom(context),
          ),
          unratedColor: CupertinoColors.systemGrey5.resolveFrom(context),
          onRatingUpdate: (value) {},
        ),
        const SizedBox(width: 8),
        Text(
          star.toString(),
          style: TextStyle(
            fontSize: 13,
            color: FixColor.text.resolveFrom(context),
          ),
        ),
      ],
    );
  }

  late final record = store.record(identity);
  Widget _buildReadButton(BuildContext context) {
    final language = _buildLanguage(context);
    return StreamBuilder<LocalGallery?>(
      stream: record,
      builder: (context, snapshot) {
        final item = snapshot.data;
        final resume = item?.readPage != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (resume)
                  Text(
                    item!.progressLabel,
                    style: TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                language,
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CupertinoButton(
                  color: CupertinoColors.systemBlue.resolveFrom(context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: const Size(76, 36),
                  borderRadius: BorderRadius.circular(20),
                  onPressed: snapshot.connectionState == ConnectionState.waiting
                      ? null
                      : () => _openReadPage(null, ReaderMode.view, item),
                  child: Text(
                    resume ? '继续阅读' : '阅读',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                ),
                if (resume)
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    onPressed: () => _openReadPage(0),
                    child: const Text('从头阅读', style: TextStyle(fontSize: 14)),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<int> chapterFor(LocalGallery item) async {
    final loader = notifier.pageLoader;
    final id = item.chapterId;
    final index = item.chapterIndex ?? 0;
    if (id == null || id.isEmpty) {
      if (index >= (loader.state.totalCount ?? index + 1)) {
        throw const SiteRuntimeException('未找到章节，可选择从头阅读');
      }
      return index;
    }
    var cursor = 0;
    while (mounted) {
      final state = loader.state;
      for (final entry in state.orderedEntries) {
        if (entry.value.idCode == id) return entry.key;
      }
      while (state.itemAt(cursor) != null) {
        cursor++;
      }
      if (cursor >=
          (state.totalCount ??
              (state.hasNext ? cursor + 1 : state.visibleLength))) {
        break;
      }
      await loader.ensureIndex(cursor);
      if (loader.state.failure case final error?) {
        throw SiteRuntimeException(error.displayMessage);
      }
      if (loader.state.loadedCount == state.loadedCount) break;
    }
    throw const SiteRuntimeException('未找到上次阅读的章节，可选择从头阅读');
  }

  bool _opening = false;

  Future<void> _openReadPage([
    int? startPage,
    ReaderMode mode = ReaderMode.view,
    LocalGallery? resume,
  ]) async {
    if (_opening) return;
    final config = widget.endpoint.config as GalleryEndpointConfig;
    final site = widget.website.session;
    final factory = ReaderSessionFactory(site.executor, site.images);
    var index = startPage ?? 0;
    _opening = true;
    try {
      if (resume?.readPage != null) {
        if (notifier.pageLoader.state.failure != null) {
          await notifier.pageLoader.retry();
        }
        index = notifier.showsGroups
            ? await chapterFor(resume!)
            : await ensureReadingPage(notifier.pageLoader, resume!.readPage!);
        if (!mounted) return;
      }
      final ReaderSession session;
      if (notifier.showsGroups) {
        session = await factory.openChapter(
          parent: notifier.pageLoader,
          chapter: widget.website.endpoint(config.group!),
          page: resume?.readPage ?? 0,
          context: widget.requestContext,
          index: index,
        );
      } else if (mode == ReaderMode.preview) {
        session = ReaderSession(
          initialSource: PagedReaderSource(
            notifier.pageLoader.fork(),
            config.reader == null
                ? widget.endpoint
                : widget.website.endpoint(config.reader!),
            widget.requestContext,
          ),
          initialIndex: index,
          executor: site.executor,
          repository: site.images,
        );
      } else {
        if (config.reader == null) {
          BotToast.showText(text: '详情端点未配置阅读链接');
          return;
        }
        session = factory.open(
          parent: notifier.pageLoader,
          endpoint: widget.website.endpoint(config.reader!),
          context: widget.requestContext,
          index: index,
        );
      }
      if (!mounted) {
        await session.dispose();
        return;
      }
      await Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => ImageReader(
            session: session,
            initialMode: mode,
            onProgress: (page, total, chapter, id, name) => unawaited(
              persist(store.progress(identity, page, total, chapter, id, name)),
            ),
            previewOnly: !notifier.showsGroups && config.reader == null,
            bookTitle:
                notifier.firstPage?.pageData.title?.display() ??
                widget.endpoint.name,
          ),
        ),
      );
    } on SiteRuntimeException catch (error) {
      if (mounted) BotToast.showText(text: error.message);
    } finally {
      _opening = false;
    }
  }

  Widget _buildTitle(BuildContext context) {
    final title = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.title?.display(),
    );
    if (title == null) return const SizedBox();
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: FixColor.title.resolveFrom(context),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, {bool uploader = false}) {
    final first = context.select((ViewerGalleryNotifier n) => n.firstPage);
    final user = first?.pageData.subtitle;
    if (first == null || user == null) return const SizedBox.shrink();
    final clickable =
        user.raw().trim().isNotEmpty &&
        widget.endpoint.actionBindings.any(
          (b) => b.trigger == ActionTrigger.userTap,
        );
    final label = Text(
      user.display(),
      style: TextStyle(
        fontSize: 13,
        color: clickable || uploader
            ? CupertinoColors.activeBlue.resolveFrom(context)
            : CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
    if (!clickable) return label;
    return PageActions(
      target: user,
      website: widget.website,
      endpoint: widget.endpoint,
      trigger: ActionTrigger.userTap,
      page: first.pageData.toJson,
      requestContext: notifier.firstContext!,
      refresh: notifier.refresh,
      child: Semantics(button: true, child: label),
    );
  }

  Widget _buildDescription(BuildContext context) {
    final description = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.description?.display(),
    );
    final uploadTime = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.uploadTime?.display(),
    );

    final showsGroups = context.select(
      (ViewerGalleryNotifier n) => n.showsGroups,
    );
    if (description == null) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showsGroups) _sectionHeader(context, '简介'),
          DescriptionWidget(text: description),
          const SizedBox(height: 15),
          _buildSubtitle(context, uploader: true),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '上传者',
                style: TextStyle(
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  fontSize: 12,
                ),
              ),
              if (uploadTime != null)
                Text(
                  uploadTime,
                  style: TextStyle(
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const CupertinoDivider(),
        ],
      ),
    );
  }

  Widget _buildCommentList(BuildContext context) {
    final comments = context.select(
      (ViewerGalleryNotifier n) => n.firstPage?.pageData.comments,
    );
    if (comments == null || comments.isEmpty) {
      return const SizedBox();
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildStarBar(context),
            const Expanded(child: SizedBox()),
            IconText(
              icon: Icons.message_outlined,
              text: '${comments.length}',
              iconColor: CupertinoColors.secondaryLabel.resolveFrom(context),
              style: TextStyle(
                fontSize: 13,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Column(
          children: comments.take(2).map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: CommentItem(model: e),
            );
          }).toList(),
        ),
        if (comments.length > 2)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildShowMore(context, () {
                showCupertinoModalSheet(
                  context: context,
                  builder: (context) {
                    return CommentListPage(comments: comments);
                  },
                );
              }),
            ],
          ),
      ],
    );
  }
}
