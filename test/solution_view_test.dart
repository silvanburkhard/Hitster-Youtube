import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/pages/solution_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('zeigt Jahr, Titel und Interpret auch bei wenig Platz', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: SizedBox(
            width: 280,
            height: 90,
            child: SolutionView(
              song: {
                'Year': 1987,
                'Title': "(I've Had) The Time of My Life " * 4,
                'Artist': 'Bill Medley & Jennifer Warnes',
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('1987'), findsOneWidget);
    expect(find.text('Bill Medley & Jennifer Warnes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
