import 'site_definition.dart';

SelectorRule _json(String path, {SelectorScript? script}) => SelectorRule(
  selector: path,
  queryType: SelectorQueryType.jsonPath,
  script: script ?? const SelectorScript.output(),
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
        format: DocumentFormat.json,
        selectors: {
          ParserSelectorKey.item: _json(r'$[*]'),
          ParserSelectorKey.idCode: _json('id'),
          ParserSelectorKey.title: _json(
            'id',
            script: const SelectorScript.javaScript(
              source: r'return "#" + $arg;',
            ),
          ),
          ParserSelectorKey.previewUrl: _json('preview_url'),
          ParserSelectorKey.previewWidth: _json('width'),
          ParserSelectorKey.previewHeight: _json('height'),
          ParserSelectorKey.nextPage: _json(
            r'$',
            script: const SelectorScript.javaScript(
              source: r'''
const posts = JSON.parse($arg);
return Array.isArray(posts) && posts.length === 50
    ? String(Number($vars.get('pid') || 0) + 1) : '';
''',
            ),
          ),
        },
      ),
    ),
    ParserRule(
      id: 'safebooru-reader-parser',
      name: '图片查看器',
      kind: EndpointKind.reader,
      config: ParserConfig(
        format: DocumentFormat.json,
        selectors: {
          ParserSelectorKey.imageUrl: _json(r'$[0].sample_url'),
          ParserSelectorKey.imageWidth: _json(
            r'$[0]',
            script: const SelectorScript.javaScript(
              source: r'const p = JSON.parse($arg); return p.sample && p.sample_width > 0 ? p.sample_width : p.width;',
            ),
          ),
          ParserSelectorKey.imageHeight: _json(
            r'$[0]',
            script: const SelectorScript.javaScript(
              source: r'const p = JSON.parse($arg); return p.sample && p.sample_height > 0 ? p.sample_height : p.height;',
            ),
          ),
          ParserSelectorKey.rawImageUrl: _json(r'$[0].file_url'),
          ParserSelectorKey.rawImageWidth: _json(r'$[0].width'),
          ParserSelectorKey.rawImageHeight: _json(r'$[0].height'),
          ParserSelectorKey.source: _json(r'$[0].source'),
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
        request: const RequestRule(
          method: RequestMethod.get,
          url: '/index.php',
          query: {
            'page': 'dapi',
            's': 'post',
            'q': 'index',
            'json': 1,
            'limit': 50,
            'pid': r'${pid??0}',
            'tags': r'${search?}',
          },
        ),
        parserId: 'safebooru-list-parser',
      ),
      config: const EndpointConfig.list(
        displayStyle: ListDisplayStyle.waterfall,
        pagination: PaginationRule.continuation(
          target: ContinuationTarget.variable,
          variable: 'pid',
        ),
        item: 'safebooru-reader',
      ),
    ),
    EndpointRule(
      id: 'safebooru-reader',
      name: '图片查看器',
      visible: false,
      source: EndpointSource.fetch(
        request: const RequestRule(
          method: RequestMethod.get,
          url: '/index.php',
          query: {
            'page': 'dapi',
            's': 'post',
            'q': 'index',
            'json': 1,
            'id': r'${idCode!}',
          },
        ),
        parserId: 'safebooru-reader-parser',
      ),
      config: const EndpointConfig.reader(),
    ),
  ],
);
