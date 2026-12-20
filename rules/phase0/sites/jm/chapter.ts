import { cdn } from './mirrors';
import { type ListItem } from 'catweb';

export interface Chapter {
  id: number;
  name: string;
  images: string[];
}

export interface ImageContext {
  chapterId: number;
  scrambleId: number;
  filename: string;
}

export function chapterItems(
  chapter: Chapter,
  id: string,
  scrambleId: number,
): { items: ListItem<ImageContext>[] } {
  return {
    items: chapter.images.map((file, index) => ({
      id: String(index),
      title: chapter.name,
      image: {
        url: cdn.url(
          `/media/photos/${encodeURIComponent(id)}/${encodeURIComponent(file)}`,
        ),
      },
      context: {
        chapterId: Number(id),
        scrambleId,
        filename: file.split(/[?#]/)[0]!.replace(/\.[^.]*$/, ''),
      },
    })),
  };
}
