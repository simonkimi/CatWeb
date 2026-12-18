import type { ListItem } from 'catweb';

// initial 必须显式省略 undefined；它只预渲染，不补齐导航参数。
export function initial(item: ListItem) {
  return {
    ...(item.title === undefined ? {} : { title: item.title }),
    ...(item.cover === undefined ? {} : { cover: item.cover }),
  };
}
