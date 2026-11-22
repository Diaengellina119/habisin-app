import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/dimens.dart';
import 'package:habisin/core/theme/app_colors.dart';
import 'package:habisin/data/models/category.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/data/models/recipe.dart';
import 'package:habisin/data/repositories/recipe_repository.dart';
import 'package:habisin/shared/widgets/app_logo.dart';
import 'package:habisin/shared/widgets/category_avatar.dart';
import 'package:habisin/shared/widgets/pantry_card.dart';
import 'package:habisin/shared/widgets/recipe_card.dart';

class _GagalBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('Berkas tidak ada: $key');
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async {
    throw FlutterError('Berkas tidak ada: $key');
  }
}

void main() {
  const categories = [
    Category(id: 1, name: 'Sayur', icon: '🥬'),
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
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  testWidgets('logo Splash/Masuk memakai logo.png dan muat di 1,3x', (tester) async {
    await pumpSempit(
      tester,
      const Center(
        child: AppLogo(
          background: AppColors.primary100,
          foreground: AppColors.primary700,
          size: AppSizes.logoLarge,
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      image.image,
      isA<AssetImage>().having(
        (assetImage) => assetImage.assetName,
        'assetName',
        'assets/images/logo.png',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('logo jatuh ke huruf H bila berkas tidak ada', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _GagalBundle(),
          child: const AppLogo(
            background: AppColors.primary100,
            foreground: AppColors.primary700,
            size: AppSizes.logo,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('H'), findsOneWidget);
  });

  testWidgets('kategori S2 dan S3 memakai gambar atau penampung emoji', (
    tester,
  ) async {
    await pumpSempit(
      tester,
      Column(
        children: const [
          CategoryAvatar(
            categoryId: 1,
            categories: categories,
            size: AppSizes.iconLarge,
          ),
          CategoryAvatar(
            categoryId: 1,
            categories: categories,
            size: AppSizes.avatarMedium,
          ),
        ],
      ),
    );

    expect(find.byType(Image), findsNWidgets(2));
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => (image.image as AssetImage).assetName)
          .toSet(),
      {'assets/images/categories/1.png'},
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _GagalBundle(),
          child: const CategoryAvatar(
            categoryId: 1,
            categories: categories,
            size: AppSizes.avatarMedium,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('🥬'), findsOneWidget);
  });

  testWidgets('kartu bahan S1/S12/S3 tidak overflow pada 1,3x', (tester) async {
    final item = PantryItem(
      userId: 1,
      name: 'Nama bahan yang sengaja dibuat sangat panjang untuk uji lebar',
      categoryId: 1,
      storage: 'fridge',
      quantity: 2,
      unit: 'pcs',
      boughtAt: DateTime(2026, 1, 1),
      expiresAt: DateTime(2026, 1, 5),
    );
    await pumpSempit(
      tester,
      PantryCard(item: item, categories: categories, onTap: () {}),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('kartu Inspirasi Masak S3 tidak overflow pada 1,3x', (
    tester,
  ) async {
    const data = RecipeWithMatch(
      recipe: Recipe(
        id: 1,
        categoryId: 1,
        title: 'Tumis kangkung bawang putih',
        summary: 'Ringkasan resep',
        image: 'tumis-kangkung-bawang-putih.jpg',
        stepsText: 'Tumis bawang.\nMasukkan kangkung.',
        cookTimeMinutes: 10,
      ),
      match: (available: 2, total: 3, soonestDaysLeft: 1),
      rows: [],
    );
    await pumpSempit(
      tester,
      Center(
        child: SizedBox(
          width: AppSizes.recipeCardWidth,
          child: RecipeCard(data: data, onTap: () {}),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      image.image,
      isA<AssetImage>().having(
        (assetImage) => assetImage.assetName,
        'assetName',
        'assets/images/recipes/tumis-kangkung-bawang-putih.jpg',
      ),
    );
  });
}
