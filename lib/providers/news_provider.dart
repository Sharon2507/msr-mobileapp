import 'package:flutter/foundation.dart';
import 'dart:async';

import '../mock_data/mock_news.dart';
import '../models/news_model.dart';
import '../repositories/mock_news_repository.dart';
import '../repositories/news_repository.dart';

/// Holds feed state for the frontend and delegates all data access to a repo.
class NewsProvider extends ChangeNotifier {
  NewsProvider({NewsRepository? repository})
    : _repository = repository ?? MockNewsRepository(),
      _stories = List<NewsModel>.of(mockNews) {
    _expiryTimer = Timer.periodic(const Duration(minutes: 1), (_) => _expire());
  }

  final NewsRepository _repository;
  List<NewsModel> _stories;
  Timer? _expiryTimer;
  bool isLoading = false;
  String? errorMessage;

  List<NewsModel> get stories {
    final now = DateTime.now();
    return List.unmodifiable(_stories.where((story) => !story.isExpiredAt(now)));
  }

  Future<void> refresh({String? category}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _stories = await _repository.fetchNews(category: category);
      _stories = _stories.where((story) => !story.isExpiredAt(DateTime.now())).toList();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<NewsModel?> fetchStory(String id) async {
    try {
      final story = await _repository.fetchNewsById(id);
      if (story != null && !story.isExpiredAt(DateTime.now())) return story;
      for (final cachedStory in _stories) {
        if (cachedStory.id == id && !cachedStory.isExpiredAt(DateTime.now())) return cachedStory;
      }
      return null;
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  void _expire() {
    final now = DateTime.now();
    final originalCount = _stories.length;
    _stories.removeWhere((story) => story.isExpiredAt(now));
    if (_stories.length != originalCount) notifyListeners();
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }
}
