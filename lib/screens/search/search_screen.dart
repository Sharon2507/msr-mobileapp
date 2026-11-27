import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/news_provider.dart';
import '../../widgets/news_card.dart';
import '../../widgets/news_feed_status.dart';
import '../../core/utils/localization.dart';
import '../../providers/location_provider.dart';
import '../../providers/language_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final allStories = newsProvider.stories;
    final languageCode = context.watch<LanguageProvider>().languageCode;
    final stories = allStories
        .where((story) => locationProvider.includes(story.location))
        .toList();
    final normalizedQuery = query.trim().toLowerCase();
    final matchingStories = stories.where((story) {
      final searchableText =
          '${story.title} ${story.category} ${story.location} ${story.summary} '
                  '${story.displayTitle(languageCode)} ${story.displaySummary(languageCode)} '
                  '${context.tr(story.title)} ${context.tr(story.summary)}'
              .toLowerCase();
      return searchableText.contains(normalizedQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Search'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: context.tr('Search news, topics, locations...'),
              ),
            ),
          ),
          Expanded(
            child: matchingStories.isEmpty
                ? stories.isEmpty
                      ? allStories.isEmpty
                            ? NewsFeedStatus(provider: newsProvider)
                            : Center(child: Text(context.tr('No stories available in this location yet.')))
                      : Center(
                          child: Text(context.tr('No stories match your search.')),
                        )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: matchingStories
                        .map((story) => NewsCard(news: story))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
