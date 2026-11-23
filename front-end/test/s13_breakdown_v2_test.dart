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
    int? priceIdr,
    int? savedIdr,
    double? co2eKg,
    double? savedCo2eKg,
  }) {
    return PantryItem(
      userId: 1,
      name: 'Nama bahan yang sengaja dibuat sangat panjang untuk uji lebar',
      categoryId: 1,
      storage: 'fridge',
      quantity: 250,
      unit: 'gr',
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

  Future<void> pumpS13(WidgetTester tester, List<PantryItem> rows) async {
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
              textScaler: const TextScaler.linear(1.3),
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
