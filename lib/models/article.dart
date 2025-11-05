class Article {
  final int id;
  final String title;
  final String category;
  final String tag;
  final String details;
  final String image;
  final String date;

  Article({
    required this.id,
    required this.title,
    required this.category,
    required this.tag,
    required this.details,
    required this.image,
    required this.date,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    // API might return numbers as strings; handle gracefully
    int parseId(dynamic v) {
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    String _str(dynamic v) => v == null ? '' : v.toString();

    return Article(
      id: parseId(json['id'] ?? json['ID'] ?? json['Id']),
      title: _str(json['title'] ?? json['heading'] ?? ''),
      category: _str(json['category'] ?? ''),
      tag: _str(json['tag'] ?? ''),
      details: _str(json['details'] ?? json['body'] ?? ''),
      image: _str(json['image'] ?? json['image_url'] ?? ''),
      date: _str(json['date'] ?? json['published_at'] ?? ''),
    );
  }
}
