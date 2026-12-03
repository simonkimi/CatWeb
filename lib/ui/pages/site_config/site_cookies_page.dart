import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class SiteCookiesPage extends StatefulWidget {
  const SiteCookiesPage({super.key, required this.site});

  final WebTableData site;

  @override
  State<SiteCookiesPage> createState() => _SiteCookiesPageState();
}

class _SiteCookiesPageState extends State<SiteCookiesPage> {
  late final CookieJarStorage _storage = CookieJarStorage(
    widget.site.uuid,
    context.read<DbService>().cookieJarDao,
  );
  late final Stream<List<SavedSiteCookie>> _cookies = _storage.watchCookies();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Cookies'),
        previousPageTitle: '站点详情',
        transitionBetweenRoutes: false,
      ),
      child: StreamBuilder<List<SavedSiteCookie>>(
        stream: _cookies,
        builder: (context, snapshot) {
          final cookies = snapshot.data ?? const <SavedSiteCookie>[];
          return ListView.builder(
            itemCount: cookies.isEmpty ? 1 : cookies.length,
            itemBuilder: (context, index) {
              if (cookies.isEmpty) return _buildStatus(snapshot);
              final cookie = cookies[index];
              final domain = cookie.hostOnly
                  ? cookie.domain
                  : '.${cookie.domain}';
              return CupertinoListTile.notched(
                title: Text(cookie.name),
                subtitle: Text('$domain${cookie.path}'),
                additionalInfo: const Text('••••••'),
                trailing: const CupertinoListTileChevron(),
                onTap: () => showCupertinoConfirmDialog(
                  context: context,
                  title: cookie.name,
                  content: cookie.value,
                  showCancel: false,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatus(AsyncSnapshot<List<SavedSiteCookie>> snapshot) {
    return CupertinoListSection.insetGrouped(
      hasLeading: false,
      children: [
        if (snapshot.hasError)
          const CupertinoListTile(title: Text('无法读取已保存的 Cookie'))
        else if (!snapshot.hasData)
          const CupertinoListTile(
            title: Text('正在读取 Cookie'),
            trailing: CupertinoActivityIndicator(),
          )
        else
          const CupertinoListTile(title: Text('没有已保存的 Cookie')),
      ],
    );
  }
}
