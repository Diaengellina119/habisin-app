import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/core/calc.dart';
import 'package:habisin/core/constants.dart';
import 'package:habisin/core/format.dart';
import 'package:habisin/core/validators.dart';
import 'package:habisin/data/models/ingredient.dart';
import 'package:habisin/data/models/pantry_item.dart';
import 'package:habisin/data/models/recipe.dart';

PantryItem _item({
  int? id,
  int? ingredientId,
  DateTime? expiresAt,
}) {
  final expiry = expiresAt ?? DateTime(2026, 11, 10);
  return PantryItem(
    id: id,
    userId: 1,
    ingredientId: ingredientId,
    name: 'Bahan',
    categoryId: 1,
    storage: 'fridge',
    quantity: 1,
    unit: 'pcs',
    boughtAt: DateTime(2026, 11, 1),
    expiresAt: expiry,
  );
}

void main() {
  group('tanggal dan status', () {
    test('dateOnly menghapus jam', () {
      expect(
        dateOnly(DateTime(2026, 11, 7, 13, 45)),
        DateTime(2026, 11, 7),
      );
    });

    test('computeExpiry menambah umur simpan', () {
      expect(
        computeExpiry(DateTime(2026, 11, 7, 20), 3),
        DateTime(2026, 11, 10),
      );
      expect(computeExpiry(DateTime(2026, 11, 7), null), isNull);
    });

    test('computeExpiry dengan 0 hari jatuh pada hari beli', () {
      final boughtAt = DateTime(2026, 11, 7, 20, 30);
      expect(computeExpiry(boughtAt, 0), DateTime(2026, 11, 7));
    });

    test('Bayam menghasilkan tiga tanggal berbeda di tiga penyimpanan', () {
      // Nilai umur simpan sesuai seed v2 (id 1).
      const bayam = Ingredient(
        id: 1,
        categoryId: 1,
        name: 'Bayam',
        defaultStorage: 'fridge',
        shelfLifeFridgeDays: 2,
        shelfLifeFreezerDays: 240,
        shelfLifePantryDays: 1,
      );
      final boughtAt = DateTime(2026, 11, 7);
      final dates = {
        for (final storage in AppConstants.storages.map((s) => s.value))
          computeExpiry(boughtAt, shelfLifeDays(bayam, storage)),
      };
      expect(dates.length, 3);
      expect(dates, contains(DateTime(2026, 11, 8)));
      expect(dates, contains(DateTime(2026, 11, 9)));
      expect(dates, contains(DateTime(2027, 7, 5)));
    });

    test('Dada Ayam di Suhu Ruang kedaluwarsa pada hari beli', () {
      // pantry = 0 hari sesuai seed v2 (id 10).
      const ayam = Ingredient(
        id: 10,
        categoryId: 2,
        name: 'Dada Ayam',
        defaultStorage: 'fridge',
        shelfLifeFridgeDays: 2,
        shelfLifeFreezerDays: 180,
        shelfLifePantryDays: 0,
      );
      final boughtAt = DateTime(2026, 11, 7);
      expect(
        computeExpiry(boughtAt, shelfLifeDays(ayam, 'pantry')),
        boughtAt,
      );
    });

    test('konstanta umur simpan bahan manual sesuai PRD 9.1', () {
      expect(AppConstants.kManualShelfLifeDays, {
        'pantry': 2,
        'fridge': 5,
        'freezer': 90,
      });
    });

    test('flag tanggal diubah manual mencegah hitung ulang otomatis', () {
      final boughtAt = DateTime(2026, 11, 7);
      final manual = DateTime(2026, 12, 1);
      expect(
        recomputeExpiryIfAuto(
          currentExpiresAt: manual,
          expiryManuallyChanged: true,
          boughtAt: boughtAt,
          shelfDays: 2,
        ),
        manual,
      );
      expect(
        recomputeExpiryIfAuto(
          currentExpiresAt: manual,
          expiryManuallyChanged: false,
          boughtAt: boughtAt,
          shelfDays: 2,
        ),
        DateTime(2026, 11, 9),
      );
      expect(
        recomputeExpiryIfAuto(
          currentExpiresAt: manual,
          expiryManuallyChanged: false,
          boughtAt: boughtAt,
          shelfDays: null,
        ),
        manual,
      );
    });

    test('tanggal kedaluwarsa sebelum tanggal beli ditolak', () {
      final boughtAt = DateTime(2026, 11, 7);
      expect(
        expiryValidationMessage(DateTime(2026, 11, 6), boughtAt),
        'Tanggal kedaluwarsa tidak boleh sebelum tanggal beli.',
      );
      expect(expiryValidationMessage(boughtAt, boughtAt), isNull);
      expect(expiryValidationMessage(null, boughtAt), isNull);
    });

    test('daysLeft memakai selisih tanggal lokal', () {
      final now = DateTime(2026, 11, 7, 23, 59);
      expect(daysLeft(DateTime(2026, 11, 7), now), 0);
      expect(daysLeft(DateTime(2026, 11, 9), now), 2);
      expect(daysLeft(DateTime(2026, 11, 6), now), -1);
    });

    test('freshStatus memetakan ambang H-2', () {
      expect(freshStatus(-1), FreshStatus.critical);
      expect(freshStatus(0), FreshStatus.critical);
      expect(freshStatus(1), FreshStatus.soon);
      expect(freshStatus(2), FreshStatus.soon);
      expect(freshStatus(3), FreshStatus.fresh);
    });

    test('daysLeftLabel berbahasa Indonesia', () {
      expect(daysLeftLabel(-2), 'Lewat 2 hari');
      expect(daysLeftLabel(0), 'Hari ini');
      expect(daysLeftLabel(1), 'Besok');
      expect(daysLeftLabel(4), '4 hari lagi');
    });

    test('inFilter membagi kelompok hari', () {
      expect(inFilter(0, HomeFilter.today), isTrue);
      expect(inFilter(1, HomeFilter.tomorrow), isTrue);
      expect(inFilter(2, HomeFilter.dayAfter), isTrue);
      expect(inFilter(4, HomeFilter.thisWeek), isTrue);
      expect(inFilter(8, HomeFilter.thisWeek), isFalse);
    });
  });

  group('berat dan emisi', () {
    test('toKg memakai faktor satuan tetap', () {
      expect(toKg(2, 'kg'), 2);
      expect(toKg(500, 'gram'), 0.5);
      expect(toKg(5, 'ons'), 0.5);
    });

    test('toKg memakai kg per unit untuk pcs', () {
      expect(toKg(3, 'pcs', kgPerUnit: 0.2), closeTo(0.6, 1e-9));
      expect(toKg(3, 'pcs'), isNull);
    });

    test('override berat total menang', () {
      expect(
        toKg(3, 'pcs', kgPerUnit: 0.2, overrideTotalKg: 1.5),
        1.5,
      );
    });

    test('co2eKg mengalikan berat dan faktor emisi', () {
      expect(co2eKg(2, 1.25), 2.5);
      expect(co2eKg(null, 1.25), isNull);
      expect(co2eKg(2, null), isNull);
    });

    test('2 ikat Kangkung menghasilkan 0,5 kg dan 0,27 kg CO2e', () {
      const kgPerUnit = 0.25; // seed v2, ingredient_units id 2
      const emissionFactor = 0.53; // seed v2, Kangkung
      final weight = toKg(2, 'ikat', kgPerUnit: kgPerUnit);
      expect(weight, closeTo(0.5, 1e-9));
      expect(AppFormat.decimal(weight!), '0,5');
      final co2 = co2eKg(weight, emissionFactor);
      expect(co2, closeTo(0.265, 1e-9));
      expect(AppFormat.carbon(co2), '0,27 kg CO₂e');
    });

    test('1 bungkus Daging Sapi menghasilkan emisi terisi', () {
      const kgPerUnit = 0.25; // seed v2, ingredient_units id 12
      const emissionFactor = 99.48; // seed v2, Daging Sapi
      final weight = toKg(1, 'bungkus', kgPerUnit: kgPerUnit);
      expect(weight, closeTo(0.25, 1e-9));
      final co2 = co2eKg(weight, emissionFactor);
      expect(co2, closeTo(24.87, 1e-9));
      expect(AppFormat.carbon(co2), isNot('-'));
    });

    test('bahan manual tanpa faktor emisi menampilkan null', () {
      final weight = toKg(1, 'kg');
      expect(weight, 1);
      expect(co2eKg(weight, null), isNull);
      expect(AppFormat.carbon(co2eKg(weight, null)), '-');
    });
  });

  group('pengingat', () {
    test('membuat slot H-2 dan H-1 pukul 08.00', () {
      final slots = reminderSlots(5, DateTime(2026, 11, 10), DateTime(2026, 11, 7));
      expect(slots, hasLength(2));
      expect(slots[0].notificationId, 51);
      expect(slots[0].at, DateTime(2026, 11, 8, 8));
      expect(slots[1].notificationId, 52);
      expect(slots[1].at, DateTime(2026, 11, 9, 8));
    });

    test('melewati slot yang sudah lewat', () {
      final slots = reminderSlots(
        7,
        DateTime(2026, 11, 10),
        DateTime(2026, 11, 8, 9),
      );
      expect(slots, hasLength(1));
      expect(slots.single.notificationId, 72);
    });
  });

  group('pencocokan resep', () {
    test('menghitung bahan utama yang tersedia', () {
      final rows = [
        const RecipeIngredient(id: 1, recipeId: 1, name: 'Tomat', ingredientId: 10),
        const RecipeIngredient(id: 2, recipeId: 1, name: 'Telur', ingredientId: 11),
        const RecipeIngredient(id: 3, recipeId: 1, name: 'Garam'),
      ];
      final active = [
        _item(id: 1, ingredientId: 10, expiresAt: DateTime(2026, 11, 9)),
        _item(id: 2, ingredientId: 10, expiresAt: DateTime(2026, 11, 8)),
      ];
      final match = matchRecipe(rows, active, DateTime(2026, 11, 7));
      expect(match.available, 1);
      expect(match.total, 2);
      expect(match.soonestDaysLeft, 1);
      expect(isFullMatch(match), isFalse);
    });

    test('semua bahan utama tersedia berarti cocok penuh', () {
      final rows = [
        const RecipeIngredient(id: 1, recipeId: 1, name: 'Tomat', ingredientId: 10),
        const RecipeIngredient(id: 2, recipeId: 1, name: 'Telur', ingredientId: 11),
      ];
      final active = [
        _item(id: 1, ingredientId: 10),
        _item(id: 2, ingredientId: 11),
      ];
      final match = matchRecipe(rows, active, DateTime(2026, 11, 7));
      expect(match.available, 2);
      expect(isFullMatch(match), isTrue);
    });

    test('resep tanpa bahan utama tidak pernah cocok penuh', () {
      final match = matchRecipe(
        const [
          RecipeIngredient(id: 1, recipeId: 1, name: 'Garam'),
        ],
        const [],
        DateTime(2026, 11, 7),
      );
      expect(match.total, 0);
      expect(isFullMatch(match), isFalse);
    });
  });

  group('format tanggal', () {
    test('dateText memakai yyyy-MM-dd', () {
      expect(dateText(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('localDateTimeText tanpa offset', () {
      expect(
        localDateTimeText(DateTime(2026, 1, 5, 8, 9, 3)),
        '2026-01-05T08:09:03',
      );
    });

    test('weekBucket membagi bulan menjadi empat', () {
      expect(weekBucket(DateTime(2026, 11, 1)), 0);
      expect(weekBucket(DateTime(2026, 11, 8)), 1);
      expect(weekBucket(DateTime(2026, 11, 21)), 2);
      expect(weekBucket(DateTime(2026, 11, 30)), 3);
    });
  });

  group('validasi', () {
    test('email', () {
      expect(AppValidators.isValidEmail('nama@email.com'), isTrue);
      expect(AppValidators.isValidEmail('nama@'), isFalse);
    });

    test('nomor telepon 8-13 digit', () {
      expect(AppValidators.isValidPhoneDigits('81234567'), isTrue);
      expect(AppValidators.isValidPhoneDigits('8123'), isFalse);
      expect(AppValidators.isValidPhoneDigits('81234567890123'), isFalse);
    });

    test('normalisasi nomor telepon selalu +62', () {
      expect(AppValidators.normalizePhone('0812 3456 7890'), '+6281234567890');
      expect(AppValidators.normalizePhone('6281234567890'), '+6281234567890');
    });

    test('kata sandi wajib huruf kecil, kapital, dan simbol', () {
      expect(AppValidators.isValidPassword('Rahasia#1'), isTrue);
      expect(AppValidators.isValidPassword('rahasiaku'), isFalse);
      expect(AppValidators.isValidPassword('RAHASIA#1'), isFalse);
      expect(AppValidators.isValidPassword('Rahasia11'), isFalse);
    });
  });
}
