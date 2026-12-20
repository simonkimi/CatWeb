import { defineMeta, defineSite, http } from 'catweb';
import Favorites from './favorites.list';
export const meta = defineMeta({
  namespace: 'https://fixture.invalid',
  id: 'eh-prototype',
  name: 'EH 收藏实验',
  version: '1.0.0',
  api: 1,
  connect: ['fixture.invalid'],
});
http.configure({ baseURL: 'https://fixture.invalid/' });
export default defineSite({
  meta,
  entries: [{ title: '收藏', page: Favorites }],
});
