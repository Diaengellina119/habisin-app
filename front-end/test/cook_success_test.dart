import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/features/recipes/cook_success_page.dart';

void main() {
  Future<void> pumpSukses(WidgetTester tester, CookSuccessData data) async {
    await tester.pumpWidget(
      MaterialApp(home: CookSuccessPage(data: data)),
    );
  }

  testWidgets('S4 menjumlahkan penghematan semua bagian yang terpakai', (
    tester,
  ) async {
    await pumpSukses(
      tester,
      const CookSuccessData(
        savedIdr: 12500 + 7500,
        savedCo2e: 0.625 + 0.375,
        count: 2,
        returnTo: '/recipes',
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('20.000'), findsOneWidget);
    expect(find.textContaining('1 kg CO₂e'), findsOneWidget);
    expect(find.text('*estimasi emisi'), findsOneWidget);
  });

  testWidgets('S4 tanpa angka memakai apresiasi tanpa 0', (tester) async {
    await pumpSukses(
      tester,
      const CookSuccessData(savedIdr: 0, savedCo2e: 0, count: 1),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Mantap, bahan terselamatkan!'), findsOneWidget);
    expect(find.textContaining('Rp0'), findsNothing);
  });
}
