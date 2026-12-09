import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import 'app_providers.dart';

final authProvider = NotifierProvider<AuthNotifier, UserProfile?>(
  AuthNotifier.new,
);

/// Profil actuellement connecté (null tant qu'aucune connexion n'a eu lieu).
class AuthNotifier extends Notifier<UserProfile?> {
  bool _registrationInProgress = false;

  @override
  UserProfile? build() => null;

  bool get registrationInProgress => _registrationInProgress;

  void finishRegistrationFlow() {
    _registrationInProgress = false;
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    required bool darkMode,
  }) async {
    _registrationInProgress = true;
    try {
      final profile = await _repository.register(
        pseudo: pseudo,
        password: password,
        rememberMe: rememberMe,
        darkMode: darkMode,
      );
      state = profile;
      ref.invalidate(profilesProvider);
      return profile;
    } catch (_) {
      _registrationInProgress = false;
      rethrow;
    }
  }

  Future<UserProfile> login({
    required UserProfile profile,
    required String password,
    required bool rememberMe,
  }) async {
    final authenticated = await _repository.login(
      profile: profile,
      password: password,
      rememberMe: rememberMe,
    );
    state = authenticated;
    ref.invalidate(profilesProvider);
    return authenticated;
  }

  Future<UserProfile> loginByPseudo({
    required String pseudo,
    required String password,
    required bool rememberMe,
  }) async {
    final authenticated = await _repository.loginByPseudo(
      pseudo: pseudo,
      password: password,
      rememberMe: rememberMe,
    );
    state = authenticated;
    ref.invalidate(profilesProvider);
    return authenticated;
  }

  Future<UserProfile> loginRemembered(UserProfile profile) async {
    final authenticated = await _repository.loginRemembered(profile);
    state = authenticated;
    return authenticated;
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _repository.updateProfile(profile);
    if (state?.id == profile.id) {
      state = profile;
    }
    ref.invalidate(profilesProvider);
  }

  Future<void> updateCurrentProfile({
    Object? avatar = _unset,
    String? bio,
    String? pseudo,
    bool? rememberMe,
    bool? darkMode,
    bool? autoplayTrailers,
    bool? notificationsEnabled,
    bool? isPublic,
  }) async {
    final current = state;
    if (current == null) return;

    var updated = current.copyWith(
      avatar: avatar == _unset ? current.avatar : avatar as String?,
      bio: bio ?? current.bio,
      rememberMe: rememberMe ?? current.rememberMe,
      darkMode: darkMode ?? current.darkMode,
      autoplayTrailers: autoplayTrailers ?? current.autoplayTrailers,
      notificationsEnabled:
          notificationsEnabled ?? current.notificationsEnabled,
      isPublic: isPublic ?? current.isPublic,
    );

    if (pseudo != null && pseudo.trim() != current.pseudo) {
      await _repository.changePseudo(updated, pseudo.trim());
      updated = updated.copyWith(pseudo: pseudo.trim());
    }

    await _repository.updateProfile(updated);
    state = updated;
    ref.invalidate(profilesProvider);
  }

  Future<void> logout() async {
    state = null;
    ref.invalidate(profilesProvider);
  }

  Future<void> deleteAccount(String password) async {
    final current = state;
    if (current?.id == null) {
      throw const AuthException('Aucun compte connecté.');
    }
    final valid = await _repository.verifyPassword(current!, password);
    if (!valid) {
      throw const AuthException('Mot de passe incorrect.');
    }
    await _repository.deleteProfile(current.id!);
    state = null;
    ref.invalidate(profilesProvider);
  }
}

const _unset = Object();
