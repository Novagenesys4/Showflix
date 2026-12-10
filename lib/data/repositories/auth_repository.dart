import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../database/app_database.dart';
import '../models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository(this._database, [this._supabase]);

  final AppDatabase _database;
  final supabase.SupabaseClient? _supabase;

  Future<List<UserProfile>> getProfiles() async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: "password_hash != ''",
      orderBy: 'created_at ASC',
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<UserProfile?> getProfile(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<bool> pseudoExists(String pseudo, {int? exceptId}) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      columns: ['id'],
      where: exceptId == null
          ? 'pseudo = ? COLLATE NOCASE'
          : 'pseudo = ? COLLATE NOCASE AND id != ?',
      whereArgs: exceptId == null ? [pseudo.trim()] : [pseudo.trim(), exceptId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    bool darkMode = true,
  }) async {
    final cleanPseudo = pseudo.trim();
    if (await pseudoExists(cleanPseudo)) {
      throw const AuthException('Ce pseudonyme est déjà utilisé.');
    }

    final salt = _generateSalt();
    final profile = UserProfile(
      pseudo: cleanPseudo,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      rememberMe: rememberMe,
      isPublic: true,
      notificationsEnabled: true,
      autoplayTrailers: false,
      darkMode: darkMode,
      createdAt: DateTime.now(),
    );

    final remoteUserId = await _createRemoteAccount(
      pseudo: cleanPseudo,
      password: password,
    );
    final remoteProfile = profile.copyWith(supabaseUserId: remoteUserId);
    var effectiveProfile = remoteProfile;
    try {
      final merged = await _mergeRemoteProfile(
        remoteProfile,
        preferRemoteSettings: true,
      );
      if (merged != null) {
        // Une inscription interrompue a déjà créé le compte : on reprend ses
        // données au lieu de les écraser avec les valeurs par défaut.
        effectiveProfile = merged;
      } else {
        await _upsertRemoteProfile(remoteProfile);
      }
    } on supabase.AuthRetryableFetchException {
      throw const AuthException(
        'Le compte en ligne a été créé mais la connexion a été interrompue. '
        'Vérifiez votre réseau puis réessayez : l’inscription reprendra.',
      );
    } on supabase.PostgrestException catch (error) {
      if (error.code == '23505') {
        throw const AuthException('Ce pseudonyme est déjà utilisé en ligne.');
      }
      throw const AuthException(
        'Le compte en ligne a été créé mais le profil n’a pas pu être '
        'enregistré. Réessayez.',
      );
    }
    final db = await _database.database;
    try {
      final id = await db.insert('profiles', effectiveProfile.toMap());
      return effectiveProfile.copyWith(id: id);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const AuthException('Ce pseudonyme est déjà utilisé.');
      }
      throw const AuthException('Impossible de créer le compte. Réessayez.');
    }
  }

  Future<UserProfile> login({
    required UserProfile profile,
    required String password,
    required bool rememberMe,
  }) async {
    final fresh = profile.id == null ? null : await getProfile(profile.id!);
    if (fresh == null) {
      throw const AuthException('Ce profil n’existe plus.');
    }
    final hash = _hashPassword(password, fresh.passwordSalt);
    if (!_constantTimeEquals(hash, fresh.passwordHash)) {
      throw const AuthException('Mot de passe incorrect.');
    }

    final remoteUserId = await _signInOrCreateRemote(
      pseudo: fresh.pseudo,
      password: password,
      // Un profil déjà lié à un compte en ligne ne doit jamais en créer un
      // second : le pseudo local a pu changer sur un autre appareil.
      allowSignUp: fresh.supabaseUserId == null,
    );
    final updated = fresh.copyWith(
      rememberMe: rememberMe,
      supabaseUserId: remoteUserId ?? fresh.supabaseUserId,
    );
    final synced = remoteUserId == null
        ? null
        : await _mergeRemoteProfile(updated);
    final result = synced ?? updated;
    await updateProfile(result);
    return result;
  }

  Future<UserProfile> loginByPseudo({
    required String pseudo,
    required String password,
    required bool rememberMe,
  }) async {
    final cleanPseudo = pseudo.trim();
    if (cleanPseudo.isEmpty || password.isEmpty) {
      throw const AuthException('Saisissez votre pseudonyme et mot de passe.');
    }

    final client = _supabase;
    if (client == null) {
      throw const AuthException(
        'La connexion multi-appareils n’est pas configurée.',
      );
    }

    late final supabase.AuthResponse response;
    try {
      response = await _signInRemote(pseudo: cleanPseudo, password: password);
    } on supabase.AuthRetryableFetchException {
      throw const AuthException(
        'Connexion Internet requise pour ce compte sur cet appareil.',
      );
    } on supabase.AuthApiException catch (error) {
      if (_isInvalidCredentials(error)) {
        throw const AuthException('Pseudonyme ou mot de passe incorrect.');
      }
      throw AuthException('Connexion Supabase impossible : ${error.message}');
    }
    final user = response.user;
    if (user == null) {
      throw const AuthException('Compte Supabase introuvable.');
    }

    final db = await _database.database;
    final localRows = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [user.id],
      limit: 1,
    );
    if (localRows.isNotEmpty) {
      final local = UserProfile.fromMap(localRows.first);
      final updated = local.copyWith(rememberMe: rememberMe);
      // Le profil distant est prioritaire pour le pseudo (il a pu changer
      // depuis un autre appareil) ; les préférences locales sont conservées
      // puis poussées par la synchronisation.
      final merged = await _mergeRemoteProfile(updated) ?? updated;
      await updateProfile(merged);
      return merged;
    }

    final legacyRows = await db.query(
      'profiles',
      where: 'pseudo = ? COLLATE NOCASE',
      whereArgs: [cleanPseudo],
      limit: 1,
    );
    if (legacyRows.isNotEmpty) {
      final legacy = UserProfile.fromMap(legacyRows.first);
      if (!await verifyPassword(legacy, password)) {
        throw const AuthException(
          'Un profil local porte ce pseudonyme avec un autre mot de passe.',
        );
      }
      final linked = legacy.copyWith(
        supabaseUserId: user.id,
        rememberMe: rememberMe,
      );
      await updateProfile(linked);
      await _upsertRemoteProfile(linked);
      return linked;
    }

    final remoteRows = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (remoteRows == null) {
      await client.from('profiles').insert({
        'id': user.id,
        'pseudo': cleanPseudo,
      });
    }

    final profileRow = remoteRows;
    final salt = _generateSalt();
    final profile = UserProfile(
      supabaseUserId: user.id,
      pseudo: profileRow?['pseudo'] as String? ?? cleanPseudo,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      rememberMe: rememberMe,
      avatar: profileRow?['avatar'] as String?,
      bio: profileRow?['bio'] as String? ?? '',
      isPublic: profileRow?['is_public'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(profileRow?['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
    final id = await db.insert('profiles', profile.toMap());
    return profile.copyWith(id: id);
  }

  Future<UserProfile> loginRemembered(UserProfile profile) async {
    if (profile.id == null) {
      throw const AuthException('Profil introuvable.');
    }
    final fresh = await getProfile(profile.id!);
    if (fresh == null) {
      throw const AuthException('Ce profil n’existe plus.');
    }
    if (!fresh.rememberMe) {
      throw const AuthException(
        'La connexion rapide est désactivée pour ce profil.',
      );
    }
    return fresh;
  }

  Future<void> updateProfile(UserProfile profile) async {
    if (profile.id == null) return;
    final db = await _database.database;
    await db.update(
      'profiles',
      profile.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> setRememberMe(int id, bool remember) async {
    final db = await _database.database;
    await db.update(
      'profiles',
      {'remember_me': remember ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> changePseudo(UserProfile profile, String pseudo) async {
    if (profile.id == null) {
      throw const AuthException('Profil introuvable.');
    }
    final cleanPseudo = pseudo.trim();
    if (cleanPseudo == profile.pseudo) return;
    if (await pseudoExists(cleanPseudo, exceptId: profile.id)) {
      throw const AuthException('Ce pseudonyme est déjà utilisé.');
    }

    final client = _supabase;
    final remoteId = profile.supabaseUserId;
    if (remoteId != null) {
      // Le pseudo est l'identifiant global du compte : le modifier hors ligne
      // ferait diverger le profil local de son e-mail de connexion.
      if (client == null || client.auth.currentUser?.id != remoteId) {
        throw const AuthException(
          'Connectez-vous à votre compte en ligne pour changer de pseudonyme : '
          'il doit rester unique pour tous les utilisateurs.',
        );
      }
      try {
        await client
            .from('profiles')
            .update({'pseudo': cleanPseudo})
            .eq('id', remoteId);
      } on supabase.AuthRetryableFetchException {
        throw const AuthException(
          'Connexion Internet requise pour changer de pseudonyme.',
        );
      } on supabase.PostgrestException catch (error) {
        if (error.code == '23505') {
          throw const AuthException('Ce pseudonyme est déjà utilisé en ligne.');
        }
        throw const AuthException(
          'Impossible de changer de pseudonyme. Réessayez.',
        );
      }
      try {
        await client.auth.updateUser(
          supabase.UserAttributes(email: _loginEmail(cleanPseudo)),
        );
      } on supabase.AuthException {
        // L'e-mail de connexion n'a pas pu suivre : on restaure le pseudo
        // distant pour garder l'alignement pseudo / e-mail.
        try {
          await client
              .from('profiles')
              .update({'pseudo': profile.pseudo})
              .eq('id', remoteId);
        } catch (_) {
          // Une prochaine connexion remettra le profil d'aplomb.
        }
        throw const AuthException(
          'Impossible de mettre à jour votre identifiant en ligne. Réessayez.',
        );
      }
    }
    await updateProfile(profile.copyWith(pseudo: cleanPseudo));
  }

  Future<bool> verifyPassword(UserProfile profile, String password) async {
    final hash = _hashPassword(password, profile.passwordSalt);
    return _constantTimeEquals(hash, profile.passwordHash);
  }

  Future<void> deleteProfile(int id) async {
    final db = await _database.database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> _createRemoteAccount({
    required String pseudo,
    required String password,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw const AuthException(
        'Une connexion Internet est requise pour créer un compte.',
      );
    }

    try {
      final response = await client.auth.signUp(
        email: _loginEmail(pseudo),
        password: password,
      );
      final user = response.user;
      if (user != null && response.session != null) {
        return user.id;
      }

      // Supabase renvoie un utilisateur sans session lorsqu'un compte existe
      // déjà : on reprend alors la session avec le mot de passe saisi, ce qui
      // rend l'inscription rejouable après une coupure réseau.
      final resumed = await _resumeRemoteSession(
        pseudo: pseudo,
        password: password,
      );
      if (resumed != null) return resumed;
      throw const AuthException(
        'La création distante a réussi sans session. Vérifiez que '
        '« Confirm email » est désactivé dans Supabase.',
      );
    } on supabase.AuthRetryableFetchException {
      throw const AuthException(
        'Connexion Internet requise : le compte n’a pas été créé. '
        'Vérifiez votre réseau puis réessayez.',
      );
    } on supabase.AuthApiException catch (error) {
      if (_isDuplicateAccount(error)) {
        final String? resumed;
        try {
          resumed = await _resumeRemoteSession(
            pseudo: pseudo,
            password: password,
          );
        } on supabase.AuthRetryableFetchException {
          throw const AuthException(
            'Connexion Internet requise : le compte n’a pas été créé. '
            'Vérifiez votre réseau puis réessayez.',
          );
        }
        if (resumed != null) return resumed;
        throw const AuthException('Ce pseudonyme est déjà utilisé en ligne.');
      }
      throw AuthException('Inscription Supabase impossible : ${error.message}');
    }
  }

  /// Reprend une session existante avec les identifiants saisis.
  ///
  /// Retourne `null` si les identifiants ne correspondent pas (le compte
  /// appartient alors à quelqu'un d'autre ou attend une confirmation).
  Future<String?> _resumeRemoteSession({
    required String pseudo,
    required String password,
  }) async {
    try {
      final response = await _signInRemote(pseudo: pseudo, password: password);
      return response.user?.id;
    } on supabase.AuthRetryableFetchException {
      rethrow;
    } on supabase.AuthApiException {
      return null;
    }
  }

  Future<String?> _signInOrCreateRemote({
    required String pseudo,
    required String password,
    bool allowSignUp = false,
  }) async {
    final client = _supabase;
    if (client == null) return null;

    try {
      final response = await _signInRemote(pseudo: pseudo, password: password);
      return response.user?.id;
    } on supabase.AuthRetryableFetchException {
      return null;
    } on supabase.AuthApiException catch (error) {
      if (!_isInvalidCredentials(error)) {
        throw AuthException('Connexion Supabase impossible : ${error.message}');
      }
      if (!allowSignUp) {
        throw const AuthException('Pseudonyme ou mot de passe incorrect.');
      }
    }

    try {
      final response = await client.auth.signUp(
        email: _loginEmail(pseudo),
        password: password,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AuthException(
          'La création distante a réussi sans session. Vérifiez que '
          '« Confirm email » est désactivé dans Supabase.',
        );
      }
      return user.id;
    } on supabase.AuthRetryableFetchException {
      return null;
    } on supabase.AuthApiException catch (error) {
      if (_isDuplicateAccount(error)) {
        throw const AuthException(
          'Le mot de passe de ce compte ne correspond pas au compte en ligne.',
        );
      }
      throw AuthException('Connexion Supabase impossible : ${error.message}');
    }
  }

  /// Aligne le profil local sur le pseudo du compte en ligne.
  ///
  /// Le pseudo distant est prioritaire car il est dérivé de l'e-mail de
  /// connexion et a pu être modifié depuis un autre appareil. Par défaut, les
  /// autres champs (avatar, bio, visibilité) restent locaux : ils sont poussés
  /// vers le compte en ligne par [pushRemoteSettings]. `preferRemoteSettings`
  /// inverse cette priorité pour reprendre un compte existant à l'inscription.
  Future<UserProfile?> _mergeRemoteProfile(
    UserProfile profile, {
    bool preferRemoteSettings = false,
  }) async {
    final client = _supabase;
    final remoteId = profile.supabaseUserId;
    if (client == null || remoteId == null) return null;

    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', remoteId)
          .maybeSingle();
      if (row == null) {
        // Compte en ligne sans fiche publique (inscription interrompue) :
        // on la recrée avec les données locales.
        await _upsertRemoteProfile(profile);
        return profile;
      }
      return profile.copyWith(
        pseudo: row['pseudo'] as String? ?? profile.pseudo,
        avatar: preferRemoteSettings
            ? row['avatar'] as String?
            : profile.avatar,
        bio: preferRemoteSettings
            ? (row['bio'] as String? ?? '')
            : profile.bio,
        isPublic: preferRemoteSettings
            ? (row['is_public'] as bool? ?? profile.isPublic)
            : profile.isPublic,
        createdAt:
            DateTime.tryParse(row['created_at'] as String? ?? '') ??
            profile.createdAt,
      );
    } on supabase.AuthRetryableFetchException {
      return null;
    } on supabase.PostgrestException {
      return null;
    }
  }

  /// Marque les réglages du profil comme non synchronisés.
  Future<void> markSettingsDirty(int? profileId) async {
    if (profileId == null) return;
    final db = await _database.database;
    await db.update(
      'profiles',
      {'settings_dirty': 1},
      where: 'id = ?',
      whereArgs: [profileId],
    );
  }

  /// Pousse les réglages en attente, sans écraser un changement distant
  /// effectué depuis un autre appareil.
  Future<void> pushPendingSettings(UserProfile profile) async {
    final profileId = profile.id;
    if (profileId == null) return;
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      columns: ['settings_dirty'],
      where: 'id = ?',
      whereArgs: [profileId],
      limit: 1,
    );
    if (rows.isEmpty || (rows.first['settings_dirty'] as int? ?? 0) == 0) {
      return;
    }
    await pushRemoteSettings(profile);
  }

  /// Pousse vers le compte en ligne les réglages modifiables hors ligne.
  ///
  /// Retourne `false` sans session correspondante (ou hors ligne) : la
  /// prochaine synchronisation réessaiera. Le pseudo est volontairement exclu
  /// pour ne jamais écraser un changement fait depuis un autre appareil.
  Future<bool> pushRemoteSettings(UserProfile profile) async {
    final client = _supabase;
    final remoteId = profile.supabaseUserId;
    if (client == null || remoteId == null) return false;
    if (client.auth.currentUser?.id != remoteId) return false;

    try {
      final updated = await client
          .from('profiles')
          .update({
            'avatar': profile.avatar,
            'bio': profile.bio,
            'is_public': profile.isPublic,
          })
          .eq('id', remoteId)
          .select('id');
      if (updated.isEmpty) {
        // La fiche publique n'existe pas encore : on la crée en entier.
        await _upsertRemoteProfile(profile);
      }
      final profileId = profile.id;
      if (profileId != null) {
        final db = await _database.database;
        await db.update(
          'profiles',
          {'settings_dirty': 0},
          where: 'id = ?',
          whereArgs: [profileId],
        );
      }
      return true;
    } on supabase.AuthRetryableFetchException {
      return false;
    } on supabase.PostgrestException {
      return false;
    }
  }

  Future<supabase.AuthResponse> _signInRemote({
    required String pseudo,
    required String password,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw const AuthException('La connexion Supabase n’est pas configurée.');
    }
    return client.auth.signInWithPassword(
      email: _loginEmail(pseudo),
      password: password,
    );
  }

  Future<void> _upsertRemoteProfile(UserProfile profile) async {
    final client = _supabase;
    final remoteId = profile.supabaseUserId;
    if (client == null || remoteId == null) return;

    await client.from('profiles').upsert({
      'id': remoteId,
      'pseudo': profile.pseudo,
      'avatar': profile.avatar,
      'bio': profile.bio,
      'is_public': profile.isPublic,
      'created_at': profile.createdAt.toUtc().toIso8601String(),
    });
  }

  String _loginEmail(String pseudo) {
    final normalized = pseudo.trim().toLowerCase();
    final encoded = base64Url
        .encode(utf8.encode(normalized))
        .replaceAll('=', '');
    return 'u$encoded@users.showflix.invalid';
  }

  bool _isInvalidCredentials(supabase.AuthApiException error) {
    return error.message.toLowerCase().contains('invalid login credentials');
  }

  bool _isDuplicateAccount(supabase.AuthApiException error) {
    final message = error.message.toLowerCase();
    return message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('user already');
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt::$password')).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
