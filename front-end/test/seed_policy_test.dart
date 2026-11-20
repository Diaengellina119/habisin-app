import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/seed_policy.dart';

void main() {
  group('keputusan memuat seed bawaan', () {
    test('instalasi baru memuat seed', () {
      final decision = seedLoadDecision(
        bundledSeedVersion: null,
        currentBundledVersion: 2,
        catalogVersion: null,
      );
      expect(decision.loadBundled, isTrue);
      expect(decision.writeCatalogVersion, isTrue);
    });

    test('versi seed bawaan sama tidak memuat ulang', () {
      final decision = seedLoadDecision(
        bundledSeedVersion: 2,
        currentBundledVersion: 2,
        catalogVersion: 2,
      );
      expect(decision.loadBundled, isFalse);
      expect(decision.writeCatalogVersion, isFalse);
    });

    test('sinkronisasi server ke versi 3 lalu restart tidak menimpa katalog', () {
      final decision = seedLoadDecision(
        bundledSeedVersion: 2,
        currentBundledVersion: 2,
        catalogVersion: 3,
      );
      expect(decision.loadBundled, isFalse);
      expect(decision.writeCatalogVersion, isFalse);
    });

    test('seed bawaan berubah tidak menimpa catalog_version yang ada', () {
      final decision = seedLoadDecision(
        bundledSeedVersion: 2,
        currentBundledVersion: 3,
        catalogVersion: 3,
      );
      expect(decision.loadBundled, isTrue);
      expect(decision.writeCatalogVersion, isFalse);
    });
  });
}
