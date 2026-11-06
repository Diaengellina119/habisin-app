import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_session.dart';
import '../../data/remote/api_client.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_text_field.dart';

/// S8 Masuk (PRD 10.4).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  String? _identifierError;
  String? _passwordError;
  String? _formError;
  bool _loading = false;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final identifier = _identifier.text.trim();
    final password = _password.text;
    setState(() {
      _identifierError = identifier.isEmpty ? 'Email/No. telepon wajib diisi.' : null;
      _passwordError = password.isEmpty ? 'Kata sandi wajib diisi.' : null;
      _formError = null;
    });
    if (_identifierError != null || _passwordError != null) return;

    setState(() => _loading = true);
    try {
      final session = await ref.read(sessionControllerProvider.notifier).login(
            identifier: identifier,
            password: password,
          );
      if (!mounted) return;
      await _offerRestore(session);
      if (!mounted) return;
      context.go('/login-success');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _formError = error.offline
            ? 'Butuh koneksi internet untuk masuk.'
            : error.isUnauthorized
                ? 'Email/No. telepon atau kata sandi salah.'
                : error.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _offerRestore(AppSession session) async {
    final userId = session.userId;
    if (userId == null) return;
    try {
      final count = await ref.read(pantryRepositoryProvider).countAll(userId);
      if (count > 0) return;
      final payload = await ref.read(backupRepositoryProvider).fetch(userId);
      if (payload.items.isEmpty || !mounted) return;
      final when = payload.backedUpAt ?? DateTime.now();
      final restore = await showAppDialog(
        context,
        title: 'Pulihkan cadangan?',
        message:
            'Ditemukan cadangan tanggal ${AppFormat.date(when)} '
            '(${payload.items.length} bahan). Pulihkan sekarang?',
        confirmLabel: 'Pulihkan',
        cancelLabel: 'Nanti',
        icon: Icons.cloud_download_outlined,
      );
      if (!restore) return;
      await ref.read(backupRepositoryProvider).restore(userId, payload.items);
      ref.read(dataVersionProvider.notifier).bump();
    } catch (_) {
      // Tawaran pemulihan bersifat opsional; kegagalan tidak menghalangi masuk.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Center(
                child: Container(
                  width: AppSizes.logo,
                  height: AppSizes.logo,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    'H',
                    style: AppTextStyles.heading2Bold.copyWith(
                      color: AppColors.primary700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: AppTextStyles.heading4Bold,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.tagline,
                textAlign: TextAlign.center,
                style: AppTextStyles.paragraph2Secondary,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              Text('Login', style: AppTextStyles.heading4Bold),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Email/Nomor Telepon',
                controller: _identifier,
                hint: 'nama@email.com atau 812345678',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                errorText: _identifierError,
                autofillHints: const [AutofillHints.username],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPasswordField(
                label: 'Kata Sandi',
                controller: _password,
                hint: 'Masukkan kata sandi',
                errorText: _passwordError,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push('/forgot'),
                  child: const Text('Lupa Sandi?'),
                ),
              ),
              if (_formError != null) ...[
                AppBanner(
                  message: _formError!,
                  icon: Icons.error_outline,
                  danger: true,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
                ),
                child: _loading
                    ? const SizedBox(
                        width: AppSizes.iconMedium,
                        height: AppSizes.iconMedium,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSizes.progressStrokeSmall,
                          color: AppColors.surface100,
                        ),
                      )
                    : const Text('Masuk'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Belum punya akun?',
                    style: AppTextStyles.paragraph2Secondary,
                  ),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: const Text('Daftar sekarang'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
