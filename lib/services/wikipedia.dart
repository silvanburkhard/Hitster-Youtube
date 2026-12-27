import 'dart:convert';

import 'package:http/http.dart' as http;

/// Artikel zum Song, sonst zum Interpreten.
typedef WikipediaArticle = ({String title, Uri url});

/// Suchseite als Ersatz, wenn kein Artikel sicher passt.
Uri wikipediaSearch(String language, String artist, String title) => Uri.https(
  '$language.wikipedia.org',
  '/w/index.php',
  {'search': '${_mainArtist(artist)} ${_mainTitle(title)}'},
);

/// Sucht zuerst den Song, dann den Interpreten. null = kein sicherer Treffer.
Future<WikipediaArticle?> findWikipediaArticle(
  http.Client client, {
  required String language,
  required String artist,
  required String title,
}) async {
  final mainArtist = _mainArtist(artist);
  final mainTitle = _mainTitle(title);
  final lead = mainArtist.split(_joined).first;
  if (_plain(mainArtist).isEmpty) return null;

  if (_plain(mainTitle).isNotEmpty) {
    // Der Interpret muss im Artikel stehen, sonst ist es ein anderer Song
    for (final page in await _search(
      client,
      language,
      '"$mainTitle" $mainArtist',
    )) {
      if (_plain(page.name) == _plain(mainTitle) &&
          _plain(page.intro).contains(_plain(lead)) &&
          _music.hasMatch(page.intro)) {
        return page.article;
      }
    }
  }
  for (final name in {mainArtist, lead}) {
    // «Band» holt bei Namen wie «America» die Musik nach vorn
    for (final page in await _search(
      client,
      language,
      'intitle:"$name" ${language == 'de' ? '(Band OR Musiker OR Sänger OR Sängerin)' : '(band OR musician OR singer)'}',
    )) {
      if (_plain(page.name) == _plain(name) && _music.hasMatch(page.intro)) {
        return page.article;
      }
    }
  }
  return null;
}

final _joined = RegExp(r'\s+(?:&|and|und|x|vs\.?)\s+', caseSensitive: false);
final _guests = RegExp(
  r'\s*(?:,|;|\(|\s-\s|\s(?:feat|ft)\.?\s|\sfeaturing\s).*',
  caseSensitive: false,
);
final _titleExtras = RegExp(
  r'\s*[(\[].*?[)\]]|\s+-\s.*|\s+(?:feat|ft)\.?\s.*',
  caseSensitive: false,
);

/// Wörter aus der Einleitung, an denen man Musikartikel erkennt.
final _music = RegExp(
  'band|musi[kc]|sänger|singer|rapper|lied|song|single|duo|trio|pop|rock|'
  'schlager|orchest|tenor|boygroup|girlgroup|vocal|hip.?hop|discjockey|dj',
  caseSensitive: false,
);

String _mainArtist(String artist) => artist.replaceFirst(_guests, '').trim();

String _mainTitle(String title) {
  final main = title.replaceAll(_titleExtras, '').trim();
  // «(I Can't Get No) Satisfaction» bleibt ohne Klammer, «(Reach …)» nicht
  return main.isEmpty ? title : main;
}

/// Vergleichbar ohne Gross/klein, Akzente, Satzzeichen und Artikel.
String _plain(String text) {
  const from = 'àáâãäåçèéêëìíîïñòóôõöøùúûüýÿ\$';
  const to = 'aaaaaaceeeeiiiinoooooouuuuyys';
  final lower = text.toLowerCase().replaceAll('ß', 'ss').replaceAll('&', 'and');
  final plain = lower.split('').map((c) {
    final i = from.indexOf(c);
    return i < 0 ? c : to[i];
  }).join();
  return plain
      .replaceFirst(RegExp(r'^(?:the|die|der|das)\s+'), '')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');
}

typedef _Page = ({String name, String intro, WikipediaArticle article});

Future<List<_Page>> _search(
  http.Client client,
  String language,
  String query,
) async {
  final response = await client
      .get(
        Uri.https('$language.wikipedia.org', '/w/api.php', {
          'action': 'query',
          'format': 'json',
          'formatversion': '2',
          // Erlaubt den Aufruf auch aus dem Browser
          'origin': '*',
          'generator': 'search',
          'gsrsearch': query,
          'gsrlimit': '20',
          'prop': 'description|extracts|info|pageprops',
          'inprop': 'url',
          'ppprop': 'disambiguation',
          'exintro': '1',
          'explaintext': '1',
          'exsentences': '3',
          'exlimit': 'max',
        }),
        // Wikipedia bremst Anfragen ohne Namen; der Browser erlaubt keinen
        headers: const bool.fromEnvironment('dart.library.js_interop')
            ? null
            : {'User-Agent': 'SongInfo/1.0'},
      )
      .timeout(const Duration(seconds: 6));
  if (response.statusCode != 200) {
    throw http.ClientException('Wikipedia antwortet ${response.statusCode}');
  }
  final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  // Fehler meldet Wikipedia mit Status 200
  if (json['error'] case final error?) throw http.ClientException('$error');
  final pages = [
    for (final page in (json['query']?['pages'] as List?) ?? const [])
      if (page['pageprops']?['disambiguation'] == null) page as Map,
  ]..sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));
  return [
    for (final page in pages)
      (
        // «Sweet (Band)» → «Sweet»
        name: (page['title'] as String).replaceFirst(
          RegExp(r'\s*\([^)]*\)$'),
          '',
        ),
        intro: '${page['description'] ?? ''} ${page['extract'] ?? ''}',
        article: (
          title: page['title'] as String,
          url: Uri.parse(page['fullurl'] as String),
        ),
      ),
  ];
}
