import 'package:flutter/material.dart';

import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/article.dart';
import 'app_card.dart';
import 'app_image.dart';

/// Kartu artikel dengan gambar kiri 88 dp (design.md 6.20).
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.field),
            child: Container(
              width: AppSizes.articleImage,
              height: AppSizes.articleImage,
              color: AppColors.background400,
              alignment: Alignment.center,
              child: AppImage(
                asset: article.image == null || article.image!.trim().isEmpty
                    ? null
                    : 'articles/${article.image}',
                width: AppSizes.articleImage,
                height: AppSizes.articleImage,
                placeholder: const AppImagePlaceholder(
                  emoji: '📰',
                  size: AppSizes.articleImage,
                  semanticLabel: 'Artikel',
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.paragraph2SemiBold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  article.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label1Secondary,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppFormat.date(article.publishedAt),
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
