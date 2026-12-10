import 'package:flutter_test/flutter_test.dart';
import 'package:showflix/data/database/app_database.dart';
import 'package:showflix/services/supabase_sync_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Database db;
  late SupabaseSyncService service;

  setUp(() async {
    db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE titres (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        nom TEXT NOT NULL,
        type TEXT NOT NULL,
        genres TEXT NOT NULL,
        annee INTEGER NOT NULL,
        duree INTEGER NOT NULL,
        plateforme TEXT NOT NULL,
        realisateur TEXT NOT NULL DEFAULT '',
        acteurs TEXT NOT NULL DEFAULT '',
        synopsis TEXT NOT NULL DEFAULT '',
        saison INTEGER,
        episode INTEGER,
        vu INTEGER NOT NULL DEFAULT 0,
        note REAL,
        date_visionnage TEXT,
        image_path TEXT,
        tmdb_id INTEGER,
        date_ajout TEXT NOT NULL,
        remote_id TEXT,
        modified_at TEXT NOT NULL DEFAULT ''
      )
    ''');
    service = SupabaseSyncService(AppDatabase.instance, null);
  });

  tearDown(() async => db.close());

  test("l'affiche locale survit à une synchronisation distante", () async {
    const localPoster =
        '/data/user/0/com.showflix.showflix/app_flutter/showflix/posters/a.jpg';
    await _insertLocalTitle(db, imagePath: localPoster);

    await service.applyRemoteTitle(db, _remoteTitle(imagePath: null), 1);

    final row = (await db.query('titres')).single;
    expect(row['image_path'], localPoster);
    expect(row['nom'], 'Titre distant');
  });

  test(
    'une affiche distante est utilisée quand aucune affiche locale existe',
    () async {
      await _insertLocalTitle(db, imagePath: null);

      await service.applyRemoteTitle(
        db,
        _remoteTitle(imagePath: 'https://image.tmdb.org/t/p/w500/poster.jpg'),
        1,
      );

      final row = (await db.query('titres')).single;
      expect(row['image_path'], 'https://image.tmdb.org/t/p/w500/poster.jpg');
    },
  );

  test('une version locale plus récente ne peut pas être écrasée', () async {
    const localPoster = '/data/local/poster.jpg';
    await _insertLocalTitle(
      db,
      imagePath: localPoster,
      modifiedAt: '2026-01-04T00:00:00.000Z',
    );

    await service.applyRemoteTitle(
      db,
      _remoteTitle(
        imagePath: null,
        updatedAt: '2026-01-03T00:00:00.000Z',
        nom: 'Titre distant obsolète',
      ),
      1,
    );

    final row = (await db.query('titres')).single;
    expect(row['nom'], 'Titre local');
    expect(row['image_path'], localPoster);
  });
}

Future<void> _insertLocalTitle(
  Database db, {
  String? imagePath,
  String modifiedAt = '2026-01-02T00:00:00.000Z',
}) {
  return db.insert('titres', {
    'user_id': 1,
    'nom': 'Titre local',
    'type': 'film',
    'genres': '["Action"]',
    'annee': 2024,
    'duree': 120,
    'plateforme': 'Autre',
    'realisateur': '',
    'acteurs': '',
    'synopsis': '',
    'saison': null,
    'episode': null,
    'vu': 0,
    'note': null,
    'date_visionnage': null,
    'image_path': imagePath,
    'tmdb_id': null,
    'date_ajout': '2026-01-01T00:00:00.000',
    'remote_id': 'remote-1',
    'modified_at': modifiedAt,
  });
}

Map<String, dynamic> _remoteTitle({
  required String? imagePath,
  String updatedAt = '2026-01-03T00:00:00.000Z',
  String nom = 'Titre distant',
}) {
  return {
    'id': 'remote-1',
    'data': <String, Object?>{
      'nom': nom,
      'type': 'film',
      'genres': <String>['Action'],
      'annee': 2024,
      'duree': 120,
      'plateforme': 'Autre',
      'realisateur': '',
      'acteurs': '',
      'synopsis': '',
      'saison': null,
      'episode': null,
      'vu': false,
      'note': null,
      'date_visionnage': null,
      'image_path': imagePath,
      'tmdb_id': null,
      'date_ajout': '2026-01-01T00:00:00.000',
    },
    'client_updated_at': updatedAt,
    'deleted_at': null,
  };
}
