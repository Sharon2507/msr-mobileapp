import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/news_provider.dart';
import '../news_detail/news_detail_screen.dart';
import '../../widgets/news_card.dart';
import '../../widgets/news_feed_status.dart';
import '../submit_news/submit_news_screen.dart';
import '../reports/my_reports_screen.dart';
import '../reports/feed_status_screen.dart';
import '../../core/utils/localization.dart';
import '../../providers/language_provider.dart';
import '../../providers/location_provider.dart';
import '../../widgets/news_image.dart';
import '../../core/utils/published_time.dart';
import '../../providers/reports_provider.dart';
import '../notifications/notifications_screen.dart';

class HomeScreen extends StatelessWidget {
  final bool isReporter;
  final String? reporterId;
  final VoidCallback? onOpenReports;
  const HomeScreen({super.key, this.isReporter = false, this.reporterId, this.onOpenReports});
  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();
    final languageCode = context.watch<LanguageProvider>().languageCode;
    final locationProvider = context.watch<LocationProvider>();
    final reportProvider = context.watch<ReportsProvider>();
    final stories = newsProvider.stories
        .where((story) => locationProvider.includes(story.location))
        .toList();
    final featuredStory = stories.isEmpty ? null : stories.first;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (isReporter && reportProvider.expiredReviewReports.isNotEmpty)
          Card(
            color: AppColors.redSoft,
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded, color: AppColors.red),
              title: Text(context.tr('Report review deadline passed')),
              subtitle: Text(
                '${reportProvider.expiredReviewReports.length} '
                '${context.tr('report(s) were removed after 15 days without admin approval.')}',
              ),
              trailing: const Icon(Icons.chevron_right, color: AppColors.navy),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
            ),
          ),
        if (isReporter)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.amberSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(Icons.person_pin_circle, color: AppColors.red),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${reporterId?.isNotEmpty == true ? reporterId : 'REP1029'} • ${context.tr('Vizianagaram Desk')}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        context.tr('Shift Active • Desk Synchronized'),
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ),
                Text(
                  context.tr('● ACTIVE'),
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        if (isReporter) const SizedBox(height: 12),
        if (isReporter)
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.add_circle,
                  color: AppColors.red,
                  label: 'Submit News',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SubmitNewsScreen(reporterId: reporterId)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionCard(
                  icon: Icons.description,
                  color: AppColors.navy,
                  label: 'My Reports',
                  onTap: onOpenReports ?? () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(context.tr('My Reports'))),
                        body: const MyReportsScreen(isReporter: true),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionCard(
                  icon: Icons.trending_up,
                  color: AppColors.green,
                  label: 'Feed Status',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FeedStatusScreen()),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Featured Desk Story').toUpperCase(),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                context.tr('Live Broadcast'),
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        ),
        NewsFeedStatus(provider: newsProvider),
        if (featuredStory != null)
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NewsDetailScreen(story: featuredStory),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 175,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NewsImage(source: featuredStory.imageUrl, height: 175),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xCC102A43)],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            context.tr(featuredStory.displayCategory(languageCode)).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.tr(featuredStory.displayTitle(languageCode)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${context.tr(featuredStory.author)}'
                            '${featuredStory.reporterId.isEmpty ? '' : ' • ${context.tr('Reporter ID')}: ${featuredStory.reporterId}'}'
                            ' • ${newsPublishedLabel(context, featuredStory)}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Text(
          context.tr('Latest Bureau Feed'),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (stories.isEmpty && newsProvider.stories.isNotEmpty)
          Text(context.tr('No stories available in this location yet.')),
        ...stories.map((story) => NewsCard(news: story)),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
  const _ActionCard({
    required this.icon,
    required this.color,
    required this.label,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 104,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 7),
          Text(
            context.tr(label),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
