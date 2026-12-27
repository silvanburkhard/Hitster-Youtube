import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/remaining_time_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    int milliseconds, {
    bool isPlaying = false,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RemainingTimeBar(
        remaining: Duration(milliseconds: milliseconds),
        total: const Duration(seconds: 15),
        isPlaying: isPlaying,
      ),
    ),
  );

  double value(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;

  testWidgets('Balken zeigt die restliche Zeit', (tester) async {
    await show(tester, 15000);
    expect(value(tester), 1);
    expect(find.text('Noch 15 s'), findsOneWidget);
    await show(tester, 7500);
    expect(find.text('Noch 8 s'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(value(tester), 0.5);
    // Der Player meldet die Position nur alle 100 ms, also auch mal zu spät
    await show(tester, -80);
    expect(find.text('Noch 0 s'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(value(tester), 0);
  });

  testWidgets('Balken läuft zwischen den Meldungen gleichmässig weiter', (
    tester,
  ) async {
    await show(tester, 15000, isPlaying: true);
    await tester.pump();
    var last = value(tester);
    for (var frame = 1; frame <= 120; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      // Alle sechs Bilder eine Meldung, abwechselnd etwas zu früh und zu spät
      if (frame % 6 == 0) {
        final jitter = frame % 12 == 0 ? 40 : -40;
        await show(tester, 15000 - frame * 16 + jitter, isPlaying: true);
      }
      final step = (last - value(tester)) * 15000;
      expect(step, inInclusiveRange(14, 18), reason: 'Bild $frame');
      last = value(tester);
    }
    expect(last * 15000, closeTo(15000 - 120 * 16, 60));

    // Pausiert bleibt er stehen
    await show(tester, 13000);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(value(tester) * 15000, closeTo(13000, 1));
  });
}
