import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// S0 Splash dengan pemuatan nyata (PRD 10.3).
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _white = false;
  bool _sessionExists = false;
  bool _pendingNotificationTap = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final startedAt = DateTime.now();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _white = true);

    try {
      await _bootstrap();
    } catch (error) {
      debugPrint('Bootstrap gagal: $error');
    }

    final elapsed = DateTime.now().difference(startedAt);
    const minimum = Duration(milliseconds: 1600);
    if (elapsed < minimum) {
      await Future<void>.delayed(minimum - elapsed);
    }
    if (!mounted) return;

    if (_sessionExists) {
      context.go(_pendingNotificationTap ? '/pantry' : '/');
    } else {
      context.go('/login');
    }
  }

  Future<void> _bootstrap() async {
    await ref.read(databaseProvider).initialize();
    await ref.read(notificationServiceProvider).init(onTap: _handleTap);

    final session = await ref.read(sessionControllerProvider.future);
    _sessionExists = session.isLoggedIn;
    if (session.userId != null) {
      final userId = session.userId!;
      final now = DateTime.now();
      final pantry = ref.read(pantryRepositoryProvider);
      final logs = ref.read(notificationRepositoryProvider);
      final notifications = ref.read(notificationServiceProvider);
      await pantry.autoMarkWasted(userId, now);
      await logs.ensureWelcome(userId);
      await logs.syncExpiryLog(userId, now);
      await notifications.rescheduleAll(await pantry.active(userId));
    }

    final result = await ref.read(catalogSyncServiceProvider).trySync();
    if (result?.updated == true) {
      ref.read(dataVersionProvider.notifier).bump();
    }
    _pendingNotificationTap =
        ref.read(notificationServiceProvider).consumeLaunchTap();

    try {
      final info = await PackageInfo.fromPlatform();
      _version = info.version;
    } catch (_) {
      _version = '1.0.0';
    }
  }

  Future<void> _handleTap(String? payload) async {
    final userId = await ref
        .read(databaseProvider)
        .getMetaInt(AppConstants.metaCurrentUserId);
    if (userId == null) return;
    if (appRouter.state.uri.path == '/splash') {
      _pendingNotificationTap = true;
      return;
    }
    appRouter.go('/pantry');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white ? AppColors.surface100 : AppColors.primary500,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeOut,
        child: _white ? _buildWhite() : _buildGreen(),
      ),
    );
  }

  Widget _buildGreen() {
    return Container(
      key: const ValueKey('green'),
      color: AppColors.primary500,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              right: -AppSpacing.huge,
              top: AppSpacing.huge,
              child: Container(
                width: AppSizes.successIcon * 2,
                height: AppSizes.successIcon * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary400.withValues(alpha: 0.3),
                    width: AppSpacing.xs,
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Logo(
                    background: AppColors.primary100,
                    foreground: AppColors.primary700,
                    size: AppSizes.logoLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'habisin',
                    style: AppTextStyles.heading2Bold.copyWith(
                      color: AppColors.surface100,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary600,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      AppConstants.tagline,
                      style: AppTextStyles.label1Medium.copyWith(
                        color: AppColors.surface100,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: AppSpacing.xxl,
              right: AppSpacing.xxl,
              bottom: AppSpacing.xxxl,
              child: Column(
                children: [
                  Text(
                    'Aplikasi Pengingat Bahan & Resep Dapur',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.paragraph2Regular.copyWith(
                      color: AppColors.primary100,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'v${_version.isEmpty ? '1.0.0' : _version} • Offline-First Android',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.label1Medium.copyWith(
                      color: AppColors.primary100,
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

  Widget _buildWhite() {
    return Container(
      key: const ValueKey('white'),
      color: AppColors.surface100,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Logo(
                background: AppColors.primary500,
                foreground: AppColors.surface100,
                size: AppSizes.logo,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Habisin', style: AppTextStyles.heading3Bold),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.tagline,
                style: AppTextStyles.subheading2SemiBold.copyWith(
                  color: AppColors.primary500,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppConstants.taglineLong,
                textAlign: TextAlign.center,
                style: AppTextStyles.paragraph2Secondary,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              const SizedBox(
                width: AppSizes.iconLarge,
                height: AppSizes.iconLarge,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStrokeSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Memuat data bahan dapur...',
                style: AppTextStyles.paragraph2Secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({
    required this.background,
    required this.foreground,
    required this.size,
  });

  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        'H',
        style: AppTextStyles.heading2Bold.copyWith(color: foreground),
      ),
    );
  }
}
