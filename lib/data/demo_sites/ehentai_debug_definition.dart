import '../site_runtime/site_definition.dart';

const _ehThumbnails =
    "//*[@id='gdt']/a | //*[@id='gdt']//*["
    "contains(concat(' ', normalize-space(@class), ' '), ' gdtm ') or "
    "contains(concat(' ', normalize-space(@class), ' '), ' gdtl ')]";

const commonRule = ParserRule(
  id: 'eh-list-parser',
  name: '通用列表',
  kind: EndpointKind.list,
  config: ParserConfig(
    selectors: {
      ParserSelectorKey.item: SelectorRule(
        selector: "//div[@class='gl1t'] | //*[starts-with(@class, 'gl2')]/..",
        queryType: SelectorQueryType.xpath,
      ),
      ParserSelectorKey.idCode: SelectorRule(
        selector: '.glname a, .gl1e a, .gl3t a',
        function: SelectorFunctionType.attribute,
        parameter: 'href',
        regex: r'g\/(\d+\/\w+)',
      ),
      ParserSelectorKey.title: SelectorRule(selector: '.glink'),
      ParserSelectorKey.subtitle: SelectorRule(
        selector: '.gl5m a, .gl4c a, .gl3e a',
      ),
      ParserSelectorKey.language: SelectorRule(
        selector: '.gt[title^=language]',
        script: _ehLanguageScript,
      ),
      ParserSelectorKey.imageCount: SelectorRule(
        selector: ".//div[@class='glthumb']/*[2]/*[2]|.//div[@class='gl3e']/*[5]|.//div[@class='gl5t']/*[2]/*[2]",
        queryType: SelectorQueryType.xpath,
        regex: r'\d+',
      ),
      ParserSelectorKey.badge: SelectorRule(selector: '.gt, .gtl'),
      ParserSelectorKey.badgeText: _ehListBadgeText,
      ParserSelectorKey.tag: SelectorRule(
        selector: '.glcat .cn, .glcat .cs, .gl3e > .cn, .gl5t .cs',
      ),
      ParserSelectorKey.tagText: _ehCategoryText,
      ParserSelectorKey.tagColor: _ehCategoryColor,
      ParserSelectorKey.rating: SelectorRule(
        selector: '.ir',
        function: SelectorFunctionType.attribute,
        parameter: 'style',
        script: SelectorScript.javaScript(
          source: r'''
const m = $arg.match(/background-position:-?(\d+)px -?(\d+)px/);
if (!m) {
  return '';
} else {
  const x = Number(m[1]);
  const y = Number(m[2]);
  return 5 - x / 16 - (y - 1) / 40;
}
''',
        ),
      ),
      ParserSelectorKey.uploadTime: SelectorRule(
        selector: '[id^=posted_], .glnew',
      ),
      ParserSelectorKey.previewUrl: SelectorRule(
        selector: '.gl2c img,.glthumb img,.gl1e img,.gl3t img',
        function: SelectorFunctionType.attribute,
        parameter: 'data-src,src',
      ),
      // 预览图 style 上的显示尺寸，列表用它提前占位。
      ParserSelectorKey.previewWidth: SelectorRule(
        selector: '.gl2c img,.glthumb img,.gl1e img,.gl3t img',
        function: SelectorFunctionType.attribute,
        parameter: 'style',
        regex: r'width:\s*(\d+(?:\.\d+)?)',
      ),
      ParserSelectorKey.previewHeight: SelectorRule(
        selector: '.gl2c img,.glthumb img,.gl1e img,.gl3t img',
        function: SelectorFunctionType.attribute,
        parameter: 'style',
        regex: r'height:\s*(\d+(?:\.\d+)?)',
      ),
      ParserSelectorKey.nextPage: SelectorRule(
        selector: '#unext',
        function: SelectorFunctionType.attribute,
        parameter: 'href',
      ),
      ParserSelectorKey.failure: SelectorRule(
        selector: '//*[contains(text(), "IP address has")]',
        queryType: SelectorQueryType.xpath,
      ),
    },
  ),
);

