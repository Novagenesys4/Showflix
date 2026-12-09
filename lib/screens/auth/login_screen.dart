import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/showflix_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _minimumTransitionDuration = Duration(milliseconds: 650);

  final _passwordController = TextEditingController();
  final _remotePseudoController = TextEditingController();
  final _passwordFocus = FocusNode();

  UserProfile? _selected;
  bool _remoteLoginMode = false;
  bool _rememberMe = false;
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _remotePseudoController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _selectProfile(UserProfile profile) async {
    if (profile.rememberMe) {
      await _loginRemembered(profile);
      return;
    }

    setState(() {
      _error = null;
      _passwordController.clear();
      _rememberMe = profile.rememberMe;
      _selected = profile;
      _submitting = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _passwordFocus.requestFocus();
    });
  }

  Future<void> _loginRemembered(UserProfile profile) async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _selected = profile;
      _passwordController.clear();
      _submitting = true;
      _error = null;
    });

    final transitionStartedAt = DateTime.now();
    try {
      _showLoginTransition(profile);
      final authenticated = await ref
          .read(authProvider.notifier)
          .loginRemembered(profile);
      await ref.read(settingsProvider.notifier).applyFromProfile(authenticated);
      await _waitForTransition(transitionStartedAt);
      if (!mounted) return;
      context.go('/accueil');
    } on AuthException catch (error) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = 'Connexion impossible. Réessayez.';
      });
    }
  }

  Future<void> _submitPassword() async {
    final profile = _selected;
    final remotePseudo = _remotePseudoController.text.trim();
    if ((!_remoteLoginMode && profile == null) ||
        (_remoteLoginMode && remotePseudo.isEmpty)) {
      setState(() => _error = 'Saisissez votre pseudonyme.');
      return;
    }
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = 'Saisissez votre mot de passe.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    final transitionStartedAt = DateTime.now();
    try {
      final transitionProfile =
          profile ??
          UserProfile(
            pseudo: remotePseudo,
            passwordHash: '',
            passwordSalt: '',
            createdAt: DateTime.now(),
          );
      _showLoginTransition(transitionProfile);
      final authenticated = _remoteLoginMode
          ? await ref
                .read(authProvider.notifier)
                .loginByPseudo(
                  pseudo: remotePseudo,
                  password: password,
                  rememberMe: _rememberMe,
                )
          : await ref
                .read(authProvider.notifier)
                .login(
                  profile: profile!,
                  password: password,
                  rememberMe: _rememberMe,
                );
      await ref.read(settingsProvider.notifier).applyFromProfile(authenticated);
      await _waitForTransition(transitionStartedAt);
      if (!mounted) return;
      context.go('/accueil');
    } on AuthException catch (error) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = 'Connexion impossible. Réessayez.';
      });
    }
  }

  void _showLoginTransition(UserProfile profile) {
    unawaited(context.push<void>('/connexion', extra: profile));
  }

  Future<void> _waitForTransition(DateTime startedAt) async {
    final remaining =
        _minimumTransitionDuration - DateTime.now().difference(startedAt);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }

  void _backToProfiles() {
    setState(() {
      _selected = null;
      _remoteLoginMode = false;
      _passwordController.clear();
      _remotePseudoController.clear();
      _error = null;
      _submitting = false;
    });
  }

  void _startRemoteLogin() {
    setState(() {
      _selected = null;
      _remoteLoginMode = true;
      _passwordController.clear();
      _remotePseudoController.clear();
      _rememberMe = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final profilesAsync = ref.watch(profilesProvider);
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _LoginHero(height: viewportHeight * .66),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 16, 0),
                      child: Row(
                        children: [
                          const ShowFlixLogo(fontSize: 27),
                          const Spacer(),
                          TextButton(
                            onPressed: _submitting
                                ? null
                                : () => context.go('/register'),
                            style: TextButton.styleFrom(
                              foregroundColor: palette.onSurface,
                              textStyle: GoogleFonts.oswald(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            child: const Text('S’inscrire'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.only(top: viewportHeight * .52),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: palette.background,
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 120),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeOut,
                              child: _selected == null
                                  ? _remoteLoginMode
                                        ? _buildRemoteLogin()
                                        : _buildProfilePicker(profilesAsync)
                                  : _buildPasswordStep(_selected!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePicker(AsyncValue<List<UserProfile>> profilesAsync) {
    final palette = AppPalette.of(context);
    return Column(
      key: const ValueKey('profile-picker'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bon retour',
          style: GoogleFonts.anton(
            fontSize: 22,
            height: 1.05,
            color: palette.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Connectez-vous pour retrouver vos films et séries.',
          style: GoogleFonts.oswald(
            fontSize: 14,
            height: 1.25,
            color: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        const AuthDividerLabel('Connectez-vous à votre compte'),
        const SizedBox(height: 8),
        profilesAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, __) => _profilesError(),
          data: (profiles) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profiles.isEmpty)
                  _noProfileCard()
                else
                  IgnorePointer(
                    ignoring: _submitting,
                    child: ProfileChoiceGrid(
                      profiles: profiles,
                      onSelect: _selectProfile,
                      onNew: () => context.go('/register'),
                    ),
                  ),
                if (profiles.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _startRemoteLogin,
                      child: const Text(
                        'Se connecter avec un compte d’un autre appareil',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Nouveau sur ShowFlix ?',
                        style: GoogleFonts.oswald(
                          fontSize: 13,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/register'),
                        style: TextButton.styleFrom(
                          foregroundColor: palette.onSurface,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 24),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: GoogleFonts.oswald(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: const Text(
                          'Créer un compte',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _noProfileCard() {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: palette.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.person_add_alt_1_rounded,
              color: palette.secondary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Aucun profil sur cet appareil',
            style: GoogleFonts.anton(fontSize: 20, color: palette.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            'Créez votre profil pour commencer votre collection.',
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 13.5,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PrimaryActionButton(
              label: 'Créer mon profil',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/register'),
              height: 46,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _startRemoteLogin,
            child: const Text('J’ai déjà un compte sur un autre appareil'),
          ),
        ],
      ),
    );
  }

  Widget _buildRemoteLogin() {
    final palette = AppPalette.of(context);
    return Column(
      key: const ValueKey('remote-login'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _submitting ? null : _backToProfiles,
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('Retour aux profils de cet appareil'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            foregroundColor: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Connexion multi-appareils',
          style: GoogleFonts.anton(fontSize: 22, color: palette.onSurface),
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _remotePseudoController,
          label: 'Pseudonyme',
          hint: 'Votre pseudonyme',
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordController,
          label: 'Mot de passe',
          hint: 'Votre mot de passe',
          obscureText: _obscure,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submitPassword(),
          prefixIcon: Icons.lock_outline_rounded,
          suffix: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        RememberMeTile(
          value: _rememberMe,
          onChanged: _submitting
              ? (_) {}
              : (value) => setState(() => _rememberMe = value),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: GoogleFonts.oswald(color: palette.error)),
        ],
        const SizedBox(height: 20),
        PrimaryActionButton(
          label: 'Se connecter',
          loading: _submitting,
          onPressed: _submitPassword,
        ),
        const SizedBox(height: 12),
        Text(
          'Cette première connexion nécessite Internet. Ensuite, vos données '
          'en cache resteront accessibles hors ligne.',
          textAlign: TextAlign.center,
          style: GoogleFonts.oswald(
            fontSize: 11,
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _profilesError() {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: palette.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Impossible de charger les profils.',
              style: GoogleFonts.oswald(fontSize: 13.5, color: palette.error),
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(profilesProvider),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStep(UserProfile profile) {
    final palette = AppPalette.of(context);
    return Column(
      key: ValueKey('password-${profile.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _submitting ? null : _backToProfiles,
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('Changer de profil'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            foregroundColor: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            AvatarView(
              avatar: profile.avatar,
              fallbackText: profile.pseudo,
              size: 64,
              radius: 18,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bon retour,',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    profile.pseudo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.anton(
                      fontSize: 27,
                      height: 1.1,
                      color: palette.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: _passwordController,
          label: 'Mot de passe',
          hint: 'Votre mot de passe',
          obscureText: _obscure,
          autofocus: true,
          focusNode: _passwordFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submitPassword(),
          prefixIcon: Icons.lock_outline_rounded,
          suffix: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        RememberMeTile(
          value: _rememberMe,
          onChanged: _submitting
              ? (_) {}
              : (value) => setState(() => _rememberMe = value),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: palette.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _error!,
              style: GoogleFonts.oswald(
                fontSize: 12.5,
                color: palette.onErrorContainer,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        PrimaryActionButton(
          label: 'Se connecter',
          loading: _submitting,
          onPressed: _submitPassword,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Votre profil local reste accessible hors ligne sur cet appareil.',
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
          ),
        ),
      ],
    );
  }
}

class ProfileChoiceGrid extends StatelessWidget {
  const ProfileChoiceGrid({
    super.key,
    required this.profiles,
    required this.onSelect,
    required this.onNew,
  });

  final List<UserProfile> profiles;
  final ValueChanged<UserProfile> onSelect;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = ((constraints.maxWidth - 24) / 3).clamp(78.0, 104.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final profile in profiles)
              ProfileChoiceTile(
                profile: profile,
                width: itemWidth,
                onTap: () => onSelect(profile),
              ),
            ProfileChoiceTile(width: itemWidth, onTap: onNew),
          ],
        );
      },
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topOpacity = isDark ? .4 : .65;
    final middleOpacity = isDark ? .75 : .85;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: 1.05,
              alignment: Alignment.topCenter,
              child: Image.asset(
                'assets/images/hero_login.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(gradient: BrandColors.gradient),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.background.withValues(alpha: topOpacity),
                    palette.background.withValues(alpha: middleOpacity),
                    palette.background,
                  ],
                  stops: const [0, .52, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileChoiceTile extends StatelessWidget {
  const ProfileChoiceTile({
    super.key,
    this.profile,
    required this.width,
    required this.onTap,
  });

  final UserProfile? profile;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isNew = profile == null;
    final selectedProfile = profile;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: width,
              height: width,
              decoration: BoxDecoration(
                color: isNew ? palette.surfaceLow : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isNew ? palette.outlineVariant : Colors.transparent,
                ),
              ),
              child: isNew
                  ? Icon(Icons.add_rounded, color: palette.onSurface, size: 28)
                  : AvatarView(
                      avatar: selectedProfile!.avatar,
                      fallbackText: selectedProfile.pseudo,
                      size: width,
                      radius: 5,
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isNew ? 'Nouveau' : profile!.pseudo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isNew ? palette.onSurfaceVariant : palette.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
