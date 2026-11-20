class Ingredient {
  const Ingredient({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.defaultStorage,
    this.icon,
    this.shelfLifeFridgeDays,
    this.shelfLifeFreezerDays,
    this.shelfLifePantryDays,
    this.standardWeightKg,
    this.avgPricePerKgIdr,
    this.emissionFactorKgco2ePerKg,
    this.sourceNote,
    this.isPopular = false,
  });

  final int id;
  final int categoryId;
  final String name;
  final String? icon;
  final String defaultStorage;
  final int? shelfLifeFridgeDays;
  final int? shelfLifeFreezerDays;
  final int? shelfLifePantryDays;
  final double? standardWeightKg;
  final int? avgPricePerKgIdr;
  final double? emissionFactorKgco2ePerKg;
  final String? sourceNote;
  final bool isPopular;

  int? shelfLifeDays(String storage) => switch (storage) {
        'fridge' => shelfLifeFridgeDays,
        'freezer' => shelfLifeFreezerDays,
        'pantry' => shelfLifePantryDays,
        _ => null,
      };

  factory Ingredient.fromMap(Map<String, Object?> map) => Ingredient(
        id: map['id'] as int,
        categoryId: map['category_id'] as int,
        name: map['name'] as String,
        icon: map['icon'] as String?,
        defaultStorage: (map['default_storage'] as String?) ?? 'fridge',
        shelfLifeFridgeDays: map['shelf_life_fridge_days'] as int?,
        shelfLifeFreezerDays: map['shelf_life_freezer_days'] as int?,
        shelfLifePantryDays: map['shelf_life_pantry_days'] as int?,
        standardWeightKg: (map['standard_weight_kg'] as num?)?.toDouble(),
        avgPricePerKgIdr: map['avg_price_per_kg_idr'] as int?,
        emissionFactorKgco2ePerKg:
            (map['emission_factor_kgco2e_per_kg'] as num?)?.toDouble(),
        sourceNote: map['source_note'] as String?,
        isPopular: (map['is_popular'] as int? ?? 0) == 1,
      );

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as int,
        categoryId: json['category_id'] as int,
        name: json['name'] as String,
        icon: json['icon'] as String?,
        defaultStorage: (json['default_storage'] as String?) ?? 'fridge',
        shelfLifeFridgeDays: json['shelf_life_fridge_days'] as int?,
        shelfLifeFreezerDays: json['shelf_life_freezer_days'] as int?,
        shelfLifePantryDays: json['shelf_life_pantry_days'] as int?,
        standardWeightKg: (json['standard_weight_kg'] as num?)?.toDouble(),
        avgPricePerKgIdr: json['avg_price_per_kg_idr'] as int?,
        emissionFactorKgco2ePerKg:
            (json['emission_factor_kgco2e_per_kg'] as num?)?.toDouble(),
        sourceNote: json['source_note'] as String?,
        isPopular: (json['is_popular'] as bool?) ?? false,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'category_id': categoryId,
        'name': name,
        'icon': icon,
        'default_storage': defaultStorage,
        'shelf_life_fridge_days': shelfLifeFridgeDays,
        'shelf_life_freezer_days': shelfLifeFreezerDays,
        'shelf_life_pantry_days': shelfLifePantryDays,
        'standard_weight_kg': standardWeightKg,
        'avg_price_per_kg_idr': avgPricePerKgIdr,
        'emission_factor_kgco2e_per_kg': emissionFactorKgco2ePerKg,
        'source_note': sourceNote,
        'is_popular': isPopular ? 1 : 0,
      };
}
