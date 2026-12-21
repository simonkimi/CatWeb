import { api } from './mirrors';
import { defineGallery, type Comment } from 'catweb';
import Reader from './chapter.reader';
import { cover, type AlbumRow } from './api';

interface Album extends AlbumRow {
  description?: string;
  addtime?: number;
  total_photos?: number;
  tags?: string[];
  series?: { id: number; name: string }[];
}

const gallery = defineGallery({
  url: () => api.url('/album'),
  format: 'json',
  query: ({ params }) => ({ id: params.id }),
  parse: (res: Album) => ({
    page: {
      title: res.name,
      subtitle: Array.isArray(res.author)
        ? res.author.filter(Boolean).join(', ')
        : (res.author ?? ''),
      description: res.description ?? '',
      uploadTime: res.addtime
        ? new Date(res.addtime * 1000).toISOString().slice(0, 10)
        : '',
      imageCount: Number(res.total_photos ?? 0),
      cover: cover(String(res.id)),
      badges: (res.tags ?? []).map((text) => ({ text })),
      // 新设计单本直读，不再为无章节专辑伪造一个章节。
      chapters: (res.series ?? []).map((s) => ({
        id: String(s.id),
        title: s.name,
      })),
    },
  }),
  target: { read: Reader, chapter: Reader },
});

gallery.source({
  url: () => api.url('/forum'),
  format: 'json',
  query: ({ params }) => ({ mode: 'all', page: 1, aid: params.id }),
  parse: (res: {
    list?: {
      nickname?: string;
      username?: string;
      content: string;
      addtime: string;
      likes?: number;
    }[];
  }) => ({
    page: {
      comments: (res.list ?? []).map((row) => ({
        username: row.nickname || row.username || '',
        content: row.content
          .replace(/<br\s*\/?\s*>/gi, '\n')
          .replace(/<[^>]*>/g, '')
          .replace(/&lt;/g, '<')
          .replace(/&gt;/g, '>')
          .replace(/&amp;/g, '&'),
        time: row.addtime,
        score: row.likes ?? 0,
      })) as Comment[],
    },
  }),
});

export default gallery;
