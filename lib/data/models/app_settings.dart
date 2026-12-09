import 'package:flutter/material.dart';

/// Préférences globales de l'application.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.autoplayTrailers = false,
    this.notificationsEnabled = true,
    this.isPublic = true,
  });

  final ThemeMode themeMode;
  final bool autoplayTrailers;
  final bool notificationsEnabled;
  final bool isPublic;

  bool get isDark => themeMode == ThemeMode.dark;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? autoplayTrailers,
    bool? notificationsEnabled,
    bool? isPublic,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      autoplayTrailers: autoplayTrailers ?? this.autoplayTrailers,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isPublic: isPublic ?? this.isPublic,
    );
  }
}
