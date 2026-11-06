class PantryItem {
  const PantryItem({
    this.id,
    required this.userId,
    this.ingredientId,
    required this.name,
    required this.categoryId,
    required this.storage,
    required this.quantity,
    required this.unit,
    required this.boughtAt,
    required this.expiresAt,
    this.quantityKg,
    this.priceIdr,
    this.co2eKg,
    this.status = 'active',
    this.statusChangedAt,
    this.savedIdr,
    this.savedCo2eKg,
  });

  final int? id;
  final int userId;
  final int? ingredientId;
  final String name;
  final int categoryId;
  final String storage;
  final double quantity;
  final String unit;
  final double? quantityKg;
  final int? priceIdr;
  final double? co2eKg;
  final DateTime boughtAt;
  final DateTime expiresAt;
  final String status;
  final String? statusChangedAt;
  final int? savedIdr;
  final double? savedCo2eKg;

  bool get isActive => status == 'active';

  PantryItem copyWith({
    int? id,
    int? userId,
    int? ingredientId,
    String? name,
    int? categoryId,
    String? storage,
    double? quantity,
    String? unit,
    double? quantityKg,
    int? priceIdr,
    double? co2eKg,
    DateTime? boughtAt,
    DateTime? expiresAt,
    String? status,
    String? statusChangedAt,
    int? savedIdr,
    double? savedCo2eKg,
  }) {
    return PantryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ingredientId: ingredientId ?? this.ingredientId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      storage: storage ?? this.storage,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      quantityKg: quantityKg ?? this.quantityKg,
      priceIdr: priceIdr ?? this.priceIdr,
      co2eKg: co2eKg ?? this.co2eKg,
      boughtAt: boughtAt ?? this.boughtAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      savedIdr: savedIdr ?? this.savedIdr,
      savedCo2eKg: savedCo2eKg ?? this.savedCo2eKg,
    );
  }

  factory PantryItem.fromMap(Map<String, Object?> map) => PantryItem(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        ingredientId: map['ingredient_id'] as int?,
        name: map['name'] as String,
        categoryId: map['category_id'] as int,
        storage: map['storage'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        unit: map['unit'] as String,
        quantityKg: (map['quantity_kg'] as num?)?.toDouble(),
        priceIdr: map['price_idr'] as int?,
        co2eKg: (map['co2e_kg'] as num?)?.toDouble(),
        boughtAt: DateTime.parse(map['bought_at'] as String),
        expiresAt: DateTime.parse(map['expires_at'] as String),
        status: (map['status'] as String?) ?? 'active',
        statusChangedAt: map['status_changed_at'] as String?,
        savedIdr: map['saved_idr'] as int?,
        savedCo2eKg: (map['saved_co2e_kg'] as num?)?.toDouble(),
      );

  factory PantryItem.fromJson(Map<String, dynamic> json, {required int userId}) => PantryItem(
        userId: userId,
        ingredientId: json['ingredient_id'] as int?,
        name: json['name'] as String,
        categoryId: json['category_id'] as int,
        storage: json['storage'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String,
        quantityKg: (json['quantity_kg'] as num?)?.toDouble(),
        priceIdr: json['price_idr'] as int?,
        co2eKg: (json['co2e_kg'] as num?)?.toDouble(),
        boughtAt: DateTime.parse(json['bought_at'] as String),
        expiresAt: DateTime.parse(json['expires_at'] as String),
        status: (json['status'] as String?) ?? 'active',
        statusChangedAt: json['status_changed_at'] as String?,
        savedIdr: json['saved_idr'] as int?,
        savedCo2eKg: (json['saved_co2e_kg'] as num?)?.toDouble(),
      );

  Map<String, Object?> toMap({bool includeId = false}) => {
        if (includeId && id != null) 'id': id,
        'user_id': userId,
        'ingredient_id': ingredientId,
        'name': name,
        'category_id': categoryId,
        'storage': storage,
        'quantity': quantity,
        'unit': unit,
        'quantity_kg': quantityKg,
        'price_idr': priceIdr,
        'co2e_kg': co2eKg,
        'bought_at': _dateText(boughtAt),
        'expires_at': _dateText(expiresAt),
        'status': status,
        'status_changed_at': statusChangedAt,
        'saved_idr': savedIdr,
        'saved_co2e_kg': savedCo2eKg,
      };

  /// Payload cadangan ke server: kolom lokal tanpa id dan user_id.
  Map<String, Object?> toBackupJson() => {
        'ingredient_id': ingredientId,
        'name': name,
        'category_id': categoryId,
        'storage': storage,
        'quantity': quantity,
        'unit': unit,
        'quantity_kg': quantityKg,
        'price_idr': priceIdr,
        'co2e_kg': co2eKg,
        'bought_at': _dateText(boughtAt),
        'expires_at': _dateText(expiresAt),
        'status': status,
        'status_changed_at': statusChangedAt,
        'saved_idr': savedIdr,
        'saved_co2e_kg': savedCo2eKg,
      };

  static String _dateText(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
