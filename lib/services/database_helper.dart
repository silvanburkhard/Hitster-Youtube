import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'package:hitster_youtube/services/solo_game.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Bei jeder Änderung an assets/hitster-de.db erhöhen, sonst behalten
  // bestehende Installationen ihre alte Kopie.
  static const int _assetDbVersion = 8;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await (kIsWeb ? _initWebDB : _initDB)('hitster-de.db');
    return _database!;
  }

  /// Im Browser gibt es kein Dateisystem: Die DB liegt nur im Speicher und
  /// kommt bei jedem Start frisch aus den Assets. Braucht web/sqlite3.wasm.
  Future<Database> _initWebDB(String fileName) async {
    final factory = createDatabaseFactoryFfiWeb(
      options: SqfliteFfiWebOptions(inMemory: true),
      noWebWorker: true,
    );
    final data = await rootBundle.load('assets/$fileName');
    await factory.writeDatabaseBytes(fileName, Uint8List.sublistView(data));
    return factory.openDatabase(
      fileName,
      options: OpenDatabaseOptions(readOnly: true),
    );
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    final versionMarkerPath = '$path.version';

    final exists = await databaseExists(path);
    final currentVersion = await _readVersionMarker(versionMarkerPath);

    if (!exists || currentVersion != _assetDbVersion) {
      await Directory(dirname(path)).create(recursive: true);

      ByteData data = await rootBundle.load(join('assets', filePath));
      List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      await File(path).writeAsBytes(bytes, flush: true);
      await File(versionMarkerPath).writeAsString('$_assetDbVersion');
    }

    return await openDatabase(path, readOnly: true);
  }

  Future<int?> _readVersionMarker(String versionMarkerPath) async {
    final file = File(versionMarkerPath);
    if (!await file.exists()) return null;
    final content = await file.readAsString();
    return int.tryParse(content.trim());
  }

  /// Sucht in allen Tabellen der DB nach der gescannten URL und gibt die
  /// gefundene Zeile unverändert zurück. Nur http(s):// wird ignoriert, der
  /// Rest muss exakt passen.
  Future<Map<String, dynamic>?> getSongByHitsterUrl(String hitsterUrl) async {
    final db = await database;
    final tables = await _getTableNames(db);
    final address = hitsterUrl.replaceFirst(
      RegExp(r'^https?://', caseSensitive: false),
      '',
    );

    for (final table in tables) {
      final result = await db.rawQuery(
        'SELECT * FROM "$table" WHERE "Hitster URL" IN (?, ?, ?) LIMIT 1',
        [address, 'https://$address', 'http://$address'],
      );
      if (result.isNotEmpty) return result.first;
    }

    return null;
  }

  /// Alle Songs aus [pack], die sich für Einzelspiel und Kartenstapel eignen.
  Future<List<SoloSong>> getSoloSongs(SoloPack pack) async =>
      selectSoloSongs(await _getSoloRows(pack.region), pack);

  /// Anzahl spielbarer Songs nach [SoloPack.id]. Füllt sich Region um Region,
  /// sobald [loadSoloCounts] läuft.
  final soloCounts = ValueNotifier<Map<String, int>>(const {});
  Future<void>? _countLoad;

  Future<void> loadSoloCounts() => _countLoad ??= _countSoloSongs();

  Future<void> _countSoloSongs() async {
    final packs = [...SoloPack.featured, ...SoloPack.editions];
    try {
      for (final region in {for (final pack in packs) pack.region}) {
        final counts = countSoloSongs(await _getSoloRows(region), [
          for (final pack in packs)
            if (pack.region == region) pack,
        ]);
        soloCounts.value = {...soloCounts.value, ...counts};
      }
    } catch (e) {
      // Ohne Songzahlen bleibt die Auswahl voll benutzbar
      debugPrint('Fehler beim Zählen der Songs: $e');
      _countLoad = null;
    }
  }

  /// Alle Songs der Version [edition] in der Reihenfolge der Karten, jedes
  /// Video nur einmal. Anders als im Solo-Modus fehlt hier keiner.
  Future<List<SoloSong>> getAllSongs(SoloPack edition) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
        SELECT MIN("Card#"), "URL", "Title", "Artist", "Year" FROM ($_allCards)
        WHERE "Set" = ? GROUP BY "URL" ORDER BY 1
      ''',
      [edition.id],
    );
    return [for (final row in rows) _toSong(row)];
  }

  /// Anzahl Songs aus [getAllSongs] nach [SoloPack.id].
  final songCounts = ValueNotifier<Map<String, int>>(const {});

  Future<void> loadSongCounts() async {
    if (songCounts.value.isNotEmpty) return;
    try {
      final db = await database;
      final rows = await db.rawQuery(
        'SELECT "Set", COUNT(DISTINCT "URL") AS "Count" FROM ($_allCards) '
        'GROUP BY "Set"',
      );
      songCounts.value = {
        for (final row in rows) row['Set'] as String: row['Count'] as int,
      };
    } catch (e) {
      // Ohne Songzahlen bleibt die Auswahl voll benutzbar
      debugPrint('Fehler beim Zählen der Songs: $e');
    }
  }

  static const _allCards = '''
    SELECT 'de' AS "Set", "Card#", "URL", "Title", "Artist", "Year"
      FROM "hitster-de"
    UNION ALL
    SELECT 'de-aaaa0026', "Card#", "URL", "Title", "Artist", "Year"
      FROM "hitster-de-aaaa0026"
    UNION ALL
    SELECT "Set", "Card#", "URL", "Title", "Artist", "Year"
      FROM "hitster-weitere"
  ''';

  SoloSong _toSong(Map<String, Object?> row) => SoloSong(
    url: row['URL'] as String,
    title: '${row['Title'] ?? ''}',
    artist: '${row['Artist'] ?? ''}',
    year: row['Year'] as int? ?? 0,
    cardUrl: row['Hitster URL'] as String? ?? '',
  );

  Future<List<SoloRow>> _getSoloRows(String region) async {
    final db = await database;
    const columns = '"Hitster URL", "URL", "Title", "Artist", "Year"';
    // Nur die Tabelle mit den weiteren Ausgaben kennt Ausgabe und Status
    final rows = [
      if (region == 'de')
        ...await db.rawQuery('''
          SELECT 'de' AS "Set", '' AS "Status", $columns FROM "hitster-de"
          UNION ALL
          SELECT 'de-aaaa0026', '', $columns FROM "hitster-de-aaaa0026"
        '''),
      ...await db.rawQuery(
        '''
          SELECT "Set", "Status", $columns FROM "hitster-weitere"
          WHERE "Set" = ? OR "Set" LIKE ?
        ''',
        [region == 'de' ? 'ch' : region, '$region-%'],
      ),
    ];
    return [
      for (final row in rows)
        (
          set: row['Set'] as String,
          status: row['Status'] as String? ?? '',
          song: _toSong(row),
        ),
    ];
  }

  Future<List<String>> _getTableNames(Database db) async {
    final result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    return result.map((row) => row['name'] as String).toList();
  }
}
