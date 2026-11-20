import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_page.dart';

/// S17 Kebijakan Privasi (PRD 10.10).
///
/// TODO_VERIFY: isi draf ini perlu ditinjau pemilik produk sebelum rilis.
/// Alamat surel dukungan juga masih berupa placeholder.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const _sections = <({String title, List<String> paragraphs})>[
    (
      title: 'Data yang disimpan di perangkat',
      paragraphs: [
        'Daftar bahan makanan, resep, ringkasan penghematan, riwayat '
            'notifikasi, dan pengaturan aplikasi disimpan di penyimpanan '
            'lokal perangkatmu.',
        'Data lokal ini tetap dapat dipakai tanpa koneksi internet. '
            'Menghapus aplikasi akan menghapus data lokal tersebut.',
      ],
    ),
    (
      title: 'Data yang dikirim ke server',
      paragraphs: [
        'Data bahan hanya dikirim ke server saat kamu memilih '
            '"Cadangkan sekarang" atau "Pulihkan dari cadangan".',
        'Nama, email, nomor telepon, dan foto profil dipakai hanya untuk '
            'mengelola akunmu. Kata sandi disimpan dalam bentuk hash dan '
            'tidak pernah ditampilkan kembali.',
        'Token sesi disimpan di penyimpanan aman perangkat, bukan di '
            'penyimpanan biasa.',
      ],
    ),
    (
      title: 'Penggunaan data',
      paragraphs: [
        'Data akun dan data dapur digunakan untuk menjalankan fitur '
            'aplikasi, seperti pengingat kedaluwarsa, pencocokan resep, dan '
            'cadangan data.',
        'Kami tidak menjual, menyewakan, atau membagikan data pribadimu '
            'kepada pihak lain untuk tujuan iklan.',
      ],
    ),
    (
      title: 'Penghapusan akun',
      paragraphs: [
        'Kamu dapat meminta penghapusan akun beserta data cadangan di '
            'server dengan mengirim permintaan ke '
            '[email kontak diisi pemilik produk] dari alamat email yang '
            'terdaftar.',
        'Data lokal di perangkat dapat dihapus dengan menghapus aplikasi '
            'atau menghapus data aplikasi melalui pengaturan Android.',
      ],
    ),
    (
      title: 'Perubahan kebijakan',
      paragraphs: [
        'Kebijakan ini dapat diperbarui seiring perkembangan fitur. '
            'Perubahan penting akan diinformasikan melalui aplikasi.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Kebijakan Privasi',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xl,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          Text('Privasi di Habisin', style: AppTextStyles.subheading1SemiBold),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Habisin menghargai data dapur dan data pribadimu. Ringkasan '
            'berikut menjelaskan data apa yang disimpan dan bagaimana data '
            'itu digunakan.',
            style: AppTextStyles.paragraph2Secondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Terakhir diperbarui: November 2026',
            style: AppTextStyles.label1Secondary,
          ),
          const SizedBox(height: AppSpacing.xxl),
          for (var i = 0; i < _sections.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xl),
            Text(
              _sections[i].title,
              style: AppTextStyles.subheading2SemiBold,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final paragraph in _sections[i].paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  paragraph,
                  style: AppTextStyles.paragraph2Regular,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(
              color: AppColors.background300,
              borderRadius: AppRadius.cardBorder,
            ),
            child: Text(
              'Dengan menggunakan Habisin, kamu menyetujui praktik data yang '
              'dijelaskan di halaman ini.',
              style: AppTextStyles.label1Secondary,
            ),
          ),
        ],
      ),
    );
  }
}
