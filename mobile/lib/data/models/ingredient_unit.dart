class IngredientUnit {
  const IngredientUnit({
    required this.id,
    required this.ingredientId,
    required this.unit,
    this.kgPerUnit,
    this.sourceNote,
  });

  final int id;
  final int ingredientId;
  final String unit;
  final double? kgPerUnit;
  final String? sourceNote;

  factory IngredientUnit.fromMap(Map<String, Object?> map) => IngredientUnit(
        id: map['id'] as int,
        ingredientId: map['ingredient_id'] as int,
        unit: map['unit'] as String,
        kgPerUnit: (map['kg_per_unit'] as num?)?.toDouble(),
        sourceNote: map['source_note'] as String?,
      );

  factory IngredientUnit.fromJson(Map<String, dynamic> json) => IngredientUnit(
        id: json['id'] as int,
        ingredientId: json['ingredient_id'] as int,
        unit: json['unit'] as String,
        kgPerUnit: (json['kg_per_unit'] as num?)?.toDouble(),
        sourceNote: json['source_note'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'ingredient_id': ingredientId,
        'unit': unit,
        'kg_per_unit': kgPerUnit,
        'source_note': sourceNote,
      };
}
