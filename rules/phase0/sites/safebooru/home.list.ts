import { defineList } from 'catweb';
import Reader from './posts.reader';
import { posts } from './posts';

export default defineList({
  ...posts,
  search: true,
  layout: 'waterfall',
  target: { page: Reader, passPages: true },
});
