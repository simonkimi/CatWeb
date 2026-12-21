import {
  dict,
  type Document,
  type Element,
  type Image,
  type ListItem,
  type ListResult,
  type GalleryData,
  type Badge,
} from 'catweb';
import { settings } from './settings.generated';

export interface GalleryParams {
  id: string;
  token: string;
}

export type GalleryItem = ListItem<{ token: string }> & {
  context: { token: string };
};

export type Preview = ListItem<{ url: string }> & { context: { url: string } };

const thumbnails =
  "//*[@id='gdt']/a | //*[@id='gdt']//*[contains(concat(' ', normalize-space(@class), ' '), ' gdtm ') or contains(concat(' ', normalize-space(@class), ' '), ' gdtl ')]";

const text = (doc: Document | Element, selector: string) =>
  doc.querySelector(selector)?.textContent.trim() ?? '';

const attribute = (node: Element | null, name: string) =>
  node?.getAttribute(name) ?? '';

const number = (value: string) => Number(/\d+(?:\.\d+)?/.exec(value)?.[0] ?? 0);

type Translations = Map<string, string | null>;
async function translations(
  doc: Document,
  gallery: boolean,
): Promise<Translations> {
  if (!settings.translateTags) return new Map();
  const keys = [
    ...new Set([
      ...doc.querySelectorAll('.gt, .gtl').map((n) => badgeKey(n, gallery)),
      ...doc.querySelectorAll('.cn,.cs').map(categoryKey),
    ]),
  ];
  if (!keys.length) return new Map();
  const values = await dict.getMany('translate', keys);
  return new Map(keys.map((k, i) => [k, values[i] ?? null]));
}
function translated(raw: string, key: string, table: Translations): Badge {
  const display = table.get(key);
  return { text: raw.trim(), ...(display ? { display } : {}) };
}

