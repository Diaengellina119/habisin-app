import 'dart:convert';

double? _tolerantDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

int? _tolerantInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

Object? _decodeJsonText(String value) {
  try {
    return jsonDecode(value);
  } catch (_) {
    return null;
  }
}

List<int>? _tolerantIntList(Object? value) {
  if (value == null) return null;
  final decoded = value is String ? _decodeJsonText(value) : value;
  if (decoded is! List) return null;
  return decoded.map(_tolerantInt).whereType<int>().toList();
}

class Recipe {
  const Recipe({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.stepsText,
    this.summary,
    this.image,
    this.cookTimeMinutes,
    this.sourceNote,
  });

  final int id;
  final int categoryId;
  final String title;
  final String? summary;
  final String? image;
  final String stepsText;
  final int? cookTimeMinutes;
  final String? sourceNote;

  List<String> get steps => stepsText
      .split('\n')
      .map((step) => step.trim())
      .where((step) => step.isNotEmpty)
      .toList();

  factory Recipe.fromMap(Map<String, Object?> map) => Recipe(
        id: map['id'] as int,
        categoryId: map['category_id'] as int,
        title: map['title'] as String,
        summary: map['summary'] as String?,
        image: map['image'] as String?,
        stepsText: map['steps_text'] as String,
        cookTimeMinutes: map['cook_time_minutes'] as int?,
        sourceNote: map['source_note'] as String?,
      );

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as int,
        categoryId: json['category_id'] as int,
        title: json['title'] as String,
        summary: json['summary'] as String?,
        image: json['image'] as String?,
        stepsText: json['steps_text'] as String,
        cookTimeMinutes: json['cook_time_minutes'] as int?,
        sourceNote: json['source_note'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'category_id': categoryId,
        'title': title,
        'summary': summary,
        'image': image,
        'steps_text': stepsText,
        'cook_time_minutes': cookTimeMinutes,
        'source_note': sourceNote,
      };
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.name,
    this.ingredientId,
    this.quantity,
    this.unit,
    this.altIngredientIds,
    this.sortOrder = 0,
  });

  final int id;
  final int recipeId;
  final int? ingredientId;
  final String name;
  final double? quantity;
  final String? unit;
  final List<int>? altIngredientIds;
  final int sortOrder;

  factory RecipeIngredient.fromMap(Map<String, Object?> map) => RecipeIngredient(
        id: map['id'] as int,
        recipeId: map['recipe_id'] as int,
        ingredientId: map['ingredient_id'] as int?,
        name: map['name'] as String,
        quantity: _tolerantDouble(map['quantity']),
        unit: map['unit'] as String?,
        altIngredientIds: _tolerantIntList(map['alt_ingredient_ids']),
        sortOrder: (map['sort_order'] as int?) ?? 0,
      );

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) => RecipeIngredient(
        id: json['id'] as int,
        recipeId: json['recipe_id'] as int,
        ingredientId: json['ingredient_id'] as int?,
        name: json['name'] as String,
        quantity: _tolerantDouble(json['quantity']),
        unit: json['unit'] as String?,
        altIngredientIds: _tolerantIntList(json['alt_ingredient_ids']),
        sortOrder: (json['sort_order'] as int?) ?? 0,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'recipe_id': recipeId,
        'ingredient_id': ingredientId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'alt_ingredient_ids': altIngredientIds == null
            ? null
            : jsonEncode(altIngredientIds),
        'sort_order': sortOrder,
      };
}
