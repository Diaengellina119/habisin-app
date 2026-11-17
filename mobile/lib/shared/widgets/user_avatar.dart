import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Avatar bulat: foto lokal, foto server, atau inisial (design.md 6.23).
///
/// Isi selalu mengisi penuh lingkaran lewat [ClipOval] dan [BoxFit.cover].
/// Cincin Primary 100 digambar sebagai foreground agar tidak memakan ruang
/// foto dan tidak meninggalkan celah di tepi.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.name,
    this.photoPath,
    this.photoUrl,
    this.size = AppSizes.avatar,
  });

  final String? name;

  /// Salinan lokal foto (hasil unggah atau unduhan dari server).
  final String? photoPath;

  /// URL foto di server, dipakai bila salinan lokal tidak tersedia.
  final String? photoUrl;

  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = _Initials(name: name, size: size);

    return Container(
      width: size,
      height: size,
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary100, width: AppSpacing.xs),
      ),
      child: ClipOval(
        child: SizedBox.expand(child: _content(fallback)),
      ),
    );
  }

  Widget _content(Widget fallback) {
    final path = photoPath;
    if (path != null && path.isNotEmpty) {
      return Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) => _remoteOrFallback(fallback),
      );
    }
    return _remoteOrFallback(fallback);
  }

  Widget _remoteOrFallback(Widget fallback) {
    final url = photoUrl;
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = (name ?? '').trim();
    final initials = value.isEmpty
        ? '?'
        : value
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part.substring(0, 1).toUpperCase())
            .join();

    return Container(
      color: AppColors.primary100,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: (size >= AppSizes.avatarLarge
                ? AppTextStyles.heading3SemiBold
                : AppTextStyles.paragraph1SemiBold)
            .copyWith(color: AppColors.primary700),
      ),
    );
  }
}
