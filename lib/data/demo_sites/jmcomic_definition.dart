import '../site_runtime/site_definition.dart';

const _apiOrigin = 'https://www.cdnutc.club';
const _cdnOrigin = r'${mirror:cdn}';
const _pageSize = 80;
const _tokenSecret = '185Hcomic3PAPP7R';
const _appVersion = '2.1.15';

const _otherApiHosts = [
  'www.cdnutc.cc',
  'www.cdngwc.net',
  'www.cdngwc.club',
  'www.cdnutc.me',
];

const _imageHosts = [
  'cdn-msp.jmdanjonproxy.vip',
  'cdn-msp2.jmdanjonproxy.vip',
  'cdn-msp.jmdanjonproxy.xyz',
  'cdn-msp12.jmdanjonproxy.xyz',
  'cdn-msp.jmapiproxy3.cc',
  'cdn-msp2.jmapiproxy3.cc',
  'cdn-msp.jmapiproxy1.cc',
  'cdn-msp.jmapiproxy2.cc',
];

const _apiSuffixes = [
  'cdnutc.club',
  'cdnutc.cc',
  'cdngwc.net',
  'cdngwc.club',
  'cdnutc.me',
];

const _userAgent =
    'Mozilla/5.0 (Linux; Android 9; V1938CT Build/PQ3A.190705.11211812; wv) '
    'AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 '
    'Chrome/91.0.4472.114 Safari/537.36';

/// 16×16 favicon，已从 ICO 转成 PNG。Flutter 不能解码 ICO。
const _siteIcon =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABxElEQVR42pWTzysEYRjHR5ucpD1IzfAHrJQThdau/WHbFQfLheLkwIWLmdUqyUHa7MVuctDm5LQhBwcHoU1RJLWTtCE5qJnkMKRJj++L0Zj9gcOnZ9959vk+P9734YiorBCqJLhUiR9WJKFKkfh+nB8Vkfdb/8cVCS5XROFBlWp12F2ct8EcsP9JgIHM3QhYRhX7sFcgDSZBXUkBlkUVhVXYF0BWIPzEhFCZLU8APdrhPC8UWICZfAGJX1TyM9KB2ErSgJcig146irQavlfg4Ew9l6sif2vNdBxpoXank4KhEPWGw+T3eeh0qtkQn+dMvVejBc0qsDDURkuJBGmaRrquUzwep+SI2/Affgg878k2DMUOxXuQMQskR1zk8/tJlmXKZrPU4fFQauxb4JpDYNC4e0w/iipm8fvNEMhFG6mn00Uut5sCgQD1dXnpJtpgtHDJ4Z5zOLDST1ggPq7A6uYq7qL1tDHupM0JJ91PO8wtbkFAaAI74A4kMci0Uvr6mHgKla7BtnFf5VcgaB3W9o93EPvxDtizhciFtfwiZIy9MAvUYB5nvwSyWcVAZcFdYA6IjMJuABlgI4Wc+rmRU9ZFYrwDl3lyy/X+sfYAAAAASUVORK5CYII=';

/// 移动端接口只检查 Cookie 是否存在，不校验内容。
const _cookieValue = 'ipcountry=CN';

const _requestProcessorScript =
    '''
const ts = String(Math.floor(\$time.timestamp() / 1000));
const context = \$request.context && typeof \$request.context === 'object'
  ? \$request.context
  : {};
return {
  headers: {
    token: \$crypto.md5(ts + '$_tokenSecret'),
    tokenparam: ts + ',$_appVersion'
  },
  ...(\$request.source === 'template' ? {url: \$request.url + '&v=' + ts} : {}),
  context: {...context, ts}
};
''';

