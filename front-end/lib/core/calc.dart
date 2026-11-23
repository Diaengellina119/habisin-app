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

/// Berat stok dalam gram. null = tidak diketahui (satuan tanpa kg_per_unit
/// dan tanpa isian pengguna).
double? stockGrams(PantryItem p) =>
    p.quantityKg == null ? null : p.quantityKg! * 1000;

enum RowStatus { enough, short, missing }

typedef RowMatch = ({
  RowStatus status,
  double? stockGrams,
  int? soonestDaysLeft,
});

/// Satu baris kartu (ingredientId != null). Kandidat = ingredientId + altIngredientIds.
/// Stok semua kandidat dijumlahkan. Berat stok atau takaran tidak diketahui
/// => dianggap cukup.
RowMatch matchRow(RecipeIngredient r, List<PantryItem> active, DateTime now) {
  final ids = {r.ingredientId!, ...?r.altIngredientIds};
  final stock = active.where((p) => ids.contains(p.ingredientId)).toList();
  if (stock.isEmpty) {
    return (status: RowStatus.missing, stockGrams: 0, soonestDaysLeft: null);
  }
  final soonest = stock
      .map((p) => daysLeft(p.expiresAt, now))
      .reduce((a, b) => a < b ? a : b);
  final known = stock.every((p) => stockGrams(p) != null);
  final total = known ? stock.fold<double>(0, (s, p) => s + stockGrams(p)!) : null;
  final need = r.quantity; // gram
  final status = (total == null || need == null || total >= need)
      ? RowStatus.enough
      : RowStatus.short;
  return (status: status, stockGrams: total, soonestDaysLeft: soonest);
}

/// Pencocokan resep. Hanya baris kartu (ingredientId != null) yang dihitung.
/// available = jumlah baris berstatus cukup. soonestDaysLeft = stok terdekat
/// kedaluwarsa di antara baris yang punya stok (cukup atau kurang).
typedef RecipeMatch = ({int available, int total, int? soonestDaysLeft});

RecipeMatch matchRecipe(
  List<RecipeIngredient> rows,
  List<PantryItem> active,
  DateTime now,
) {
  final cards = rows.where((r) => r.ingredientId != null).toList();
  var available = 0;
  int? soonest;
  for (final r in cards) {
    final m = matchRow(r, active, now);
    if (m.status == RowStatus.missing) continue;
    final d = m.soonestDaysLeft!;
    if (soonest == null || d < soonest) soonest = d;
    if (m.status == RowStatus.enough) available++;
  }
  return (available: available, total: cards.length, soonestDaysLeft: soonest);
}

/// Satu stok untuk kartu S6b (PRD 10.7): dari stok `active` berbahan utama
/// atau pengganti baris itu, pilih yang `expires_at`-nya terdekat; null bila
/// tidak ada. Ties dipecah oleh id terkecil agar sama dengan
/// `RecipeIngredientStatus.displayStock` di repository.
PantryItem? pickCardStock(RecipeIngredient row, List<PantryItem> active) {
  final mainId = row.ingredientId;
  if (mainId == null) return null;
  final ids = {mainId, ...?row.altIngredientIds};
  PantryItem? best;
  for (final item in active) {
    if (!item.isActive || !ids.contains(item.ingredientId)) continue;
    if (best == null) {
      best = item;
      continue;
    }
    final byDate = item.expiresAt.compareTo(best.expiresAt);
    if (byDate < 0 || (byDate == 0 && (item.id ?? 0) < (best.id ?? 0))) {
      best = item;
    }
  }
  return best;
}

/// Resep "cocok" = semua baris kartunya berstatus cukup.
bool isFullMatch(RecipeMatch m) => m.total > 0 && m.available == m.total;

/// Rencana pengurangan stok untuk "Sudah Dimasak". Per baris kartu: ambil dari stok kandidat
/// berurutan expiresAt terdekat sampai takaran terpenuhi atau stok habis.
/// usedGrams null = seluruh item dipakai (berat atau takaran tidak diketahui,
/// perilaku lama).
typedef CookStep = ({PantryItem item, double? usedGrams});

List<CookStep> planCooking(List<RecipeIngredient> rows, List<PantryItem> active) {
  final steps = <CookStep>[];
  for (final r in rows.where((r) => r.ingredientId != null)) {
    final ids = {r.ingredientId!, ...?r.altIngredientIds};
    final stock = active.where((p) => ids.contains(p.ingredientId)).toList()
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    var need = r.quantity; // gram
    for (final p in stock) {
      final g = stockGrams(p);
      if (g == null || need == null) {
        steps.add((item: p, usedGrams: null));
        break;
      }
      final used = g < need ? g : need;
      steps.add((item: p, usedGrams: used));
      need -= used;
      if (need <= 0) break;
    }
  }
  return steps;
}

/// Ringkasan dialog "Sudah Dimasak" (PRD 9.3): satu baris per stok yang
/// dikurangi, dengan total gram. Baris yang muncul pada beberapa langkah
/// dijumlahkan supaya angka di dialog sama dengan pengurangan di `cookPlan`.
List<({String name, double? grams})> cookConfirmation(List<CookStep> steps) {
  final ringkasan = <String, double?>{};
  final urutan = <String>[];
  for (final step in steps) {
    final name = step.item.name;
    if (!ringkasan.containsKey(name)) {
      ringkasan[name] = step.usedGrams;
      urutan.add(name);
      continue;
    }
    final sebelumnya = ringkasan[name];
    ringkasan[name] = (sebelumnya == null || step.usedGrams == null)
        ? null
        : sebelumnya + step.usedGrams!;
  }
  return urutan.map((name) => (name: name, grams: ringkasan[name])).toList();
}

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
