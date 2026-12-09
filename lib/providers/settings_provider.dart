import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/app_settings.dart';
import '../data/models/user_profile.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _darkKey = 'settings_dark_mode';
  static const _autoplayKey = 'settings_autoplay';
  static const _notificationsKey = 'settings_notifications';
  static const _publicKey = 'settings_public';

  late SharedPreferences _preferences;

  @override
  AppSettings build() {
    _preferences = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      themeMode: (_preferences.getBool(_darkKey) ?? true)
          ? ThemeMode.dark
          : ThemeMode.light,
      autoplayTrailers: _preferences.getBool(_autoplayKey) ?? false,
      notificationsEnabled: _preferences.getBool(_notificationsKey) ?? true,
      isPublic: _preferences.getBool(_publicKey) ?? true,
    );
  }

  /// Applique les préférences du profil qui vient de se connecter.
  Future<void> applyFromProfile(UserProfile profile) async {
    state = AppSettings(
      themeMode: profile.darkMode ? ThemeMode.dark : ThemeMode.light,
      autoplayTrailers: profile.autoplayTrailers,
      notificationsEnabled: profile.notificationsEnabled,
      isPublic: profile.isPublic,
    );
    await _saveToPreferences();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setDarkMode(bool enabled) {
    return setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setAutoplay(bool enabled) async {
    state = state.copyWith(autoplayTrailers: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setPublic(bool enabled) async {
    state = state.copyWith(isPublic: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> _saveToPreferences() async {
    await _preferences.setBool(_darkKey, state.isDark);
    await _preferences.setBool(_autoplayKey, state.autoplayTrailers);
    await _preferences.setBool(_notificationsKey, state.notificationsEnabled);
    await _preferences.setBool(_publicKey, state.isPublic);
  }

  Future<void> _syncProfile() async {
    final user = ref.read(authProvider);
    if (user == null) return;
    await ref.read(authProvider.notifier).updateCurrentProfile(
          darkMode: state.isDark,
          autoplayTrailers: state.autoplayTrailers,
          notificationsEnabled: state.notificationsEnabled,
          isPublic: state.isPublic,
        );
  }
}
