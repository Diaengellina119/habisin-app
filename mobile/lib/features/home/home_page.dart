import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_session.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/article_card.dart';
import '../../shared/widgets/choice_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pantry_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';

/// S1 Beranda (PRD 10.5).
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  HomeFilter _filter = HomeFilter.today;

  Future<void> _refresh() async {
    ref.read(dataVersionProvider.notifier).bump();
    ref.invalidate(notificationPermissionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final session =
        ref.watch(sessionControllerProvider).value ?? const AppSession.empty();
    final now = DateTime.now();
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final pantry = ref.watch(activePantryProvider);
    final articles = ref.watch(articlesProvider);
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final permission = ref.watch(notificationPermissionProvider).value;

    final allItems = pantry.value ?? const [];
    final filtered = allItems
        .where((item) => inFilter(daysLeft(item.expiresAt, now), _filter))
        .toList(growable: false);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.lg,
            AppSpacing.screen,
            AppSpacing.xxxl,
          ),
          children: [
            _Header(
              session: session,
              unread: unread,
              onBell: () => context.push('/notifications'),
              onAvatar: () => context.push('/profile'),
            ),
            const SizedBox(height: AppSpacing.xl),
            _HeroCard(
              totals: ref.watch(homeTotalsProvider).value,
              onDetail: () => context.go('/impact'),
            ),
            if (permission == false) ...[
              const SizedBox(height: AppSpacing.md),
              AppBanner(
                message: 'Notifikasi dimatikan, pengingat tidak akan muncul.',
                icon: Icons.notifications_off_outlined,
                danger: true,
                actionLabel: 'Buka pengaturan',
                onAction: () async {
                  await ref
                      .read(notificationServiceProvider)
                      .openNotificationSettings();
                  ref.invalidate(notificationPermissionProvider);
                },
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Bahan Hampir Kedaluwarsa',
              actionLabel: 'Lihat Semua',
              onAction: () => context.push('/pantry'),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppChipRow(
              children: [
                for (final filter in HomeFilter.values)
                  AppChoiceChip(
                    label: _filterLabel(filter),
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (pantry.isLoading && pantry.value == null)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (allItems.isEmpty)
              const EmptyState(
                emoji: '🥬',
                title: 'Belum ada bahan',
                message: 'Ketuk + untuk mencatat belanjaanmu.',
              )
            else if (filtered.isEmpty)
              const EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'Tidak ada bahan untuk filter ini',
              )
            else
              Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    PantryCard(
                      item: filtered[i],
                      categories: categories,
                      now: now,
                      onTap: () => context.push('/item/${filtered[i].id}'),
                    ),
                  ],
                ],
              ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'Artikel'),
            const SizedBox(height: AppSpacing.md),
            if (articles.isLoading && articles.value == null)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Column(
                children: [
                  for (var i = 0;
                      i < (articles.value ?? const []).length;
                      i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    ArticleCard(
                      article: articles.value![i],
                      onTap: () => context.push('/article/${articles.value![i].id}'),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(HomeFilter filter) => switch (filter) {
        HomeFilter.today => 'Hari Ini',
        HomeFilter.tomorrow => 'Besok',
        HomeFilter.dayAfter => 'Lusa',
        HomeFilter.thisWeek => 'Minggu Ini',
      };
}

class _Header extends StatelessWidget {
  const _Header({
    required this.session,
    required this.unread,
    required this.onBell,
    required this.onAvatar,
  });

  final AppSession session;
  final int unread;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Buka profil',
          child: GestureDetector(
            onTap: onAvatar,
            child: UserAvatar(
              name: session.name,
              photoPath: session.photoPath,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hai, ${session.name ?? 'Sahabat'}!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subheading2SemiBold,
              ),
              Text(
                'Selamat Datang Kembali',
                style: AppTextStyles.label1Secondary,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onBell,
          tooltip: 'Notifikasi',
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_outlined, size: AppSizes.icon),
              if (unread > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: AppSizes.unreadDot,
                    height: AppSizes.unreadDot,
                    decoration: const BoxDecoration(
                      color: AppColors.danger600,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.totals, required this.onDetail});

  final Map<String, num>? totals;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final co2 = totals?['co2e'] ?? 0;
    final idr = totals?['idr'] ?? 0;

    return ClipRRect(
      borderRadius: AppRadius.cardBorder,
      child: Container(
        color: AppColors.primary500,
        child: Stack(
          children: [
            Positioned(
              right: -AppSpacing.xxl,
              top: -AppSpacing.xxl,
              child: Container(
                width: AppSizes.successIcon * 1.6,
                height: AppSizes.successIcon * 1.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary400.withValues(alpha: 0.3),
                    width: AppSpacing.sm,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total Emisi Karbon Berhasil Dihemat',
                          style: AppTextStyles.label1Medium.copyWith(
                            color: AppColors.primary100,
                          ),
                        ),
                      ),
                      Container(
                        width: AppSizes.avatar,
                        height: AppSizes.avatar,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary400.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.eco_outlined,
                          color: AppColors.primary100,
                          size: AppSizes.icon,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${AppFormat.carbonValue(co2)} kg CO₂e',
                    style: AppTextStyles.heading4Bold.copyWith(
                      color: AppColors.surface100,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Hemat ${AppFormat.rupiah(idr)}',
                    style: AppTextStyles.paragraph1SemiBold.copyWith(
                      color: AppColors.primary100,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onDetail,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.surface100,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Lihat Detail'),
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
