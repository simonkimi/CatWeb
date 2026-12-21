import { defineImageTransform, crypto } from 'catweb';
import type { ImageContext } from './chapter';
export const restore = defineImageTransform<ImageContext>(
  'jm.restore',
  ({ width, height, url, context }) => {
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
);
