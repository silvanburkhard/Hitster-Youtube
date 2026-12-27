import 'package:hitster_youtube/services/app_locale.dart';
import 'package:hitster_youtube/services/haptics.dart';
import 'package:hitster_youtube/services/wikipedia.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Öffnet den Wikipedia-Artikel zum Song oder zum Interpreten.
///
/// Ohne sicheren Treffer (oder ohne Netz) führt er zur Suche bei Wikipedia.
class WikipediaButton extends StatefulWidget {
  const WikipediaButton({super.key, required this.song, this.client});

  /// Zeile aus der Datenbank
  final Map<String, dynamic> song;

  /// Nur für Tests
  final http.Client? client;

  @override
  State<WikipediaButton> createState() => _WikipediaButtonState();
}

class _WikipediaButtonState extends State<WikipediaButton> {
  late final _client = widget.client ?? http.Client();
  String? _language;
  WikipediaArticle? _article;

  String get _artist => '${widget.song['Artist'] ?? ''}';
  String get _title => '${widget.song['Title'] ?? ''}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    _article = null;
    _find(language);
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Future<void> _find(String language) async {
    try {
      final article = await findWikipediaArticle(
        _client,
        language: language,
        artist: _artist,
        title: _title,
      );
      if (mounted && language == _language) setState(() => _article = article);
    } on Exception catch (e) {
      debugPrint('Wikipedia-Suche: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final article = _article;
    return TextButton.icon(
      onPressed: () {
        haptic(HapticFeedback.lightImpact);
        launchUrl(
          article?.url ?? wikipediaSearch(_language!, _artist, _title),
          mode: LaunchMode.externalApplication,
        );
      },
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      icon: const Icon(Icons.menu_book, size: 20),
      label: Text(
        article == null
            ? context.l10n.searchWikipedia
            : 'Wikipedia: ${article.title}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}
