import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/remote/api_client.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/app_text_field.dart';

/// S7 Pengaturan (PRD 10.10).
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String? _busy;

  Future<void> _run(String key, Future<void> Function() task) async {
    if (_busy != null) return;
    setState(() => _busy = key);
    try {
      await task();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<int?> _activeUserId() async {
    final session = await ref.read(sessionControllerProvider.future);
    return session.userId;
  }

  Future<void> _toggleNotifications(bool enabled) async {
    await ref
        .read(databaseProvider)
        .setMeta(AppConstants.metaNotifEnabled, enabled ? '1' : '0');
    ref.read(dataVersionProvider.notifier).bump();

    if (!enabled) {
      await ref.read(notificationServiceProvider).cancelAll();
      if (!mounted) return;
      showAppSnackBar(context, 'Notifikasi dimatikan.');
      return;
    }

    final granted =
        await ref.read(notificationServiceProvider).requestPermission();
    ref.invalidate(notificationPermissionProvider);
    final userId = await _activeUserId();
    if (userId != null) {
      final active = await ref.read(pantryRepositoryProvider).active(userId);
      await ref.read(notificationServiceProvider).rescheduleAll(active);
    }
    if (!mounted) return;
    showAppSnackBar(
      context,
      granted
          ? 'Notifikasi diaktifkan.'
          : 'Notifikasi dimatikan, pengingat tidak akan muncul.',
    );
  }

  Future<void> _backup() async {
    final userId = await _activeUserId();
    if (userId == null) return;
    final repository = ref.read(backupRepositoryProvider);
    final count = await ref.read(pantryRepositoryProvider).countAll(userId);
    if (count == 0) {
      if (!mounted) return;
      showAppSnackBar(context, 'Belum ada bahan untuk dicadangkan.');
      return;
    }
    final last = await repository.lastBackupAt();
    if (!mounted) return;
    final confirmed = await showAppDialog(
      context,
      title: 'Cadangkan sekarang?',
      message: last == null
          ? 'Data bahan di HP ini akan diunggah ke server.'
          : 'Cadangan sebelumnya (${AppFormat.dateTime(last)}) akan diganti.',
      confirmLabel: 'Cadangkan',
      icon: Icons.cloud_upload_outlined,
    );
    if (!confirmed || !mounted) return;

    await _run('backup', () async {
      try {
        final saved = await repository.backup(userId);
        ref.read(dataVersionProvider.notifier).bump();
        if (!mounted) return;
        showAppSnackBar(context, 'Cadangan berhasil. $saved bahan tersimpan.');
      } on ApiException {
        if (!mounted) return;
        showAppSnackBar(context, 'Cadangan gagal, coba lagi.');
      }
    });
  }

  Future<void> _restore() async {
    final userId = await _activeUserId();
    if (userId == null) return;

    await _run('restore', () async {
      try {
        final repository = ref.read(backupRepositoryProvider);
        final payload = await repository.fetch(userId);
        if (!mounted) return;
        if (payload.items.isEmpty) {
          showAppSnackBar(context, 'Belum ada cadangan di server.');
          return;
        }
        final localCount =
            await ref.read(pantryRepositoryProvider).countAll(userId);
        if (!mounted) return;
        final when = payload.backedUpAt ?? DateTime.now();
        final confirmed = await showAppDialog(
          context,
          title: 'Pulihkan cadangan?',
          message:
              'Data di HP ini ($localCount bahan) akan diganti dengan cadangan '
              '${AppFormat.dateTime(when)} (${payload.items.length} bahan).',
          confirmLabel: 'Pulihkan',
          icon: Icons.cloud_download_outlined,
        );
        if (!confirmed || !mounted) return;
        await repository.restore(userId, payload.items);
        ref.read(dataVersionProvider.notifier).bump();
        if (!mounted) return;
        showAppSnackBar(context, 'Cadangan dipulihkan.');
      } on ApiException {
        if (!mounted) return;
        showAppSnackBar(context, 'Pemulihan gagal, coba lagi.');
      }
    });
  }

  Future<void> _syncCatalog() async {
    await _run('sync', () async {
      try {
        final result = await ref.read(catalogSyncServiceProvider).sync();
        ref.invalidate(categoriesProvider);
        ref.invalidate(ingredientsProvider);
        ref.invalidate(articlesProvider);
        ref.invalidate(articleProvider);
        ref.invalidate(recipesWithIngredientProvider);
        ref.read(dataVersionProvider.notifier).bump();
        if (!mounted) return;
        showAppSnackBar(
          context,
          result.updated
              ? 'Katalog diperbarui.'
              : 'Katalog sudah versi terbaru.',
        );
      } on ApiException {
        if (!mounted) return;
        showAppSnackBar(
          context,
          'Tidak bisa terhubung ke server. Katalog lokal tetap dipakai.',
        );
      }
    });
  }

  Future<void> _editBaseUrl(String current) async {
    final controller = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alamat Server'),
        content: SingleChildScrollView(
          child: AppTextField(
            label: 'URL API',
            controller: controller,
            hint: AppConstants.defaultApiBaseUrl,
            keyboardType: TextInputType.url,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    await ref.read(apiClientProvider).updateBaseUrl(result);
    ref.invalidate(apiBaseUrlProvider);
    if (!mounted) return;
    showAppSnackBar(context, 'Alamat server disimpan.');
  }

  Future<void> _requestPermission() async {
    final granted =
        await ref.read(notificationServiceProvider).requestPermission();
    ref.invalidate(notificationPermissionProvider);
    if (granted) {
      final userId = await _activeUserId();
      if (userId != null) {
        final active = await ref.read(pantryRepositoryProvider).active(userId);
        await ref.read(notificationServiceProvider).rescheduleAll(active);
      }
    } else {
      await ref.read(notificationServiceProvider).openNotificationSettings();
    }
    if (!mounted) return;
    showAppSnackBar(
      context,
      granted
          ? 'Izin notifikasi diberikan.'
          : 'Notifikasi dimatikan, pengingat tidak akan muncul.',
    );
  }

  Future<void> _testNotification() async {
    final items = ref.read(activePantryProvider).value ?? const [];
    final sorted = [...items]
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    await ref
        .read(notificationServiceProvider)
        .showTest(sorted.isEmpty ? null : sorted.first);
    if (!mounted) return;
    showAppSnackBar(context, 'Notifikasi contoh dikirim.');
  }

  Future<void> _logout() async {
    final confirmed = await showAppDialog(
      context,
      title: 'Keluar?',
      message:
          'Data di HP ini tetap tersimpan dan pengingat akun ini dimatikan.',
      confirmLabel: 'Keluar',
      destructive: true,
      icon: Icons.logout,
    );
    if (!confirmed || !mounted) return;
    await ref.read(sessionControllerProvider.notifier).logout();
    ref.read(dataVersionProvider.notifier).bump();
    if (!mounted) return;
    context.go('/login');
  }

  Future<void> _relogin() async {
    await ref.read(sessionControllerProvider.notifier).logout();
    ref.read(dataVersionProvider.notifier).bump();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider).value;
    final tokenExpired = session?.tokenExpired ?? false;
    final permission = ref.watch(notificationPermissionProvider).value;
    final notifEnabled = ref.watch(notificationEnabledProvider).value ?? true;
    final lastBackup = ref.watch(lastBackupProvider).value;
    final baseUrl =
        ref.watch(apiBaseUrlProvider).value ?? AppConstants.defaultApiBaseUrl;
    final catalogInfo = ref.watch(catalogInfoProvider).value;
    final version = ref.watch(appVersionProvider).value ?? '...';
    final itemCount = ref.watch(pantryCountProvider).value ?? 0;
    final lastSync = catalogInfo?.lastSync;
    final canBackup = !tokenExpired && itemCount > 0 && _busy == null;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.lg,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          Text('Pengaturan', style: AppTextStyles.heading4Bold),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Atur pengingat, akun, dan cadangan datamu.',
            style: AppTextStyles.paragraph2Secondary,
          ),
          if (tokenExpired) ...[
            const SizedBox(height: AppSpacing.lg),
            AppBanner(
              message: 'Sesi berakhir. Masuk ulang untuk mencadangkan data.',
              icon: Icons.lock_outline,
              danger: true,
              actionLabel: 'Masuk ulang',
              onAction: _relogin,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _SettingsSection(
            title: 'Umum',
            children: [
              _SettingsRow(
                icon: Icons.notifications_outlined,
                title: 'Notifikasi',
                subtitle: notifEnabled
                    ? 'Pengingat H-2 dan H-1 aktif'
                    : 'Seluruh pengingat dimatikan',
                trailing: Switch(
                  value: notifEnabled,
                  onChanged: _busy == null ? _toggleNotifications : null,
                ),
              ),
              _SettingsRow(
                icon: Icons.language,
                title: 'Bahasa',
                value: 'Bahasa Indonesia',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingsSection(
            title: 'Akun dan Privasi',
            children: [
              _SettingsRow(
                icon: Icons.person_outline,
                title: 'Profil Saya',
                subtitle: session?.name,
                onTap: tokenExpired || _busy != null
                    ? null
                    : () => context.push('/profile'),
              ),
              _SettingsRow(
                icon: Icons.lock_outline,
                title: 'Ubah Kata Sandi',
                onTap: tokenExpired || _busy != null
                    ? null
                    : () => context.push('/change-password'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingsSection(
            title: 'Data',
            children: [
              _SettingsRow(
                icon: Icons.cloud_upload_outlined,
                title: 'Cadangkan sekarang',
                subtitle: itemCount == 0
                    ? 'Belum ada bahan untuk dicadangkan'
                    : '$itemCount bahan di HP ini',
                trailing: _busy == 'backup'
                    ? const _RowSpinner()
                    : null,
                onTap: canBackup ? _backup : null,
              ),
              _SettingsRow(
                icon: Icons.cloud_download_outlined,
                title: 'Pulihkan dari cadangan',
                subtitle: 'Ganti seluruh data lokal dengan cadangan terakhir',
                trailing: _busy == 'restore'
                    ? const _RowSpinner()
                    : null,
                onTap: tokenExpired || _busy != null ? null : _restore,
              ),
              _SettingsRow(
                icon: Icons.history,
                title: 'Cadangan terakhir',
                value: lastBackup == null
                    ? 'Belum pernah'
                    : AppFormat.dateTime(lastBackup),
              ),
              _SettingsRow(
                icon: Icons.sync,
                title: 'Sinkronkan katalog',
                subtitle: lastSync == null
                    ? 'Versi ${catalogInfo?.version ?? 0} • Belum pernah'
                    : 'Versi ${catalogInfo?.version ?? 0} • '
                        '${AppFormat.dateTime(lastSync)}',
                trailing:
                    _busy == 'sync' ? const _RowSpinner() : null,
                onTap: _busy == null ? _syncCatalog : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingsSection(
            title: 'Pengembangan',
            children: [
              _SettingsRow(
                icon: Icons.dns_outlined,
                title: 'Alamat server',
                subtitle: baseUrl,
                onTap: _busy == null ? () => _editBaseUrl(baseUrl) : null,
              ),
              _SettingsRow(
                icon: Icons.notifications_active_outlined,
                title: 'Izin notifikasi',
                value: permission == null
                    ? 'Memeriksa...'
                    : permission
                        ? 'Diizinkan'
                        : 'Belum diizinkan',
                onTap: _busy == null ? _requestPermission : null,
              ),
              _SettingsRow(
                icon: Icons.send_outlined,
                title: 'Tes notifikasi',
                subtitle: 'Kirim contoh pengingat memakai bahan terdekat',
                onTap: _busy == null ? _testNotification : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingsSection(
            title: 'Tentang Aplikasi',
            children: [
              _SettingsRow(
                icon: Icons.info_outline,
                title: 'Versi Aplikasi',
                value: version,
              ),
              _SettingsRow(
                icon: Icons.description_outlined,
                title: 'Kebijakan Privasi',
                onTap: () => context.push('/privacy'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: _busy == null ? _logout : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger600,
              minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
            ),
            child: const Text('Keluar'),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Habisin v$version • Offline-First Android',
            textAlign: TextAlign.center,
            style: AppTextStyles.label1Secondary,
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(const Divider(height: AppSizes.hairline));
      }
      items.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: AppTextStyles.label1SemiBold.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.settingRow),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AppSizes.icon,
                  color: AppColors.text500,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: AppTextStyles.paragraph2Medium),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label1Secondary,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (value != null)
                  Text(
                    value!,
                    style: AppTextStyles.label1Medium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (trailing != null) trailing!,
                if (onTap != null && trailing == null)
                  const Icon(
                    Icons.chevron_right,
                    size: AppSizes.icon,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowSpinner extends StatelessWidget {
  const _RowSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: AppSizes.iconMedium,
      height: AppSizes.iconMedium,
      child: CircularProgressIndicator(
        strokeWidth: AppSizes.progressStrokeSmall,
      ),
    );
  }
}
