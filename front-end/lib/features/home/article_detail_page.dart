import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_image.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';

/// S18 Detail Artikel (PRD 10.5).
class ArticleDetailPage extends ConsumerWidget {
  const ArticleDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(articleProvider(id));

    return AppPage(
      title: 'Artikel',
      body: article.when(
        loading: () => const AppLoading(),
        error: (error, stackTrace) => AppErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(articleProvider(id)),
        ),
        data: (value) {
          if (value == null) {
            return const AppErrorView(message: 'Artikel tidak ditemukan.');
          }
          final paragraphs = value.body
              .split(RegExp(r'\n\s*\n'))
              .map((p) => p.trim())
              .where((p) => p.isNotEmpty)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.xxxl,
            ),
            children: [
              ClipRRect(
                borderRadius: AppRadius.cardBorder,
                child: AspectRatio(
                  aspectRatio: AppSizes.articleHeroAspect,
                  child: Container(
                    color: AppColors.background400,
                    alignment: Alignment.center,
                    child: AppImage(
                      asset: value.image == null || value.image!.trim().isEmpty
                          ? null
                          : 'articles/${value.image}',
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: const AppImagePlaceholder(
                        emoji: '📰',
                        size: AppSizes.successIcon,
                        semanticLabel: 'Artikel',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(value.title, style: AppTextStyles.heading4Bold),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppFormat.date(value.publishedAt),
                style: AppTextStyles.label1Secondary,
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final paragraph in paragraphs) ...[
                Text(paragraph, style: AppTextStyles.paragraph1Regular),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.sm),
              if (value.sourceUrl == null)
                Text(
                  'Sumber: ${value.sourceName}',
                  style: AppTextStyles.label1Secondary,
                )
              else
                InkWell(
                  onTap: () => _openSource(context, value.sourceUrl!),
                  child: Text(
                    'Sumber: ${value.sourceName}',
                    style: AppTextStyles.label1Medium.copyWith(
                      color: AppColors.primary500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openSource(BuildContext context, String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // Tautan sumber hanya pelengkap; kegagalan tidak perlu menghentikan layar.
    }
  }
}
