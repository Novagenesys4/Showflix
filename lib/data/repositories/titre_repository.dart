import '../../core/text_utils.dart';
import '../database/app_database.dart';
import '../models/titre.dart';
import '../../services/supabase_sync_service.dart';

class TitreRepository {
  TitreRepository(this._database, [this._syncService]);

  final AppDatabase _database;
  final SupabaseSyncService? _syncService;

  Future<List<Titre>> getAll(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date_ajout DESC',
    );
    return rows.map(Titre.fromMap).toList();
  }

  Future<Titre?> getById(int id, int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Titre.fromMap(rows.first);
  }

  Future<Titre> insert(Titre titre) async {
    final db = await _database.database;
    final values = titre.toMap()
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    final id = await db.insert('titres', values);
    await _syncService?.syncUser(titre.userId);
    return titre.copyWith(id: id);
  }

  Future<void> update(Titre titre) async {
    if (titre.id == null) return;
    final db = await _database.database;
    final values = titre.toMap()
      ..remove('id')
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'titres',
      values,
      where: 'id = ? AND user_id = ?',
      whereArgs: [titre.id, titre.userId],
    );
    await _syncService?.syncUser(titre.userId);
  }

  Future<void> delete(int id, int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      columns: ['remote_id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    await _syncService?.recordTombstone(
      entity: 'titles',
      remoteId: rows.first['remote_id'] as String?,
      ownerLocalId: userId,
    );
    await db.delete(
      'titres',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    await _syncService?.syncUser(userId);
  }

  Future<bool> hasDuplicate({
    required int userId,
    required String nom,
    required int annee,
    int? tmdbId,
  }) async {
    final db = await _database.database;
    if (tmdbId != null) {
      final rows = await db.query(
        'titres',
        columns: ['id'],
        where: 'user_id = ? AND tmdb_id = ?',
        whereArgs: [userId, tmdbId],
        limit: 1,
      );
      if (rows.isNotEmpty) return true;
    }

    final normalized = normalizeText(nom);
    final rows = await db.query(
      'titres',
      columns: ['nom'],
      where: 'user_id = ? AND annee = ?',
      whereArgs: [userId, annee],
    );
    return rows.any(
      (row) => normalizeText(row['nom'] as String? ?? '') == normalized,
    );
  }

  /// Importe un titre (liste partagée, liste d'un ami) dans la collection
  /// de l'utilisateur courant. Retourne `false` si le titre est déjà présent.
  Future<bool> importTitre(Titre source, int userId) async {
    final duplicate = await hasDuplicate(
      userId: userId,
      nom: source.nom,
      annee: source.annee,
      tmdbId: source.tmdbId,
    );
    if (duplicate) return false;

    final imported = Titre(
      userId: userId,
      nom: source.nom,
      type: source.type,
      genres: source.genres,
      annee: source.annee,
      duree: source.duree,
      plateforme: source.plateforme,
      realisateur: source.realisateur,
      acteurs: source.acteurs,
      synopsis: source.synopsis,
      saison: source.saison,
      episode: source.episode,
      vu: source.vu,
      note: source.note,
      dateVisionnage: source.dateVisionnage,
      imagePath: source.imagePath,
      tmdbId: source.tmdbId,
      dateAjout: DateTime.now(),
    );

    final db = await _database.database;
    final values = imported.toMap()
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.insert('titres', values);
    await _syncService?.syncUser(userId);
    return true;
  }

  Future<void> deleteAllForUser(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      columns: ['remote_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    for (final row in rows) {
      await _syncService?.recordTombstone(
        entity: 'titles',
        remoteId: row['remote_id'] as String?,
        ownerLocalId: userId,
      );
    }
    await db.delete('titres', where: 'user_id = ?', whereArgs: [userId]);
    await _syncService?.syncUser(userId);
  }
}