/// 新建规则时使用的 E-Hentai 调试模板。
///
/// 该定义直接使用当前运行时模型，不承担旧 schema 的转换职责。
SiteDefinition buildEhentaiDebugDefinition(String id) => SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: SiteMeta(
    id: id,
    name: 'E-Hentai',
    namespace: 'https://github.com/simonkimi',
    author: 'simonkimi',
    baseUrl: 'https://e-hentai.org/',
    version: '1.1.3',
    description: 'E-Hentai 调试模板',
    supportUrl: 'https://github.com/simonkimi/catweb/issues',
  ),
  options: SiteOptions(
    icon: 'https://e-hentai.org/favicon.ico',
    ignoreCertificate: true,
    activeDomains: const ['api.e-hentai.org'],
    headers: const [],
    cookies: [
      DomainValueRule(
        mode: DomainMatchMode.suffix,
        pattern: 'e-hentai.org',
        value: 'nw=1',
      ),
    ],
  ),
  actions: const [
    ActionRule(
      id: 'eh-tag-search',
      title: '搜索相似画廊',
      icon: 'search',
      script: r'''
const tag = $event.tag;
const text = tag.text?.rawValue?.trim();
if (!text) return {error: '标签为空'};
const category = tag.category?.rawValue;
return {search: {
  endpointId: 'eh-home',
  query: category ? category + ':"' + text + '$"' : text
}};''',
    ),
    ActionRule(
      id: 'eh-user-search',
      title: '搜索该用户上传的画廊',
      icon: 'person',
      script: r'''
const name = $event.user?.rawValue?.trim();
if (!name) return {};
return {search: {endpointId: 'eh-home', query: 'uploader:"' + name + '"'}};''',
    ),
    _ehFavoriteAction,
    ActionRule(
      id: 'eh-similar-search',
      title: '类似画廊',
      icon: 'search',
      script: r'''
const raw = $event.page?.title?.rawValue?.trim();
if (!raw) return {error: '画廊标题为空'};
const title = raw.replace(/\[.*?\]|\(.*?\)|\{.*?\}/g, '')
  .replace(/"/g, ' ').replace(/\s+/g, ' ').trim();
if (!title) return {error: '未找到可搜索的画廊标题'};
return {search: {endpointId: 'eh-home', query: 'title:"' + title + '"'}};''',
    ),
  ],
  parsers: [
    commonRule,
    commonRule.copyWith(
      id: 'eh-favorites-list-parser',
      name: '收藏列表',
      config: commonRule.config.copyWith(extras: _ehFavoriteListExtras),
    ),
    ParserRule(
      id: 'eh-gallery-parser',
      name: '画廊',
      kind: EndpointKind.gallery,
      config: ParserConfig(
        extras: const [
          ExtraSelectorRule(
            id: 'ehFavorited',
            selector: SelectorRule(
              selector: '#fav > .i[style]',
              function: SelectorFunctionType.attribute,
              parameter: 'style',
              defaultValue: 'none',
              script: SelectorScript.javaScript(
                source: r'''
const m = /background-position:\s*0(?:px)?\s+-(\d+)px/i.exec($arg);
const index = m ? Math.floor((Number(m[1]) - 2) / 19) : -1;
$var.set('ehFavoriteIndex', index, 'default');
if (index < 0 || index >= 10) return '0';
const name = $var.get('favourite' + index + '-name', 'extra')?.trim()
  || $root.css('#favoritelink')[0]?.text()?.trim();
$var.set('ehFavoriteName', name || ('Favourite ' + index), 'default');
return '1';''',
              ),
            ),
          ),
        ],
        selectors: {
          ParserSelectorKey.title: SelectorRule(
            selector: '//h1[@id="gj"]/text() | //h1[@id="gn"]/text()',
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.subtitle: SelectorRule(selector: '#gdn a'),
          ParserSelectorKey.uploadTime: SelectorRule(
            selector: '#gdd tr:nth-child(1)>.gdt2',
          ),
          ParserSelectorKey.language: SelectorRule(
            selector: '#gdd tr:nth-child(4)>.gdt2',
            regex: r'\S+',
            script: _ehLanguageScript,
          ),
          ParserSelectorKey.imageCount: SelectorRule(
            selector: '#gdd tr:nth-child(6)>.gdt2',
            regex: r'\d+',
          ),
          ParserSelectorKey.rating: SelectorRule(
            selector: "//script[contains(.,'average_rating')]",
            queryType: SelectorQueryType.xpath,
            regex: r'average_rating\s*=\s*([0-9]+(?:\.[0-9]+)?)',
          ),
          ParserSelectorKey.tag: SelectorRule(selector: '#gdc .cs'),
          ParserSelectorKey.tagText: _ehCategoryText,
          ParserSelectorKey.tagColor: _ehCategoryColor,
          ParserSelectorKey.badge: SelectorRule(
            selector: '#taglist .gt, #taglist .gtl',
          ),
          ParserSelectorKey.badgeText: _ehGalleryBadgeText,
          ParserSelectorKey.badgeCategory: SelectorRule(
            selector: "ancestor::tr[1]/td[contains(@class,'tc')][1]",
            queryType: SelectorQueryType.xpath,
            script: SelectorScript.javaScript(
              source: r"""
const raw = $arg.replace(/:\s*$/, '').trim();
const hit = $dict.search('translate', 'rows:' + raw, {field: 'key', mode: 'exact', limit: 1})[0];
if (hit) $setDisplay(hit.display);
return raw;
""",
            ),
          ),
          ParserSelectorKey.description: SelectorRule(
            selector: '//a[@name="ulcomment"]/ancestor::div[@class="c1"]//div[@id="comment_0"]',
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.comment: SelectorRule(selector: '#cdiv .c1'),
          ParserSelectorKey.commentContent: SelectorRule(selector: '.c6'),
          ParserSelectorKey.commentUsername: SelectorRule(selector: '.c3 a'),
          ParserSelectorKey.commentTime: SelectorRule(
            selector: '.c3',
            regex: r'Posted on (.+?) by:',
          ),
          ParserSelectorKey.commentScore: SelectorRule(selector: '.c5 span'),
          ParserSelectorKey.commentAvatarUrl: SelectorRule(
            selector: '.c3 img, img.avatar',
            function: SelectorFunctionType.attribute,
            parameter: 'data-src,src',
          ),
          ParserSelectorKey.thumbnail: SelectorRule(
            selector: _ehThumbnails,
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.thumbnailTarget: SelectorRule(
            selector: './@href | .//a/@href',
            queryType: SelectorQueryType.xpath,
            regex: r'/s/(.+)',
          ),
          ParserSelectorKey.thumbnailUrl: SelectorRule(
            selector: '(.//img/@data-src | .//img[not(@data-src)]/@src | .//div[contains(@style,"url(")]/@style)[1]',
            queryType: SelectorQueryType.xpath,
            script: SelectorScript.javaScript(
              source: r'''const m=$arg.match(/url\(\s*['\"]?([^'\")]+)['\"]?\s*\)/);return m?m[1]:$arg''',
            ),
          ),
          ParserSelectorKey.thumbnailWidth: SelectorRule(
            selector: '(.//img/@width | .//img/@style | .//div[contains(@style,"url(")]/@style)[1]',
            queryType: SelectorQueryType.xpath,
            script: SelectorScript.javaScript(
              source: r'const m=$arg.match(/width:\s*(\d+(?:\.\d+)?)px/);return m?m[1]:$arg',
            ),
          ),
          ParserSelectorKey.thumbnailHeight: SelectorRule(
            selector: '(.//img/@height | .//img/@style | .//div[contains(@style,"url(")]/@style)[1]',
            queryType: SelectorQueryType.xpath,
            script: SelectorScript.javaScript(
              source: r'const m=$arg.match(/height:\s*(\d+(?:\.\d+)?)px/);return m?m[1]:$arg',
            ),
          ),
          ParserSelectorKey.thumbnailX: SelectorRule(
            selector: './/div[contains(@style,"url(")]/@style',
            queryType: SelectorQueryType.xpath,
            defaultValue: '0',
            script: SelectorScript.javaScript(
              source: r'const m=$arg.match(/(?:\)|background-position:)\s*(-?\d+(?:\.\d+)?)px\s+(-?\d+(?:\.\d+)?)(?:px)?/);return m?String(-Number(m[1])):"0"',
            ),
          ),
          ParserSelectorKey.thumbnailY: SelectorRule(
            selector: './/div[contains(@style,"url(")]/@style',
            queryType: SelectorQueryType.xpath,
            defaultValue: '0',
            script: SelectorScript.javaScript(
              source: r'const m=$arg.match(/(?:\)|background-position:)\s*(-?\d+(?:\.\d+)?)px\s+(-?\d+(?:\.\d+)?)(?:px)?/);return m?String(-Number(m[2])):"0"',
            ),
          ),
          ParserSelectorKey.coverUrl: SelectorRule(
            selector: '#gd1 div',
            function: SelectorFunctionType.attribute,
            parameter: 'style',
            regex: r'''url\(\s*['"]?([^'")]+)['"]?\s*\)''',
          ),
          ParserSelectorKey.countPerPage: SelectorRule(
            // 固定分页沿用首页容量，末页不足一页时不会覆盖。
            selector: 'count($_ehThumbnails)',
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.pageCount: SelectorRule(
            selector: "(//table[contains(@class,'ptt')])[1]//a[normalize-space(.)!='' and number(normalize-space(.))=number(normalize-space(.))][last()]",
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.nextPage: SelectorRule(
            selector:
                "(//table[contains(@class,'ptt')])[1]//td[last()]/a/@href",
            queryType: SelectorQueryType.xpath,
          ),
          ParserSelectorKey.failure: SelectorRule(
            selector: '//*[contains(text(), "IP address has")]',
            queryType: SelectorQueryType.xpath,
          ),
        },
      ),
    ),
    ParserRule(
      id: 'eh-reader-parser',
      name: '画廊查看器',
      kind: EndpointKind.reader,
      config: ParserConfig(
        selectors: {
          ParserSelectorKey.imageUrl: SelectorRule(
            selector: '#i3 img',
            function: SelectorFunctionType.attribute,
            parameter: 'src',
          ),
          ParserSelectorKey.rawImageUrl: SelectorRule(
            selector: '#i7 a',
            function: SelectorFunctionType.attribute,
            parameter: 'href',
          ),
        },
      ),
    ),
    ParserRule(
      id: 'eh-autocomplete-parser',
      name: '自动补全',
      kind: EndpointKind.autocomplete,
      config: ParserConfig(
        selectors: {
          ParserSelectorKey.item: SelectorRule(
            selector: r'tags.*',
            queryType: SelectorQueryType.jsonPath,
          ),
          ParserSelectorKey.title: SelectorRule(
            queryType: SelectorQueryType.self,
            script: SelectorScript.javaScript(
              source: r'const item=JSON.parse($arg);return item.ns+":"+item.tn',
            ),
          ),
          ParserSelectorKey.subtitle: SelectorRule(
            queryType: SelectorQueryType.self,
            script: SelectorScript.javaScript(
              source:
                  r'const item=JSON.parse($arg);return item.mns+":"+item.mtn',
            ),
          ),
        },
      ),
    ),
  ],
  endpoints: [
    EndpointRule(
      id: 'eh-autocomplete',
      name: '搜索补全',
      visible: false,
      source: EndpointSource.fetch(
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.post,
            url: 'https://api.e-hentai.org/api.php',
            body: RequestBodyRule.json({
              'method': 'tagsuggest',
              'text': r'${search}',
            }),
          ),
        ),
        parserId: 'eh-autocomplete-parser',
      ),
      config: const EndpointConfig.autocomplete(timeout: 2000),
    ),
    EndpointRule(
      id: 'eh-reader',
      name: '图片显示器',
      visible: false,
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(
            method: RequestMethod.get,
            url: r'/s/${idCode!}',
          ),
        ),
        parserId: 'eh-reader-parser',
      ),
      config: EndpointConfig.reader(),
    ),
    EndpointRule(
      id: 'eh-gallery',
      actionBindings: const [
        ActionBinding(actionId: 'eh-tag-search', trigger: ActionTrigger.tagTap),
        ActionBinding(
          actionId: 'eh-user-search',
          trigger: ActionTrigger.userTap,
        ),
        ActionBinding(
          actionId: 'eh-favorite',
          trigger: ActionTrigger.galleryButton,
          selectedVariable: 'extra:ehFavorited',
        ),
        ActionBinding(
          actionId: 'eh-similar-search',
          trigger: ActionTrigger.galleryButton,
        ),
      ],
      name: '画廊',
      visible: false,
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(
            method: RequestMethod.get,
            url: r'/g/${idCode!}/',
            query: {'p': r'${page!}'},
          ),
        ),
        parserId: 'eh-gallery-parser',
      ),
      config: EndpointConfig.gallery(
        pagination: PaginationRule.fixed(variable: 'page', initial: 0, step: 1),
        reader: 'eh-reader',
      ),
    ),
    EndpointRule(
      id: 'eh-home',
      name: '主页',
      icon: 'home',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(
            method: RequestMethod.get,
            url: '/',
            query: {'f_search': r'${search}'},
          ),
        ),
        parserId: 'eh-list-parser',
      ),
      config: EndpointConfig.list(
        pagination: _ehNextPage,
        item: 'eh-gallery',
        search: true,
        autocomplete: 'eh-autocomplete',
        filters: _ehHomeFilters,
        filterScript: SelectorScript.javaScript(
          source: r'var a=JSON.parse($arg),r=0,i=0,o=["misc","doujinshi","manga","artistcg","gamecg","imageset","cosplay","asianporn","nonh","western"];for(var s in o)r+=a["b_"+o[s]]?0:1<<i,i+=1;var e=["advsearch=1"];for(var s in 0!=r&&e.push("f_cats="+r),a)-1!=s.indexOf("f")&&a[s]&&e.push(s+"=on");return e.join("&")',
        ),
      ),
    ),
    EndpointRule(
      id: 'eh-popular',
      name: '热门',
      icon: 'flame',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(method: RequestMethod.get, url: '/popular'),
        ),
        parserId: 'eh-list-parser',
      ),
      config: EndpointConfig.list(pagination: _ehNextPage, item: 'eh-gallery'),
    ),
    EndpointRule(
      id: 'eh-watched',
      name: '关注',
      icon: 'eye',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(method: RequestMethod.get, url: '/watched'),
        ),
        parserId: 'eh-list-parser',
      ),
      config: EndpointConfig.list(pagination: _ehNextPage, item: 'eh-gallery'),
    ),
    EndpointRule(
      id: 'eh-favorites',
      name: '收藏',
      icon: 'heart',
      source: EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(
            method: RequestMethod.get,
            url: '/favorites.php',
            query: {'favcat': r'${?favcat}'},
          ),
        ),
        parserId: 'eh-favorites-list-parser',
      ),
      config: EndpointConfig.list(
        pagination: _ehNextPage,
        item: 'eh-gallery',
        subpages: _ehFavoriteSubpages,
      ),
    ),
  ],
);