const _responseProcessorScript =
    '''
if (\$request.source === 'template') return null;
let envelope;
try {
  envelope = \$response.json();
} catch (error) {
  return null;
}
if (!envelope || typeof envelope.data !== 'string' || envelope.data === '') {
  return null;
}
const ts = String((\$request.context && \$request.context.ts) || '');
const key = \$bytes.utf8Encode(\$crypto.md5(ts + '$_tokenSecret'));
const plain = \$crypto.aesDecrypt(\$bytes.base64Decode(envelope.data), {
  key,
  mode: 'ecb',
  padding: 'pkcs7'
});
return {kind: 'json', value: JSON.parse(\$bytes.utf8Decode(plain))};
''';

SelectorRule _path(
  String selector, {
  String script = '',
  String replace = '',
  String defaultValue = '',
}) => SelectorRule(
  selector: selector,
  queryType: SelectorQueryType.jsonPath,
  replace: replace,
  defaultValue: defaultValue,
  script: script.isEmpty
      ? const SelectorScript.output()
      : SelectorScript.javaScript(source: script),
);

final _listParser = ParserRule(
  id: 'jm-list-parser',
  name: '本子列表',
  kind: EndpointKind.list,
  config: ParserConfig(
    selectors: {
      ParserSelectorKey.item: _path('content[*]'),
      ParserSelectorKey.idCode: _path('id'),
      ParserSelectorKey.title: _path('name'),
      ParserSelectorKey.subtitle: _path('author'),
      ParserSelectorKey.tag: _path('category'),
      ParserSelectorKey.tagText: _path('title'),
      ParserSelectorKey.badge: _path('category_sub'),
      ParserSelectorKey.badgeText: _path('title'),
      ParserSelectorKey.previewUrl: _path(
        'id',
        replace: r'${mirror:cdn}/media/albums/${0}_3x4.jpg',
      ),
      ParserSelectorKey.totalCount: _path(
        'total',
        defaultValue: '0',
        script: _intScript,
      ),
      ParserSelectorKey.pageCount: _path(
        'total',
        defaultValue: '0',
        script: _pageCountScript,
      ),
      ParserSelectorKey.countPerPage: _path(
        'total',
        defaultValue: '$_pageSize',
        script: "return '$_pageSize'",
      ),
      ParserSelectorKey.success: _path('content'),
    },
  ),
);

const _intScript = r'''
const n = parseInt($arg, 10);
return Number.isFinite(n) ? String(n) : '0';
''';

const _pageCountScript =
    '''
const n = parseInt(\$arg, 10);
const total = Number.isFinite(n) ? n : 0;
return String(Math.ceil(total / $_pageSize));
''';

const _searchRedirectScript =
    '''
if (\$arg.items && \$arg.items.length) return \$arg;
const aid = \$root && \$root.redirect_aid;
if (aid == null || aid === '') return \$arg;
const id = String(aid);
const query = \$root.search_query;
const title = query == null || query === '' ? id : String(query);
\$arg.items.push({
  idCode: id,
  title: {rawValue: title},
  previewImage: {url: '$_cdnOrigin/media/albums/' + id + '_3x4.jpg'},
  badges: [],
  tags: []
});
return \$arg;
''';

const _authorScript = r'''
const raw = $arg == null ? '' : String($arg);
let authors = raw;
try {
  const parsed = JSON.parse(raw);
  if (Array.isArray(parsed)) authors = parsed.filter(Boolean).join(', ');
} catch (e) {}
return authors;
''';

const _uploadTimeScript = r'''
const n = parseInt($arg, 10);
if (!Number.isFinite(n) || n <= 0) {
  return '';
} else {
  const d = new Date(n * 1000);
  const p = (value) => String(value).padStart(2, '0');
  return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate());
}
''';

const _albumGroupScript = r'''
if ($arg.groups && $arg.groups.length) return $arg;
const id = $root && $root.id != null ? String($root.id) : '';
if (!id) return $arg;
const name = $root && $root.name != null ? String($root.name) : id;
$arg.groups = [{target: id, title: {rawValue: name}}];
return $arg;
''';

const _chapterUrlScript =
    '''
const id = \$var.get('idCode', 'default');
const name = \$arg == null ? '' : String(\$arg);
return '$_cdnOrigin/media/photos/' + encodeURIComponent(String(id)) + '/' + encodeURIComponent(name);
''';

