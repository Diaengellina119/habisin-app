import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_session.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/article_card.dart';
import '../../shared/widgets/choice_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pantry_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';
import 'home_hero_card_v2.dart';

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
            HomeHeroCardV2(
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
              photoUrl: session.photoUrl,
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
