import { api } from './mirrors';
import { defineReader, http, crypto, type ListItem } from 'catweb';
import { chapterItems, type Chapter, type ImageContext } from './chapter';

export type { ImageContext } from './chapter';

const reader = defineReader({
  list: {
    url: () => api.url('/chapter'),
    format: 'json',
    query: ({ params }) => ({ id: params.id }),
    // 章节和模板共同提供 context；只在本 Reader 内组装，不从画廊搬运原始响应。
    async load({
      params,
    }): Promise<{ page: { items: ListItem<ImageContext>[] } }> {
      const [chapter, template] = await Promise.all([
        http.request<Chapter>({
          format: 'json',
          url: api.url('/chapter'),
          query: { id: params.id },
        }),
        http.request<string>({
          format: 'text',
          url: api.url('/chapter_view_template'),
          query: {
            id: params.id,
            mode: 'vertical',
            page: 0,
            app_img_shunt: '1',
            express: 'off',
          },
        }),
      ]);
      const scrambleId = Number(
        /\bvar\s+scramble_id\s*=\s*([0-9]+)/.exec(template)?.[1] ?? 220980,
      );
      return { page: chapterItems(chapter, params.id, scrambleId) };
    },
    parse: (res: Chapter, { params }) => ({
      page: chapterItems(res, params.id, 220980),
    }),
  },
  transform({ width, height, url, context }) {
    const { chapterId, scrambleId, filename } = context;
    if (
      !Number.isSafeInteger(chapterId) ||
      chapterId <= 0 ||
      !Number.isSafeInteger(scrambleId) ||
      !filename
    )
      throw new Error('缺少章节图片参数');
    if (chapterId < scrambleId || /\.gif(?:[?#]|$)/i.test(url)) return null;
    let count = 10;
    if (chapterId >= 268850) {
      const mod = chapterId < 421926 ? 10 : 8,
        hash = crypto.md5(String(chapterId) + filename);
      count = (hash.charCodeAt(hash.length - 1) % mod) * 2 + 2;
    }
    const size = Math.floor(height / count),
      remainder = height % count;
    if (!size) return null;
    let dy = 0;
    return Array.from({ length: count }, (_, i) => {
      const h = size + (i === 0 ? remainder : 0),
        block = {
          sx: 0,
          sy: height - size * (i + 1) - remainder,
          width,
          height: h,
          dx: 0,
          dy,
        };
      dy += h;
      return block;
    });
  },
});

reader.on('load', () => {
  /* 宿主管理首次加载，阶段 0 仅检查事件签名。 */
});

export default reader;
