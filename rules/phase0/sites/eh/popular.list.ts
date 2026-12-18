import { defineList, type Navigation } from 'catweb';
import Gallery from './album.gallery';
import { listing } from './lists';
import { initial } from './navigation';

export default defineList({
  ...listing,
  url: '/popular',
  target: (item): Navigation<typeof Gallery> => ({
    page: Gallery,
    params: { id: item.id, token: item.context.token },
    initial: initial(item),
  }),
});
