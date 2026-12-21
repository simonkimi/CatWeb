import { cookies, http, ui, type Document, type GalleryData } from 'catweb';
import { favoriteCategories, type GalleryParams } from './parser';

export async function changeFavorite(
  params: GalleryParams,
  page: GalleryData,
): Promise<void> {
  if (!/^\d+$/.test(params.id) || !/^\w+$/.test(params.token))
    throw new Error('画廊 ID 无效');
  if (
    !(await cookies.has(
      ['ipb_member_id', 'ipb_pass_hash'],
      'https://e-hentai.org/',
    ))
  )
    throw new Error('请先登录 E 站');
  const query = { gid: params.id, t: params.token, act: 'addfav' };
  const popup = await http.request<Document>({
    format: 'html',
    url: '/gallerypopups.php',
    query,
  });
  const current = page.favorite ? String(page.favoriteIndex) : null;
  const categories = favoriteCategories(popup)
    .slice(1)
    .map((c, i) => ({
      title: String(i) === current ? `✓ ${c.title}` : c.title,
      value: String(i),
    }));
  if (page.favorite) categories.push({ title: '取消收藏', value: 'favdel' });
  const choice = await ui.select({
    title: '选择收藏夹',
    options: categories.map(({ title, value }) => ({ label: title, value })),
  });
  if (choice === null || choice === current) return;
  const remove = choice === 'favdel';
  if (remove ? !page.favorite : !/^[0-9]$/.test(choice))
    throw new Error('无效的收藏夹');
  let note = '';
  if (!remove && page.favorite) {
    const textarea = popup.querySelector(
      'textarea[name="favnote"], #galpop textarea',
    );
    if (!textarea) throw new Error('无法读取原收藏备注，已停止修改');
    note = textarea.textContent;
  }
  const body = `favcat=${choice}&favnote=${encodeURIComponent(note)}&apply=${remove ? 'Apply+Changes' : 'Add+to+Favorites'}&update=1`;
  const result = await http.request<Document>({
    format: 'html',
    url: '/gallerypopups.php',
    method: 'POST',
    query,
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });
  if (result.querySelector('input[type="password"]'))
    throw new Error('登录已失效，请重新登录');
  const closed = result
    .querySelectorAll('script')
    .some((s) => /\b(?:window|self)\.close\s*\(/i.test(s.textContent));
  if (!closed || result.querySelector('form')) {
    const check = await http.request<Document>({
      format: 'html',
      url: `/g/${params.id}/${params.token}/`,
      query: { p: 0 },
    });
    const style =
      check.querySelector('#fav .i[style]')?.getAttribute('style') ?? '';
    const offset = /background-position:\s*0(?:px)?\s+-(\d+)px/i.exec(style);
    const confirmed = remove
      ? !style &&
        check
          .querySelectorAll('#favoritelink, #fav a')
          .some((a) => /Add to Favorites/i.test(a.textContent))
      : offset && Math.floor((Number(offset[1]) - 2) / 19) === Number(choice);
    if (!confirmed) throw new Error('已提交收藏请求，请刷新画廊核对结果');
  }
  page.favorite = !remove;
  page.favoriteIndex = remove ? -1 : Number(choice);
  page.favoriteName = remove
    ? ''
    : (categories[Number(choice)]?.title.replace(/^✓ /, '') ?? '');
  ui.toast(remove ? '已取消收藏' : '收藏成功');
}
