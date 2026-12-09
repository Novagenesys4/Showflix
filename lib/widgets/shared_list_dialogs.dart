import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/shared_list.dart';
import '../data/models/titre.dart';
import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../providers/social_providers.dart';
import 'app_fields.dart';
import 'app_snackbar.dart';

Future<SharedList?> showCreateSharedListDialog(
  BuildContext context,
  WidgetRef ref, {
  bool defaultPublic = true,
}) {
  return showDialog<SharedList>(
    context: context,
    builder: (_) => _CreateSharedListDialog(
      ref: ref,
      defaultPublic: defaultPublic,
    ),
  );
}

class _CreateSharedListDialog extends StatefulWidget {
  const _CreateSharedListDialog({required this.ref, required this.defaultPublic});

  final WidgetRef ref;
  final bool defaultPublic;

  @override
  State<_CreateSharedListDialog> createState() => _CreateSharedListDialogState();
}

class _CreateSharedListDialogState extends State<_CreateSharedListDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isPublic = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isPublic = widget.defaultPublic;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = widget.ref.read(authProvider);
    if (user?.id == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final list = await widget.ref
          .read(sharedListRepositoryProvider)
          .create(
            ownerId: user!.id!,
            nom: _nameController.text,
            description: _descriptionController.text,
            isPublic: _isPublic,
          );
      widget.ref.invalidate(mySharedListsProvider);
      if (!mounted) return;
      Navigator.of(context).pop(list);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible de créer la liste.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: const Text('Nouvelle liste partagée'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Donnez un nom à cette sélection. Vos amis pourront la consulter '
                'et importer les titres dans leur propre liste.',
                style: GoogleFonts.oswald(
                  fontSize: 13.5,
                  height: 1.45,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _nameController,
                label: 'Nom de la liste',
                hint: 'Ex. Soirée science-fiction',
                textInputAction: TextInputAction.next,
                autofocus: true,
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Nom obligatoire.';
                  if (name.length > 60) return '60 caractères maximum.';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _descriptionController,
                label: 'Description (optionnelle)',
                hint: 'Quelques mots sur cette sélection',
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              SwitchListTile.adaptive(
                value: _isPublic,
                onChanged: (value) => setState(() => _isPublic = value),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Visible par mes amis',
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
                subtitle: Text(
                  _isPublic
                      ? 'Les autres profils peuvent la consulter.'
                      : 'Vous seul pouvez la consulter.',
                  style: GoogleFonts.oswald(
                    fontSize: 11.5,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                Text(
                  _error!,
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    color: palette.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _saving ? null : _create,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
          child: _saving
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Créer la liste'),
        ),
      ],
    );
  }
}

Future<void> showAddToSharedListSheet(
  BuildContext context,
  WidgetRef ref,
  Titre titre,
) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, sheetRef, _) {
          final palette = AppPalette.of(context);
          final listsAsync = sheetRef.watch(mySharedListsProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ajouter à une liste partagée',
                    style: GoogleFonts.anton(
                      fontSize: 23,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    titre.nom,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ActionRowButton(
                    icon: Icons.add_rounded,
                    label: 'Créer une nouvelle liste',
                    onTap: () async {
                      final list = await showCreateSharedListDialog(
                        sheetContext,
                        sheetRef,
                      );
                      if (list?.id == null) return;
                      await sheetRef.read(sharedListRepositoryProvider).addTitre(
                            listId: list!.id!,
                            titre: titre,
                          );
                      sheetRef.invalidate(mySharedListsProvider);
                      sheetRef.invalidate(sharedListDetailProvider);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop(true);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: listsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, __) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'Impossible de charger vos listes.',
                          style: GoogleFonts.oswald(color: palette.error),
                        ),
                      ),
                      data: (lists) {
                        if (lists.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Vous n’avez encore aucune liste. Créez-en une '
                              'pour partager cette sélection.',
                              style: GoogleFonts.oswald(
                                fontSize: 13.5,
                                height: 1.45,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: lists.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final list = lists[index];
                            return Material(
                              color: palette.surfaceLow,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: list.id == null
                                    ? null
                                    : () async {
                                        await sheetRef
                                            .read(sharedListRepositoryProvider)
                                            .addTitre(
                                              listId: list.id!,
                                              titre: titre,
                                            );
                                        sheetRef
                                            .invalidate(mySharedListsProvider);
                                        sheetRef.invalidate(
                                          sharedListDetailProvider,
                                        );
                                        if (sheetContext.mounted) {
                                          Navigator.of(sheetContext)
                                              .pop(true);
                                        }
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.playlist_add_rounded,
                                        size: 20,
                                        color: palette.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              list.nom,
                                              style: GoogleFonts.oswald(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: palette.onSurface,
                                              ),
                                            ),
                                            Text(
                                              '${list.itemCount} titre(s) · ${list.isPublic ? 'partagée' : 'privée'}',
                                              style: GoogleFonts.oswald(
                                                fontSize: 11,
                                                color:
                                                    palette.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 20,
                                        color: palette.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  if (result == true && context.mounted) {
    AppSnackBar.show(
      context,
      '« ${titre.nom} » ajouté à la liste partagée.',
    );
  }
}

class ActionRowButton extends StatelessWidget {
  const ActionRowButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: palette.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: palette.outline,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showShareListsSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, sheetRef, _) {
          final palette = AppPalette.of(context);
          final listsAsync = sheetRef.watch(mySharedListsProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Partager ma liste',
                    style: GoogleFonts.anton(
                      fontSize: 24,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Une liste partagée est en lecture seule pour les autres. '
                    'Ils peuvent en importer les titres.',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      height: 1.45,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ActionRowButton(
                    icon: Icons.add_rounded,
                    label: 'Créer une liste partagée',
                    onTap: () async {
                      final list = await showCreateSharedListDialog(
                        sheetContext,
                        sheetRef,
                      );
                      if (list == null || !sheetContext.mounted) return;
                      Navigator.of(sheetContext).pop();
                      if (list.id != null) {
                        context.push('/liste/${list.id}');
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ActionRowButton(
                    icon: Icons.folder_shared_outlined,
                    label: 'Voir toutes mes listes',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/listes');
                    },
                  ),
                  const SizedBox(height: 8),
                  listsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (lists) {
                      if (lists.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Text(
                            'MES LISTES',
                            style: GoogleFonts.oswald(
                              fontSize: 10.5,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                              color: palette.secondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final list in lists.take(4))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: Icon(
                                Icons.playlist_play_rounded,
                                color: palette.primary,
                              ),
                              title: Text(
                                list.nom,
                                style: GoogleFonts.oswald(
                                  fontSize: 14,
                                  color: palette.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                '${list.itemCount} titre(s)',
                                style: GoogleFonts.oswald(
                                  fontSize: 11,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: palette.outline,
                              ),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                if (list.id != null) {
                                  context.push('/liste/${list.id}');
                                }
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
