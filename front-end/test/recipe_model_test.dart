import 'package:flutter_test/flutter_test.dart';
import 'package:habisin/data/models/recipe.dart';

Map<String, dynamic> row(Object? quantity, Object? alt) => <String, dynamic>{
  'id': 1,
  'recipe_id': 1,
  'ingredient_id': 1,
  'name': 'Dada Ayam',
  'quantity': quantity,
  'unit': 'gr',
  'alt_ingredient_ids': alt,
  'sort_order': 0,
};

void main() {
  group('RecipeIngredient parsing toleran', () {
    test('quantity bulat, desimal, teks, dan null', () {
      expect(RecipeIngredient.fromJson(row(250, null)).quantity, 250.0);
      expect(RecipeIngredient.fromJson(row(250.5, null)).quantity, 250.5);
      expect(RecipeIngredient.fromJson(row('250.00', null)).quantity, 250.0);
      expect(RecipeIngredient.fromJson(row(null, null)).quantity, isNull);
      expect(RecipeIngredient.fromJson(row('abc', null)).quantity, isNull);
      expect(RecipeIngredient.fromJson(row(<int>[1], null)).quantity, isNull);
    });

    test('altIngredientIds larik, null, string JSON, dan nilai rusak', () {
      expect(
        RecipeIngredient.fromJson(row(250, <int>[2, 3])).altIngredientIds,
        <int>[2, 3],
      );
      expect(
        RecipeIngredient.fromJson(row(250, null)).altIngredientIds,
        isNull,
      );
      expect(
        RecipeIngredient.fromJson(row(250, '[2,3]')).altIngredientIds,
        <int>[2, 3],
      );
      expect(
        RecipeIngredient.fromJson(row(250, 'bukan json')).altIngredientIds,
        isNull,
      );
      expect(
        RecipeIngredient.fromJson(row(250, <String, dynamic>{'a': 1})).altIngredientIds,
        isNull,
      );
      expect(
        RecipeIngredient.fromJson(row(250, <Object?>[1, 'x', 3.0])).altIngredientIds,
        <int>[1, 3],
      );
    });

    test('fromMap menerima string JSON dari SQLite', () {
      final parsed = RecipeIngredient.fromMap(row('250.00', '[7]'));
      expect(parsed.quantity, 250.0);
      expect(parsed.altIngredientIds, <int>[7]);
      expect(parsed.toMap()['alt_ingredient_ids'], '[7]');
    });
  });
}
