import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/news_provider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/news_card.dart';
import '../../widgets/news_feed_status.dart';
import '../../core/utils/localization.dart';
import '../../providers/location_provider.dart';

class LocalScreen extends StatefulWidget {
  final String? initialFilter;
  const LocalScreen({super.key, this.initialFilter});

  @override
  State<LocalScreen> createState() => _LocalScreenState();
}

class _LocalScreenState extends State<LocalScreen> {
  late String filter = widget.initialFilter ?? 'All Local';
  final filters = ['All Local', 'City', 'Traffic', 'Community'];

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final allStories = newsProvider.stories;
    final stories = allStories
        .where((story) => locationProvider.includes(story.location))
        .toList();
    final items = stories
        .where(
          (story) =>
              filter == 'All Local' ||
              (filter == 'Mandal' && story.location.toLowerCase().contains('mandal')) ||
              story.category.toLowerCase() == filter.toLowerCase(),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.near_me, color: AppColors.navy),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('Vizianagaram Zone • 24 Wards Monitored'),
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(context.tr('＋ Post Local'), style: TextStyle(color: AppColors.navy)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters
                .map(
                  (category) => CategoryChip(
                    label: context.tr(category),
                    selected: filter == category,
                    onTap: () => setState(() => filter = category),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.tr('◉ FIELD UPDATE: Monsoon drainage clearance • Live'),
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
        ),
        const SizedBox(height: 12),
        NewsFeedStatus(provider: newsProvider),
        if (stories.isEmpty && allStories.isNotEmpty)
          Text(context.tr('No stories available in this location yet.')),
        if (items.isEmpty && stories.isNotEmpty)
          Text(context.tr('No local updates in this category yet.')),
        ...items.map((story) => NewsCard(news: story)),
      ],
    );
  }
}
