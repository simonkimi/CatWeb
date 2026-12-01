import 'package:catweb/data/controller/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('loads defaults when a value is missing or unknown', () async {
    SharedPreferences.setMockInitialValues({
      'themeMode': 'dark',
      'displayType': 'missing',
    });
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingService(prefs);
    addTearDown(settings.dispose);

    expect(settings.defaultSite.value, -1);
    expect(settings.imageMaskInDarkMode.value, isTrue);
    expect(settings.cardSize.value, CardSize.medium);
    expect(settings.readerDirectory.value, ReaderDirection.rtl);
    expect(settings.themeMode.value, AppThemeMode.dark);
    expect(settings.displayType.value, ReaderDisplayType.single);
  });

  test('writes the current value when it changes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingService(prefs);
    addTearDown(settings.dispose);

    settings.cardSize.value = CardSize.huge;
    settings.protectCookie.value = false;

    expect(prefs.getString('cardSize'), 'huge');
    expect(prefs.getBool('protectCookie'), isFalse);

    final reloaded = SettingService(prefs);
    addTearDown(reloaded.dispose);
    expect(reloaded.cardSize.value, CardSize.huge);
    expect(reloaded.protectCookie.value, isFalse);
  });
}
