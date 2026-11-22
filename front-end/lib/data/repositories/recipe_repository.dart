import '../../core/calc.dart';
import '../models/pantry_item.dart';
import '../models/recipe.dart';
import 'catalog_repository.dart';
import 'notification_repository.dart';
import 'pantry_repository.dart';

class RecipeWithMatch {
  const RecipeWithMatch({
    required this.recipe,
    required this.match,
    required this.rows,
  });

  final Recipe recipe;
  final RecipeMatch match;
  final List<RecipeIngredient> rows;
}

class RecipeIngredientStatus {
  const RecipeIngredientStatus({
    required this.row,
    required this.isMain,
    this.stock,
    this.candidates = const [],
    this.match,
  });

  final RecipeIngredient row;
  final bool isMain;
  final PantryItem? stock;

  /// Semua stok kandidat (bahan utama + pengganti), terdekat kedaluwarsa dulu.
  final List<PantryItem> candidates;

  /// Hasil [matchRow] untuk baris kartu; null pada bumbu.
  final RowMatch? match;

  bool get isAvailable => !isMain || stock != null;

  RowStatus get status =>
      match?.status ?? (stock == null ? RowStatus.missing : RowStatus.enough);

  /// Nama dan stok yang dipakai di kartu: kandidat dengan expiry terdekat.
  PantryItem? get displayStock {
    if (candidates.isEmpty) return stock;
    final sorted = [...candidates]
      ..sort((a, b) {
        final byDate = a.expiresAt.compareTo(b.expiresAt);
        return byDate != 0 ? byDate : (a.id ?? 0).compareTo(b.id ?? 0);
      });
    return sorted.first;
  }
}

class RecipeDetail {
  const RecipeDetail({
    required this.recipe,
    required this.rows,
    required this.match,
    required this.statuses,
  });

  final Recipe recipe;
  final List<RecipeIngredient> rows;
  final RecipeMatch match;
  final List<RecipeIngredientStatus> statuses;

  /// Tombol "Sudah Dimasak" aktif bila ada baris kartu cukup atau kurang
  /// (PRD 9.3), bukan hanya baris cukup.
  bool get hasCookableStock =>
      statuses.any((status) => status.isMain && status.status != RowStatus.missing);
}

class RecipeRepository {
  RecipeRepository(this._catalog, this._pantry, this._logs);

  final CatalogRepository _catalog;
  final PantryRepository _pantry;
  final NotificationRepository _logs;

  Future<List<RecipeWithMatch>> list(
    int userId, {
    int? categoryId,
    String query = '',
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final recipes = await _catalog.recipes(categoryId: categoryId);
    final allRows = await _catalog.allRecipeIngredients();
    final active = await _pantry.active(userId);
    final rowsByRecipe = <int, List<RecipeIngredient>>{};
    for (final row in allRows) {
      rowsByRecipe.putIfAbsent(row.recipeId, () => []).add(row);
    }

    final needle = query.trim().toLowerCase();
    final result = <RecipeWithMatch>[];
    for (final recipe in recipes) {
      final rows = rowsByRecipe[recipe.id] ?? const <RecipeIngredient>[];
      if (needle.isNotEmpty) {
        final inTitle = recipe.title.toLowerCase().contains(needle);
        final inIngredients =
            rows.any((r) => r.name.toLowerCase().contains(needle));
        if (!inTitle && !inIngredients) continue;
      }
      result.add(
        RecipeWithMatch(
          recipe: recipe,
          match: matchRecipe(rows, active, clock),
          rows: rows,
        ),
      );
    }

    result.sort((a, b) {
      final sa = a.match.soonestDaysLeft;
      final sb = b.match.soonestDaysLeft;
      if (sa == null && sb != null) return 1;
      if (sa != null && sb == null) return -1;
      if (sa != null && sb != null && sa != sb) return sa.compareTo(sb);
      if (a.match.available != b.match.available) {
        return b.match.available.compareTo(a.match.available);
      }
      return a.recipe.title.toLowerCase().compareTo(b.recipe.title.toLowerCase());
    });
    return result;
  }

  Future<RecipeDetail?> detail(int userId, int recipeId, {DateTime? now}) async {
    final clock = now ?? DateTime.now();
    final recipe = await _catalog.recipe(recipeId);
    if (recipe == null) return null;
    final rows = await _catalog.recipeIngredients(recipeId);
    final active = await _pantry.active(userId);
    final match = matchRecipe(rows, active, clock);

    final statuses = <RecipeIngredientStatus>[];
    for (final row in rows) {
      if (row.ingredientId == null) {
        statuses.add(RecipeIngredientStatus(row: row, isMain: false));
        continue;
      }
      // Kandidat = bahan utama dan penggantinya (PRD 10.7). Stok dihitung
      // dari semua kandidat, nama/expiry diambil dari yang terdekat.
      final ids = {row.ingredientId!, ...?row.altIngredientIds};
      final stocks = active.where((p) => ids.contains(p.ingredientId)).toList()
        ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
      statuses.add(
        RecipeIngredientStatus(
          row: row,
          isMain: true,
          stock: stocks.isEmpty ? null : stocks.first,
          candidates: stocks,
          match: matchRow(row, active, clock),
        ),
      );
    }
    const urutan = [RowStatus.enough, RowStatus.short, RowStatus.missing];
    statuses.sort((a, b) {
      if (a.isMain != b.isMain) return a.isMain ? -1 : 1;
      if (a.isMain && b.isMain) {
        final statusA = urutan.indexOf(a.status);
        final statusB = urutan.indexOf(b.status);
        if (statusA != statusB) return statusA.compareTo(statusB);
        final tanggalA = a.displayStock?.expiresAt;
        final tanggalB = b.displayStock?.expiresAt;
        if (tanggalA != null && tanggalB != null && tanggalA != tanggalB) {
          return tanggalA.compareTo(tanggalB);
        }
      }
      return a.row.sortOrder.compareTo(b.row.sortOrder);
    });

    return RecipeDetail(
      recipe: recipe,
      rows: rows,
      match: match,
      statuses: statuses,
    );
  }

  /// Satu stok active terdekat untuk setiap bahan utama yang tersedia.
  Future<List<PantryItem>> cookableItems(
    int userId,
    List<RecipeIngredient> rows, {
    DateTime? now,
  }) async {
    final active = await _pantry.active(userId);
    final chosen = <PantryItem>[];
    final main = rows.where((r) => r.ingredientId != null);
    for (final row in main) {
      final stocks = active
          .where((p) => p.ingredientId == row.ingredientId)
          .toList()
        ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
      if (stocks.isNotEmpty) chosen.add(stocks.first);
    }
    return chosen;
  }

  /// Kurangi stok sesuai takaran resep memakai [planCooking] (PRD 9.3).
  Future<List<PantryItem>> cookRecipe(
    int userId,
    int recipeId, {
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final rows = await _catalog.recipeIngredients(recipeId);
    if (rows.isEmpty) return const [];
    final active = await _pantry.active(userId);
    final steps = planCooking(rows, active);
    if (steps.isEmpty) return const [];
    final changed = await _pantry.cookPlan(userId, steps, clock);
    if (changed.isNotEmpty) {
      await _logs.syncExpiryLog(userId, clock);
    }
    return changed;
  }
}