/// 浅色用 E-Hentai 渐变中心色，深色用 ExHentai 纯色。
const _ehCategoryColor = SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(
    source: r'''
const light = {
  ct2: '#f26f5f',
  ct3: '#fcb417',
  ct4: '#dde500',
  ct5: '#05bf0b',
  cta: '#14e723',
  ct9: '#08d7e2',
  ct6: '#5f5fff',
  ct7: '#9755f5',
  ct8: '#fe93ff',
  ct1: '#9e9e9e',
  ct0: '#000000',
};
const dark = {
  ct0: '#000000',
  ct1: '#777777',
  ct2: '#9E2720',
  ct3: '#DB6C24',
  ct4: '#D38F1D',
  ct5: '#6A936D',
  ct6: '#325CA2',
  ct7: '#6A32A2',
  ct8: '#A23282',
  ct9: '#5FA9CF',
  cta: '#AB9F60',
};
const colors = $isDark() ? dark : light;
const matched = ($self.attr('class') || '').match(/\bct[0-9a]\b/);
return matched ? colors[matched[0]] || '' : ''
''',
  ),
);

/// EhTagTranslation.json 的 translate 表使用完整的 namespace:name 词头。
const _ehCategoryText = SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(
    source: r'''
const click = $self.attr('onclick') || '';
const matched = click.match(/hentai\.org\/([^'"\s]+)/);
if (matched) {
  const hit = $dict.search('translate', 'reclass:' + matched[1], {field: 'key', mode: 'exact', limit: 1})[0];
  if (hit) $setDisplay(hit.display);
}
return $arg.trim();
''',
  ),
);

