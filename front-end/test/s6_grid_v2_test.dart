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
                      reserveTwoLineTitle: true,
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

  // design.md 13.8: judul satu dan dua baris tidak boleh overflow, dan tidak
  // boleh menyisakan ruang kosong besar, pada skala font 1,0 dan 1,3.
  for (final skala in [1.0, 1.3]) {
    for (final judul in ['Capcay Sederhana', 'Ikan Goreng Bumbu Kunyit']) {
      testWidgets('grid S6 "$judul" skala $skala rapat tanpa overflow', (
        tester,
      ) async {
        const screenWidth = 392.7272727;
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1080 / screenWidth;
        addTearDown(tester.view.reset);

        final data = RecipeWithMatch(
          recipe: Recipe(
            id: 2,
            categoryId: 1,
            title: judul,
            summary: 'Ringkasan resep',
            image: 'capcay-sederhana.jpg',
            stepsText: 'Tumis.',
            cookTimeMinutes: 20,
          ),
          match: (available: 3, total: 3, soonestDaysLeft: 1),
          rows: [],
        );

        late double extent;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(screenWidth, 872.7272727),
              textScaler: TextScaler.linear(skala),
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
                          reserveTwoLineTitle: true,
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
        final card = tester.getRect(find.byType(KartuResepV2));
        final info = tester.getRect(find.text('20 mnt'));
        expect(card.bottom - info.bottom, lessThan(24));
      });
    }
  }
}
