import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../data/models/titre.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/titres_provider.dart';
import '../../services/tmdb_service.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/genre_selector.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/star_rating.dart';

class TitreFormScreen extends ConsumerStatefulWidget {
  const TitreFormScreen({super.key, this.titreId});

  final int? titreId;

  bool get isEditing => titreId != null;

  @override
  ConsumerState<TitreFormScreen> createState() => _TitreFormScreenState();
}

class _TitreFormScreenState extends ConsumerState<TitreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _anneeController = TextEditingController();
  final _dureeController = TextEditingController();
  final _realisateurController = TextEditingController();
  final _acteursController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _saisonController = TextEditingController();
  final _episodeController = TextEditingController();

  Titre? _existing;
  TitreType _type = TitreType.film;
  Set<String> _genres = <String>{};
  String _plateforme = 'Autre';
  bool _vu = false;
  double? _note;
  DateTime? _dateVisionnage;
  String? _imagePath;
  int? _tmdbId;

  bool _ready = false;
  bool _saving = false;
  bool _downloadingPoster = false;
  bool _genreError = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _anneeController.text = '${DateTime.now().year}';
    _dureeController.text = '90';
    if (widget.isEditing) {
      Future.microtask(_loadExisting);
    } else {
      _ready = true;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _anneeController.dispose();
    _dureeController.dispose();
    _realisateurController.dispose();
    _acteursController.dispose();
    _synopsisController.dispose();
    _saisonController.dispose();
    _episodeController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    try {
      final all = await ref.read(titresProvider.future);
      Titre? found;
      for (final titre in all) {
        if (titre.id == widget.titreId) {
          found = titre;
          break;
        }
      }
      if (found == null) {
        setState(() => _loadError = 'Ce titre est introuvable.');
        return;
      }
      _existing = found;
      _nomController.text = found.nom;
      _anneeController.text = found.annee == 0 ? '' : '${found.annee}';
      _dureeController.text = found.duree == 0 ? '' : '${found.duree}';
      _realisateurController.text = found.realisateur;
      _acteursController.text = found.acteurs;
      _synopsisController.text = found.synopsis;
      _saisonController.text = found.saison == null ? '' : '${found.saison}';
      _episodeController.text = found.episode == null ? '' : '${found.episode}';
      setState(() {
        _type = found!.type;
        _genres = found.genres.toSet();
        _plateforme = kPlatforms.contains(found.plateforme)
            ? found.plateforme
            : 'Autre';
        _vu = found.vu;
        _note = found.note;
        _dateVisionnage = found.dateVisionnage;
        _imagePath = found.imagePath;
        _tmdbId = found.tmdbId;
        _ready = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = 'Impossible de charger ce titre.');
    }
  }

  Future<void> _pickPoster() async {
    try {
      final path = await ref
          .read(imageStorageProvider)
          .pickImage(folder: 'posters');
      if (path == null || !mounted) return;
      setState(() => _imagePath = path);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible d’importer cette image.',
        error: true,
      );
    }
  }

  Future<void> _openTmdbSearch() async {
    final details = await showModalBottomSheet<TmdbTitleDetails>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TmdbSearchSheet(),
    );
    if (details == null || !mounted) return;
    await _applyTmdbDetails(details);
  }

  Future<void> _applyTmdbDetails(TmdbTitleDetails details) async {
    final result = details.searchResult;
    setState(() {
      _tmdbId = result.id;
      _type = result.type;
      _nomController.text = result.title;
      if (result.year != null) _anneeController.text = '${result.year}';
      _dureeController.text = '${details.duration}';
      _genres = details.genres.toSet();
      _plateforme = kPlatforms.contains(details.platform)
          ? details.platform
          : 'Autre';
      _realisateurController.text = details.director;
      _acteursController.text = details.actors;
      _synopsisController.text = details.synopsis;
      _saisonController.text = details.saison == null
          ? ''
          : '${details.saison}';
      _episodeController.text = details.episode == null
          ? ''
          : '${details.episode}';
      _genreError = false;
      _downloadingPoster = details.posterUrl != null;
    });

    if (details.posterUrl != null) {
      final path = await ref
          .read(imageStorageProvider)
          .saveNetworkImage(details.posterUrl!, folder: 'posters');
      if (!mounted) return;
      setState(() {
        if (path != null) _imagePath = path;
        _downloadingPoster = false;
      });
    }

    if (!mounted) return;
    AppSnackBar.show(context, 'Informations pré-remplies depuis TMDB.');
  }

  Future<void> _pickWatchDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateVisionnage ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Date de visionnage',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) setState(() => _dateVisionnage = picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_genres.isEmpty) {
      setState(() => _genreError = true);
      AppSnackBar.show(context, 'Choisissez au moins un genre.', error: true);
      return;
    }

    final user = ref.read(authProvider);
    if (user?.id == null) {
      AppSnackBar.show(context, 'Aucun profil connecté.', error: true);
      return;
    }

    final userId = user!.id!;
    final seen = _vu;
    final titre = Titre(
      id: _existing?.id,
      userId: userId,
      nom: _nomController.text.trim(),
      type: _type,
      genres: _genres.toList(),
      annee: int.tryParse(_anneeController.text.trim()) ?? 0,
      duree: int.tryParse(_dureeController.text.trim()) ?? 0,
      plateforme: _plateforme,
      realisateur: _realisateurController.text.trim(),
      acteurs: _acteursController.text.trim(),
      synopsis: _synopsisController.text.trim(),
      saison: _type == TitreType.serie
          ? int.tryParse(_saisonController.text.trim())
          : null,
      episode: _type == TitreType.serie
          ? int.tryParse(_episodeController.text.trim())
          : null,
      vu: seen,
      note: seen ? _note : null,
      dateVisionnage: seen ? (_dateVisionnage ?? DateTime.now()) : null,
      imagePath: _imagePath,
      tmdbId: _tmdbId,
      dateAjout: _existing?.dateAjout ?? DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      if (_existing == null) {
        final duplicate = await ref
            .read(titreRepositoryProvider)
            .hasDuplicate(
              userId: userId,
              nom: titre.nom,
              annee: titre.annee,
              tmdbId: titre.tmdbId,
            );
        if (duplicate && mounted) {
          final addAnyway = await showConfirmDialog(
            context,
            title: 'Titre déjà présent',
            message: 'Un titre similaire existe déjà dans votre collection. L’ajouter quand même ?',
            confirmLabel: 'Ajouter',
          );
          if (!addAnyway) {
            setState(() => _saving = false);
            return;
          }
        }
        await ref.read(titresProvider.notifier).add(titre);
        if (!mounted) return;
        // Ouvre l'onglet correspondant au statut du nouveau titre et efface
        // recherche/filtres : sans cela, la carte restait invisible tant que
        // l'utilisateur n'avait pas relancé l'application.
        ref.read(titreQueryProvider.notifier).reveal(titre.vu);
        ref.read(listRevealProvider.notifier).reveal();
        AppSnackBar.show(context, '« ${titre.nom} » ajouté à votre liste.');
      } else {
        await ref.read(titresProvider.notifier).updateTitre(titre);
        if (!mounted) return;
        AppSnackBar.show(context, '« ${titre.nom} » mis à jour.');
      }
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(
        context,
        'Impossible d’enregistrer le titre.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(widget.isEditing ? 'Modifier le titre' : 'Nouveau titre'),
      ),
      body: _buildBody(palette),
      bottomNavigationBar: _ready && _loadError == null
          ? Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              decoration: BoxDecoration(
                color: palette.background,
                border: Border(top: BorderSide(color: palette.outlineVariant)),
              ),
              child: SafeArea(
                top: false,
                child: PrimaryActionButton(
                  label: widget.isEditing
                      ? 'Enregistrer les modifications'
                      : 'Ajouter à ma liste',
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(AppPalette palette) {
    if (!_ready) {
      if (_loadError != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(fontSize: 14, color: palette.error),
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _TmdbBanner(onTap: _openTmdbSearch),
          SectionHeader(
            title: 'Affiche',
            padding: const EdgeInsets.only(top: 12, bottom: 6),
          ),
          _PosterPicker(
            imagePath: _imagePath,
            title: _nomController.text,
            downloading: _downloadingPoster,
            onPick: _pickPoster,
            onRemove: () => setState(() => _imagePath = null),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _nomController,
            label: 'Nom du film ou de la série',
            hint: 'Ex. Dune : Deuxième Partie',
            prefixIcon: Icons.movie_outlined,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: Validators.titreNom,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          SectionLabel('Type de contenu'),
          SegmentedButton<TitreType>(
            segments: const [
              ButtonSegment(
                value: TitreType.film,
                label: Text('Film'),
                icon: Icon(Icons.movie_outlined, size: 16),
              ),
              ButtonSegment(
                value: TitreType.serie,
                label: Text('Série'),
                icon: Icon(Icons.live_tv_outlined, size: 16),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (selection) {
              setState(() => _type = selection.first);
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: palette.secondary,
              selectedForegroundColor: palette.onSecondary,
              foregroundColor: palette.onSurfaceVariant,
              side: BorderSide(color: palette.outlineVariant),
              textStyle: GoogleFonts.oswald(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_type == TitreType.serie) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _saisonController,
                    label: 'Saison',
                    hint: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    controller: _episodeController,
                    label: 'Épisode',
                    hint: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GenreSelector(
                  selected: _genres,
                  label: 'Genre',
                  onChanged: (genres) {
                    setState(() {
                      _genres = genres;
                      _genreError = false;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: _anneeController,
                  label: 'Année',
                  hint: '2024',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.year,
                ),
              ),
            ],
          ),
          if (_genreError)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Sélectionnez au moins un genre.',
                style: GoogleFonts.oswald(fontSize: 11, color: palette.error),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _dureeController,
                  label: _type == TitreType.serie
                      ? 'Durée / épisode'
                      : 'Durée (min)',
                  hint: '120',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.duration,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppDropdownField<String>(
                  value: _plateforme,
                  items: kPlatforms,
                  label: 'Plateforme',
                  onChanged: (value) {
                    if (value != null) setState(() => _plateforme = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _realisateurController,
                  label: 'Réalisateur',
                  hint: 'Ex. Denis Villeneuve',
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: _acteursController,
                  label: 'Acteurs clés',
                  hint: 'Séparés par des virgules',
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _synopsisController,
            label: 'Synopsis',
            hint: 'Résumé de l’histoire…',
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
          ),
          SectionHeader(
            title: 'Statut',
            padding: const EdgeInsets.only(top: 10, bottom: 6),
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('À voir')),
              ButtonSegment(value: true, label: Text('Déjà vu')),
            ],
            selected: {_vu},
            onSelectionChanged: (selection) {
              setState(() {
                _vu = selection.first;
                if (_vu) _dateVisionnage ??= DateTime.now();
              });
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: palette.secondary,
              selectedForegroundColor: palette.onSecondary,
              foregroundColor: palette.onSurfaceVariant,
              side: BorderSide(color: palette.outlineVariant),
              textStyle: GoogleFonts.oswald(fontSize: 13),
            ),
          ),
          if (_vu) ...[
            const SizedBox(height: 10),
            SectionLabel('Date de visionnage'),
            InkWell(
              onTap: _pickWatchDate,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatShortDate(_dateVisionnage),
                        style: GoogleFonts.oswald(
                          fontSize: 13.5,
                          color: palette.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: palette.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Note sur 5',
                          style: GoogleFonts.oswald(
                            fontSize: 13,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${formatNote(_note)} / 5',
                        style: GoogleFonts.anton(
                          fontSize: 14,
                          color: palette.star,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StarRating(
                    value: _note,
                    size: 28,
                    spacing: 8,
                    onChanged: (value) => setState(() => _note = value),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TmdbBanner extends StatelessWidget {
  const _TmdbBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Remplissage auto',
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'TMDB · API',
                      style: GoogleFonts.oswald(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: palette.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: palette.onSurfaceVariant,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Rechercher un film ou une série',
                        style: GoogleFonts.oswald(
                          fontSize: 11,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: palette.primary,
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
}

class _PosterPicker extends StatelessWidget {
  const _PosterPicker({
    required this.imagePath,
    required this.title,
    required this.downloading,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final String title;
  final bool downloading;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final hasPoster = imagePath != null && imagePath!.isNotEmpty;
    return GestureDetector(
      onTap: downloading ? null : onPick,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: double.infinity,
          height: 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  border: Border.all(color: palette.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: hasPoster
                    ? PosterImage(path: imagePath, title: title)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: palette.surfaceContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 20,
                              color: palette.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ajouter une affiche',
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                          Text(
                            'Visible sur la carte du titre',
                            style: GoogleFonts.oswald(
                              fontSize: 10.5,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
              if (hasPoster)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Material(
                    color: palette.surfaceLowest.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Retirer l’affiche',
                      onPressed: downloading ? null : onRemove,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: palette.error,
                      ),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              if (downloading)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TmdbSearchSheet extends ConsumerStatefulWidget {
  const _TmdbSearchSheet();

  @override
  ConsumerState<_TmdbSearchSheet> createState() => _TmdbSearchSheetState();
}

class _TmdbSearchSheetState extends ConsumerState<_TmdbSearchSheet> {
  final _searchController = TextEditingController();
  final _keyController = TextEditingController();

  Timer? _debounce;
  List<TmdbSearchResult> _results = const [];
  bool _searching = false;
  int? _loadingId;
  bool _showKeyField = false;
  String? _error;
  bool _keySaved = false;

  TmdbService get _service => ref.read(tmdbServiceProvider);

  @override
  void initState() {
    super.initState();
    _showKeyField = !_service.hasCredentials;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(value));
  }

  Future<void> _search([String? value]) async {
    final query = (value ?? _searchController.text).trim();
    if (query.length < 2) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await _service.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _searching = false;
        _showKeyField = false;
      });
    } on TmdbException catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = error.message;
        if (error.missingKey) _showKeyField = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = 'Recherche impossible. Réessayez.';
      });
    }
  }

  Future<void> _saveKey() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      setState(() => _error = 'Collez votre clé API TMDB.');
      return;
    }
    await _service.saveManualKey(key);
    if (!mounted) return;
    setState(() {
      _keySaved = true;
      _showKeyField = false;
      _error = null;
    });
    if (_searchController.text.trim().length >= 2) {
      await _search();
    }
  }

  Future<void> _select(TmdbSearchResult result) async {
    if (_loadingId != null) return;
    setState(() {
      _loadingId = result.id;
      _error = null;
    });
    try {
      final details = await _service.details(result);
      if (!mounted) return;
      Navigator.of(context).pop(details);
    } on TmdbException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingId = null;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingId = null;
        _error = 'Impossible de charger les détails de ce titre.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rechercher sur TMDB',
            style: GoogleFonts.anton(fontSize: 25, color: palette.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'Les informations et l’affiche seront importées sur cet appareil.',
            style: GoogleFonts.oswald(
              fontSize: 12.5,
              height: 1.4,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            autofocus: _service.hasCredentials,
            onChanged: _onChanged,
            onSubmitted: _search,
            textInputAction: TextInputAction.search,
            style: GoogleFonts.oswald(fontSize: 14.5, color: palette.onSurface),
            decoration: InputDecoration(
              hintText: 'Titre d’un film ou d’une série…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      onPressed: _search,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                    ),
            ),
          ),
          if (_showKeyField) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clé API TMDB requise',
                    style: GoogleFonts.oswald(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Créez une clé gratuite sur themoviedb.org (Paramètres → API), '
                    'puis collez-la ici. Elle reste stockée sur votre téléphone.',
                    style: GoogleFonts.oswald(
                      fontSize: 11.5,
                      height: 1.4,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keyController,
                    obscureText: false,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Clé API v3',
                      prefixIcon: Icon(Icons.vpn_key_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saveKey,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Enregistrer la clé'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: palette.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error!,
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  color: palette.onErrorContainer,
                ),
              ),
            ),
          ],
          if (_keySaved)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Clé enregistrée. La recherche est maintenant active.',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  color: palette.success,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Flexible(
            child: _results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        _searching ? 'Recherche en cours…' : 'Tapez au moins deux caractères pour lancer la recherche.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.oswald(
                          fontSize: 12.5,
                          color: palette.outline,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => Divider(
                      color: palette.outlineVariant.withValues(alpha: 0.5),
                    ),
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      final loading = _loadingId == result.id;
                      return InkWell(
                        onTap: loading ? null : () => _select(result),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 2,
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  width: 46,
                                  height: 68,
                                  child: PosterImage(
                                    path: result.posterUrl,
                                    title: result.title,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      result.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.oswald(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      result.subtitle,
                                      style: GoogleFonts.oswald(
                                        fontSize: 11.5,
                                        color: palette.onSurfaceVariant,
                                      ),
                                    ),
                                    if (result.overview.trim().isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        result.overview,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.oswald(
                                          fontSize: 10.5,
                                          height: 1.35,
                                          color: palette.outline,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (loading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: palette.primary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
