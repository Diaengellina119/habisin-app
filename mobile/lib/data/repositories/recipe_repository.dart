import '../../core/calc.dart';
import '../local/app_database.dart';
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
  });

  final RecipeIngredient row;
  final bool isMain;
  final PantryItem? stock;

  bool get isAvailable => !isMain || stock != null;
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
}

class RecipeRepository {
  RecipeRepository(this._db, this._catalog, this._pantry, this._logs);

  final AppDatabase _db;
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
      final stocks = active
          .where((p) => p.ingredientId == row.ingredientId)
          .toList()
        ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
      statuses.add(
        RecipeIngredientStatus(
          row: row,
          isMain: true,
          stock: stocks.isEmpty ? null : stocks.first,
        ),
      );
    }
    statuses.sort((a, b) {
      if (a.isMain != b.isMain) return a.isMain ? -1 : 1;
      if (a.isMain && b.isMain) {
        final aStock = a.stock;
        final bStock = b.stock;
        if (aStock == null && bStock != null) return 1;
        if (aStock != null && bStock == null) return -1;
        if (aStock != null && bStock != null) {
          return aStock.expiresAt.compareTo(bStock.expiresAt);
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

  /// Menandai satu stok terdekat untuk tiap bahan utama sebagai cooked.
  Future<List<PantryItem>> cookRecipe(
    int userId,
    int recipeId, {
    DateTime? now,
  }) async {
    final clock = now ?? DateTime.now();
    final rows = await _catalog.recipeIngredients(recipeId);
    final items = await cookableItems(userId, rows, now: clock);
    final ids = items
        .map((item) => item.id)
        .whereType<int>()
        .toList(growable: false);
    final changed = await _pantry.markCookedMany(userId, ids, clock);
    if (changed.isNotEmpty) {
      await _logs.syncExpiryLog(userId, clock);
    }
    return changed;
  }
}
