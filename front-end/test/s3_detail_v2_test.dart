import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:habisin/data/models/category.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/features/pantry/item_detail_v2.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  const categories = [Category(id: 1, name: 'Sayur', icon: '🥬')];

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

  PantryItem item({double? co2eKg}) => PantryItem(
        userId: 1,
        ingredientId: 1,
        name: 'Nama bahan yang sengaja dibuat sangat panjang untuk uji lebar',
        categoryId: 1,
        storage: 'fridge',
        quantity: 280,
        unit: 'gr',
        priceIdr: 17000,
        co2eKg: co2eKg,
        boughtAt: DateTime(2026, 10, 31),
        expiresAt: DateTime(2026, 11, 2),
      );

  testWidgets('kartu atas S3 V2 tidak overflow pada 1,3x', (tester) async {
    await pumpSempit(
      tester,
      TopCardV2(
        item: item(),
        categories: categories,
        now: DateTime(2026, 11, 1),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Besok'), findsOneWidget);
  });

  testWidgets('grid informasi S3 V2 menampilkan tilde dan "-" tanpa crash', (
    tester,
  ) async {
    await pumpSempit(
      tester,
      StorageInfoCardV2(item: item(co2eKg: 2.47), now: DateTime(2026, 11, 1)),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('~2,47 kg CO₂e'), findsOneWidget);
    expect(find.text('Perkiraan'), findsOneWidget);

    await pumpSempit(
      tester,
      StorageInfoCardV2(item: item(), now: DateTime(2026, 11, 1)),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('-'), findsOneWidget);
  });

  testWidgets('tombol aksi S3 V2 tidak overflow pada 1,3x', (tester) async {
    await pumpSempit(
      tester,
      DetailActionsV2(
        busy: false,
        onCooked: () {},
        onEdit: () {},
        onWasted: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Sudah Dimasak'), findsOneWidget);
  });
}
