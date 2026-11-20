import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Cangkang empat tab dengan tombol tambah di tengah (design.md 6.2).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: Semantics(
        button: true,
        label: 'Tambah bahan',
        child: FloatingActionButton(
          heroTag: 'add-pantry',
          onPressed: () => context.push('/add'),
          backgroundColor: AppColors.primary500,
          foregroundColor: AppColors.surface100,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppColors.surface100,
        elevation: 8,
        shadowColor: AppColors.text500.withValues(alpha: 0.12),
        shape: const CircularNotchedRectangle(),
        notchMargin: AppSpacing.sm,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: AppSizes.navBar,
          child: Row(
            children: [
              _NavItem(
                label: 'Beranda',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                selected: location == '/',
                onTap: () => context.go('/'),
              ),
              _NavItem(
                label: 'Resep',
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book,
                selected: location == '/recipes',
                onTap: () => context.go('/recipes'),
              ),
              const Expanded(child: SizedBox.shrink()),
              _NavItem(
                label: 'Ringkasan',
                icon: Icons.bar_chart_outlined,
                selectedIcon: Icons.bar_chart,
                selected: location == '/impact',
                onTap: () => context.go('/impact'),
              ),
              _NavItem(
                label: 'Pengaturan',
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                selected: location == '/settings',
                onTap: () => context.go('/settings'),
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
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary500 : AppColors.textSecondary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: AppSizes.navIndicator,
                width: AppSizes.touch,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary500 : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(selected ? selectedIcon : icon, size: AppSizes.icon, color: color),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label1SemiBold.copyWith(color: color),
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
