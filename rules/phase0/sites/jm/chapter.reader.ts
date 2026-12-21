import { restore } from './transform';
import { api } from './mirrors';
import { defineReader, http, type ListItem } from 'catweb';
import { chapterItems, type Chapter, type ImageContext } from './chapter';

export type { ImageContext } from './chapter';

const reader = defineReader<Chapter, ListItem<ImageContext>>({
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
  transform: restore,
});

reader.on('load', () => {
  /* 宿主管理首次加载，阶段 0 仅检查事件签名。 */
});

export default reader;