/// 列表取 title 中的完整词头；画廊详情按可见语言名构造词头。
const _ehLanguageScript = SelectorScript.javaScript(
  source: r'''
const title = ($self.attr('title') || '').trim();
const name = $arg.trim().toLowerCase();
const key = title || (name ? 'language:' + name : '');
const hit = $dict.search('translate', key, {field: 'key', mode: 'exact', limit: 1})[0];
if (hit) $setDisplay(hit.display);
return $arg.trim();
''',
);

/// 列表标签的 title 就是完整词头，显示值不改变可见原文。
const _ehListBadgeText = SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(
    source: r'''
const key = ($self.attr('title') || '').trim();
const hit = $dict.search('translate', key, {field: 'key', mode: 'exact', limit: 1})[0];
if (hit) $setDisplay(hit.display);
return $arg.trim();
''',
  ),
);

/// 画廊标签的完整词头在 /tag/ 路径里，先还原 + 和 URL 编码。
const _ehGalleryBadgeText = SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(
    source: r'''
const link = $self.css('a')[0];
const path = link ? (link.attr('href') || '') : '';
const raw = (path.split('/tag/')[1] || '').split(/[?#]/)[0];
const key = decodeURIComponent(raw.replace(/\+/g, ' '));
const hit = $dict.search('translate', key, {field: 'key', mode: 'exact', limit: 1})[0];
if (hit) $setDisplay(hit.display);
return $arg.trim();
''',
  ),
);

