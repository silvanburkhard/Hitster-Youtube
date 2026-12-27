import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/settings_page.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_player.dart';

void main() {
  testWidgets('Einstellungen werden gespeichert', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    expect(AppSettings.instance.autoPlay, isTrue);
    expect(AppSettings.instance.playSeconds, 0);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: const SettingsPage(),
      ),
    );
    await tester.tap(find.text('Automatisch abspielen'));
    expect(find.text('Restzeit anzeigen'), findsNothing);
    await tester.tap(find.text('Spielzeit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 Sekunden'));
    await tester.pumpAndSettle();
    expect(find.text('Ganzer Song'), findsNothing);
    expect(find.text('Restzeit anzeigen'), findsOneWidget);

    await AppSettings.load();
    expect(AppSettings.instance.autoPlay, isFalse);
    expect(AppSettings.instance.playSeconds, 30);
    expect(AppSettings.instance.vibrateOnScan, isTrue);
  });

  testWidgets('Haptik lässt sich für die ganze App ausschalten', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    final haptics = recordHaptics(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme,
        home: const SettingsPage(),
      ),
    );
    await tester.tap(find.text('Automatisch abspielen'));
    expect(haptics, ['HapticFeedbackType.selectionClick']);

    haptics.clear();
    final row = find.text('Haptik');
    await tester.scrollUntilVisible(row, 100);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beim Scannen vibrieren'));
    expect(haptics, isEmpty);
  });
}
