import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/social_providers.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/info_row.dart';
import '../../widgets/section_header.dart';

class AccountStatsScreen extends ConsumerWidget {
  const AccountStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    final dashboard = ref.watch(dashboardProvider).value;
    final friendsCount = ref.watch(friendsCountProvider).value ?? 0;
    final listsCount = ref.watch(mySharedListsProvider).value?.length ?? 0;

    final days = user == null
        ? 0
        : DateTime.now().difference(user.createdAt).inDays;
    final totalMinutes = dashboard == null
        ? 0
        : dashboard.watchedMinutes + dashboard.remainingMinutes;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Statistiques du compte'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          Row(
            children: [
              AvatarView(
                avatar: user?.avatar,
                fallbackText: user?.pseudo ?? '?',
                size: 56,
                radius: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.pseudo ?? 'Profil',
                      style: GoogleFonts.anton(
                        fontSize: 24,
                        height: 1.1,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      user == null
                          ? ''
                          : 'Inscrit le ${formatFrenchDate(user.createdAt)}',
                      style: GoogleFonts.oswald(
                        fontSize: 11.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Text(
                  '100 % LOCAL',
                  style: GoogleFonts.oswald(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          SectionHeader(title: 'Ma collection'),
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.movie_filter_outlined,
                  label: 'Titres enregistrés',
                  value: '${dashboard?.totalCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.done_all_rounded,
                  label: 'Films et séries vus',
                  value: '${dashboard?.seenCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.bookmark_border_rounded,
                  label: 'En attente',
                  value: '${dashboard?.toSeeCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.star_rounded,
                  label: 'Note moyenne',
                  value: dashboard?.averageNote == null
                      ? '—'
                      : '${formatNote(dashboard!.averageNote)} / 5',
                ),
                InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Temps visionné',
                  value: formatTotalDuration(dashboard?.watchedMinutes ?? 0),
                  showDivider: false,
                ),
              ],
            ),
          ),
          SectionHeader(title: 'Temps & partage'),
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.hourglass_bottom_rounded,
                  label: 'Temps restant à voir',
                  value: formatTotalDuration(dashboard?.remainingMinutes ?? 0),
                ),
                InfoRow(
                  icon: Icons.av_timer_rounded,
                  label: 'Durée totale de la collection',
                  value: formatTotalDuration(totalMinutes),
                ),
                InfoRow(
                  icon: Icons.folder_shared_outlined,
                  label: 'Listes partagées',
                  value: '$listsCount',
                ),
                InfoRow(
                  icon: Icons.people_outline_rounded,
                  label: 'Amis',
                  value: '$friendsCount',
                ),
                InfoRow(
                  icon: Icons.cake_outlined,
                  label: 'Ancienneté du compte',
                  value: days <= 0
                      ? 'Aujourd’hui'
                      : formatCount(days, 'jour'),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 19,
                  color: palette.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Toutes ces statistiques sont calculées sur votre appareil à '
                    'partir de vos titres. Aucun serveur, aucun compte en ligne, '
                    'aucune synchronisation.',
                    style: GoogleFonts.oswald(
                      fontSize: 12,
                      height: 1.5,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
