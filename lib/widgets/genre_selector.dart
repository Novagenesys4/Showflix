import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/titre.dart';
import 'app_buttons.dart';
import 'app_fields.dart';

class GenreSelector extends StatelessWidget {
  const GenreSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.label = 'Genre',
  });

  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final String label;

  Future<void> _open(BuildContext context) async {
    final result = await showGenreSelectorSheet(
      context,
      selected: selected,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: true),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: selected.isEmpty
                      ? Text(
                          'Choisir un ou plusieurs genres',
                          style: GoogleFonts.oswald(
                            fontSize: 15,
                            color: palette.outline,
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            for (final genre in selected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  genre,
                                  style: GoogleFonts.oswald(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: palette.onSecondaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: palette.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<Set<String>?> showGenreSelectorSheet(
  BuildContext context, {
  required Set<String> selected,
  String title = 'Genres',
}) {
  final palette = AppPalette.of(context);
  var working = {...selected};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.anton(
                            fontSize: 24,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => working.clear()),
                        child: const Text('Tout effacer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final genre in kGenres)
                            FilterChip(
                              selected: working.contains(genre),
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    working.add(genre);
                                  } else {
                                    working.remove(genre);
                                  }
                                });
                              },
                              avatar: working.contains(genre)
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: palette.secondary,
                                    )
                                  : null,
                              label: Text(genre),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: working.isEmpty
                          ? 'Aucun genre sélectionné'
                          : 'Valider (${working.length})',
                      icon: Icons.check_rounded,
                      onPressed: () =>
                          Navigator.of(sheetContext).pop({...working}),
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
}

Future<Set<String>?> showGenreFilterSheet(
  BuildContext context, {
  required List<String> genres,
  required Map<String, int> counts,
  required Set<String> selected,
}) {
  final palette = AppPalette.of(context);
  var working = {...selected};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Filtrer par genre',
                          style: GoogleFonts.anton(
                            fontSize: 24,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      if (working.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => working.clear()),
                          child: const Text('Effacer'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Touchez un ou plusieurs genres à afficher.',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (genres.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Ajoutez des titres pour voir apparaître vos genres.',
                        style: GoogleFonts.oswald(
                          fontSize: 14,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final genre in genres)
                              FilterChip(
                                selected: working.contains(genre),
                                onSelected: (value) {
                                  setState(() {
                                    if (value) {
                                      working.add(genre);
                                    } else {
                                      working.remove(genre);
                                    }
                                  });
                                },
                                label: Text(
                                  '${genre}${counts[genre] == null ? '' : ' · ${counts[genre]}'}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: 'Afficher les titres',
                      icon: Icons.tune_rounded,
                      onPressed: () =>
                          Navigator.of(sheetContext).pop({...working}),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(sheetContext).pop(<String>{}),
                      child: const Text('Réinitialiser le filtre'),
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
}
