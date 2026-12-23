import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/pages/settings_page.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Einstellungen werden gespeichert', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    expect(AppSettings.instance.autoPlay, isTrue);
    expect(AppSettings.instance.playSeconds, 0);

    await tester.pumpWidget(
      MaterialApp(theme: appTheme, home: const SettingsPage()),
    );
    await tester.tap(find.text('Automatisch abspielen'));
    await tester.tap(find.text('30 s'));
    await tester.pumpAndSettle();

    await AppSettings.load();
    expect(AppSettings.instance.autoPlay, isFalse);
    expect(AppSettings.instance.playSeconds, 30);
    expect(AppSettings.instance.vibrateOnScan, isTrue);
  });
}
