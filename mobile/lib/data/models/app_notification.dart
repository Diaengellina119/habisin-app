class AppNotification {
  const AppNotification({
    this.id,
    required this.userId,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.pantryItemId,
    this.slot,
    this.readAt,
  });

  final int? id;
  final int userId;
  final String kind;
  final int? pantryItemId;
  final int? slot;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory AppNotification.fromMap(Map<String, Object?> map) => AppNotification(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        kind: map['kind'] as String,
        pantryItemId: map['pantry_item_id'] as int?,
        slot: map['slot'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        readAt: map['read_at'] == null ? null : DateTime.parse(map['read_at'] as String),
      );
}
