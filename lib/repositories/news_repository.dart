import '../models/news_model.dart';

/// Data access contract for news feeds.
///
/// Backend integration should provide another implementation of this
/// interface that maps API/database records to [NewsModel]. UI screens should
/// depend on the presentation state layer, not on an HTTP client or database
/// package.
/// Public feed implementations should return admin-approved stories only and
/// include `postedAt`/`expiresAt` for the 30-day lifecycle.
abstract interface class NewsRepository {
  Future<List<NewsModel>> fetchNews({String? category});

  Future<NewsModel?> fetchNewsById(String id);
}
