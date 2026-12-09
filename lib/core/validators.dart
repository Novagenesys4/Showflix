abstract final class Validators {
  static String? pseudo(String? value) {
    final pseudo = value?.trim() ?? '';
    if (pseudo.isEmpty) return 'Choisissez un pseudonyme.';
    if (pseudo.length < 2) return 'Le pseudonyme doit contenir au moins 2 caractères.';
    if (pseudo.length > 24) return '24 caractères maximum.';
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Saisissez un mot de passe.';
    if (password.length < 6) return '6 caractères minimum.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirmez le mot de passe.';
    if (value != password) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  static String? titreNom(String? value) {
    final nom = value?.trim() ?? '';
    if (nom.isEmpty) return 'Le nom du titre est obligatoire.';
    if (nom.length < 2) return 'Au moins 2 caractères.';
    if (nom.length > 120) return '120 caractères maximum.';
    return null;
  }

  static String? year(String? value) {
    final year = int.tryParse(value?.trim() ?? '');
    final maxYear = DateTime.now().year + 2;
    if (year == null) return 'Année invalide.';
    if (year < 1888 || year > maxYear) return 'Entre 1888 et $maxYear.';
    return null;
  }

  static String? duration(String? value) {
    final minutes = int.tryParse(value?.trim() ?? '');
    if (minutes == null || minutes <= 0) return 'Durée invalide.';
    if (minutes > 1440) return 'Durée trop longue.';
    return null;
  }

  static String? requiredShort(String? value, {String? message}) {
    if (value == null || value.trim().isEmpty) {
      return message ?? 'Champ obligatoire.';
    }
    return null;
  }
}