const _chapterImageContext = r'''
const chapterId = Number($var.get('idCode', 'default'));
const scramble = String($var.get('scramble_id', 'extra') ?? '');
const name = String($arg).split(/[?#]/)[0];
return JSON.stringify({
  chapterId,
  scrambleId: /^\d+$/.test(scramble) ? Number(scramble) : 220980,
  filename: name.replace(/\.[^.]*$/, '')
});
''';

const _chapterTransform = r'''
const {width, height, context} = $image;
const {chapterId, scrambleId, filename} = context;
if (!Number.isSafeInteger(chapterId) || chapterId <= 0 ||
    !Number.isSafeInteger(scrambleId) || !filename) {
  throw Error('缺少章节图片参数');
}
if (chapterId < scrambleId || /\.gif(?:[?#]|$)/i.test($image.url)) return null;

let count = 10;
if (chapterId >= 268850) {
  const mod = chapterId < 421926 ? 10 : 8;
  const hash = $crypto.md5(String(chapterId) + filename);
  count = hash.charCodeAt(hash.length - 1) % mod * 2 + 2;
}
const size = Math.floor(height / count);
if (!size) return null;
const remainder = height % count;
const blocks = [];
let dy = 0;
for (let i = 0; i < count; i++) {
  const h = size + (i === 0 ? remainder : 0);
  blocks.push({
    sx: 0, sy: height - size * (i + 1) - remainder,
    width, height: h, dx: 0, dy
  });
  dy += h;
}
return blocks;
''';

SelectorRule _self({String script = ''}) => SelectorRule(
  queryType: SelectorQueryType.self,
  script: script.isEmpty
      ? const SelectorScript.output()
      : SelectorScript.javaScript(source: script),
);

const _categorySubpages = [
  EndpointSubpage(name: '全部'),
  EndpointSubpage(name: '同人', key: 'c', value: 'doujin'),
  EndpointSubpage(name: '单本', key: 'c', value: 'single'),
  EndpointSubpage(name: '短篇', key: 'c', value: 'short'),
  EndpointSubpage(name: '韩漫', key: 'c', value: 'hanman'),
  EndpointSubpage(name: '美漫', key: 'c', value: 'meiman'),
  EndpointSubpage(name: 'Cosplay', key: 'c', value: 'doujin_cosplay'),
  EndpointSubpage(name: '3D', key: 'c', value: '3D'),
  EndpointSubpage(name: '英文站', key: 'c', value: 'english_site'),
  EndpointSubpage(name: '其他', key: 'c', value: 'another'),
];

const _rankingSubpages = [
  EndpointSubpage(name: '日榜', key: 'o', value: 'mv_t'),
  EndpointSubpage(name: '周榜', key: 'o', value: 'mv_w'),
  EndpointSubpage(name: '月榜', key: 'o', value: 'mv_m'),
];

const _page = PaginationRule.fixed(variable: 'page', initial: 1, step: 1);

