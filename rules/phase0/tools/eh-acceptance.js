// Acceptance-only instrumentation of real EH setup and parsing.
const sdk = globalThis.__catweb;
export function defineList(config) {
  const page = sdk.defineList(config);
  if (config.url === '/favorites.php')
    config.actions = [
      {
        title: '收藏首项',
        run() {
          page.main.pages.get(1)[0].favorite = true;
        },
      },
    ];
  return page;
}
export function defineGallery(config) {
  const parse = config.parse;
  config.parse = async (...args) => {
    const result = await parse(...args);
    delete result.page.comments;
    return result;
  };
  let ready;
  const received = new Promise((resolve) => {
    ready = resolve;
  });
  const gallery = sdk.defineGallery(config);
  config.actions.unshift({
    title: '合批测试',
    async run() {
      gallery.page.title = '星河 · 同步修改';
      gallery.page.cover = { url: 'https://fixture.invalid/img/105.png' };
      await received;
      throw Error('PHASE2_AFTER_COMMENTS');
    },
  });
  gallery.source({
    name: 'comments',
    url: '/prototype/comments/{id}',
    parse(doc) {
      const comments = doc.querySelectorAll('.c1').map((n) => ({
        username: n.querySelector('.c3 a')?.textContent ?? '',
        content: n.querySelector('.c6')?.textContent ?? '',
      }));
      ready();
      return { page: { comments } };
    },
  });
  return gallery;
}
export const http = {
  ...sdk.http,
  configure(config) {
    sdk.http.configure({
      ...config,
      baseURL: 'https://fixture.invalid/',
      beforeRequest: undefined,
    });
  },
};
