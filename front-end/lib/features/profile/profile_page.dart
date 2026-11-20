import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/providers.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/validators.dart';
import '../../data/remote/api_client.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/user_avatar.dart';

/// S14 Profil Saya (PRD 10.10).
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  String? _pendingPhotoPath;
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final session = await ref.read(sessionControllerProvider.future);
    if (!mounted) return;
    _name.text = session.name ?? '';
    _email.text = session.email ?? '';
    _phone.text = AppValidators.phoneDigits(session.phone ?? '');
    setState(() => _initialized = true);
  }

  Future<void> _choosePhotoSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Ubah Foto Profil',
                style: AppTextStyles.subheading2SemiBold,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamera'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeri'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: AppConstants.photoMaxDimension.toDouble(),
        maxHeight: AppConstants.photoMaxDimension.toDouble(),
        imageQuality: AppConstants.photoQuality,
      );
      if (picked == null || !mounted) return;
      final problem = _photoValidationMessage(
        length: await picked.length(),
        path: picked.path,
      );
      if (problem != null) {
        if (!mounted) return;
        showAppSnackBar(context, problem);
        return;
      }
      setState(() => _pendingPhotoPath = picked.path);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Tidak bisa mengambil foto. Periksa izin kamera atau galeri.',
      );
    }
  }

  /// Validasi awal agar kesalahan berkas tidak tampil sebagai galat jaringan.
  String? _photoValidationMessage({
    required int length,
    required String path,
  }) {
    final lower = path.toLowerCase();
    final validFormat = lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png');
    if (!validFormat) return 'Format foto harus JPG atau PNG.';
    if (length > AppConstants.photoMaxBytes) {
      return 'Ukuran foto terlalu besar. Maksimal 2 MB.';
    }
    return null;
  }

  String _photoUploadMessage(ApiException error) {
    if (error.statusCode == 413) {
      return 'Ukuran foto terlalu besar. Maksimal 2 MB.';
    }
    if (error.firstError('photo') != null) {
      return 'Foto tidak valid. Gunakan JPG atau PNG maksimal 2 MB.';
    }
    if (error.offline) {
      return 'Nyalakan koneksi internet untuk memperbarui foto.';
    }
    return 'Gagal mengunggah foto ke server. Coba lagi.';
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final phoneDigits = AppValidators.onlyDigits(_phone.text);
    final email = _email.text.trim().toLowerCase();

    setState(() {
      _formError = null;
      _nameError = AppValidators.isValidName(name)
          ? null
          : 'Nama lengkap minimal 2 karakter.';
      _phoneError = AppValidators.isValidPhoneDigits(phoneDigits)
          ? null
          : AppValidators.phoneError;
      _emailError =
          AppValidators.isValidEmail(email) ? null : AppValidators.emailError;
    });
    if (_nameError != null || _phoneError != null || _emailError != null) {
      return;
    }

    setState(() => _saving = true);
    try {
      final repository = ref.read(profileRepositoryProvider);
      final profile = await repository.update(
        name: name,
        email: email,
        phone: AppValidators.normalizePhone(phoneDigits),
      );
      await ref.read(sessionControllerProvider.notifier).updateLocalProfile(
            profile,
          );

      String? photoError;
      final pending = _pendingPhotoPath;
      if (pending != null) {
        try {
          await repository.uploadPhoto(pending);
          await ref.read(sessionControllerProvider.notifier).refreshLocal();
          if (mounted) setState(() => _pendingPhotoPath = null);
        } on ApiException catch (error) {
          photoError = _photoUploadMessage(error);
          // Biarkan pratinjau tetap ada agar pengguna dapat mencoba lagi.
        }
      }

      if (!mounted) return;
      showAppSnackBar(context, photoError ?? 'Profil diperbarui.');
      if (photoError == null) context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (error.offline) {
          _formError = 'Butuh koneksi internet untuk menyimpan profil.';
        } else {
          _nameError = error.firstError('name');
          _emailError = error.firstError('email');
          _phoneError = error.firstError('phone');
          _formError = error.errors.isEmpty ? error.message : null;
        }
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
    final photoPath = _pendingPhotoPath ?? session?.photoPath;

    return AppPage(
      title: 'Profil Saya',
      body: !_initialized
          ? const AppLoading(message: 'Memuat profil...')
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xl,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                if (tokenExpired) ...[
                  AppBanner(
                    message:
                        'Sesi berakhir. Masuk ulang untuk mencadangkan data.',
                    icon: Icons.lock_outline,
                    danger: true,
                    actionLabel: 'Masuk ulang',
                    onAction: _relogin,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                if (_formError != null) ...[
                  AppBanner(
                    message: _formError!,
                    icon: Icons.error_outline,
                    danger: true,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                Center(
                  child: Column(
                    children: [
                      UserAvatar(
                        name: session?.name,
                        photoPath: photoPath,
                        photoUrl: session?.photoUrl,
                        size: AppSizes.avatarLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton(
                        onPressed: _saving ? null : _choosePhotoSource,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(
                            AppSizes.touch * 2,
                            AppSizes.buttonSmall,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                        ),
                        child: const Text('Ubah Foto'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Memperbarui foto membutuhkan koneksi internet.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.label1Secondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  label: 'Nama Lengkap',
                  controller: _name,
                  hint: 'Nama lengkap',
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  errorText: _nameError,
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Email',
                  controller: _email,
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'No. Telepon',
                  controller: _phone,
                  hint: '81234567890',
                  prefixText: '+62 ',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  errorText: _phoneError,
                  onChanged: (_) {
                    if (_phoneError != null) {
                      setState(() => _phoneError = null);
                    }
                  },
                ),
              ],
            ),
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _saving ? null : () => context.pop(),
              child: const Text('Batalkan'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: AppSizes.iconMedium,
                      height: AppSizes.iconMedium,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.progressStrokeSmall,
                        color: AppColors.surface100,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ),
        ],
      ),
    );
  }
}
