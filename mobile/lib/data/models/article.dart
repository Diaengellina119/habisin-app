class Article {
  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.sourceName,
    required this.publishedAt,
    this.image,
    this.sourceUrl,
    this.sortOrder = 0,
  });

  final int id;
  final String title;
  final String summary;
  final String body;
  final String? image;
  final String sourceName;
  final String? sourceUrl;
  final DateTime publishedAt;
  final int sortOrder;

  factory Article.fromMap(Map<String, Object?> map) => Article(
        id: map['id'] as int,
        title: map['title'] as String,
        summary: map['summary'] as String,
        body: map['body'] as String,
        image: map['image'] as String?,
        sourceName: map['source_name'] as String,
        sourceUrl: map['source_url'] as String?,
        publishedAt: DateTime.parse(map['published_at'] as String),
        sortOrder: (map['sort_order'] as int?) ?? 0,
      );

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: json['id'] as int,
        title: json['title'] as String,
        summary: json['summary'] as String,
        body: json['body'] as String,
        image: json['image'] as String?,
        sourceName: json['source_name'] as String,
        sourceUrl: json['source_url'] as String?,
        publishedAt: DateTime.parse(json['published_at'] as String),
        sortOrder: (json['sort_order'] as int?) ?? 0,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'summary': summary,
        'body': body,
        'image': image,
        'source_name': sourceName,
        'source_url': sourceUrl,
        'published_at': publishedAt.toIso8601String().split('T').first,
        'sort_order': sortOrder,
      };
}
