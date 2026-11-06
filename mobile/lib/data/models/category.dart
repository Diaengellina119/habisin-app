class Category {
  const Category({
    required this.id,
    required this.name,
    this.icon,
    this.sortOrder = 0,
  });

  final int id;
  final String name;
  final String? icon;
  final int sortOrder;

  factory Category.fromMap(Map<String, Object?> map) => Category(
        id: map['id'] as int,
        name: map['name'] as String,
        icon: map['icon'] as String?,
        sortOrder: (map['sort_order'] as int?) ?? 0,
      );

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category.fromMap(Map<String, Object?>.from(json));
}
