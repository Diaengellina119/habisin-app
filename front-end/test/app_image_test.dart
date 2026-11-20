import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/dimens.dart';
import 'package:habisin/core/theme/app_colors.dart';
import 'package:habisin/shared/widgets/app_image.dart';

/// Bundle yang selalu gagal, dipakai untuk memaksa `errorBuilder` tanpa
/// bergantung pada I/O berkas di lingkungan tes.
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
  testWidgets('gambar yang ada tampil', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppImage(
          asset: 'logo.png',
          placeholder: Text('penampung'),
          width: AppSizes.touch,
          height: AppSizes.touch,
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
    expect(find.text('penampung'), findsNothing);
  });

  testWidgets('kolom image null langsung tampil penampung', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppImage(asset: null, placeholder: Text('penampung')),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.text('penampung'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('berkas tidak ada jatuh ke penampung tanpa crash', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _GagalBundle(),
          child: const AppImage(
            asset: 'recipes/tidak-ada.jpg',
            placeholder: Text('penampung'),
            width: AppSizes.touch,
            height: AppSizes.touch,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('penampung'), findsOneWidget);
  });

  testWidgets('penampung memakai lingkaran Primary 100 dan emoji', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppImagePlaceholder(emoji: '🍽️', size: AppSizes.touch),
      ),
    );

    final circle = tester.widget<Container>(find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
    ));
    expect((circle.decoration! as BoxDecoration).color, AppColors.primary100);
    expect(find.text('🍽️'), findsOneWidget);
  });
}
