import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    var selected = 0;
    if (location.startsWith('/stats')) {
      selected = 1;
    } else if (location.startsWith('/reglages')) {
      selected = 3;
    } else if (location.startsWith('/profil')) {
      selected = 4;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: _ShowFlixBottomBar(
        selectedIndex: selected,
        onSelect: (index) {
          switch (index) {
            case 0:
              context.go('/accueil');
            case 1:
              context.go('/stats');
            case 3:
              context.go('/reglages');
            case 4:
              context.go('/profil');
          }
        },
        onAdd: () => context.push('/titre/ajouter'),
      ),
    );
  }
}

class _ShowFlixBottomBar extends StatelessWidget {
  const _ShowFlixBottomBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.onAdd,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.cardSurface(context),
        border: Border(
          top: BorderSide(color: palette.outlineVariant.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Row(
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Accueil',
                    active: selectedIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                  _NavItem(
                    icon: Icons.bar_chart_outlined,
                    activeIcon: Icons.bar_chart_rounded,
                    label: 'Stats',
                    active: selectedIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                  const Expanded(child: SizedBox()),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    label: 'Réglages',
                    active: selectedIndex == 3,
                    onTap: () => onSelect(3),
                  ),
                  _NavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profil',
                    active: selectedIndex == 4,
                    onTap: () => onSelect(4),
                  ),
                ],
              ),
              Positioned(
                top: -16,
                child: Semantics(
                  button: true,
                  label: 'Ajouter un titre',
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? palette.primaryContainer
                            : palette.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.surface, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColors.purple.withValues(alpha: 0.38),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 28,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? palette.onPrimaryContainer
                            : palette.onPrimary,
                      ),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final color = active ? palette.onSurface : palette.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 21, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
