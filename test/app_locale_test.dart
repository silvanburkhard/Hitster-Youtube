import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/main.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/solo_editions.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('nur die Hauptsprache entscheidet', () {
    String language(List<Locale>? preferred) =>
        resolveAppLocale(preferred).languageCode;
    expect(language(const [Locale('de', 'CH'), Locale('en')]), 'de');
    expect(language(const [Locale('gsw', 'CH')]), 'de');
    expect(language(const [Locale('en'), Locale('de')]), 'en');
    expect(language(const [Locale('fr'), Locale('de')]), 'en');
    expect(language(const []), 'en');
    expect(language(null), 'en');
  });

  test('Länder und Pakete sind übersetzt', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final de = lookupAppLocalizations(const Locale('de'));
    expect(SoloPack.all.fullName(en), 'All mixed');
    final french = SoloPack.editions.firstWhere((p) => p.id == 'fr-aaaa0085');
    expect(french.fullName(en), 'France: Rock');
    expect(french.fullName(de), 'Frankreich: Rock');
    final countries = {for (final (country, _, _) in soloEditions) country};
    expect(countries, containsAll(englishCountries.keys));
  });

  testWidgets('Seiten passen auf Englisch und folgen der Gerätesprache', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    SharedPreferences.setMockInitialValues({'playSeconds': 15});
    await AppSettings.load();
    tester.platformDispatcher.localesTestValue = const [
      Locale('fr'),
      Locale('de'),
    ];
    await tester.pumpWidget(const MainApp());
    expect(find.text('START A GAME'), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final (route, text) in const [
      ('/settings_page', 'Play automatically'),
      ('/solo_start_page', 'DEAL THE CARDS'),
      ('/offline_page', 'CHECK AGAIN'),
    ]) {
      navigator.pushNamed(route);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(text), findsOneWidget);
      navigator.pop();
      await tester.pump(const Duration(seconds: 1));
    }

    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    await tester.pump();
    await tester.pump();
    expect(find.text('STARTE EIN SPIEL'), findsOneWidget);
  });

  testWidgets('gewählte Sprache gilt sofort und bleibt gespeichert', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    addTearDown(() => chosenLocale.value = null);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    await tester.pumpWidget(const MainApp());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings_page');
    await tester.pumpAndSettle();

    Future<void> choose(String language) async {
      final row = find.byIcon(Icons.language_rounded);
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text(language).last);
      await tester.pumpAndSettle();
    }

    await choose('English');
    expect(find.text('Language'), findsOneWidget);
    expect(currentL10n.localeName, 'en');

    // Wie nach einem Neustart
    chosenLocale.value = null;
    await AppSettings.load();
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);

    await choose('Automatic');
    expect(find.text('Sprache'), findsOneWidget);
    expect(currentL10n.localeName, 'de');
  });
}