const _ehNextPage = PaginationRule.continuation(target: ContinuationTarget.url);

const _ehHomeFilters = [
  EndpointFilter(
    name: '同人志',
    key: 'b_doujinshi',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '漫画',
    key: 'b_manga',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '游戏CG',
    key: 'b_gamecg',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '图片集',
    key: 'b_imageset',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '画师CG',
    key: 'b_artistcg',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: 'Cosplay',
    key: 'b_cosplay',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '西方',
    key: 'b_western',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '无H',
    key: 'b_nonh',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '杂项',
    key: 'b_misc',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '搜索画廊名称',
    key: 'f_sname',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '搜索画廊标签',
    key: 'f_stags',
    type: EndpointFilterType.boolean,
    defaultValue: 'true',
  ),
  EndpointFilter(
    name: '搜索画廊种子',
    key: 'f_storr',
    type: EndpointFilterType.boolean,
    defaultValue: 'false',
  ),
  EndpointFilter(
    name: '搜索低愿力标签',
    key: 'f_sdt1',
    type: EndpointFilterType.boolean,
    defaultValue: 'false',
  ),
  EndpointFilter(
    name: '搜索画廊描述',
    key: 'f_sdesc',
    type: EndpointFilterType.boolean,
    defaultValue: 'false',
  ),
  EndpointFilter(
    name: '显示删除的画廊',
    key: 'f_sh',
    type: EndpointFilterType.boolean,
    defaultValue: 'false',
  ),
];

