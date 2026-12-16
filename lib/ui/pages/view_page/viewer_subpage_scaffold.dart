import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/view_page/list/viewer_list.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/pages/view_page/viewer_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'gallery/viewer_gallery.dart';
import 'page_actions.dart';

class ViewerPage extends StatelessWidget {
  const ViewerPage({
    super.key,
    required this.endpoint,
    required this.website,
    this.seed,
    this.requestContext,
    this.pushed = false,
  });

  final bool pushed;
  final ListParserResultItem? seed;
  final EndpointRule endpoint;
  final SiteRenderConfigModel website;
  final RequestContext? requestContext;

  @override
  Widget build(BuildContext context) {
    final pageContext = requestContext ?? RequestContext();
    return MultiProvider(
      providers: [
        Provider(create: (_) => ActionMemory()),
        Provider(
          create: (_) =>
              PageConfigProvider(endpoint: endpoint, context: pageContext),
        ),
        Provider(
          create: (_) => ViewerConfigProvider(website: website, pushed: pushed),
        ),
      ],
      child: _buildFragment(pageContext),
    );
  }

  Widget _buildFragment(RequestContext context) {
    return switch (endpoint.kind) {
      EndpointKind.list => const ViewerListFragment(),
      EndpointKind.gallery => ViewerGalleryFragment(
        endpoint: endpoint,
        website: website,
        requestContext: context,
        seed: seed,
      ),
      EndpointKind.reader => const _UnsupportedEndpoint(
        message: '阅读端点缺少图片列表上下文',
      ),
      EndpointKind.autocomplete => const _UnsupportedEndpoint(
        message: '自动补全端点不能作为页面打开',
      ),
    };
  }
}

class _UnsupportedEndpoint extends StatelessWidget {
  const _UnsupportedEndpoint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    navigationBar: CupertinoNavigationBar(
      leading: CupertinoBackLeading(
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ),
    child: Center(child: Text(message)),
  );
}
