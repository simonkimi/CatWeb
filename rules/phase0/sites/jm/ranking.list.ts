import { defineList } from 'catweb';
import Album from './album.gallery';
import { listing } from './api';

export default defineList({
  ...listing,
  query: ({ cursor, query }) => ({
    page: cursor,
    order: '',
    c: '0',
    o: query.o ?? 'mv_t',
  }),
  categoryKey: 'o',
  categories: [
    { title: '日榜', value: 'mv_t' },
    { title: '周榜', value: 'mv_w' },
    { title: '月榜', value: 'mv_m' },
  ],
  target: Album,
});
