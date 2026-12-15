import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_selection.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class SiteSettingsSection extends StatefulWidget {
  const SiteSettingsSection({super.key, required this.site});

  final WebTableData site;

  @override
  State<SiteSettingsSection> createState() => _SiteSettingsSectionState();
}

class _SiteSettingsSectionState extends State<SiteSettingsSection> {
  static const _followGlobal = '跟随全局';
  static const _enabled = '开启';

  late final ValueNotifier<bool?> _imageMask;
  late final ValueNotifier<int?> _concurrency;
  late final ValueNotifier<int?> _preload;
  late final ValueNotifier<ReaderDirection?> _direction;
  late final ValueNotifier<bool?> _protectCookie;
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    final settings = SiteSettings.parse(widget.site.settings);
    _imageMask = ValueNotifier(settings.imageMaskInDarkMode)
      ..addListener(_persist);
    _concurrency = ValueNotifier(settings.concurrencyCount)
      ..addListener(_persist);
    _preload = ValueNotifier(settings.preloadCount)..addListener(_persist);
    _direction = ValueNotifier(settings.readerDirection)..addListener(_persist);
    _protectCookie = ValueNotifier(settings.protectCookie)
      ..addListener(_persist);
  }

  @override
  void didUpdateWidget(SiteSettingsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.site.settings == oldWidget.site.settings) return;
    final settings = SiteSettings.parse(widget.site.settings);
    _syncing = true;
    _assign(_imageMask, settings.imageMaskInDarkMode);
    _assign(_concurrency, settings.concurrencyCount);
    _assign(_preload, settings.preloadCount);
    _assign(_direction, settings.readerDirection);
    _assign(_protectCookie, settings.protectCookie);
    _syncing = false;
  }

  @override
  void dispose() {
    for (final notifier in [
      _imageMask,
      _concurrency,
      _preload,
      _direction,
      _protectCookie,
    ]) {
      notifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = I.of(context);
    return ListView(
      children: [
        CupertinoListSection.insetGrouped(
          header: SettingGroupTitle(strings.preview),
          hasLeading: false,
          children: [
            _boolTile(strings.dark_mask, _imageMask),
            SettingSelectionTile<int?>(
              title: strings.image_concurrency,
              previousPageTitle: '设置',
              value: _concurrency,
              items: [
                const SelectTileItem(value: null, title: _followGlobal),
                SelectTileItem(value: -1, title: strings.no_limit),
                for (var i = 1; i <= 10; i += 2)
                  SelectTileItem(value: i, title: '$i'),
              ],
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: SettingGroupTitle(strings.read),
          hasLeading: false,
          children: [
            SettingSelectionTile<int?>(
              title: strings.pre_load_count,
              previousPageTitle: '设置',
              value: _preload,
              items: [
                const SelectTileItem(value: null, title: _followGlobal),
                SelectTileItem(value: 0, title: strings.disable),
                for (var i = 1; i <= 17; i += 2)
                  SelectTileItem(value: i, title: '$i'),
              ],
            ),
            SettingSelectionTile<ReaderDirection?>(
              title: strings.read_direction,
              previousPageTitle: '设置',
              value: _direction,
              items: [
                const SelectTileItem(value: null, title: _followGlobal),
                SelectTileItem(value: ReaderDirection.ltr, title: strings.ltr),
                SelectTileItem(value: ReaderDirection.rtl, title: strings.rtl),
                SelectTileItem(
                  value: ReaderDirection.ttbPaged,
                  title: strings.ttbPaged,
                ),
                SelectTileItem(value: ReaderDirection.ttb, title: strings.ttb),
              ],
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: SettingGroupTitle(strings.security),
          hasLeading: false,
          children: [_boolTile('启用安全模式', _protectCookie)],
        ),
      ],
    );
  }

  SettingSelectionTile<bool?> _boolTile(
    String title,
    ValueNotifier<bool?> value,
  ) {
    return SettingSelectionTile<bool?>(
      title: title,
      previousPageTitle: '设置',
      value: value,
      items: [
        const SelectTileItem(value: null, title: _followGlobal),
        const SelectTileItem(value: true, title: _enabled),
        SelectTileItem(value: false, title: I.of(context).close),
      ],
    );
  }

  void _assign<T>(ValueNotifier<T> notifier, T value) {
    if (notifier.value != value) notifier.value = value;
  }

  void _persist() {
    if (_syncing || !mounted) return;
    final encoded = SiteSettings(
      imageMaskInDarkMode: _imageMask.value,
      concurrencyCount: _concurrency.value,
      preloadCount: _preload.value,
      readerDirection: _direction.value,
      protectCookie: _protectCookie.value,
    ).encode();
    if (encoded == widget.site.settings) return;
    context.read<DbService>().webDao.replace(
      widget.site.copyWith(settings: encoded),
    );
  }
}
