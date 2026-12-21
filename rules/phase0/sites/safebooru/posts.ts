import type {
  XMLDocument,
  Image,
  ListItem,
  ListResult,
  Provider,
} from 'catweb';

export type Post = ListItem<{ tags: string }>;

export function parsePosts(doc: XMLDocument): ListResult<Post> {
  const count = doc.xpathNumber('/posts/@count');
  return {
    items: doc.querySelectorAll('post').map((post) => {
      const image = (url: string, w: string, h: string): Image => ({
        url: post.url(url) ?? '',
        width:
          Number(post.getAttribute(w)) || Number(post.getAttribute('width')),
        height:
          Number(post.getAttribute(h)) || Number(post.getAttribute('height')),
      });
      const id = post.getAttribute('id') ?? '';
      return {
        id,
        title: `#${id}`,
        cover: image('preview_url', 'width', 'height'),
        image: image('sample_url', 'sample_width', 'sample_height'),
        rawImage: image('file_url', 'width', 'height'),
        source: post.getAttribute('source') ?? '',
        context: { tags: post.getAttribute('tags') ?? '' },
      };
    }),
    // 未知总数省略字段，明确的 0 仍然保留。
    pagination: {
      pageSize: 50,
      ...(count === undefined ? {} : { totalCount: count }),
    },
  };
}

export const posts: Provider<
  XMLDocument,
  import('catweb').Result<ListResult<Post>>
> = {
  url: '/index.php',
  format: 'xml',
  pagination: { type: 'fixed', start: 0, step: 1, pageSize: 50 },
  query: ({ cursor, query }) => ({
    page: 'dapi',
    s: 'post',
    q: 'index',
    limit: 50,
    pid: cursor,
    tags: query.keyword,
  }),
  parse: (doc) => ({ page: parsePosts(doc) }),
};
