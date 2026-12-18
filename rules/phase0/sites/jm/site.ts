import { defineMeta, defineSite, mirrorURL } from 'catweb';
import Category from './category.list';
import Ranking from './ranking.list';
import Search from './search.list';
import { beforeRequest, afterResponse } from './api';

export const meta = defineMeta({
  namespace: 'https://github.com/simonkimi',
  id: 'jmcomic',
  name: '禁漫天堂',
  version: '1.4.0',
  api: 1,
  author: 'simonkimi',
  description: '禁漫天堂',
  supportURL: 'https://github.com/simonkimi/catweb/issues',
  icon: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABxElEQVR42pWTzysEYRjHR5ucpD1IzfAHrJQThdau/WHbFQfLheLkwIWLmdUqyUHa7MVuctDm5LQhBwcHoU1RJLWTtCE5qJnkMKRJj++L0Zj9gcOnZ9959vk+P9734YiorBCqJLhUiR9WJKFKkfh+nB8Vkfdb/8cVCS5XROFBlWp12F2ct8EcsP9JgIHM3QhYRhX7sFcgDSZBXUkBlkUVhVXYF0BWIPzEhFCZLU8APdrhPC8UWICZfAGJX1TyM9KB2ErSgJcig146irQavlfg4Ew9l6sif2vNdBxpoXank4KhEPWGw+T3eeh0qtkQn+dMvVejBc0qsDDURkuJBGmaRrquUzwep+SI2/Affgg878k2DMUOxXuQMQskR1zk8/tJlmXKZrPU4fFQauxb4JpDYNC4e0w/iipm8fvNEMhFG6mn00Uut5sCgQD1dXnpJtpgtHDJ4Z5zOLDST1ggPq7A6uYq7qL1tDHupM0JJ91PO8wtbkFAaAI74A4kMci0Uvr6mHgKla7BtnFf5VcgaB3W9o93EPvxDtizhciFtfwiZIy9MAvUYB5nvwSyWcVAZcFdYA6IjMJuABlgI4Wc+rmRU9ZFYrwDl3lyy/X+sfYAAAAASUVORK5CYII=',
  connect: [
    'www.cdnutc.club',
    'www.cdnutc.cc',
    'www.cdngwc.net',
    'www.cdngwc.club',
    'www.cdnutc.me',
    'cdn-msp.jmdanjonproxy.vip',
    'cdn-msp2.jmdanjonproxy.vip',
    'cdn-msp.jmdanjonproxy.xyz',
    'cdn-msp12.jmdanjonproxy.xyz',
    'cdn-msp.jmapiproxy3.cc',
    'cdn-msp2.jmapiproxy3.cc',
    'cdn-msp.jmapiproxy1.cc',
    'cdn-msp.jmapiproxy2.cc',
  ],
  grant: ['cookies'],
});

export default defineSite({
  meta,
  entries: [
    { title: '分类', page: Category },
    { title: '热门', page: Ranking },
    { title: '搜索', page: Search },
  ],
  http: {
    baseURL: 'https://www.cdnutc.club/',
    headers: { 'User-Agent': '' },
    imageHeaders: {
      'X-Requested-With': 'com.JMComic3.app',
      Referer: mirrorURL('api', '/'),
      Accept: 'image/webp,image/png,image/jpeg,image/gif',
    },
    cookies: [
      {
        domain: 'cdnutc.club',
        value: 'ipcountry=CN',
      },
      {
        domain: 'cdnutc.cc',
        value: 'ipcountry=CN',
      },
      {
        domain: 'cdngwc.net',
        value: 'ipcountry=CN',
      },
      {
        domain: 'cdngwc.club',
        value: 'ipcountry=CN',
      },
      {
        domain: 'cdnutc.me',
        value: 'ipcountry=CN',
      },
    ],
    mirrors: {
      api: [
        'https://www.cdnutc.club',
        'https://www.cdnutc.cc',
        'https://www.cdngwc.net',
        'https://www.cdngwc.club',
        'https://www.cdnutc.me',
      ],
      cdn: [
        'https://cdn-msp.jmdanjonproxy.vip',
        'https://cdn-msp2.jmdanjonproxy.vip',
        'https://cdn-msp.jmdanjonproxy.xyz',
        'https://cdn-msp12.jmdanjonproxy.xyz',
        'https://cdn-msp.jmapiproxy3.cc',
        'https://cdn-msp2.jmapiproxy3.cc',
        'https://cdn-msp.jmapiproxy1.cc',
        'https://cdn-msp.jmapiproxy2.cc',
      ],
    },
    beforeRequest,
    afterResponse,
  },
});
