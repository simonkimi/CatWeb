import { defineList, type Navigation } from 'catweb';
import Gallery from './album.gallery';
import { listing, homeQuery, suggest, filterNames } from './lists';
import { initial } from './navigation';

export default defineList({
  ...listing,
  search: true,
  suggest,
  query: ({ query }) => homeQuery(query),
  filters: Object.fromEntries(
    filterNames.map((key) => [
      `b_${key}`,
      { title: key, type: 'switch' as const, default: true },
    ]),
  ),
  target: (item): Navigation<typeof Gallery> => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: initial(item),
  }),
});
