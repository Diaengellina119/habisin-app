import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/dimens.dart';
import 'package:habisin/data/models/recipe.dart';
import 'package:habisin/data/repositories/recipe_repository.dart';
import 'package:habisin/features/recipes/recipes_page.dart';
import 'package:habisin/shared/widgets/kartu_resep_v2.dart';

void main() {
  testWidgets('grid S6 tidak overflow pada lebar dan skala teks HP', (
    tester,
  ) async {
    // Ukuran dan skala yang memicu overflow 9,7 px di HP saat uji manual.
    const screenWidth = 392.7272727;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1080 / screenWidth;
    addTearDown(tester.view.reset);

    const data = RecipeWithMatch(
      recipe: Recipe(
        id: 1,
        categoryId: 1,
        title: 'Tumis kangkung bawang putih dengan cabai rawit',
        summary: 'Ringkasan resep',
        image: 'tumis-kangkung-bawang-putih.jpg',
        stepsText: 'Tumis bawang.\nMasukkan kangkung.',
        cookTimeMinutes: 10,
      ),
      match: (available: 2, total: 3, soonestDaysLeft: 1),
      rows: [],
    );

    late double extent;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(screenWidth, 872.7272727),
          textScaler: TextScaler.linear(1.24),
        ),
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                extent = recipeGridExtent(context);
                final cardWidth = (MediaQuery.sizeOf(context).width -
                        (AppSpacing.screen * 2) -
                        (AppSpacing.xs * 2) -
                        AppSpacing.md) /
                    2;
                return Center(
                  child: SizedBox(
                    width: cardWidth,
                    height: extent,
                    child: KartuResepV2(
                      data: data,
                      aspectRatio: AppSizes.recipeImageAspectV2,
                      padding: AppSpacing.sm,
                      onTap: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(extent, greaterThan(180));
  });
}
