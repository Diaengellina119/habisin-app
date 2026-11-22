import 'dart:convert';

import '../local/app_database.dart';
import '../models/article.dart';
import '../models/category.dart';
import '../models/ingredient.dart';
import '../models/ingredient_unit.dart';
import '../models/recipe.dart';

/// Baca katalog dari SQLite lokal.
class CatalogRepository {
  CatalogRepository(this._db);

  final AppDatabase _db;

  Future<List<Category>> categories() async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_categories',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Category.fromMap).toList();
  }

  Future<Category?> category(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Category.fromMap(rows.first);
  }

  Future<List<Ingredient>> ingredients({int? categoryId}) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_ingredients',
      where: categoryId == null ? null : 'category_id = ?',
      whereArgs: categoryId == null ? null : [categoryId],
      orderBy: 'is_popular DESC, name ASC',
    );
    return rows.map(Ingredient.fromMap).toList();
  }

  Future<Ingredient?> ingredient(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_ingredients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Ingredient.fromMap(rows.first);
  }

  Future<List<IngredientUnit>> units(int ingredientId) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_ingredient_units',
      where: 'ingredient_id = ?',
      whereArgs: [ingredientId],
    );
    return rows.map(IngredientUnit.fromMap).toList();
  }

  Future<double?> kgPerUnit(int ingredientId, String unit) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_ingredient_units',
      columns: ['kg_per_unit'],
      where: 'ingredient_id = ? AND unit = ?',
      whereArgs: [ingredientId, unit],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (rows.first['kg_per_unit'] as num?)?.toDouble();
  }

  Future<List<Recipe>> recipes({int? categoryId}) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_recipes',
      where: categoryId == null ? null : 'category_id = ?',
      whereArgs: categoryId == null ? null : [categoryId],
      orderBy: 'title ASC',
    );
    return rows.map(Recipe.fromMap).toList();
  }

  Future<Recipe?> recipe(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_recipes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Recipe.fromMap(rows.first);
  }

  Future<List<RecipeIngredient>> recipeIngredients(int recipeId) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_recipe_ingredients',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(RecipeIngredient.fromMap).toList();
  }

  Future<List<RecipeIngredient>> allRecipeIngredients() async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_recipe_ingredients',
      orderBy: 'recipe_id ASC, sort_order ASC, id ASC',
    );
    return rows.map(RecipeIngredient.fromMap).toList();
  }

  /// Resep yang memuat bahan ini sebagai utama ATAU pengganti (PRD 10.6).
  Future<List<Recipe>> recipesContainingIngredient(int ingredientId) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_recipe_ingredients',
      columns: ['recipe_id', 'ingredient_id', 'alt_ingredient_ids'],
    );
    final recipeIds = <int>{};
    for (final row in rows) {
      final recipeId = row['recipe_id'];
      if (recipeId is! int) continue;
      if (row['ingredient_id'] == ingredientId) {
        recipeIds.add(recipeId);
        continue;
      }
      if (_hasAlt(row['alt_ingredient_ids'], ingredientId)) {
        recipeIds.add(recipeId);
      }
    }
    if (recipeIds.isEmpty) return const [];
    final semua = await recipes();
    return semua.where((recipe) => recipeIds.contains(recipe.id)).toList();
  }

  bool _hasAlt(Object? raw, int ingredientId) {
    if (raw == null) return false;
    final decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! List) return false;
    return decoded.any((value) => value == ingredientId);
  }

  Future<List<Article>> articles() async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_articles',
      orderBy: 'sort_order ASC, published_at DESC',
    );
    return rows.map(Article.fromMap).toList();
  }

  Future<Article?> article(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'catalog_articles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Article.fromMap(rows.first);
  }
}
