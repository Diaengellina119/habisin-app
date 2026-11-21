import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/features/auth/splash_white_v2.dart';
import 'package:habisin/shared/widgets/app_logo.dart';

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

  testWidgets('frame putih S0 memakai logo.png apa adanya dan muat di 1,3x', (
    tester,
  ) async {
    await pumpSempit(tester, const SplashWhiteFrameV2());

    expect(tester.takeException(), isNull);
    expect(find.byType(AppLogo), findsNothing);
    expect(find.byType(ClipOval), findsNothing);

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      image.image,
      isA<AssetImage>().having(
        (assetImage) => assetImage.assetName,
        'assetName',
        'assets/images/logo.png',
      ),
    );
    expect(image.fit, BoxFit.contain);

    final halos = tester.widgetList<Container>(find.byType(Container)).where((
      container,
    ) {
      final decoration = container.decoration;
      return decoration is BoxDecoration &&
          decoration.shape == BoxShape.circle;
    });
    expect(halos.length, 2);

    expect(find.text('Habisin'), findsOneWidget);
    expect(find.text('Dapur Hemat, Bumi Selamat'), findsOneWidget);
    expect(find.text('Habisin sebelum basi, masak tanpa sisa.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Memuat data bahan dapur...'), findsOneWidget);
  });

  testWidgets('logo S0 jatuh ke H bila berkas tidak ada', (tester) async {
    await pumpSempit(
      tester,
      DefaultAssetBundle(bundle: _GagalBundle(), child: const SplashWhiteFrameV2()),
    );
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('H'), findsOneWidget);
  });
}
