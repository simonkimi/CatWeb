import { cookies } from 'catweb';
import { defineMeta, defineSite, http, loggedIn } from 'catweb';
import Favorites from './favorites.list';
import Home from './home.list';
import Popular from './popular.list';
import Watched from './watched.list';

export const meta = defineMeta({
  namespace: 'https://github.com/simonkimi',
  id: 'eh',
  name: 'E-Hentai',
  version: '1.1.3',
  api: 1,
  author: 'simonkimi',
  description: 'E-Hentai 调试模板',
  supportURL: 'https://github.com/simonkimi/catweb/issues',
  icon: 'https://e-hentai.org/favicon.ico',
  connect: [
    'e-hentai.org',
    'api.e-hentai.org',
    '*.hath.network',
    '*.ehgt.org',
    '*.exhentai.org',
  ],
  grant: ['cookies'],
});

http.configure({
  baseURL: 'https://e-hentai.org/',
  async beforeRequest(req) {
    await cookies.set('nw', '1', 'https://e-hentai.org/');
    return req;
  },
});
export default defineSite({
  meta,
  settings: {
    translateTags: { type: 'switch', title: '翻译标签', default: true },
    language: {
      type: 'select',
      title: '首选语言',
      default: 'chinese',
      options: [
        { title: '中文', value: 'chinese' },
        { title: '日文', value: 'japanese' },
      ],
    },
  },
  login: { cookies: ['ipb_member_id', 'ipb_pass_hash'] },
  search: Home,
  entries: [
    { title: '收藏', page: Favorites, visible: loggedIn },
    { title: '主页', page: Home },
    { title: '热门', page: Popular },
    { title: '关注', page: Watched, visible: loggedIn },
  ],
});
