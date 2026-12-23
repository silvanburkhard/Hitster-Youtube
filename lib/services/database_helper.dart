import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Bei jeder Änderung an assets/hitster-de.db erhöhen, sonst behalten
  // bestehende Installationen ihre alte Kopie.
  static const int _assetDbVersion = 3;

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

  Future<List<String>> _getTableNames(Database db) async {
    final result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    return result.map((row) => row['name'] as String).toList();
  }
}