const _ehFavoriteAction = ActionRule(
  id: 'eh-favorite',
  title: '收藏',
  icon: 'heart',
  selectedTitle: r'${js:ehFavoriteName??已收藏}',
  selectedIcon: 'heart_fill',
  script: r'''
const match = /^(\d+)\/(\w+)$/.exec($event.idCode || '');
if (!match) return {error: '画廊 ID 无效'};
const url = '/gallerypopups.php';
const params = {gid: match[1], t: match[2], act: 'addfav'};
const choice = $event.choice;
const current = $event.selected ? String($var.get('ehFavoriteIndex')) : null;
if (choice != null && choice === current) return {};

const cookies = $cookieStore.get({expired:false});
const loggedIn = ['ipb_member_id', 'ipb_pass_hash'].every(name =>
  cookies.some(c => c.name === name && c.value.trim() &&
    c.domain.toLowerCase().replace(/^\./, '') === 'e-hentai.org' &&
    (c.path === '/' || c.path === url)));
if (!loggedIn) return {error:'请先登录 E 站'};

if (choice == null) {
  const items = Array.from({length: 10}, (_, i) => {
    const name = $var.get('favourite' + i + '-name', 'extra')?.trim() || ('Favourite ' + i);
    return {value: String(i), title: String(i) === current ? '✓ ' + name : name};
  });
  if ($event.selected) items.push({value:'favdel', title:'取消收藏', destructive:true});
  return {select:{title:'选择收藏夹', items}};
}

const remove = choice === 'favdel';
if (remove ? !$event.selected : !/^[0-9]$/.test(choice)) return {error:'无效的收藏夹'};
let note = '';
if (!remove && $event.selected) {
  const popup = $fetch(url, {params});
  const doc = popup?.status === 200 ? $parseHtml(popup.data) : null;
  note = doc?.css('textarea[name="favnote"], #galpop textarea')[0]?.text();
  if (note == null) return {error:'无法读取原收藏备注，已停止修改'};
}
const body = 'favcat=' + choice + '&favnote=' + encodeURIComponent(note)
  + '&apply=' + (remove ? 'Apply+Changes' : 'Add+to+Favorites') + '&update=1';
const response = $fetch(url, {
  method: 'POST', params,
  headers: {'Content-Type': 'application/x-www-form-urlencoded'},
  data: body
});
if (response?.status === 401 || response?.status === 403) return {error:'收藏请求被拒绝，请检查登录状态'};
if (response?.status !== 200) return {error:'收藏请求失败'};
const result = $parseHtml(response.data);
if (result.css('input[type="password"]').length) return {error:'登录已失效，请重新登录'};
// 弹窗可能先用包含 HTML 的字符串更新父窗口，再关闭自身。
const closed = result.css('script').some(script =>
  /\b(?:window|self)\.close\s*\(/i.test(script.text()));
if (!closed || result.css('form').length) {
  const check = $fetch('/g/' + $event.idCode + '/', {params:{p:0}});
  const doc = check?.status === 200 ? $parseHtml(check.data) : null;
  const style = doc?.css('#fav .i[style]')[0]?.attr('style') || '';
  const offset = /background-position:\s*0(?:px)?\s+-(\d+)px/i.exec(style);
  const confirmed = remove
    ? !style && doc?.css('#favoritelink, #fav a').some(a => /Add to Favorites/i.test(a.text()))
    : offset && Math.floor((Number(offset[1]) - 2) / 19) === Number(choice);
  if (!confirmed) return {error:'已提交收藏请求，请刷新画廊核对结果'};
}
$var.set('ehFavoriteName', remove ? null : $event.choiceTitle, 'default');
$var.set('ehFavoriteIndex', remove ? -1 : Number(choice), 'default');
return {selected: !remove, toast: remove ? '已取消收藏' : '收藏成功'};
''',
);

final _ehFavoriteListExtras = <ExtraSelectorRule>[
  for (var i = 0; i < 10; i++)
    ExtraSelectorRule(
      id: 'favourite$i-name',
      lifetime: VariableLifetime.global,
      selector: SelectorRule(
        queryType: SelectorQueryType.css,
        selector: '.ido .nosel .fp:nth-child(${i + 1}) .i',
        function: SelectorFunctionType.attribute,
        parameter: 'title',
      ),
    ),
];

final _ehFavoriteSubpages = [
  EndpointSubpage(name: '全部'),
  for (var i = 0; i < 10; i++)
    EndpointSubpage(
      name: r'${extra:favourite{}-name??Favourite {}}'.replaceAll(
        '{}',
        i.toString(),
      ),
      key: 'favcat',
      value: i.toString(),
    ),
];
