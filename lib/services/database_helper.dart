import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // WICHTIG: Diese Nummer bei jedem Update von assets/hitster-de.db erhöhen.
  // Ohne diesen Mechanismus bleibt eine einmal auf dem Gerät kopierte
  // Datenbank für immer bestehen ("if exists -> skip"), auch wenn im Asset
  // längst neue Songs/Karten drin sind. Über die Versionsnummer wird die
  // Kopie erzwungen, sobald sie nicht mehr zur mitgelieferten Asset-Version
  // passt.
  static const int _assetDbVersion = 1;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hitster-de.db');
    return _database!;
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

    try {
      // WICHTIG: Hier wird readOnly auf true gesetzt.
      // Die Parameter 'version' und 'onUpgrade' wurden entfernt, da bei einer
      // Read-Only-Datenbank keine Strukturänderungen vorgenommen werden können.
      return await openDatabase(path, readOnly: true);
    } catch (e) {
      // Falls die Datei beschädigt ist (z.B. abgebrochene Kopie beim letzten
      // Start), einmalig neu aus dem Asset kopieren statt die App dauerhaft
      // kaputt zu lassen.
      final asset = await rootBundle.load(join('assets', filePath));
      final bytes = asset.buffer.asUint8List(
        asset.offsetInBytes,
        asset.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes, flush: true);
      await File(versionMarkerPath).writeAsString('$_assetDbVersion');
      return await openDatabase(path, readOnly: true);
    }
  }

  Future<int?> _readVersionMarker(String versionMarkerPath) async {
    final file = File(versionMarkerPath);
    if (!await file.exists()) return null;
    final content = await file.readAsString();
    return int.tryParse(content.trim());
  }

  // =========================
  // HITSTER LOOKUP (NUR LESEN)
  // =========================
  //
  // Ein exakter String-Vergleich ist zu fragil: je nachdem, was der QR-Code
  // der Karte tatsächlich enthält (mit/ohne "https://", mit/ohne "www.",
  // Groß-/Kleinschreibung, abschließender Slash, oder sogar nur die kurze
  // Kartennummer wie "00001"), schlägt ein "=" Vergleich fehl, obwohl der
  // Song in der DB vorhanden ist. Deshalb wird hier zuerst normalisiert
  // verglichen und als Fallback nach der Kartennummer gesucht.
  Future<Map<String, dynamic>?> getSongByHitsterUrl(String hitsterUrl) async {
    final db = await database;
    final normalized = _normalizeHitsterUrl(hitsterUrl);

    if (normalized.isEmpty) return null;

    // WICHTIG: Der Tabellenname "hitster-de" enthält einen Bindestrich.
    // db.query() setzt Tabellennamen NICHT automatisch in Anführungszeichen,
    // wodurch SQLite "hitster-de" als "hitster MINUS de" auswertet und mit
    // einem Syntaxfehler abbricht. Deshalb hier rawQuery mit explizit
    // gequotetem Tabellennamen (in doppelten Anführungszeichen).
    const table = '"hitster-de"';

    // 1. Normalisierter Vergleich: Protokoll, "www." und Groß-/Kleinschreibung
    //    spielen keine Rolle.
    var result = await db.rawQuery(
      'SELECT * FROM $table WHERE '
      "LOWER(REPLACE(REPLACE(REPLACE(TRIM(\"Hitster URL\"), 'https://', ''), 'http://', ''), 'www.', '')) = ? "
      'LIMIT 1',
      [normalized],
    );

    if (result.isNotEmpty) return result.first;

    // 2. Fallback: Nur die Kartennummer wurde gescannt (z.B. "00001")
    final cardNumber = _extractCardNumber(hitsterUrl);
    if (cardNumber != null) {
      result = await db.rawQuery(
        'SELECT * FROM $table WHERE "Hitster URL" LIKE ? LIMIT 1',
        ['%/$cardNumber'],
      );
    }

    return result.isNotEmpty ? result.first : null;
  }

  /// Entfernt Protokoll, "www.", abschließende Slashes, Whitespace und
  /// vereinheitlicht Groß-/Kleinschreibung, damit der Vergleich unabhängig
  /// vom genauen Format des gescannten Codes funktioniert.
  String _normalizeHitsterUrl(String raw) {
    var s = raw.trim().toLowerCase();
    s = s.replaceFirst(RegExp(r'^https?://'), '');
    s = s.replaceFirst(RegExp(r'^www\.'), '');
    s = s.replaceFirst(RegExp(r'/+$'), '');
    return s;
  }

  /// Extrahiert eine reine Kartennummer (z.B. "00001") aus dem gescannten
  /// Code, falls dieser keine vollständige URL enthält.
  String? _extractCardNumber(String raw) {
    final match = RegExp(r'(\d{3,})\s*$').firstMatch(raw.trim());
    return match?.group(1);
  }

  // =========================
  // DIRECT YOUTUBE ID QUERY (NUR LESEN)
  // =========================
  Future<String?> getYoutubeIdByHitsterUrl(String hitsterUrl) async {
    final song = await getSongByHitsterUrl(hitsterUrl);
    return song?['URL'] as String?;
  }
}
