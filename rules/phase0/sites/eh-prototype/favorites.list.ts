import { defineList, type Navigation, type Document } from 'catweb';
import Gallery from './album.gallery';
import { parseItems } from '../eh/parser';
import { initial } from '../eh/navigation';

export default defineList({
  url: '/favorites.php',
  pagination: { type: 'nextUrl' },
  query: ({ query }) => ({ favcat: query.favcat }),
  parse(doc: Document) {
    const { items, pagination, categories } = parseItems(doc);
    const tabs = doc.querySelector('.ido .nosel .fp .i')
      ? categories
      : undefined;
    return {
      items,
      ...(pagination && { pagination }),
      ...(tabs && { categories: tabs }),
    };
  },
  target: (item): Navigation<typeof Gallery> => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: initial(item),
  }),
});
