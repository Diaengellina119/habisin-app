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
  double? quantityKg,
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
    quantityKg: quantityKg,
    boughtAt: DateTime(2026, 11, 1),
    expiresAt: expiry,
  );
}

RecipeIngredient _row(
  int id,
  int ingredientId, {
  double? quantity,
  List<int>? altIngredientIds,
}) =>
    RecipeIngredient(
      id: id,
      recipeId: 1,
      ingredientId: ingredientId,
      name: 'Bahan $id',
      quantity: quantity,
      unit: 'gr',
      altIngredientIds: altIngredientIds,
    );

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

  group('D3 — pilih stok kartu S6b', () {
    test('satu stok bahan utama dipilih', () {
      final stok = _item(
        id: 1,
        ingredientId: 10,
        expiresAt: DateTime(2026, 11, 25),
      );
      expect(pickCardStock(_row(1, 10), [stok])?.id, 1);
    });

    test('beberapa stok: yang terdekat kedaluwarsa dipilih', () {
      final jauh = _item(
        id: 1,
        ingredientId: 10,
        expiresAt: DateTime(2026, 11, 28),
      );
      final dekat = _item(
        id: 2,
        ingredientId: 10,
        expiresAt: DateTime(2026, 11, 24),
      );
      final lain = _item(
        id: 3,
        ingredientId: 99,
        expiresAt: DateTime(2026, 11, 20),
      );
      expect(pickCardStock(_row(1, 10), [jauh, dekat, lain])?.id, 2);
    });

    test('stok pengganti saja dipilih', () {
      final pengganti = _item(
        id: 4,
        ingredientId: 21,
        expiresAt: DateTime(2026, 11, 26),
      );
      final row = _row(1, 20, altIngredientIds: [21]);
      expect(pickCardStock(row, [pengganti])?.id, 4);
    });

    test('tanpa stok mengembalikan null', () {
      expect(pickCardStock(_row(1, 10), const []), isNull);
      expect(
        pickCardStock(
          const RecipeIngredient(id: 9, recipeId: 1, name: 'Garam'),
          [_item(id: 1, ingredientId: 10)],
        ),
        isNull,
      );
    });

    test('tanggal sama dipecah oleh id terkecil', () {
      final a = _item(
        id: 7,
        ingredientId: 10,
        expiresAt: DateTime(2026, 11, 24),
      );
      final b = _item(
        id: 3,
        ingredientId: 10,
        expiresAt: DateTime(2026, 11, 24),
      );
      expect(pickCardStock(_row(1, 10), [a, b])?.id, 3);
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

  group('PRD 15.2 — kasus uji fungsi murni', () {
    final now = DateTime(2026, 11, 7);

    test('Expiry: beli 2026-11-01, umur 3 hari → 2026-11-04', () {
      expect(computeExpiry(DateTime(2026, 11, 1), 3), DateTime(2026, 11, 4));
    });

    test('Expiry, umur null → null', () {
      expect(computeExpiry(DateTime(2026, 11, 1), null), isNull);
    });

    test('Sisa hari: expires 11-04, now 11-02 14.00 → 2', () {
      expect(daysLeft(DateTime(2026, 11, 4), DateTime(2026, 11, 2, 14)), 2);
    });

    test('Slot pengingat normal: id 7 → (71, 11-02 08.00), (72, 11-03 08.00)', () {
      final slots = reminderSlots(
        7,
        DateTime(2026, 11, 4),
        DateTime(2026, 11, 1, 10),
      );
      expect(slots, hasLength(2));
      expect(slots[0].notificationId, 71);
      expect(slots[0].at, DateTime(2026, 11, 2, 8));
      expect(slots[1].notificationId, 72);
      expect(slots[1].at, DateTime(2026, 11, 3, 8));
    });

    test('Slot sebagian lewat → hanya (72, 11-03 08.00)', () {
      final slots = reminderSlots(
        7,
        DateTime(2026, 11, 4),
        DateTime(2026, 11, 2, 9),
      );
      expect(slots, hasLength(1));
      expect(slots.single.notificationId, 72);
      expect(slots.single.at, DateTime(2026, 11, 3, 8));
    });

    test('Slot semua lewat → kosong', () {
      expect(
        reminderSlots(7, DateTime(2026, 11, 4), DateTime(2026, 11, 3, 9)),
        isEmpty,
      );
    });

    test('Karbon: co2eKg(0.5, 2.0) → 1,0', () {
      expect(co2eKg(0.5, 2.0), 1.0);
    });

    test('Karbon, faktor null → null dan savedCo2eKg = 0', () {
      final carbon = co2eKg(0.5, null);
      expect(carbon, isNull);
      expect(savedCo2eKg(carbon), 0.0);
    });

    test('Berat, ons: toKg(3, ons) → 0,3', () {
      expect(toKg(3, 'ons'), closeTo(0.3, 1e-9));
    });

    test('Berat, ikat dengan kgPerUnit 0,2 → 0,4', () {
      expect(toKg(2, 'ikat', kgPerUnit: 0.2), closeTo(0.4, 1e-9));
    });

    test('Berat, ikat tanpa kgPerUnit → null', () {
      expect(toKg(2, 'ikat'), isNull);
    });

    test('Berat, isian pengguna overrideTotalKg 0,35 → 0,35', () {
      expect(toKg(2, 'ikat', overrideTotalKg: 0.35), 0.35);
    });

    test('Pencocokan penuh: [A, B, bumbu], stok A dan B → available 2, total 2', () {
      final rows = [
        _row(1, 10, quantity: 500),
        _row(2, 11, quantity: 500),
        const RecipeIngredient(id: 3, recipeId: 1, name: 'Garam'),
      ];
      final active = [
        _item(id: 1, ingredientId: 10, quantityKg: 0.8),
        _item(id: 2, ingredientId: 11, quantityKg: 0.8),
      ];
      final match = matchRecipe(rows, active, now);
      expect(match.available, 2);
      expect(match.total, 2);
      expect(isFullMatch(match), isTrue);
    });

    test('Pencocokan sebagian: stok A kedaluwarsa 1 hari → available 1, total 2, soonest 1', () {
      final rows = [_row(1, 10, quantity: 500), _row(2, 11, quantity: 500)];
      final active = [
        _item(
          id: 1,
          ingredientId: 10,
          expiresAt: DateTime(2026, 11, 8),
          quantityKg: 0.8,
        ),
      ];
      final match = matchRecipe(rows, active, now);
      expect(match.available, 1);
      expect(match.total, 2);
      expect(match.soonestDaysLeft, 1);
      expect(isFullMatch(match), isFalse);
    });

    test('Resep tanpa bahan utama: [bumbu] → total 0, isFullMatch salah', () {
      final match = matchRecipe(
        const [RecipeIngredient(id: 1, recipeId: 1, name: 'Garam')],
        const [],
        now,
      );
      expect(match.total, 0);
      expect(match.available, 0);
      expect(isFullMatch(match), isFalse);
    });

    test('Baris cukup: takaran 500 gr, stok A 800 gr → enough', () {
      final m = matchRow(
        _row(1, 10, quantity: 500),
        [_item(id: 1, ingredientId: 10, quantityKg: 0.8)],
        now,
      );
      expect(m.status, RowStatus.enough);
      expect(m.stockGrams, closeTo(800, 1e-9));
    });

    test('Baris stok kurang: takaran 500 gr, stok A 200 gr → short, available 0', () {
      final row = _row(1, 10, quantity: 500);
      final active = [_item(id: 1, ingredientId: 10, quantityKg: 0.2)];
      expect(matchRow(row, active, now).status, RowStatus.short);
      final match = matchRecipe([row], active, now);
      expect(match.available, 0);
      expect(match.total, 1);
      expect(isFullMatch(match), isFalse);
    });

    test('Baris belum tersedia: tanpa stok → missing', () {
      final m = matchRow(_row(1, 10, quantity: 500), const [], now);
      expect(m.status, RowStatus.missing);
      expect(m.stockGrams, 0);
      expect(m.soonestDaysLeft, isNull);
      expect(matchRecipe([_row(1, 10, quantity: 500)], const [], now).available, 0);
    });

    test('Bahan pengganti: baris A (pengganti B), stok B 600 gr, takaran 500 → enough', () {
      final m = matchRow(
        _row(1, 10, quantity: 500, altIngredientIds: [11]),
        [_item(id: 2, ingredientId: 11, quantityKg: 0.6)],
        now,
      );
      expect(m.status, RowStatus.enough);
      expect(m.stockGrams, closeTo(600, 1e-9));
    });

    test('Stok digabung: takaran 500 gr, A 300 gr + pengganti B 300 gr → enough', () {
      final m = matchRow(
        _row(1, 10, quantity: 500, altIngredientIds: [11]),
        [
          _item(id: 1, ingredientId: 10, quantityKg: 0.3),
          _item(id: 2, ingredientId: 11, quantityKg: 0.3),
        ],
        now,
      );
      expect(m.status, RowStatus.enough);
      expect(m.stockGrams, closeTo(600, 1e-9));
    });

    test('Berat stok tidak diketahui → enough', () {
      final item = _item(id: 1, ingredientId: 10);
      expect(stockGrams(item), isNull);
      final m = matchRow(_row(1, 10, quantity: 500), [item], now);
      expect(m.status, RowStatus.enough);
      expect(m.stockGrams, isNull);
    });

    test('planCooking: terdekat kedaluwarsa dulu → [(A, 300), (B, 200)]', () {
      final steps = planCooking(
        [_row(1, 10, quantity: 500)],
        [
          _item(
            id: 1,
            ingredientId: 10,
            expiresAt: DateTime(2026, 11, 8),
            quantityKg: 0.3,
          ),
          _item(
            id: 2,
            ingredientId: 10,
            expiresAt: DateTime(2026, 11, 10),
            quantityKg: 0.4,
          ),
        ],
      );
      expect(steps, hasLength(2));
      expect(steps[0].item.id, 1);
      expect(steps[0].usedGrams, closeTo(300, 1e-9));
      expect(steps[1].item.id, 2);
      expect(steps[1].usedGrams, closeTo(200, 1e-9));
    });

    test('planCooking: sebagian → [(A, 500)]', () {
      final steps = planCooking(
        [_row(1, 10, quantity: 500)],
        [_item(id: 1, ingredientId: 10, quantityKg: 0.8)],
      );
      expect(steps, hasLength(1));
      expect(steps.single.item.id, 1);
      expect(steps.single.usedGrams, closeTo(500, 1e-9));
    });

    test('planCooking: berat tidak diketahui → [(A, null)]', () {
      final steps = planCooking(
        [_row(1, 10, quantity: 500)],
        [_item(id: 1, ingredientId: 10)],
      );
      expect(steps, hasLength(1));
      expect(steps.single.item.id, 1);
      expect(steps.single.usedGrams, isNull);
    });

    test('Minggu ke-: tanggal 7, 8, 22, 31 → 0, 1, 3, 3', () {
      // Oktober punya 31 hari supaya tanggal 31 tidak ternormalisasi.
      expect(weekBucket(DateTime(2026, 10, 7)), 0);
      expect(weekBucket(DateTime(2026, 10, 8)), 1);
      expect(weekBucket(DateTime(2026, 10, 22)), 3);
      expect(weekBucket(DateTime(2026, 10, 31)), 3);
    });

    test('Filter Beranda: 0, 1, 2, 5, 9 → today, tomorrow, dayAfter, thisWeek, tidak ada', () {
      expect(inFilter(0, HomeFilter.today), isTrue);
      expect(inFilter(1, HomeFilter.tomorrow), isTrue);
      expect(inFilter(2, HomeFilter.dayAfter), isTrue);
      expect(inFilter(5, HomeFilter.thisWeek), isTrue);
      for (final f in HomeFilter.values) {
        expect(inFilter(9, f), isFalse, reason: '$f');
      }
    });
  });

  group('PRD 9.2 — kasus tepi pencocokan', () {
    final now = DateTime(2026, 11, 7);

    test('takaran null dianggap cukup', () {
      final m = matchRow(
        _row(1, 10, quantity: null),
        [_item(id: 1, ingredientId: 10, quantityKg: 0.2)],
        now,
      );
      expect(m.status, RowStatus.enough);
    });

    test('takaran null tanpa stok tetap missing', () {
      final m = matchRow(_row(1, 10, quantity: null), const [], now);
      expect(m.status, RowStatus.missing);
      expect(planCooking([_row(1, 10, quantity: null)], const []), isEmpty);
    });

    test('quantityKg 0 bukan null: stok 0 gr dan short bila takaran terisi', () {
      final item = _item(id: 1, ingredientId: 10, quantityKg: 0);
      expect(stockGrams(item), 0.0);
      expect(
        matchRow(_row(1, 10, quantity: 500), [item], now).status,
        RowStatus.short,
      );
    });

    test('quantityKg null → stockGrams null', () {
      expect(stockGrams(_item(id: 1, ingredientId: 10)), isNull);
    });

    test('takaran lebih besar dari total stok → short', () {
      final m = matchRow(
        _row(1, 10, quantity: 1000),
        [_item(id: 1, ingredientId: 10, quantityKg: 0.2)],
        now,
      );
      expect(m.status, RowStatus.short);
      expect(m.stockGrams, closeTo(200, 1e-9));
    });

    test('stok kurang tetap menyumbang soonestDaysLeft di matchRecipe', () {
      final match = matchRecipe(
        [_row(1, 10, quantity: 500)],
        [
          _item(
            id: 1,
            ingredientId: 10,
            expiresAt: DateTime(2026, 11, 8),
            quantityKg: 0.2,
          ),
        ],
        now,
      );
      expect(match.available, 0);
      expect(match.soonestDaysLeft, 1);
    });
  });

  group('ringkasan dialog Sudah Dimasak', () {
    PantryItem baris(String name, double kg) => PantryItem(
          id: name.hashCode,
          userId: 1,
          ingredientId: 1,
          name: name,
          categoryId: 1,
          storage: 'fridge',
          quantity: kg * 1000,
          unit: 'gram',
          quantityKg: kg,
          boughtAt: DateTime(2026, 11, 1),
          expiresAt: DateTime(2026, 11, 10),
        );

    test('nama dan gram ditampilkan per baris stok', () {
      final ringkasan = cookConfirmation([
        (item: baris('Dada Ayam', 0.8), usedGrams: 500),
        (item: baris('Bawang Putih', 0.2), usedGrams: 50),
      ]);

      expect(ringkasan, hasLength(2));
      expect(ringkasan.first.name, 'Dada Ayam');
      expect(ringkasan.first.grams, 500);
      expect(ringkasan.last.name, 'Bawang Putih');
      expect(ringkasan.last.grams, 50);
    });

    test('baris yang sama pada beberapa langkah dijumlahkan sekali', () {
      final ayam = baris('Dada Ayam', 0.8);
      final ringkasan = cookConfirmation([
        (item: ayam, usedGrams: 300),
        (item: baris('Bayam', 0.3), usedGrams: 100),
        (item: ayam, usedGrams: 200),
      ]);

      expect(ringkasan, hasLength(2));
      expect(ringkasan.where((entry) => entry.name == 'Dada Ayam'), hasLength(1));
      expect(
        ringkasan.firstWhere((entry) => entry.name == 'Dada Ayam').grams,
        500,
      );
    });

    test('berat tidak diketahui hanya menampilkan nama', () {
      final ringkasan = cookConfirmation([
        (item: baris('Ikat Kangkung', 0.5), usedGrams: null),
      ]);
      expect(ringkasan.single.grams, isNull);
    });
  });
}
