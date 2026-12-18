import { defineList, type Navigation } from 'catweb';
import Gallery from './album.gallery';
import { listing } from './lists';
import { initial } from './navigation';

const favorites = defineList({
  ...listing,
  url: '/favorites.php',
  // 全部 undefined 由请求构造器省略，收藏夹 0 必须保留。
  query: ({ query }) => ({ favcat: query.favcat }),
  target: (item): Navigation<typeof Gallery> => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: initial(item),
  }),
});

// 验证内部 main.pages 仍为可编辑 Map，导入方不可见。
favorites.on('load', () => {
  void favorites.main.pages.get(1);
});

export default favorites;
