import { defineList, mirrorURL } from 'catweb';
import Album from './album.gallery';
import { listing } from './api';

export default defineList({
  ...listing,
  url: () => mirrorURL('api', '/search'),
  search: true,
  query: ({ cursor, query }) => ({
    main_tag: 0,
    search_query: query.keyword,
    page: cursor,
    o: 'mr',
  }),
  target: Album,
});
