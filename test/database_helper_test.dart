import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/services/database_helper.dart';
import 'package:hitster_youtube/services/solo_game.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final helper = DatabaseHelper.instance;
  late Directory tempDir;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('hitster_test');
    await databaseFactory.setDatabasesPath(tempDir.path);
  });

  tearDownAll(() async {
    await (await helper.database).close();
    await tempDir.delete(recursive: true);
  });

  test('findet je eine Karte aus alten und neuen Ausgaben', () async {
    const cards = {
      'www.hitstergame.com/de/00001': 'Rudi Carrell',
      'www.hitstergame.com/de/aaaa0026/00002': 'Thomas Newman',
      'www.hitstergame.com/de/aaaa0015/00002': "The B-52's",
      'www.hitstergame.com/ch/00003': 'Starship',
    };
    for (final MapEntry(key: url, value: artist) in cards.entries) {
      final song = await helper.getSongByHitsterUrl(url);
      expect(song?['Artist'], artist, reason: url);
    }
  });

  test('http(s):// am Anfang spielt keine Rolle', () async {
    for (final url in [
      'https://www.hitstergame.com/de/00001',
      'http://www.hitstergame.com/de/00001',
      'app.hitsternordics.com/resources/songs/2',
      'https://app.hitsternordics.com/resources/songs/2',
    ]) {
      expect(await helper.getSongByHitsterUrl(url), isNotNull, reason: url);
    }
  });

  test('unbekannte Codes liefern null', () async {
    for (final url in [
      '',
      'https://example.com',
      'www.hitstergame.com/de/99999',
    ]) {
      expect(await helper.getSongByHitsterUrl(url), isNull, reason: url);
    }
  });

  test(
    'jede Karte hat einen gültigen Link und eine eindeutige Adresse',
    () async {
      final db = await helper.database;
      final link = RegExp(r'^https://www\.youtube\.com/watch\?v=[\w-]{11}$');
      final addresses = <String>{};
      for (final table in [
        'hitster-de',
        'hitster-de-aaaa0026',
        'hitster-weitere',
      ]) {
        final rows = await db.rawQuery(
          'SELECT "Hitster URL", "URL", "Year" FROM "$table"',
        );
        expect(rows, isNotEmpty);
        for (final row in rows) {
          final address = row['Hitster URL'] as String;
          expect(link.hasMatch(row['URL'] as String), isTrue, reason: address);
          // Einzelnen ausländischen Karten fehlt das Jahr
          if (address.contains('/de/') || address.contains('/ch/')) {
            expect(row['Year'], inInclusiveRange(1880, 2030), reason: address);
          }
          expect(addresses.add(address), isTrue, reason: 'doppelt: $address');
        }
      }
    },
  );

  test('Songlisten zeigen jede Version vollständig und ohne Doppel', () async {
    await helper.loadSongCounts();
    final counts = helper.songCounts.value;
    for (final edition in SoloPack.editions) {
      final songs = await helper.getAllSongs(edition);
      expect(songs, isNotEmpty, reason: edition.id);
      expect(counts[edition.id], songs.length, reason: edition.id);
      expect(songs.map((s) => s.url).toSet(), hasLength(songs.length));
    }
    final original = await helper.getAllSongs(SoloPack.editions.first);
    expect(original, hasLength(308));
    expect(original.first.artist, 'Rudi Carrell');
  });

  test('jede Version reicht für eine ganze Solo-Partie', () async {
    final db = await helper.database;
    final sets = await db.rawQuery(
      'SELECT DISTINCT "Set" FROM "hitster-weitere"',
    );
    expect(
      {for (final pack in SoloPack.editions) pack.id},
      {'de', 'de-aaaa0026', for (final row in sets) row['Set']},
    );
    await helper.loadSoloCounts();
    final counts = helper.soloCounts.value;
    expect(counts['de'], 308);
    for (final pack in [...SoloPack.featured, ...SoloPack.editions]) {
      final songs = await helper.getSoloSongs(pack);
      expect(songs.length, greaterThan(30), reason: pack.id);
      expect(counts[pack.id], songs.length, reason: pack.id);
      expect(songs.map((s) => s.url).toSet(), hasLength(songs.length));
      expect(songs.map((s) => s.year), everyElement(greaterThan(1880)));
    }
  });
}
