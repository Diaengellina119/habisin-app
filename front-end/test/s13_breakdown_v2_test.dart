import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/app/providers.dart';
import 'package:habisin/core/format.dart';
import 'package:habisin/core/theme/app_colors.dart';
import 'package:habisin/data/models/category.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/data/repositories/savings_repository.dart';
import 'package:habisin/features/impact/breakdown_page.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  const categories = [Category(id: 1, name: 'Sayur', icon: '🥬')];
  const screenWidth = 392.7272727;

  PantryItem row({
    required String status,
    String name = 'Nama bahan yang sengaja dibuat sangat panjang untuk uji lebar',
    double quantity = 250,
    String unit = 'gr',
    int? priceIdr,
    int? savedIdr,
    double? co2eKg,
    double? savedCo2eKg,
  }) {
    return PantryItem(
      userId: 1,
      name: name,
      categoryId: 1,
      storage: 'fridge',
      quantity: quantity,
      unit: unit,
      priceIdr: priceIdr,
      co2eKg: co2eKg,
      status: status,
      statusChangedAt: '2026-11-23T08:00:00',
      savedIdr: savedIdr,
      savedCo2eKg: savedCo2eKg,
      boughtAt: DateTime(2026, 11, 1),
      expiresAt: DateTime(2026, 11, 5),
    );
  }

  Future<void> pumpS13(
    WidgetTester tester,
    List<PantryItem> rows, {
    double skala = 1.3,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1080 / screenWidth;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          breakdownProvider(SavingsPeriod.month).overrideWith(
            (ref) async => rows,
          ),
          categoriesProvider.overrideWith((ref) async => categories.toList()),
        ],
        child: MaterialApp(
          home: const BreakdownPage(period: SavingsPeriod.month),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(skala),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('S13 memakai badge solid dan warna nilai sesuai 13.12', (
    tester,
  ) async {
    await pumpS13(tester, [
      row(
        status: 'cooked',
        priceIdr: 17000,
        savedIdr: 17000,
        co2eKg: 2.47,
        savedCo2eKg: 2.47,
      ),
      row(status: 'wasted', priceIdr: 8000, co2eKg: 1.2),
    ]);

    expect(tester.takeException(), isNull);
    expect(find.text('Sudah Dimasak'), findsOneWidget);
    expect(find.text('Terbuang'), findsOneWidget);
    expect(find.text('-${AppFormat.rupiah(8000)}'), findsOneWidget);
    expect(find.text(AppFormat.rupiah(17000)), findsOneWidget);
    expect(find.text(AppFormat.date(DateTime(2026, 11, 23))), findsNWidgets(2));

    final cookedBadge = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Sudah Dimasak'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (cookedBadge.decoration as BoxDecoration).color,
      AppColors.primary500,
    );
    final wastedBadge = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Terbuang'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((wastedBadge.decoration as BoxDecoration).color, AppColors.danger600);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    expect(find.byIcon(Icons.error_outline), findsNothing);

    expect(
      tester.widget<Text>(find.text('2,47 kg CO₂e')).style?.color,
      AppColors.primary500,
    );
    expect(
      tester.widget<Text>(find.text('1,2 kg CO₂e')).style?.color,
      AppColors.danger600,
    );
  });

  testWidgets('nilai null tampil "-" berwarna ink tanpa overflow', (tester) async {
    await pumpS13(tester, [
      row(status: 'cooked'),
    ]);

    expect(tester.takeException(), isNull);
    final minus = find.text('-');
    expect(minus, findsNWidgets(2));
    for (final text in tester.widgetList<Text>(minus)) {
      expect(text.style?.color, AppColors.ink);
    }
  });

  for (final skala in [1.0, 1.3]) {
    testWidgets('grid S13 skala $skala: kanan lurus, tanpa turun baris', (
      tester,
    ) async {
      await pumpS13(
        tester,
        [
          row(
            status: 'cooked',
            quantity: 100,
            unit: 'gram',
            savedIdr: 5000,
            savedCo2eKg: 0.05,
          ),
          row(
            status: 'cooked',
            quantity: 1,
            unit: 'kg',
            savedIdr: 40000,
            savedCo2eKg: 4.67,
          ),
          row(status: 'cooked', quantity: 2, unit: 'ikat'),
          row(status: 'wasted', priceIdr: 8000, co2eKg: 1.2),
          row(
            status: 'cooked',
            quantity: 1250,
            unit: 'gram',
            savedIdr: 1250000,
            savedCo2eKg: 12.34,
          ),
        ],
        skala: skala,
      );

      expect(tester.takeException(), isNull);
      double right(Finder finder) => tester.getRect(finder).right;
      final tepi = right(
        find
            .ancestor(
              of: find.text('Terbuang'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(right(find.text('-${AppFormat.rupiah(8000)}')), closeTo(tepi, 1));
      expect(right(find.text('1,2 kg CO₂e')), closeTo(tepi, 1));
      expect(right(find.text(AppFormat.rupiah(5000))), closeTo(tepi, 1));
      expect(right(find.text('0,05 kg CO₂e')), closeTo(tepi, 1));
      expect(right(find.text(AppFormat.rupiah(1250000))), closeTo(tepi, 1));
      expect(right(find.text('12,34 kg CO₂e')), closeTo(tepi, 1));

      final minus = find.text('-');
      expect(minus, findsNWidgets(2));
      expect(right(minus.at(0)), closeTo(tepi, 1));
      expect(right(minus.at(1)), closeTo(tepi, 1));

      expect(find.text('100 gram'), findsOneWidget);
      expect(find.text('1 kg'), findsOneWidget);
      expect(find.text('2 ikat'), findsOneWidget);
    });
  }

  testWidgets('daftar panjang S13 tetap bisa digulir', (tester) async {
    await pumpS13(
      tester,
      List.generate(
        20,
        (index) => row(status: 'wasted', priceIdr: 8000, co2eKg: 1.2),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
