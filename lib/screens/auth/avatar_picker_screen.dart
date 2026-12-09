import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/showflix_logo.dart';

const _presetAvatars = <({String asset, String label})>[
  (asset: 'assets/avatars/avatar_4.png', label: 'Avatar Néon Violet'),
  (asset: 'assets/avatars/avatar_5.png', label: 'Avatar Musique & Ciné'),
  (asset: 'assets/avatars/cat.png', label: 'Avatar Chat Cinéphile'),
  (asset: 'assets/avatars/avatar_3.png', label: 'Avatar Astronaute'),
  (asset: 'assets/avatars/avatar_1.png', label: 'Avatar Réalisateur'),
  (asset: 'assets/avatars/avatar_6.png', label: 'Avatar Robot Popcorn'),
];

class AvatarPickerScreen extends ConsumerStatefulWidget {
  const AvatarPickerScreen({super.key, this.source = 'signup'});

  final String source;

  @override
  ConsumerState<AvatarPickerScreen> createState() => _AvatarPickerScreenState();
}

class _AvatarPickerScreenState extends ConsumerState<AvatarPickerScreen> {
  String? _selected;
  String? _hoveredAvatar;
  bool _saving = false;
  bool _initialized = false;

  bool get _isSignup => widget.source == 'signup';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _selected = ref.read(authProvider)?.avatar ?? _presetAvatars.first.asset;
      _initialized = true;
    }
  }

  Future<void> _importPhoto() async {
    try {
      final path = await ref
          .read(imageStorageProvider)
          .pickImage(folder: 'avatars');
      if (path == null || !mounted) return;
      setState(() {
        _selected = path;
        _hoveredAvatar = null;
      });
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible d’importer cette photo.',
        error: true,
      );
    }
  }

  Future<void> _save({bool skip = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (!skip) {
        await ref
            .read(authProvider.notifier)
            .updateCurrentProfile(avatar: _selected);
      }
      if (!mounted) return;
      if (_isSignup) {
        context.go('/accueil');
      } else {
        context.pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(
        context,
        'Impossible d’enregistrer l’avatar.',
        error: true,
      );
    }
  }

  Future<void> _backToRegistration() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authProvider.notifier)
          .updateCurrentProfile(avatar: _selected);
      if (!mounted) return;
      context.go('/register?returnFromAvatar=true');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(
        context,
        'Impossible d’enregistrer l’avatar.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    final previewText = user?.pseudo ?? '?';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, palette),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Choisissez votre avatar',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.anton(
                                fontSize: 28,
                                height: 36 / 28,
                                color: palette.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sélectionnez une photo de profil avant d’accéder à votre liste.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.oswald(
                                fontSize: 14,
                                height: 20 / 14,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            _buildPreview(palette, previewText),
                            const SizedBox(height: 12),
                            _buildImportButton(context, palette),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          container: true,
                          label: 'Galerie d’avatars',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Avatars Ciné & Séries',
                                style: GoogleFonts.oswald(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? palette.secondary
                                      : palette.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _presetAvatars.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                    ),
                                itemBuilder: (context, index) {
                                  final avatar = _presetAvatars[index];
                                  return _buildAvatarOption(
                                    avatar,
                                    palette,
                                    previewText,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _saving ? null : () => _save(),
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
                                    height: 20 / 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              child: _saving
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
                                            _isSignup
                                                ? 'Accéder à ma liste'
                                                : 'Enregistrer l’avatar',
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

  Widget _buildHeader(BuildContext context, AppPalette palette) {
    final backLabel = _isSignup ? 'Retour à l’inscription' : 'Retour';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: backLabel,
            child: Tooltip(
              message: backLabel,
              child: Material(
                color: palette.surfaceLow,
                shape: CircleBorder(
                  side: BorderSide(color: palette.outlineVariant),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _saving
                      ? null
                      : () {
                          if (_isSignup) {
                            _backToRegistration();
                          } else {
                            context.pop();
                          }
                        },
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const ShowFlixLogo(fontSize: 24),
          const Spacer(),
          TextButton(
            onPressed: _saving ? null : () => _save(skip: true),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                    ? palette.onSurface
                    : palette.onSurfaceVariant,
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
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
            child: Text(_isSignup ? 'Passer' : 'Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(AppPalette palette, String fallbackText) {
    String? selectedLabel;
    for (final avatar in _presetAvatars) {
      if (avatar.asset == _selected) {
        selectedLabel = avatar.label;
        break;
      }
    }

    return Semantics(
      image: true,
      label: selectedLabel ?? 'Photo de profil sélectionnée',
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                border: Border.all(color: palette.primary, width: 2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AvatarView(
                key: const ValueKey('selected-avatar-preview'),
                avatar: _selected,
                fallbackText: fallbackText,
                size: 108,
                radius: 10,
              ),
            ),
            Positioned(
              right: -8,
              bottom: -8,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.secondary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(Icons.check, size: 18, color: palette.onSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportButton(BuildContext context, AppPalette palette) {
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(3),
      child: InkWell(
        onTap: _saving ? null : _importPhoto,
        borderRadius: BorderRadius.circular(3),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: palette.outlineVariant),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_a_photo_outlined,
                size: 18,
                color: palette.primary,
              ),
              const SizedBox(width: 4),
              Text(
                'Importer une photo',
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: palette.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarOption(
    ({String asset, String label}) avatar,
    AppPalette palette,
    String fallbackText,
  ) {
    final selected = _selected == avatar.asset;
    final hovered = _hoveredAvatar == avatar.asset;

    return Semantics(
      button: true,
      selected: selected,
      label: avatar.label,
      child: Tooltip(
        message: avatar.label,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _saving
                ? null
                : () => setState(() {
                    _selected = avatar.asset;
                    _hoveredAvatar = null;
                  }),
            onHover: (value) =>
                setState(() => _hoveredAvatar = value ? avatar.asset : null),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              padding: EdgeInsets.all(selected ? 2 : 1),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected || hovered
                      ? palette.primary
                      : palette.outlineVariant,
                  width: selected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: LayoutBuilder(
                  builder: (context, constraints) => ExcludeSemantics(
                    child: AvatarView(
                      avatar: avatar.asset,
                      fallbackText: fallbackText,
                      size: constraints.maxWidth,
                      radius: 11,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
