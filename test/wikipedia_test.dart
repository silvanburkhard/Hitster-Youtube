import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/l10n/app_localizations.dart';
import 'package:hitster_youtube/pages/wikipedia_button.dart';
import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/wikipedia.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Antwortet auf jede Suche mit denselben Artikeln (Titel → Einleitung).
MockClient wikipedia(
  Map<String, String> articles, {
  Set<String> disambiguation = const {},
}) => MockClient((request) async {
  var index = 0;
  final pages = [
    for (final MapEntry(:key, :value) in articles.entries)
      {
        'index': ++index,
        'title': key,
        'extract': value,
        'fullurl':
            'https://${request.url.host}/wiki/${Uri.encodeComponent(key)}',
        if (disambiguation.contains(key)) 'pageprops': {'disambiguation': ''},
      },
  ];
  return http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'query': {'pages': pages.reversed.toList()},
      }),
    ),
    200,
  );
});

void main() {
  Future<String?> search(
    http.Client client,
    String artist,
    String title,
  ) async => (await findWikipediaArticle(
    client,
    language: 'de',
    artist: artist,
    title: title,
  ))?.title;

  test('nimmt den Song nur, wenn der Interpret dazu passt', () async {
    final client = wikipedia({
      'Hello (Lionel-Richie-Lied)': 'Hello ist ein Lied von Lionel Richie.',
      'Hello (Adele-Lied)': 'Hello ist ein Lied der Sängerin Adele.',
      'Adele (Sängerin)': 'Adele ist eine britische Sängerin.',
    });
    expect(await search(client, 'Adele', 'Hello'), 'Hello (Adele-Lied)');
    expect(await search(client, 'Adele', 'Skyfall'), 'Adele (Sängerin)');
  });

  test('verwechselt Bands nicht mit anderen Artikeln', () async {
    final client = wikipedia(
      {
        'Queen': 'Queen steht für:',
        'Queen (Schiff)': 'Die Queen war ein Fährschiff.',
        'Queen (Band)': 'Queen ist eine britische Rockband.',
      },
      disambiguation: {'Queen'},
    );
    expect(await search(client, 'Queen', 'Innuendo'), 'Queen (Band)');
    expect(await search(client, 'Titanic', 'Sultana'), isNull);
  });

  test('kommt mit Gästen, Zusätzen und Schreibweisen zurecht', () async {
    final client = wikipedia({
      'Beyoncé': 'Beyoncé ist eine amerikanische Sängerin.',
      '(I Can’t Get No) Satisfaction': 'Ein Lied der Rolling Stones.',
      'Simon & Garfunkel': 'Ein amerikanisches Folk-Rock-Duo.',
    });
    expect(await search(client, 'Beyonce feat. JAY-Z', 'X - Live'), 'Beyoncé');
    expect(
      await search(client, 'Simon & Garfunkel', 'America'),
      'Simon & Garfunkel',
    );
  });

  testWidgets('Knopf nennt den Artikel, sonst bietet er die Suche an', (
    tester,
  ) async {
    Future<void> show(http.Client client) => tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WikipediaButton(
          key: UniqueKey(),
          song: const {'Artist': 'Queen', 'Title': 'Innuendo'},
          client: client,
        ),
      ),
    );

    await show(wikipedia({'Queen (Band)': 'Eine britische Rockband.'}));
    expect(find.text('Auf Wikipedia suchen'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Wikipedia: Queen (Band)'), findsOneWidget);

    await show(MockClient((_) async => http.Response('', 429)));
    await tester.pumpAndSettle();
    expect(find.text('Auf Wikipedia suchen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
