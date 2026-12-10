import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_config.dart';
import '../../core/app_palette.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/section_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(authProvider);
    final tmdb = ref.read(tmdbServiceProvider);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
          children: [
            Row(
              children: [
                SurfaceIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Retour au profil',
                  onPressed: () => context.go('/profil'),
                ),
                Expanded(
                  child: Text(
                    'Paramètres',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 16,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                const NotificationBell(),
              ],
            ),
            const SizedBox(height: 8),
            _SettingsCard(
              children: [
                InkWell(
                  onTap: () => context.push('/profil/modifier'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        AvatarView(
                          avatar: user?.avatar,
                          fallbackText: user?.pseudo ?? '?',
                          size: 40,
                          radius: 10,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            user?.pseudo ?? 'Profil',
                            style: GoogleFonts.oswald(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: palette.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SectionHeader(
              title: 'Apparence & lecture',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Mode sombre',
                  subtitle: 'Interface nuit profonde',
                  value: settings.isDark,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setDarkMode(value),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SwitchTile(
                  icon: Icons.play_circle_outline_rounded,
                  title: 'Lecture automatique',
                  subtitle: 'Bandes-annonces dans les fiches',
                  value: settings.autoplayTrailers,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setAutoplay(value),
                ),
              ],
            ),
            SectionHeader(
              title: 'Notifications & partage',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Rappels de sorties',
                  subtitle: 'Nouveaux épisodes suivis',
                  value: settings.notificationsEnabled,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setNotifications(value),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SwitchTile(
                  icon: Icons.visibility_outlined,
                  title: 'Liste publique',
                  subtitle: 'Accessible par vos amis',
                  value: settings.isPublic,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setPublic(value),
                ),
              ],
            ),
            SectionHeader(
              title: 'Recherche TMDB',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Clé API TMDB',
                  subtitle: tmdb.hasCredentials
                      ? (tmdb.isUsingCompiledKey
                            ? 'Clé fournie à la compilation (prioritaire).'
                            : 'Clé personnelle enregistrée sur cet appareil.')
                      : 'Ajoutez une clé pour pré-remplir vos fiches automatiquement.',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tmdb.hasCredentials
                          ? palette.successContainer
                          : palette.errorContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tmdb.hasCredentials ? 'Active' : 'Inactive',
                      style: GoogleFonts.oswald(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: tmdb.hasCredentials
                            ? palette.success
                            : palette.error,
                      ),
                    ),
                  ),
                  onTap: () => _showTmdbKeyDialog(context, ref),
                ),
              ],
            ),
            SectionHeader(
              title: 'Compte',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.account_circle_outlined,
                  title: 'Modifier l’avatar',
                  subtitle: '',
                  onTap: () => context.push('/avatar?source=settings'),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SettingsTile(
                  icon: Icons.insights_outlined,
                  title: 'Statistiques du compte',
                  subtitle: '',
                  onTap: () => context.push('/profil/statistiques'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SecondaryActionButton(
              label: 'Se déconnecter',
              icon: Icons.logout_rounded,
              onPressed: () => _logout(context, ref),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.errorContainer,
                  foregroundColor: palette.onErrorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _deleteAccount(context, ref),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Supprimer le compte'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Se déconnecter ?',
      message:
          'Votre collection reste enregistrée localement. Vous pourrez vous '
          'reconnecter avec votre pseudonyme et votre mot de passe.',
      confirmLabel: 'Déconnexion',
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;
    context.go('/login');
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (deleted == true && context.mounted) {
      context.go('/login');
    }
  }

  Future<void> _showTmdbKeyDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _TmdbKeyDialog(),
    );
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Réglage TMDB mis à jour.');
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.cardSurface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Row(
        children: [
          Icon(icon, size: 19, color: palette.primary),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.oswald(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        height: 1.35,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 19, color: palette.onSurfaceVariant),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.oswald(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.oswald(
                      fontSize: 10.5,
                      height: 1.35,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: palette.outline,
                      )),
          ],
        ),
      ),
    );
  }
}

class _TmdbKeyDialog extends ConsumerStatefulWidget {
  const _TmdbKeyDialog();

  @override
  ConsumerState<_TmdbKeyDialog> createState() => _TmdbKeyDialogState();
}

class _TmdbKeyDialogState extends ConsumerState<_TmdbKeyDialog> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString(ApiConfig.tmdbKeyPreference);
    _controller.text = saved ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(tmdbServiceProvider).saveManualKey(_controller.text);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final hasBuildKey =
        ApiConfig.tmdbApiKey.isNotEmpty || ApiConfig.tmdbReadToken.isNotEmpty;
    return AlertDialog(
      title: const Text('Clé API TMDB'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La recherche TMDB permet de pré-remplir automatiquement le nom, '
              'l’année, les genres, le casting, le synopsis et l’affiche.',
              style: GoogleFonts.oswald(
                fontSize: 13,
                height: 1.45,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            if (hasBuildKey) ...[
              Text(
                'Cette version utilise une clé fournie à la compilation. '
                'Elle est prioritaire : la clé enregistrée sur l’appareil est '
                'ignorée.',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  height: 1.45,
                  color: palette.success,
                ),
              ),
            ] else ...[
              Text(
                'Créez une clé API gratuite sur themoviedb.org, puis collez-la '
                'ci-dessous. Elle est stockée uniquement sur votre téléphone.',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  height: 1.45,
                  color: palette.outline,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                style: GoogleFonts.oswald(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Clé API v3',
                  prefixIcon: Icon(Icons.vpn_key_outlined, size: 19),
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
        if (!hasBuildKey)
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Enregistrer'),
          ),
      ],
    );
  }
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _controller = TextEditingController();
  bool _deleting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final password = _controller.text;
    if (password.isEmpty) {
      setState(() => _error = 'Saisissez votre mot de passe.');
      return;
    }
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).deleteAccount(password);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = 'Suppression impossible. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: const Text('Supprimer mon compte ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tous vos titres, notes, listes et amitiés seront définitivement '
            'effacés de cet appareil. Cette action est irréversible.',
            style: GoogleFonts.oswald(
              fontSize: 13,
              height: 1.45,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: true,
            autofocus: true,
            style: GoogleFonts.oswald(fontSize: 14),
            onSubmitted: (_) => _delete(),
            decoration: const InputDecoration(
              hintText: 'Mot de passe du profil',
              prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: GoogleFonts.oswald(fontSize: 12, color: palette.error),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _deleting ? null : _delete,
          style: FilledButton.styleFrom(backgroundColor: palette.error),
          child: _deleting
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Supprimer'),
        ),
      ],
    );
  }
}
