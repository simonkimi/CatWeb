import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart'
    show DocumentFragment;
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/image_with_preview.dart';

/// 图库详情页的元数据及不可变预览项集合。
final class GalleryPageModel {
  GalleryPageModel(this.pageData, [RequestContext? context])
    : items = List<GalleryItemModel>.unmodifiable(
        (pageData.previews ?? const []).map(
          (item) => GalleryItemModel(item, context),
        ),
      ),
      groups = List<GalleryGroupModel>.unmodifiable(
        pageData.groups.map((item) => GalleryGroupModel(item, context)),
      );

  final DetailParserResult pageData;

  final List<GalleryItemModel> items;
  final List<GalleryGroupModel> groups;
}

/// 外层画廊中的一章。
final class GalleryGroupModel {
  GalleryGroupModel(this.group, [this.requestContext]);

  final DetailGroupItem group;
  final RequestContext? requestContext;

  String? get title => group.title?.display();
  int? get imageCount => group.imageCount;
  ImageResult? get previewImage => group.previewImage;
  String? get target => group.target;
  DocumentFragment? get parentData => group.parentData;
}

/// 图库预览结果的不可变业务适配项。
final class GalleryItemModel implements ImageWithPreviewModel {
  GalleryItemModel(
    this.previewModel, [
    this.requestContext,
    this.title,
    this.imageCount,
  ]);

  @override
  final RequestContext? requestContext;

  final DetailPreviewItem previewModel;
  final String? title;
  final int? imageCount;

  @override
  DocumentFragment? get parentData => previewModel.parentData;

  @override
  ImageResult? get previewImage => previewModel.previewImage;

  @override
  String? get idCode => previewModel.target;
}
