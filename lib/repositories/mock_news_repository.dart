import '../mock_data/mock_news.dart';
import '../models/news_model.dart';
import 'news_repository.dart';

/// Local sample data implementation used until a backend repository is wired.
class MockNewsRepository implements NewsRepository {
  @override
  Future<List<NewsModel>> fetchNews({String? category}) async {
    final normalizedCategory = category?.trim().toLowerCase();
    final stories = normalizedCategory == null || normalizedCategory.isEmpty
        ? mockNews
        : mockNews
              .where(
                (story) => story.category.toLowerCase() == normalizedCategory,
              )
              .toList();
    return List<NewsModel>.unmodifiable(stories);
  }

  @override
  Future<NewsModel?> fetchNewsById(String id) async {
    for (final story in mockNews) {
      if (story.id == id) return story;
    }
    return null;
  }
}
