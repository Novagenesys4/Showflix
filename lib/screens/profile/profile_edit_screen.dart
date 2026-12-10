import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/validators.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/section_header.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudoController = TextEditingController();
  final _bioController = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(authProvider);
      _pseudoController.text = user?.pseudo ?? '';
      _bioController.text = user?.bio ?? '';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).updateCurrentProfile(
            pseudo: _pseudoController.text,
            bio: _bioController.text.trim(),
          );
      if (!mounted) return;
      AppSnackBar.show(context, 'Profil mis à jour.');
      context.pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible de mettre à jour le profil.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Modifier le profil'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: Column(
                children: [
                  AvatarView(
                    avatar: user?.avatar,
                    fallbackText: user?.pseudo ?? '?',
                    size: 104,
                    radius: 52,
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => context.push('/avatar?source=settings'),
                    icon: const Icon(Icons.photo_camera_outlined, size: 17),
                    label: const Text('Changer la photo'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _pseudoController,
              label: 'Pseudonyme',
              hint: 'Votre prénom ou pseudo',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: Validators.pseudo,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _bioController,
              label: 'Bio (optionnelle)',
              hint: 'Vos genres préférés, votre rituel cinéma…',
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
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
            const SizedBox(height: 22),
            PrimaryActionButton(
              label: 'Enregistrer',
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: 20),
            const SectionLabel('À propos du profil'),
            SectionCard(
              child: Text(
                'Votre pseudonyme, votre bio et votre photo sont synchronisés '
                'avec votre compte en ligne. Leur visibilité dépend de votre '
                'réglage de confidentialité dans les paramètres.',
                style: GoogleFonts.oswald(
                  fontSize: 13,
                  height: 1.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
