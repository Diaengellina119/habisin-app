import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/dimens.dart';
import 'package:habisin/data/models/category.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/features/home/home_list_v2.dart';
import 'package:habisin/shared/widgets/kartu_bahan_v2.dart';

void main() {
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

  testWidgets('kartu bahan V2 tidak overflow pada 1,3x', (tester) async {
    final item = PantryItem(
      userId: 1,
      name: 'Nama bahan yang sengaja dibuat sangat panjang untuk uji lebar',
      categoryId: 1,
      storage: 'fridge',
      quantity: 200,
      unit: 'gr',
      boughtAt: DateTime(2026, 1, 1),
      expiresAt: DateTime(2026, 1, 2),
    );
    await pumpSempit(
      tester,
      KartuBahanV2.fromItem(
        item: item,
        categories: categories,
        now: DateTime(2026, 1, 1),
        onTap: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Besok'), findsOneWidget);
    expect(find.text('200 gr'), findsOneWidget);
  });

  testWidgets('baris kedua rata kiri jarak 16 dan badge di tengah vertikal', (
    tester,
  ) async {
    await pumpSempit(
      tester,
      const KartuBahanV2(
        categoryId: 1,
        title: 'Bayam',
        location: 'Chiller',
        amount: '250 gr',
        badgeDays: 1,
      ),
    );

    final location = tester.getRect(find.text('Chiller'));
    final amount = tester.getRect(find.text('250 gr'));
    expect((amount.left - location.right).round(), AppSpacing.metaGap);
    expect(location.top, amount.top);

    final card = tester.getRect(find.byType(KartuBahanV2));
    final badge = tester.getCenter(find.text('Besok'));
    expect((badge.dy - card.center.dy).abs(), lessThan(1));
  });

  testWidgets('header seksi dan chip filter V2 tidak overflow pada 1,3x', (
    tester,
  ) async {
    await pumpSempit(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const S1SectionHeaderV2(
            title: 'Bahan Hampir Kedaluwarsa',
            actionLabel: 'Lihat Semua',
          ),
          S1FilterChipRowV2(
            labels: ['Hari Ini', 'Besok', 'Lusa', 'Minggu Ini'],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Minggu Ini'), findsOneWidget);
  });
}