/// 禁漫天堂移动端 API。章节图通过独立转换器还原条带，封面使用未打乱的专辑图。
SiteDefinition buildJmcomicDefinition(String id) => SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: SiteMeta(
    id: id,
    name: '禁漫天堂',
    namespace: 'https://github.com/simonkimi',
    author: 'simonkimi',
    baseUrl: '$_apiOrigin/',
    version: '1.4.0',
    description: '禁漫天堂',
    supportUrl: 'https://github.com/simonkimi/catweb/issues',
  ),
  imageTransformers: const [
    ImageTransformerRule(
      id: 'jm-unscramble',
      name: '章节图片还原',
      script: _chapterTransform,
    ),
  ],
  options: SiteOptions(
    icon: _siteIcon,
    headers: [
      for (final host in _imageHosts)
        for (final header in const [
          'X-Requested-With=com.JMComic3.app',
          r'Referer=${mirror:api}/',
          'Accept=image/webp,image/png,image/jpeg,image/gif',
        ])
          DomainValueRule(
            mode: DomainMatchMode.exact,
            pattern: host,
            value: header,
          ),
      const DomainValueRule(
        mode: DomainMatchMode.all,
        value: 'user-agent=$_userAgent',
      ),
    ],
    cookies: [
      for (final suffix in _apiSuffixes)
        DomainValueRule(
          mode: DomainMatchMode.suffix,
          pattern: suffix,
          value: _cookieValue,
        ),
    ],
    requestProcessor: const NetworkProcessorOptions(
      enabled: true,
      targets: [ProcessorTarget.document, ProcessorTarget.fetch],
      script: _requestProcessorScript,
    ),
    responseProcessor: const NetworkProcessorOptions(
      enabled: true,
      targets: [ProcessorTarget.document, ProcessorTarget.fetch],
      script: _responseProcessorScript,
    ),
    mirrorGroups: [
      MirrorGroup(
        id: 'api',
        name: '接口线路',
        origins: [
          _apiOrigin,
          for (final host in _otherApiHosts) 'https://$host',
        ],
      ),
      MirrorGroup(
        id: 'cdn',
        name: '图片线路',
        origins: [for (final host in _imageHosts) 'https://$host'],
      ),
    ],
  ),
  parsers: [
    _listParser,
    _listParser.copyWith(
      id: 'jm-search-parser',
      name: '搜索列表',
      config: _listParser.config.copyWith(
        postProcessScript: _searchRedirectScript,
      ),
    ),
    ParserRule(
      id: 'jm-album-parser',
      name: '本子',
      kind: EndpointKind.gallery,
      config: ParserConfig(
        selectors: {
          ParserSelectorKey.title: _path('name'),
          ParserSelectorKey.subtitle: _path('author', script: _authorScript),
          ParserSelectorKey.description: _path('description'),
          ParserSelectorKey.uploadTime: _path(
            'addtime',
            script: _uploadTimeScript,
          ),
          ParserSelectorKey.imageCount: _path(
            'total_photos',
            defaultValue: '0',
            script: _intScript,
          ),
          ParserSelectorKey.coverUrl: _path(
            'id',
            replace: r'${mirror:cdn}/media/albums/${0}_3x4.jpg',
          ),
          ParserSelectorKey.badge: _path('tags[*]'),
          ParserSelectorKey.badgeText: _self(),
          ParserSelectorKey.comment: _path('list[*]')
              .copyWith(source: 'comments'),
          ParserSelectorKey.commentUsername: _self(
            script: r'''const row=JSON.parse($arg); return String(row.nickname || row.username || '');''',
          ),
          ParserSelectorKey.commentContent: _path(
            'content',
            script: r'''return String($arg).replace(/<br\s*\/?\s*>/gi,'\n').replace(/<[^>]*>/g,'').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&amp;/g,'&');''',
          ),
          ParserSelectorKey.commentTime: _path('addtime'),
          ParserSelectorKey.commentScore: _path('likes'),
          ParserSelectorKey.group: _path('series[*]'),
          ParserSelectorKey.groupTarget: _path('id'),
          ParserSelectorKey.groupTitle: _path('name'),
          ParserSelectorKey.success: _path('id'),
        },
        postProcessScript: _albumGroupScript,
      ),
    ),
    ParserRule(
      id: 'jm-chapter-parser',
      name: '章节',
      kind: EndpointKind.gallery,
      config: ParserConfig(
        imageTransforms: const {'thumbnail': 'jm-unscramble'},
        selectors: {
          ParserSelectorKey.title: _path('name'),
          ParserSelectorKey.thumbnail: _path('images[*]'),
          ParserSelectorKey.thumbnailProcessingContext: _self(
            script: _chapterImageContext,
          ),
          ParserSelectorKey.thumbnailUrl: _self(script: _chapterUrlScript),
          ParserSelectorKey.success: _path('id'),
        },
        extras: const [
          ExtraSelectorRule(
            id: 'scramble_id',
            lifetime: VariableLifetime.context,
            selector: SelectorRule(
              source: 'template',
              queryType: SelectorQueryType.xpath,
              selector: '//script[contains(., "scramble_id")]',
              regex: r'\bvar\s+scramble_id\s*=\s*([0-9]+)',
            ),
          ),
        ],
      ),
    ),
  ],
  endpoints: [
    EndpointRule(
      id: 'jm-category',
      name: '分类',
      icon: 'home',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.get,
            mirrorGroup: 'api',
            url: '/categories/filter',
            query: {
              'page': r'${page??1}',
              'order': '',
              'c': r'${c??0}',
              'o': 'mr',
            },
          ),
        ),
        parserId: 'jm-list-parser',
      ),
      config: const EndpointConfig.list(
        defaultAspectRatio: 3 / 4,
        pagination: _page,
        item: 'jm-album',
        subpages: _categorySubpages,
      ),
    ),
    EndpointRule(
      id: 'jm-ranking',
      name: '热门',
      icon: 'flame',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.get,
            mirrorGroup: 'api',
            url: '/categories/filter',
            query: {
              'page': r'${page??1}',
              'order': '',
              'c': '0',
              'o': r'${o??mv_t}',
            },
          ),
        ),
        parserId: 'jm-list-parser',
      ),
      config: const EndpointConfig.list(
        defaultAspectRatio: 3 / 4,
        pagination: _page,
        item: 'jm-album',
        subpages: _rankingSubpages,
      ),
    ),
    EndpointRule(
      id: 'jm-search',
      name: '搜索',
      icon: 'search',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.get,
            mirrorGroup: 'api',
            url: '/search',
            query: {
              'main_tag': 0,
              'search_query': r'${search}',
              'page': r'${page??1}',
              'o': 'mr',
              't': 'a',
            },
          ),
        ),
        parserId: 'jm-search-parser',
      ),
      config: const EndpointConfig.list(
        defaultAspectRatio: 3 / 4,
        pagination: _page,
        item: 'jm-album',
        search: true,
      ),
    ),
    const EndpointRule(
      id: 'jm-album',
      name: '本子',
      visible: false,
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.get,
            mirrorGroup: 'api',
            url: '/album',
            query: {'id': r'${idCode!}'},
          ),
        ),
        parserId: 'jm-album-parser',
        additional: {
          'comments': AdditionalRequestRule(
            format: DocumentFormat.json,
            timing: RequestTiming.firstPageOnly,
            request: RequestRule(
              method: RequestMethod.get,
              mirrorGroup: 'api',
              url: '/forum',
              query: {'mode': 'all', 'page': 1, 'aid': r'${idCode!}'},
            ),
          ),
        },
      ),
      config: EndpointConfig.gallery(
        defaultAspectRatio: 3 / 4,
        pagination: PaginationRule.none(),
        group: 'jm-chapter',
      ),
    ),
    const EndpointRule(
      id: 'jm-chapter',
      name: '章节',
      visible: false,
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.get,
            mirrorGroup: 'api',
            url: '/chapter',
            query: {'id': r'${idCode!}'},
          ),
        ),
        parserId: 'jm-chapter-parser',
        additional: {
          'template': AdditionalRequestRule(
            format: DocumentFormat.html,
            request: RequestRule(
              method: RequestMethod.get,
              mirrorGroup: 'api',
              url: '/chapter_view_template',
              query: {
                'id': r'${idCode!}',
                'mode': 'vertical',
                'page': 0,
                'app_img_shunt': '1',
                'express': 'off',
              },
            ),
          ),
        },
      ),
      config: EndpointConfig.gallery(
        defaultAspectRatio: 3 / 4,
        pagination: PaginationRule.none(),
        reader: 'jm-reader',
      ),
    ),
    const EndpointRule(
      id: 'jm-reader',
      name: '阅读器',
      visible: false,
      source: EndpointSource.directImage(),
      config: EndpointConfig.reader(defaultAspectRatio: 2 / 3),
    ),
  ],
);
