import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/news_provider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/news_card.dart';
import '../../widgets/news_feed_status.dart';
import '../../core/utils/localization.dart';
import '../../providers/location_provider.dart';

class NewsWireScreen extends StatefulWidget {
  final String? initialCategory;
  const NewsWireScreen({super.key, this.initialCategory});

  @override
  State<NewsWireScreen> createState() => _NewsWireScreenState();
}

class _NewsWireScreenState extends State<NewsWireScreen> {
  late String selected = widget.initialCategory ?? 'All';
  final categories = [
    'All',
    'District',
    'Breaking',
    'Politics',
    'Sports',
    'Cinema',
    'Business',
    'Education',
    'Agriculture',
  ];

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final allStories = newsProvider.stories;
    final stories = allStories
        .where((story) => locationProvider.includes(story.location))
        .toList();
    final visibleStories = selected == 'All'
        ? stories
        : selected == 'Breaking'
              ? stories.where((story) => story.category.toLowerCase() == 'breaking' || story.time.toLowerCase().contains('min')).toList()
        : stories
              .where(
                (story) =>
                    story.category.toLowerCase() == selected.toLowerCase(),
              )
              .toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          context.tr('News Wire'),
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories
                .map(
                  (category) => CategoryChip(
                    label: context.tr(category),
                    selected: selected == category,
                    onTap: () => setState(() => selected = category),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        NewsFeedStatus(provider: newsProvider),
        if (stories.isEmpty && allStories.isNotEmpty)
          Text(context.tr('No stories available in this location yet.')),
        if (visibleStories.isEmpty && stories.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(24),
            child: Text(context.tr('No stories in this category. Check back soon.')),
          ),
        ...visibleStories.map((story) => NewsCard(news: story)),
      ],
    );
  }
}
