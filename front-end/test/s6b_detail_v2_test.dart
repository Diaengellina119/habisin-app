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
  });
}
