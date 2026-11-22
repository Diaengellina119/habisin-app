import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/format.dart';

void main() {
  group('pemformat takaran resep (PRD 10.7)', () {
    test('angka bulat tanpa desimal', () {
      expect(AppFormat.recipeAmount(500), '500');
      expect(AppFormat.recipeAmount(3), '3');
      expect(AppFormat.recipeAmount(1000.0), '1000');
    });

    test('setengah dan seperempat memakai simbol', () {
      expect(AppFormat.recipeAmount(0.5), '½');
      expect(AppFormat.recipeAmount(0.25), '¼');
    });

    test('selain itu maksimal dua desimal dengan koma', () {
      expect(AppFormat.recipeAmount(1.234), '1,23');
      expect(AppFormat.recipeAmount(0.75), '0,75');
      expect(AppFormat.recipeAmount(2.5), '2,5');
      expect(AppFormat.recipeAmount(0.1), '0,1');
    });

    test('jumlah belum ada hanya menampilkan nama', () {
      expect(AppFormat.recipeIngredientLine('Garam', null, 'sdt'), 'Garam');
      expect(AppFormat.recipeAmount(null), '');
    });

    test('baris lengkap memakai nama, jumlah, dan satuan', () {
      expect(
        AppFormat.recipeIngredientLine('Dada ayam atau paha ayam', 500, 'gr'),
        'Dada ayam atau paha ayam, 500 gr',
      );
      expect(
        AppFormat.recipeIngredientLine('Bawang putih', 3, 'siung'),
        'Bawang putih, 3 siung',
      );
      expect(
        AppFormat.recipeIngredientLine('Minyak', 0.5, 'sdk'),
        'Minyak, ½ sdk',
      );
      expect(
        AppFormat.recipeIngredientLine('Merica', 0.25, 'sdt'),
        'Merica, ¼ sdt',
      );
    });
  });
}