const light: Record<string, string> = {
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

const dark: Record<string, string> = {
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

function categoryKey(node: Element) {
  const key =
    /hentai\.org\/([^'"\s]+)/.exec(attribute(node, 'onclick'))?.[1] ?? '';
  return `reclass:${key}`;
}
function category(node: Element, table: Translations): Badge {
  const cls = /\bct[0-9a]\b/.exec(attribute(node, 'class'))?.[0] ?? '';
  return {
    ...translated(node.textContent, categoryKey(node), table),
    color: light[cls] ?? '',
    darkColor: dark[cls] ?? '',
  };
}

function badgeKey(node: Element, gallery: boolean) {
  const path = node.querySelector('a')?.getAttribute('href') ?? '';
  const raw = (path.split('/tag/')[1] ?? '').split(/[?#]/)[0] ?? '';
  return gallery
    ? decodeURIComponent(raw.replace(/\+/g, ' '))
    : attribute(node, 'title');
}
function badge(node: Element, gallery: boolean, table: Translations): Badge {
  return {
    ...translated(node.textContent, badgeKey(node, gallery), table),
    category: gallery
      ? node
          .xpathString("ancestor::tr[1]/td[contains(@class,'tc')][1]")
          .replace(/:\s*$/, '')
          .trim()
      : '',
  };
}

function rating(node: Element | null): number {
  const m = /background-position:\s*-?(\d+)px\s+-?(\d+)px/.exec(
    attribute(node, 'style'),
  );
  return m ? 5 - Number(m[1]) / 16 - (Number(m[2]) - 1) / 40 : 0;
}

function check(doc: Document) {
  if (doc.xpathBoolean('//*[contains(text(), "IP address has")]'))
    throw new Error('EH IP 访问限制');
}

export function favoriteCategories(doc: Document) {
  return [
    { title: '全部' },
    ...Array.from({ length: 10 }, (_, i) => ({
      title:
        doc
          .querySelector(`.ido .nosel .fp:nth-child(${i + 1}) .i`)
          ?.getAttribute('title')
          ?.trim() || `Favourite ${i}`,
      value: i,
    })),
  ];
}

export async function parseItems(
  doc: Document,
): Promise<ListResult<GalleryItem>> {
  const table = await translations(doc, false);
  check(doc);
  const items = doc
    .xpathAll("//div[@class='gl1t'] | //*[starts-with(@class, 'gl2')]/..")
    .flatMap((row) => {
      if (row.nodeType !== 1) return [];
      const link = row.querySelector('.glname a, .gl1e a, .gl3t a');
      const match = /\/g\/(\d+)\/(\w+)/.exec(link?.getAttribute('href') ?? '');
      if (!match) return [];
      const img = row.querySelector(
        '.gl2c img,.glthumb img,.gl1e img,.gl3t img',
      );
      const style = attribute(img, 'style');
      return [
        {
          id: match[1]!,
          context: { token: match[2]! },
          title: text(row, '.glink'),
          subtitle: text(row, '.gl5m a, .gl4c a, .gl3e a'),
          language: text(row, '.gt[title^=language]'),
          imageCount: number(
            row.xpathString(
              ".//div[@class='glthumb']/*[2]/*[2]|.//div[@class='gl3e']/*[5]|.//div[@class='gl5t']/*[2]/*[2]",
            ),
          ),
          rating: rating(row.querySelector('.ir')),
          uploadTime: text(row, '[id^=posted_], .glnew'),
          cover: {
            url: img?.url('data-src') || img?.url('src') || '',
            width: number(/width:\s*([\d.]+)/.exec(style)?.[1] ?? ''),
            height: number(/height:\s*([\d.]+)/.exec(style)?.[1] ?? ''),
          },
          badges: row
            .querySelectorAll('.gt, .gtl')
            .map((n) => badge(n, false, table)),
          tags: row
            .querySelectorAll('.glcat .cn, .glcat .cs, .gl3e > .cn, .gl5t .cs')
            .map((n) => category(n, table)),
        },
      ];
    });
  return {
    items,
    pagination: { nextUrl: doc.querySelector('#unext')?.url('href') ?? null },
    categories: favoriteCategories(doc),
  };
}

export function parsePreviews(doc: Document): ListResult<Preview> {
  check(doc);
  const items = doc.xpathAll(thumbnails).flatMap((node) => {
    if (node.nodeType !== 1) return [];
    const link = node.getAttribute('href') ? node : node.querySelector('a');
    const url = link?.url('href') ?? '',
      id = /\/s\/(.+)/.exec(url)?.[1] ?? url;
    const raw = node.xpathString(
      '(.//img/@data-src | .//img[not(@data-src)]/@src | .//div[contains(@style,"url(")]/@style)[1]',
    );
    const cover: Image = {
      url: /url\(\s*['"]?([^'")]+)['"]?\s*\)/.exec(raw)?.[1] ?? raw,
    };
    const dimension = (axis: 'width' | 'height') =>
      number(
        node
          .xpathString(
            `(.//img/@${axis} | .//img/@style | .//div[contains(@style,"url(")]/@style)[1]`,
          )
          .match(new RegExp(`${axis}:\\s*([\\d.]+)px`))?.[1] ??
          node.xpathString(`.//img/@${axis}`),
      );
    const width = dimension('width'),
      height = dimension('height');
    cover.width = width;
    cover.height = height;
    const style = node.xpathString('.//div[contains(@style,"url(")]/@style');
    const offset =
      /(?:\)|background-position:)\s*(-?\d+(?:\.\d+)?)px\s+(-?\d+(?:\.\d+)?)(?:px)?/.exec(
        style,
      );
    if (offset)
      cover.crop = {
        x: -Number(offset[1]),
        y: -Number(offset[2]),
        width,
        height,
      };
    return [{ id, cover, context: { url } }];
  });
  return {
    items,
    pagination: {
      pageSize: items.length,
      totalPages:
        doc.xpathNumber(
          "((//table[contains(@class,'ptt')])[1]//a[number(normalize-space(.))=number(normalize-space(.))])[last()]",
        ) ?? 1,
      nextUrl:
        doc.xpathString(
          "(//table[contains(@class,'ptt')])[1]//td[last()]/a/@href",
        ) || null,
    },
  };
}

export async function parseGallery(
  doc: Document,
): Promise<{ page: GalleryData }> {
  const table = await translations(doc, true);
  check(doc);
  const style = attribute(doc.querySelector('#fav > .i[style]'), 'style');
  const offset = /background-position:\s*0(?:px)?\s+-(\d+)px/i.exec(style);
  const favoriteIndex = offset ? Math.floor((Number(offset[1]) - 2) / 19) : -1;
  const coverStyle = attribute(
    doc.querySelector('#gd1 div, #gd1 > div'),
    'style',
  );
  return {
    page: {
      title: doc.xpathString('//h1[@id="gj"]/text() | //h1[@id="gn"]/text()'),
      subtitle: text(doc, '#gdn a'),
      uploadTime: text(doc, '#gdd tr:nth-child(1)>.gdt2'),
      language: text(doc, '#gdd tr:nth-child(4)>.gdt2').split(/\s+/)[0] ?? '',
      imageCount: number(text(doc, '#gdd tr:nth-child(6)>.gdt2')),
      rating: number(
        /average_rating\s*=\s*([\d.]+)/.exec(
          doc.xpathString("//script[contains(.,'average_rating')]"),
        )?.[1] ?? '',
      ),
      cover: {
        url: /url\(\s*['"]?([^'")]+)['"]?\s*\)/.exec(coverStyle)?.[1] ?? '',
      },
      description: doc.xpathString(
        '//a[@name="ulcomment"]/ancestor::div[@class="c1"]//div[@id="comment_0"]',
      ),
      tags: doc.querySelectorAll('#gdc .cs').map((n) => category(n, table)),
      badges: doc
        .querySelectorAll('#taglist .gt, #taglist .gtl')
        .map((n) => badge(n, true, table)),
      comments: doc.querySelectorAll('#cdiv .c1').map((n) => ({
        username: text(n, '.c3 a'),
        content: text(n, '.c6'),
        time: /Posted on (.+?) by:/.exec(text(n, '.c3'))?.[1] ?? '',
        score: number(text(n, '.c5 span')),
        avatar:
          n.querySelector('.c3 img, img.avatar')?.url('data-src') ||
          n.querySelector('.c3 img, img.avatar')?.url('src') ||
          '',
      })),
      previews: parsePreviews(doc).items,
      favorite: favoriteIndex >= 0 && favoriteIndex < 10,
      favoriteIndex,
      favoriteName:
        favoriteCategories(doc)[favoriteIndex + 1]?.title ||
        text(doc, '#favoritelink'),
    },
  };
}

export function parseImage(doc: Document): Partial<ListItem> {
  return {
    image: { url: doc.querySelector('#i3 img')?.url('src') ?? '' },
    ...(doc.querySelector('#i7 a')?.url('href')
      ? { rawImage: { url: doc.querySelector('#i7 a')!.url('href')! } }
      : {}),
  };
}

export function tokenOf(item: ListItem): string {
  if (
    item.context &&
    'token' in item.context &&
    typeof item.context.token === 'string'
  )
    return item.context.token;
  throw new Error('条目缺少 EH token');
}
