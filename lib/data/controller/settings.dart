import 'package:catweb/data/controller/pref_value.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingService {
  SettingService(SharedPreferences prefs)
    : imageSaveMode = PrefValue.enumByName(
        prefs: prefs,
        key: 'imageSaveMode',
        values: ImageSaveMode.values,
        defaultValue: ImageSaveMode.unselected,
      ),
      imageSaveDirectory = PrefValue.string(
        prefs: prefs,
        key: 'imageSaveDirectory',
      ),
      defaultSite = PrefValue.integer(
        prefs: prefs,
        key: 'defaultSite',
        defaultValue: -1,
      ),
      imageMaskInDarkMode = PrefValue.boolean(
        prefs: prefs,
        key: 'imageMaskInDarkMode',
        defaultValue: true,
      ),
      cardSize = PrefValue.enumByName(
        prefs: prefs,
        key: 'cardSize',
        values: CardSize.values,
        defaultValue: CardSize.medium,
      ),
      preloadCount = PrefValue.integer(
        prefs: prefs,
        key: 'preloadCount',
        defaultValue: 3,
      ),
      readerDirectory = PrefValue.enumByName(
        prefs: prefs,
        key: 'readerDirectory',
        values: ReaderDirection.values,
        defaultValue: ReaderDirection.rtl,
      ),
      displayType = PrefValue.enumByName(
        prefs: prefs,
        key: 'displayType',
        values: ReaderDisplayType.values,
        defaultValue: ReaderDisplayType.single,
      ),
      cacheConcurrency = PrefValue.integer(
        prefs: prefs,
        key: 'cacheConcurrency',
        defaultValue: 3,
      ),
      concurrencyCount = PrefValue.integer(
        prefs: prefs,
        key: 'concurrencyCount',
        defaultValue: 3,
      ),
      protectCookie = PrefValue.boolean(
        prefs: prefs,
        key: 'protectCookie',
        defaultValue: true,
      ),
      blurWhenBackground = PrefValue.boolean(
        prefs: prefs,
        key: 'blurWhenBackground',
        defaultValue: false,
      ),
      imageQuality = PrefValue.enumByName(
        prefs: prefs,
        key: 'imageQuality',
        values: ImageQuality.values,
        defaultValue: ImageQuality.defaultQ,
      ),
      themeMode = PrefValue.enumByName(
        prefs: prefs,
        key: 'themeMode',
        values: AppThemeMode.values,
        defaultValue: AppThemeMode.system,
      );

  final PrefValue<ImageSaveMode> imageSaveMode;

  /// Platform-tagged directory credential and display name, encoded together.
  final PrefValue<String> imageSaveDirectory;
  final PrefValue<int> defaultSite;
  final PrefValue<bool> imageMaskInDarkMode;
  final PrefValue<CardSize> cardSize;
  final PrefValue<int> preloadCount;
  final PrefValue<ReaderDirection> readerDirectory;
  final PrefValue<ReaderDisplayType> displayType;
  final PrefValue<int> cacheConcurrency;
  final PrefValue<int> concurrencyCount;
  final PrefValue<bool> protectCookie;
  final PrefValue<bool> blurWhenBackground;
  final PrefValue<ImageQuality> imageQuality;
  final PrefValue<AppThemeMode> themeMode;

  void dispose() {
    for (final value in [
      imageSaveMode,
      imageSaveDirectory,
      defaultSite,
      imageMaskInDarkMode,
      cardSize,
      preloadCount,
      readerDirectory,
      displayType,
      cacheConcurrency,
      concurrencyCount,
      protectCookie,
      blurWhenBackground,
      imageQuality,
      themeMode,
    ]) {
      value.dispose();
    }
  }
}

enum ImageSaveMode { unselected, album, directory }

enum CardSize { small, medium, large, huge }

enum ReaderDirection { ltr, rtl, ttb, ttbPaged }

enum ReaderDisplayType { single, double, doubleCover }

enum ImageQuality { defaultQ, larger, original }

enum AppThemeMode { light, dark, system }

extension AppThemeModeBrightness on AppThemeMode {
  Brightness? get forcedBrightness => switch (this) {
    AppThemeMode.light => Brightness.light,
    AppThemeMode.dark => Brightness.dark,
    AppThemeMode.system => null,
  };
}
