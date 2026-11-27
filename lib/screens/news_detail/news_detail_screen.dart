import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/news_model.dart';
import '../../providers/news_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/news_image.dart';
import '../../core/utils/localization.dart';
import '../../core/utils/published_time.dart';
import '../../core/utils/share_news_story.dart';

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.story});

  final NewsModel story;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  Future<NewsModel?>? _storyFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _storyFuture ??= context.read<NewsProvider>().fetchStory(widget.story.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<NewsModel?>(
      future: _storyFuture,
      builder: (context, snapshot) {
        final story = snapshot.data ?? widget.story;
        final languageCode = context.watch<LanguageProvider>().languageCode;
        final articleBody = story.displayBody(languageCode).trim().isEmpty
            ? story.displaySummary(languageCode)
            : story.displayBody(languageCode);

        return Scaffold(
          appBar: AppBar(
            title: Text(context.tr('Story')),
            actions: [
              IconButton(
                tooltip: context.tr('Share'),
                onPressed: () => shareNewsStory(context, story),
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (story.imageUrl.trim().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: NewsImage(
                      source: story.imageUrl,
                      height: 220,
                    ),
                  ),
                if (story.imageUrl.trim().isNotEmpty)
                  const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      label: Text(context.tr(story.displayCategory(languageCode))),
                      backgroundColor: AppColors.redSoft,
                      labelStyle: const TextStyle(color: AppColors.red),
                      side: BorderSide.none,
                    ),
                    Text(
                      newsPublishedLabel(context, story),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(story.displayTitle(languageCode)),
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        context.tr(story.location),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${context.tr('By')} ${context.tr(story.author)}'
                  '${story.reporterId.isEmpty ? '' : ' • ${context.tr('Reporter ID')}: ${story.reporterId}'}',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 30),
                Text(
                  context.tr(articleBody),
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(
                      child: SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
