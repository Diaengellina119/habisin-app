import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/data/models/category.dart';
import 'package:habisin/data/models/ingredient.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/data/models/recipe.dart';
import 'package:habisin/data/repositories/recipe_repository.dart';
import 'package:habisin/features/recipes/recipe_detail_v2.dart';
import 'package:habisin/shared/widgets/app_image.dart';
import 'package:habisin/shared/widgets/kartu_bahan_v2.dart';

void main() {
  const categories = [Category(id: 1, name: 'Sayur', icon: '🥬')];
  const ingredients = <Ingredient>[
    Ingredient(
      id: 10,
      name: 'Bayam',
      categoryId: 2,
      icon: '🥬',
      defaultStorage: 'fridge',
    ),
  ];

  Future<void> pumpSempit(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
  }

  testWidgets('bumbu hanya tampil di teks, bukan kartu', (tester) async {
    const main = RecipeIngredient(
      id: 1,
      recipeId: 1,
      name: 'Bayam',
      ingredientId: 10,
      quantity: 100,
      unit: 'gr',
      sortOrder: 0,
    );
    const bumbu = RecipeIngredient(
      id: 2,
      recipeId: 1,
      name: 'Garam',
      quantity: 1,
      unit: 'sdt',
      sortOrder: 1,
    );
    final stock = PantryItem(
      userId: 1,
      ingredientId: 10,
      name: 'Bayam',
      categoryId: 2,
      storage: 'fridge',
      quantity: 800,
      unit: 'gr',
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 3),
    );
    final detail = RecipeDetail(
      recipe: const Recipe(
        id: 1,
        categoryId: 1,
        title: 'Tumis Bayam',
        summary: 'Ringkasan resep',
        stepsText: 'Tumis bayam.',
        cookTimeMinutes: 20,
      ),
      rows: const [main, bumbu],
      match: (available: 1, total: 2, soonestDaysLeft: 2),
      statuses: [
        RecipeIngredientStatus(row: main, isMain: true, stock: stock),
        const RecipeIngredientStatus(row: bumbu, isMain: false),
      ],
    );

    await pumpSempit(
      tester,
      RecipeDetailBodyV2(
        detail: detail,
        categories: categories,
        ingredients: ingredients,
        tab: 'bahan',
        expanded: true,
        onTabChanged: (_) {},
        onToggleSummary: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(KartuBahanV2), findsOneWidget);
    expect(find.text('Garam, 1 sdt'), findsOneWidget);
    expect(
      tester
          .widgetList<AppImage>(find.byType(AppImage))
          .any((image) => image.asset == 'categories/2.png'),
      isTrue,
    );

    // Lingkaran centang berada di tengah vertikal kartu (13.9).
    final card = tester.getRect(find.byType(KartuBahanV2));
    final centang = tester.getCenter(find.byIcon(Icons.check));
    expect((centang.dy - card.center.dy).abs(), lessThan(1));
  });

  for (final aktif in ['bahan', 'cara']) {
    testWidgets('segmen S6b tab $aktif tidak terpotong pada 1,3x', (
      tester,
    ) async {
      await pumpSempit(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: SegmentV2(selected: aktif, onChanged: (_) {}),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final wadah = tester.getRect(find.byType(SegmentV2));
      final segmen = tester.widgetList<InkWell>(
        find.descendant(
          of: find.byType(SegmentV2),
          matching: find.byType(InkWell),
        ),
      );
      expect(segmen.length, 2);
      final kiri = tester.getRect(find.byWidget(segmen.first));
      final kanan = tester.getRect(find.byWidget(segmen.last));
      expect((kiri.width - kanan.width).abs(), lessThan(1));
      expect(kiri.left - wadah.left, greaterThanOrEqualTo(4));
      expect(wadah.right - kanan.right, greaterThanOrEqualTo(4));
      expect(kiri.top, greaterThanOrEqualTo(wadah.top));
      expect(kanan.bottom, lessThanOrEqualTo(wadah.bottom));
    });
  }
}
