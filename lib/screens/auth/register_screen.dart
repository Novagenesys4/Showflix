import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/validators.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/showflix_logo.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.returnFromAvatar = false});

  final bool returnFromAvatar;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

typedef RegisterScreen = SignupScreen;

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _pseudoController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _initialized = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    if (widget.returnFromAvatar) {
      final profile = ref.read(authProvider);
      _pseudoController.text = profile?.pseudo ?? '';
      _rememberMe = profile?.rememberMe ?? true;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (Validators.pseudo(_pseudoController.text) != null ||
        (!widget.returnFromAvatar &&
            Validators.password(_passwordController.text) != null)) {
      setState(() {
        _error = widget.returnFromAvatar
            ? 'Choisissez un prénom ou pseudo valide.'
            : 'Complétez tous les champs (mot de passe de 6 caractères minimum).';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      if (widget.returnFromAvatar) {
        await ref
            .read(authProvider.notifier)
            .updateCurrentProfile(
              pseudo: _pseudoController.text,
              rememberMe: _rememberMe,
            );
        if (!mounted) return;
        context.go('/avatar?source=signup');
        return;
      }

      final profile = await ref
          .read(authProvider.notifier)
          .register(
            pseudo: _pseudoController.text,
            password: _passwordController.text,
            rememberMe: _rememberMe,
            darkMode: ref.read(settingsProvider).isDark,
          );
      await ref.read(settingsProvider.notifier).applyFromProfile(profile);
      if (!mounted) return;
      context.go('/avatar?source=signup');
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Création du compte impossible. Réessayez.';
      });
    } finally {
      if (!widget.returnFromAvatar) {
        ref.read(authProvider.notifier).finishRegistrationFlow();
      }
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: palette.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SignupHero(height: viewportHeight * .58),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _pseudoController,
                          label: 'Prénom ou pseudo',
                          hint: 'Erza',
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          underline: true,
                          labelGap: 4,
                          labelColor: isDark
                              ? palette.secondary
                              : palette.primary,
                          hintFontSize: 16,
                          textStyle: GoogleFonts.oswald(
                            fontSize: 16,
                            height: 1.5,
                            color: palette.onSurface,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          onChanged: (_) => _clearError(),
                        ),
                        if (!widget.returnFromAvatar) ...[
                          const SizedBox(height: 16),
                          AppTextField(
                            controller: _passwordController,
                            label: 'Mot de passe',
                            hint: '6 caractères minimum',
                            keyboardType: TextInputType.visiblePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            autofillHints: const [AutofillHints.newPassword],
                            autocorrect: false,
                            enableSuggestions: false,
                            obscureText: _obscurePassword,
                            onChanged: (_) => _clearError(),
                            underline: true,
                            labelGap: 4,
                            labelColor: isDark
                                ? palette.secondary
                                : palette.primary,
                            hintFontSize: 16,
                            textStyle: GoogleFonts.oswald(
                              fontSize: 16,
                              height: 1.5,
                              color: palette.onSurface,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            suffix: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Afficher le mot de passe'
                                  : 'Masquer le mot de passe',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 36,
                              ),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 120),
                                child: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  key: ValueKey(_obscurePassword),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Une connexion Internet est nécessaire pour créer '
                            'et vérifier votre pseudo. Le compte sera ensuite '
                            'conservé sur cet appareil pour un usage hors ligne.',
                            style: GoogleFonts.oswald(
                              fontSize: 11.5,
                              height: 1.4,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Theme(
                          data: Theme.of(context).copyWith(
                            checkboxTheme: CheckboxThemeData(
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) =>
                                    states.contains(WidgetState.selected)
                                    ? palette.primary
                                    : palette.surfaceLow,
                              ),
                              checkColor: const WidgetStatePropertyAll(
                                Colors.white,
                              ),
                              side: BorderSide(color: palette.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: RememberMeTile(
                              value: _rememberMe,
                              compact: true,
                              onChanged: _submitting
                                  ? (_) {}
                                  : (value) =>
                                        setState(() => _rememberMe = value),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            label: _error,
                            child: ExcludeSemantics(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.errorContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _error!,
                                  style: GoogleFonts.oswald(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: palette.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Center(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ButtonStyle(
                                minimumSize: const WidgetStatePropertyAll(
                                  Size(0, 48),
                                ),
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 24),
                                ),
                                elevation: const WidgetStatePropertyAll(0),
                                shape: const WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(3),
                                    ),
                                  ),
                                ),
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.primary
                                            : palette.primaryContainer;
                                      }
                                      return isDark
                                          ? palette.primaryContainer
                                          : palette.primary;
                                    }),
                                foregroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.onPrimary
                                            : palette.onPrimaryContainer;
                                      }
                                      return isDark
                                          ? palette.onPrimaryContainer
                                          : palette.onPrimary;
                                    }),
                                textStyle: WidgetStatePropertyAll(
                                  GoogleFonts.oswald(
                                    fontSize: 16,
                                    height: 1.25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            widget.returnFromAvatar
                                                ? 'Continuer vers mon avatar'
                                                : 'Commencer sur ShowFlix',
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        if (!widget.returnFromAvatar) ...[
                          const SizedBox(height: 8),
                          Center(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Déjà un compte ? ',
                                  style: GoogleFonts.oswald(
                                    fontSize: 14,
                                    height: 20 / 14,
                                    color: palette.onSurfaceVariant,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _submitting
                                      ? null
                                      : () => context.go('/login'),
                                  style: ButtonStyle(
                                    foregroundColor:
                                        WidgetStateProperty.resolveWith(
                                          (states) =>
                                              states.contains(
                                                    WidgetState.hovered,
                                                  ) ||
                                                  states.contains(
                                                    WidgetState.pressed,
                                                  )
                                              ? palette.primary
                                              : palette.onSurface,
                                        ),
                                    padding: const WidgetStatePropertyAll(
                                      EdgeInsets.symmetric(horizontal: 4),
                                    ),
                                    minimumSize: const WidgetStatePropertyAll(
                                      Size(0, 44),
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: WidgetStatePropertyAll(
                                      GoogleFonts.oswald(
                                        fontSize: 14,
                                        height: 20 / 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'Se connecter',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      decorationThickness: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignupHero extends StatelessWidget {
  const _SignupHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = palette.background;

    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: 1.05,
              child: Image.asset(
                'assets/images/hero_login.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    background.withValues(alpha: isDark ? .4 : .65),
                    background.withValues(alpha: isDark ? .8 : .85),
                    background,
                  ],
                  stops: const [0, .5, 1],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 24,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: const ShowFlixLogo(fontSize: 24),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      style: ButtonStyle(
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) =>
                              states.contains(WidgetState.hovered) ||
                                  states.contains(WidgetState.pressed)
                              ? palette.primary
                              : palette.onSurface,
                        ),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 8),
                        ),
                        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                        textStyle: WidgetStatePropertyAll(
                          GoogleFonts.oswald(
                            fontSize: 14,
                            height: 18 / 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      child: const Text('Se connecter'),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Créer un compte',
                    style: GoogleFonts.anton(
                      fontSize: 22,
                      height: 28 / 22,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Organisez vos films et séries en quelques secondes.',
                    style: GoogleFonts.oswald(
                      fontSize: 14,
                      height: 20 / 14,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
