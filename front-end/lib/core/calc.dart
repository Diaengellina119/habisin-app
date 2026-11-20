import '../data/models/ingredient.dart';
import '../data/models/pantry_item.dart';
import '../data/models/recipe.dart';

/// Fungsi murni dari PRD bagian 9.2. Tidak boleh bergantung pada widget/database.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int? shelfLifeDays(Ingredient ing, String storage) => switch (storage) {
      'fridge' => ing.shelfLifeFridgeDays,
      'freezer' => ing.shelfLifeFreezerDays,
      'pantry' => ing.shelfLifePantryDays,
      _ => null,
    };

DateTime? computeExpiry(DateTime boughtAt, int? shelfDays) =>
    shelfDays == null ? null : dateOnly(boughtAt).add(Duration(days: shelfDays));

/// Hitung ulang tanggal kedaluwarsa saat penyimpanan atau tanggal beli berubah.
/// Bila pengguna sudah mengubah tanggalnya sendiri, nilai lama dipertahankan
/// (PRD 9.1). Nilai lama juga dipertahankan bila umur simpan tidak tersedia.
DateTime? recomputeExpiryIfAuto({
  required DateTime? currentExpiresAt,
  required bool expiryManuallyChanged,
  required DateTime boughtAt,
  required int? shelfDays,
}) {
  if (expiryManuallyChanged) return currentExpiresAt;
  return computeExpiry(boughtAt, shelfDays) ?? currentExpiresAt;
}

/// Pesan galat tanggal kedaluwarsa; null berarti valid.
String? expiryValidationMessage(DateTime? expiresAt, DateTime boughtAt) =>
    expiresAt != null && dateOnly(expiresAt).isBefore(dateOnly(boughtAt))
        ? 'Tanggal kedaluwarsa tidak boleh sebelum tanggal beli.'
        : null;

int daysLeft(DateTime expiresAt, DateTime now) =>
    dateOnly(expiresAt).difference(dateOnly(now)).inDays;

/// Berat total dalam kg. kg/gram/ons tetap, pcs/ikat/bungkus memakai kgPerUnit.
/// [overrideTotalKg] adalah isian "Perkiraan berat total" pengguna (sudah kg).
double? toKg(
  double quantity,
  String unit, {
  double? kgPerUnit,
  double? overrideTotalKg,
}) {
  if (overrideTotalKg != null && overrideTotalKg > 0) return overrideTotalKg;
  const fixed = {'kg': 1.0, 'gram': 0.001, 'ons': 0.1};
  final f = fixed[unit];
  if (f != null) return quantity * f;
  return kgPerUnit == null ? null : quantity * kgPerUnit;
}

double? co2eKg(double? weightKg, double? emissionFactor) =>
    (weightKg == null || emissionFactor == null)
        ? null
        : weightKg * emissionFactor;

int savedIdr(int? priceIdr) => priceIdr ?? 0;

double savedCo2eKg(double? co2e) => co2e ?? 0;

enum FreshStatus { fresh, soon, critical }

FreshStatus freshStatus(int days) =>
    days <= 0 ? FreshStatus.critical : days <= 2 ? FreshStatus.soon : FreshStatus.fresh;

String daysLeftLabel(int days) => days < 0
    ? 'Lewat ${-days} hari'
    : days == 0
        ? 'Hari ini'
        : days == 1
            ? 'Besok'
            : '$days hari lagi';

/// Filter chip di Beranda.
enum HomeFilter { today, tomorrow, dayAfter, thisWeek }

bool inFilter(int days, HomeFilter f) => switch (f) {
      HomeFilter.today => days <= 0,
      HomeFilter.tomorrow => days == 1,
      HomeFilter.dayAfter => days == 2,
      HomeFilter.thisWeek => days >= 3 && days <= 7,
    };

/// Slot pengingat: H-2 -> slot 1, H-1 -> slot 2. Hanya yang waktunya masih di masa depan.
List<({int notificationId, DateTime at})> reminderSlots(
  int itemId,
  DateTime expiresAt,
  DateTime now,
) {
  final e = dateOnly(expiresAt);
  final out = <({int notificationId, DateTime at})>[];
  for (final (daysBefore, slot) in [(2, 1), (1, 2)]) {
    final at = DateTime(e.year, e.month, e.day - daysBefore, 8);
    if (at.isAfter(now)) out.add((notificationId: itemId * 10 + slot, at: at));
  }
  return out;
}

/// Minggu ke-1..4 dalam bulan (indeks 0..3): tanggal 1-7, 8-14, 15-21, 22-akhir.
int weekBucket(DateTime d) => ((d.day - 1) ~/ 7).clamp(0, 3);

/// Pencocokan resep dengan stok. Hanya bahan utama (ingredientId != null).
typedef RecipeMatch = ({int available, int total, int? soonestDaysLeft});

RecipeMatch matchRecipe(
  List<RecipeIngredient> rows,
  List<PantryItem> active,
  DateTime now,
) {
  final main = rows.where((r) => r.ingredientId != null).toList();
  var available = 0;
  int? soonest;
  for (final r in main) {
    final days = active
        .where((p) => p.ingredientId == r.ingredientId)
        .map((p) => daysLeft(p.expiresAt, now))
        .toList();
    if (days.isEmpty) continue;
    available++;
    final d = days.reduce((a, b) => a < b ? a : b);
    if (soonest == null || d < soonest) soonest = d;
  }
  return (available: available, total: main.length, soonestDaysLeft: soonest);
}

/// Resep "cocok" = semua bahan utamanya tersedia.
bool isFullMatch(RecipeMatch m) => m.total > 0 && m.available == m.total;

/// Tanggal lokal tanpa offset: yyyy-MM-ddTHH:mm:ss.
String localDateTimeText(DateTime value) {
  final d = value;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}'
      'T${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

String dateText(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-${two(value.month)}-${two(value.day)}';
}
