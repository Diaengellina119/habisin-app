import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_notification.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/empty_state.dart';

/// S11 Notifikasi (PRD 10.5).
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    final itemId = notification.pantryItemId;
    if (itemId == null) return;
    final session = await ref.read(sessionControllerProvider.future);
    final userId = session.userId;
    if (userId == null) return;
    final item = await ref.read(pantryRepositoryProvider).byId(userId, itemId);
    if (!context.mounted) return;
    if (item == null) {
      showAppSnackBar(context, 'Bahan tidak ditemukan');
      return;
    }
    context.push('/item/$itemId');
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final session = await ref.read(sessionControllerProvider.future);
    final userId = session.userId;
    if (userId == null) return;
    await ref.read(notificationRepositoryProvider).markAllRead(userId);
    ref.read(dataVersionProvider.notifier).bump();
    if (!context.mounted) return;
    showAppSnackBar(context, 'Semua notifikasi ditandai sudah dibaca.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final hasUnread =
        (ref.watch(unreadNotificationsProvider).value ?? 0) > 0;

    return AppPage(
      title: 'Notifikasi',
      body: notifications.when(
        loading: () => const AppLoading(),
        error: (error, stackTrace) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              title: 'Belum ada notifikasi.',
              message: 'Pengingat H-2 dan H-1 akan muncul di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screen),
            itemCount: items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final item = items[index];
              return _NotificationRow(
                notification: item,
                onTap: () => _open(context, ref, item),
              );
            },
          );
        },
      ),
      bottom: FilledButton(
        onPressed: hasUnread ? () => _markAllRead(context, ref) : null,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
        ),
        child: const Text('Tandai Sudah Dibaca'),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: notification.pantryItemId == null ? null : onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.avatar,
            height: AppSizes.avatar,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              notification.kind == 'welcome'
                  ? Icons.waving_hand_outlined
                  : Icons.notifications_active_outlined,
              size: AppSizes.iconMedium,
              color: AppColors.primary700,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: notification.isRead
                            ? AppTextStyles.paragraph2Medium
                            : AppTextStyles.paragraph2SemiBold,
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: AppSizes.unreadDot,
                        height: AppSizes.unreadDot,
                        margin: const EdgeInsets.only(
                          left: AppSpacing.sm,
                          top: AppSpacing.xs,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.danger600,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notification.body,
                  style: AppTextStyles.label1Secondary,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppFormat.dateTime(notification.createdAt),
                  style: AppTextStyles.label1Secondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
