import '../site_runtime/site_definition.dart';

SelectorRule _xml(String path, {String replace = ''}) => SelectorRule(
  selector: path,
  queryType: SelectorQueryType.xpath,
  replace: replace,
);

SelectorRule _dimension(String preferred, String fallback) => SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(
    source:
        "const preferred = Number(\$self.attr('$preferred'));"
        "const fallback = Number(\$self.attr('$fallback'));"
        'return String(preferred > 0 ? preferred : fallback);',
  ),
);

/// Safebooru DAPI: paginated posts open directly in the image reader.
SiteDefinition buildSafebooruDefinition(String id) => SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: SiteMeta(
    id: id,
    name: 'Safebooru',
    baseUrl: 'https://safebooru.org/',
    version: '1.0.0',
    description: 'Safebooru 图片瀑布流',
  ),
  options: const SiteOptions(icon: 'https://safebooru.org/favicon.ico'),
  parsers: [
    ParserRule(
      id: 'safebooru-list-parser',
      name: '图片列表',
      kind: EndpointKind.list,
      config: ParserConfig(
        selectors: {
          ParserSelectorKey.item: _xml('/posts/post'),
          ParserSelectorKey.idCode: _xml('@id'),
          ParserSelectorKey.parentData: const SelectorRule(
            queryType: SelectorQueryType.self,
          ),
          ParserSelectorKey.title: _xml('@id', replace: r'#${0}'),
          ParserSelectorKey.previewUrl: _xml('@preview_url'),
          ParserSelectorKey.previewWidth: _xml('@width'),
          ParserSelectorKey.previewHeight: _xml('@height'),
          ParserSelectorKey.totalCount: _xml('/posts/@count'),
          ParserSelectorKey.countPerPage: _xml('50'),
        },
      ),
    ),
    ParserRule(
      id: 'safebooru-reader-parser',
      name: '图片查看器',
      kind: EndpointKind.reader,
      config: ParserConfig(
        selectors: {
          ParserSelectorKey.imageUrl: _xml('@sample_url'),
          ParserSelectorKey.imageWidth: _dimension('sample_width', 'width'),
          ParserSelectorKey.imageHeight: _dimension('sample_height', 'height'),
          ParserSelectorKey.rawImageUrl: _xml('@file_url'),
          ParserSelectorKey.rawImageWidth: _xml('@width'),
          ParserSelectorKey.rawImageHeight: _xml('@height'),
          ParserSelectorKey.source: _xml('@source'),
        },
      ),
    ),
  ],
  endpoints: [
    EndpointRule(
      id: 'safebooru-posts',
      name: '图片',
      icon: 'photo',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.xml,
          request: RequestRule(
            method: RequestMethod.get,
            url: '/index.php',
            query: {
              'page': 'dapi',
              's': 'post',
              'q': 'index',
              'limit': 50,
              'pid': r'${pid??0}',
              'tags': r'${?search}',
            },
          ),
        ),
        parserId: 'safebooru-list-parser',
      ),
      config: const EndpointConfig.list(
        displayStyle: ListDisplayStyle.waterfall,
        pagination: PaginationRule.fixed(variable: 'pid', initial: 0, step: 1),
        item: 'safebooru-reader',
        search: true,
      ),
    ),
    EndpointRule(
      id: 'safebooru-reader',
      name: '图片查看器',
      visible: false,
      source: const EndpointSource.parent(parserId: 'safebooru-reader-parser'),
      config: const EndpointConfig.reader(),
    ),
  ],
);
