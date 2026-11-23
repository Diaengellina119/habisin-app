import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/calc.dart';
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

  /// Font Ahem di `flutter test` membuat tiap huruf selebar `fontSize`, sehingga
  /// label "Stok kurang" jauh lebih lebar daripada Poppins di HP. Uji kondisi
  /// memakai kanvas lebar; uji potongan/segmen memakai [pumpSempit].
  Future<void> pumpLebar(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(600, 1200)),
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
  }

  RecipeDetail detailDengan(List<RecipeIngredientStatus> statuses) =>
      RecipeDetail(
        recipe: const Recipe(
          id: 1,
          categoryId: 1,
          title: 'Tumis Ayam',
          summary: 'Ringkasan resep',
          stepsText: 'Tumis.',
          cookTimeMinutes: 15,
        ),
        rows: const [],
        match: (available: 1, total: 3, soonestDaysLeft: 2),
        statuses: statuses,
      );

  testWidgets('tiga kondisi kartu: cukup, stok kurang, belum tersedia', (
    tester,
  ) async {
    final cukup = PantryItem(
      userId: 1,
      ingredientId: 10,
      name: 'Dada Ayam',
      categoryId: 2,
      storage: 'fridge',
      quantity: 800,
      unit: 'gr',
      quantityKg: 0.8,
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 10),
    );
    final kurang = PantryItem(
      userId: 1,
      ingredientId: 11,
      name: 'Bayam',
      categoryId: 1,
      storage: 'fridge',
      quantity: 200,
      unit: 'gr',
      quantityKg: 0.2,
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 11),
    );
    final detail = detailDengan([
      RecipeIngredientStatus(
        row: const RecipeIngredient(
          id: 1,
          recipeId: 1,
          name: 'Dada Ayam',
          ingredientId: 10,
          quantity: 500,
          unit: 'gr',
          sortOrder: 0,
        ),
        isMain: true,
        stock: cukup,
        candidates: [cukup],
        match: (
          status: RowStatus.enough,
          stockGrams: 800,
          soonestDaysLeft: 3,
        ),
      ),
      RecipeIngredientStatus(
        row: const RecipeIngredient(
          id: 2,
          recipeId: 1,
          name: 'Bayam',
          ingredientId: 11,
          quantity: 500,
          unit: 'gr',
          sortOrder: 1,
        ),
        isMain: true,
        stock: kurang,
        candidates: [kurang],
        match: (
          status: RowStatus.short,
          stockGrams: 200,
          soonestDaysLeft: 4,
        ),
      ),
      const RecipeIngredientStatus(
        row: RecipeIngredient(
          id: 3,
          recipeId: 1,
          name: 'Belum Ada',
          ingredientId: 12,
          quantity: 100,
          unit: 'gr',
          sortOrder: 2,
        ),
        isMain: true,
        match: (
          status: RowStatus.missing,
          stockGrams: 0,
          soonestDaysLeft: null,
        ),
      ),
    ]);

    await pumpLebar(
      tester,
      RecipeDetailBodyV2(
        detail: detail,
        categories: categories,
        ingredients: ingredients,
        tab: 'bahan',
        expanded: false,
        onTabChanged: (_) {},
        onToggleSummary: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(KartuBahanV2), findsNWidgets(3));
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Stok kurang'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('Belum Tersedia'), findsOneWidget);
    expect(find.text('Dada Ayam'), findsOneWidget);
    expect(find.text('800 gr'), findsOneWidget);
    expect(find.text('200 gr'), findsOneWidget);
  });

  testWidgets('nama, gambar, dan stok memakai kandidat pengganti', (tester) async {
    final paha = PantryItem(
      userId: 1,
      ingredientId: 21,
      name: 'Paha Ayam',
      categoryId: 3,
      storage: 'freezer',
      quantity: 300,
      unit: 'gr',
      quantityKg: 0.3,
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 8),
    );
    final dada = PantryItem(
      userId: 1,
      ingredientId: 20,
      name: 'Dada Ayam',
      categoryId: 2,
      storage: 'fridge',
      quantity: 500,
      unit: 'gr',
      quantityKg: 0.5,
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 9),
    );
    final detail = detailDengan([
      RecipeIngredientStatus(
        row: const RecipeIngredient(
          id: 4,
          recipeId: 1,
          name: 'Dada ayam atau paha ayam',
          ingredientId: 20,
          altIngredientIds: [21],
          quantity: 500,
          unit: 'gr',
          sortOrder: 0,
        ),
        isMain: true,
        stock: paha,
        candidates: [dada, paha],
        match: (
          status: RowStatus.enough,
          stockGrams: 800,
          soonestDaysLeft: 1,
        ),
      ),
    ]);

    await pumpSempit(
      tester,
      RecipeDetailBodyV2(
        detail: detail,
        categories: categories,
        ingredients: const [],
        tab: 'bahan',
        expanded: false,
        onTabChanged: (_) {},
        onToggleSummary: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Paha Ayam'), findsOneWidget);
    expect(find.text('Dada ayam atau paha ayam'), findsNothing);
    expect(find.text('800 gr'), findsOneWidget);
    expect(find.text('Freezer'), findsOneWidget);
    expect(
      tester
          .widgetList<AppImage>(find.byType(AppImage))
          .any((image) => image.asset == 'categories/3.png'),
      isTrue,
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('ketuk kartu bermutu memanggil rute S3 dengan id stok terdekat', (
    tester,
  ) async {
    final dekat = PantryItem(
      id: 5,
      userId: 1,
      ingredientId: 10,
      name: 'Bayam',
      categoryId: 1,
      storage: 'fridge',
      quantity: 500,
      unit: 'gr',
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 24),
    );
    final jauh = PantryItem(
      id: 9,
      userId: 1,
      ingredientId: 10,
      name: 'Bayam',
      categoryId: 1,
      storage: 'fridge',
      quantity: 500,
      unit: 'gr',
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 28),
    );
    final kurang = PantryItem(
      id: 6,
      userId: 1,
      ingredientId: 11,
      name: 'Wortel',
      categoryId: 1,
      storage: 'fridge',
      quantity: 100,
      unit: 'gr',
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 25),
    );
    final detail = detailDengan([
      RecipeIngredientStatus(
        row: const RecipeIngredient(
          id: 1,
          recipeId: 1,
          name: 'Bayam',
          ingredientId: 10,
          quantity: 200,
          unit: 'gr',
          sortOrder: 0,
        ),
        isMain: true,
        stock: dekat,
        candidates: [jauh, dekat],
        match: (
          status: RowStatus.enough,
          stockGrams: 1000,
          soonestDaysLeft: 2,
        ),
      ),
      RecipeIngredientStatus(
        row: const RecipeIngredient(
          id: 2,
          recipeId: 1,
          name: 'Wortel',
          ingredientId: 11,
          quantity: 500,
          unit: 'gr',
          sortOrder: 1,
        ),
        isMain: true,
        stock: kurang,
        candidates: [kurang],
        match: (
          status: RowStatus.short,
          stockGrams: 100,
          soonestDaysLeft: 3,
        ),
      ),
      const RecipeIngredientStatus(
        row: RecipeIngredient(
          id: 3,
          recipeId: 1,
          name: 'Belum Ada',
          ingredientId: 12,
          quantity: 100,
          unit: 'gr',
          sortOrder: 2,
        ),
        isMain: true,
        match: (
          status: RowStatus.missing,
          stockGrams: 0,
          soonestDaysLeft: null,
        ),
      ),
    ]);
    final dibuka = <int>[];

    await pumpLebar(
      tester,
      RecipeDetailBodyV2(
        detail: detail,
        categories: categories,
        ingredients: ingredients,
        tab: 'bahan',
        expanded: false,
        onTabChanged: (_) {},
        onToggleSummary: () {},
        onOpenStock: dibuka.add,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(KartuBahanV2), findsNWidgets(3));
    await tester.tap(find.byType(KartuBahanV2).at(0));
    await tester.tap(find.byType(KartuBahanV2).at(1));
    await tester.tap(find.byType(KartuBahanV2).at(2));
    await tester.pump();
    expect(dibuka, [5, 6]);
    expect(tester.takeException(), isNull);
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
