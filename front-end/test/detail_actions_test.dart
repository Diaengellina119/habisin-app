import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/dimens.dart';
import 'package:habisin/core/theme/app_theme.dart';
import 'package:habisin/features/pantry/item_detail_page.dart';

void main() {
  testWidgets(
    'tombol aksi S3 muat di 360 dp tanpa overflow pada skala font 1,3x',
    (tester) async {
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
            theme: AppTheme.light,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: DetailActions(
                  busy: false,
                  onCooked: () {},
                  onEdit: () {},
                  onWasted: () {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);

      final cooked = find.ancestor(
        of: find.text('Sudah Dimasak'),
        matching: find.byType(FilledButton),
      );
      final edit = find.ancestor(
        of: find.text('Edit Detail'),
        matching: find.byType(OutlinedButton),
      );
      final wasted = find.byWidgetPredicate(
        (widget) =>
            widget is FilledButton &&
            widget.child is Text &&
            (widget.child! as Text).data == 'Buang Bahan',
      );

      expect(cooked, findsOneWidget);
      expect(edit, findsOneWidget);
      expect(wasted, findsOneWidget);

      final cookedBox = tester.renderObject<RenderBox>(cooked);
      final editBox = tester.renderObject<RenderBox>(edit);
      final wastedBox = tester.renderObject<RenderBox>(wasted);

      // Material memaksa area sentuh 48 dp; pada skala 1,3x tinggi boleh tumbuh
      // sedikit asal tidak melampaui batas token dan tidak melintir.
      for (final box in [cookedBox, editBox, wastedBox]) {
        expect(
          box.size.height,
          inInclusiveRange(
            AppSizes.buttonMedium,
            AppSizes.touch + AppSpacing.sm,
          ),
        );
      }
      expect(editBox.size.width, closeTo(wastedBox.size.width, 0.5));
      expect(
        tester.getTopLeft(cooked).dy,
        lessThan(tester.getTopLeft(edit).dy),
      );
      expect(
        tester.getTopLeft(edit).dy,
        closeTo(tester.getTopLeft(wasted).dy, 0.5),
      );
      expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(wasted).dx));
      expect(tester.getBottomRight(wasted).dx, lessThanOrEqualTo(360));
    },
  );
}
