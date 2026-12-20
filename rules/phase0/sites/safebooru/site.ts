import { defineMeta, defineSite, http } from 'catweb';
import Home from './home.list';

export const meta = defineMeta({
  namespace: 'https://github.com/simonkimi',
  id: 'safebooru',
  name: 'Safebooru',
  version: '1.0.0',
  api: 1,
  description: 'Safebooru 图片瀑布流',
  icon: 'https://safebooru.org/favicon.ico',
  connect: ['safebooru.org', '*.safebooru.org'],
});

http.configure({ baseURL: 'https://safebooru.org/' });
export default defineSite({
  meta,
  entries: [{ title: '图片', page: Home }],
});
