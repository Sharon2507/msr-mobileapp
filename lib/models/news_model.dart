/// Frontend representation of a news story.
///
/// `id` is the stable key used by API responses and detail routes. The JSON
/// keys in [fromJson] and [toJson] form the frontend/backend contract. Include
/// `postedAt` and `expiresAt` so feeds can hide stories after 30 days.
class NewsModel {
  final String id;
  final String title;
  final String category;
  final String location;
  final String time;
  final String imageUrl;
  final String summary;
  final String body;
  final String author;
  final String reporterId;
  final String shareUrl;
  final DateTime? postedAt;
  final DateTime? expiresAt;
  final Map<String, Map<String, String>> translations;

  const NewsModel({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.time,
    required this.summary,
    this.body = '',
    this.imageUrl = '',
    this.author = 'MSR News Desk',
    this.reporterId = '',
    this.shareUrl = '',
    this.postedAt,
    this.expiresAt,
    this.translations = const {},
  });

  String _localized(String field, String languageCode, String fallback) =>
      translations[languageCode]?[field] ?? fallback;
  String displayTitle(String languageCode) => _localized('title', languageCode, title);
  String displaySummary(String languageCode) => _localized('summary', languageCode, summary);
  String displayBody(String languageCode) => _localized('body', languageCode, body);
  String displayCategory(String languageCode) => _localized('category', languageCode, category);
  bool isExpiredAt(DateTime now) {
    final expiry = expiresAt ?? postedAt?.add(const Duration(days: 30));
    return expiry != null && !expiry.isAfter(now);
  }

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      time: (json['time'] ?? json['publishedAt'] ?? json['published_at'] ?? '')
          .toString(),
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      author: (json['author'] ?? json['reporterName'] ?? 'MSR News Desk').toString(),
      reporterId: (json['reporterId'] ?? json['reporter_id'] ?? '').toString(),
      shareUrl: (json['shareUrl'] ?? json['share_url'] ?? json['permalink'] ?? '').toString(),
      postedAt: DateTime.tryParse(
        (json['postedAt'] ?? json['posted_at'] ?? json['publishedAt'] ?? json['createdAt'] ?? '').toString(),
      ),
      expiresAt: DateTime.tryParse(
        (json['expiresAt'] ?? json['expires_at'] ?? '').toString(),
      ),
      translations: _parseTranslations(json['translations']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'location': location,
    'time': time,
    'imageUrl': imageUrl,
    'summary': summary,
    'body': body,
    'author': author,
    'reporterId': reporterId,
    'shareUrl': shareUrl,
    'postedAt': postedAt?.toUtc().toIso8601String(),
    'expiresAt': (expiresAt ?? postedAt?.add(const Duration(days: 30)))
        ?.toUtc()
        .toIso8601String(),
    'translations': translations,
  };
}

Map<String, Map<String, String>> _parseTranslations(dynamic raw) {
  if (raw is! Map) return const {};
  return raw.map<String, Map<String, String>>((language, fields) {
    final fieldMap = fields is Map ? fields : const <dynamic, dynamic>{};
    return MapEntry(
      language.toString(),
      fieldMap.map<String, String>(
        (field, value) => MapEntry(field.toString(), value.toString()),
      ),
    );
  });
}
