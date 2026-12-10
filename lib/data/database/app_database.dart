import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Base SQLite locale unique de ShowFlix.
///
/// Toutes les données (profils, titres, listes partagées, amitiés) vivent
/// dans ce fichier. Vider les données de l'application efface donc tout.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const databaseName = 'showflix_v2.db';
  static const schemaVersion = 8;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = databaseFactory;
    final directory = await factory.getDatabasesPath();
    final path = p.join(directory, databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE profiles (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              supabase_user_id TEXT UNIQUE,
              pseudo TEXT NOT NULL COLLATE NOCASE UNIQUE,
              password_hash TEXT NOT NULL,
              password_salt TEXT NOT NULL,
              remember_me INTEGER NOT NULL DEFAULT 0,
              avatar TEXT,
              bio TEXT NOT NULL DEFAULT '',
              is_public INTEGER NOT NULL DEFAULT 1,
              notifications_enabled INTEGER NOT NULL DEFAULT 1,
              autoplay_trailers INTEGER NOT NULL DEFAULT 0,
              dark_mode INTEGER NOT NULL DEFAULT 1,
              settings_dirty INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL
            )
          ''');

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
              modified_at TEXT NOT NULL DEFAULT '',
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute('CREATE INDEX idx_titres_user ON titres (user_id)');

          await db.execute('''
            CREATE TABLE shared_lists (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              owner_id INTEGER NOT NULL,
              nom TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              is_public INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              remote_id TEXT,
              share_token TEXT,
              modified_at TEXT NOT NULL DEFAULT '',
              FOREIGN KEY (owner_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_shared_lists_owner ON shared_lists (owner_id)',
          );

          await db.execute('''
            CREATE TABLE shared_list_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              list_id INTEGER NOT NULL,
              data TEXT NOT NULL,
              added_at TEXT NOT NULL,
              remote_id TEXT,
              modified_at TEXT NOT NULL DEFAULT '',
              FOREIGN KEY (list_id) REFERENCES shared_lists (id) ON DELETE CASCADE
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_shared_items_list ON shared_list_items (list_id)',
          );

          await db.execute('''
            CREATE TABLE friendships (
              user_id INTEGER NOT NULL,
              friend_id INTEGER NOT NULL,
              remote_id TEXT,
              status TEXT NOT NULL DEFAULT 'accepted'
                CHECK (status IN ('pending', 'accepted', 'removed')),
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL DEFAULT '',
              requested_by_me INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (user_id, friend_id),
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE,
              FOREIGN KEY (friend_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute('''
            CREATE TABLE notifications (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id INTEGER NOT NULL,
              type TEXT NOT NULL,
              title TEXT NOT NULL,
              body TEXT NOT NULL DEFAULT '',
              profile_id INTEGER,
              friendship_remote_id TEXT,
              dedupe_key TEXT NOT NULL,
              is_read INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              UNIQUE (user_id, dedupe_key),
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE,
              FOREIGN KEY (profile_id) REFERENCES profiles (id) ON DELETE SET NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_notifications_user '
            'ON notifications (user_id, is_read, created_at)',
          );
          await db.execute('''
            CREATE TABLE sync_tombstones (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              entity TEXT NOT NULL,
              remote_id TEXT NOT NULL,
              owner_remote_id TEXT NOT NULL,
              deleted_at TEXT NOT NULL,
              UNIQUE (entity, remote_id)
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 3) {
            await db.delete('titres');
            await db.execute('DROP TABLE IF EXISTS sample_seeded_profiles');
          }
          if (oldVersion < 4) {
            await db.execute(
              'ALTER TABLE profiles ADD COLUMN supabase_user_id TEXT',
            );
            await db.execute(
              'CREATE UNIQUE INDEX idx_profiles_supabase_user '
              'ON profiles (supabase_user_id)',
            );
          }
          if (oldVersion < 5) {
            await db.execute(
              "ALTER TABLE friendships ADD COLUMN status TEXT NOT NULL "
              "DEFAULT 'accepted'",
            );
            await db.execute(
              'ALTER TABLE friendships ADD COLUMN remote_id TEXT',
            );
          }
          if (oldVersion < 6) {
            await db.execute('ALTER TABLE titres ADD COLUMN remote_id TEXT');
            await db.execute(
              "ALTER TABLE titres ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE titres SET modified_at = date_ajout WHERE modified_at = \'\'',
            );
            await db.execute(
              'ALTER TABLE shared_lists ADD COLUMN remote_id TEXT',
            );
            await db.execute(
              'ALTER TABLE shared_lists ADD COLUMN share_token TEXT',
            );
            await db.execute(
              "ALTER TABLE shared_lists ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE shared_lists SET modified_at = created_at WHERE modified_at = \'\'',
            );
            await db.execute(
              'ALTER TABLE shared_list_items ADD COLUMN remote_id TEXT',
            );
            await db.execute(
              "ALTER TABLE shared_list_items ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE shared_list_items SET modified_at = added_at WHERE modified_at = \'\'',
            );
            await db.execute('''
              CREATE TABLE sync_tombstones (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                entity TEXT NOT NULL,
                remote_id TEXT NOT NULL,
                owner_remote_id TEXT NOT NULL,
                deleted_at TEXT NOT NULL,
                UNIQUE (entity, remote_id)
              )
            ''');
          }
          if (oldVersion < 7) {
            await db.execute(
              "ALTER TABLE friendships ADD COLUMN updated_at TEXT NOT NULL "
              "DEFAULT ''",
            );
            await db.execute(
              'ALTER TABLE friendships ADD COLUMN requested_by_me INTEGER '
              'NOT NULL DEFAULT 0',
            );
            await db.execute(
              "UPDATE friendships SET updated_at = created_at "
              "WHERE updated_at = ''",
            );
            await db.execute('''
              CREATE TABLE notifications (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER NOT NULL,
                type TEXT NOT NULL,
                title TEXT NOT NULL,
                body TEXT NOT NULL DEFAULT '',
                profile_id INTEGER,
                friendship_remote_id TEXT,
                dedupe_key TEXT NOT NULL,
                is_read INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                UNIQUE (user_id, dedupe_key),
                FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE,
                FOREIGN KEY (profile_id) REFERENCES profiles (id) ON DELETE SET NULL
              )
            ''');
            await db.execute(
              'CREATE INDEX idx_notifications_user '
              'ON notifications (user_id, is_read, created_at)',
            );
          }
          if (oldVersion < 8) {
            await db.execute(
              'ALTER TABLE profiles ADD COLUMN settings_dirty INTEGER '
              'NOT NULL DEFAULT 0',
            );
          }
        },
      ),
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
