import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../providers/news_provider.dart';
import '../core/utils/localization.dart';

/// Shared loading, empty, and retry states for repository-backed feeds.
class NewsFeedStatus extends StatelessWidget {
  const NewsFeedStatus({super.key, required this.provider});

  final NewsProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
              Expanded(
              child: Text(
                context.tr('News could not be refreshed. Please try again.'),
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            TextButton(
              onPressed: () => provider.refresh(),
              child: Text(context.tr('Retry')),
            ),
          ],
        ),
      );
    }

    if (provider.isLoading && provider.stories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!provider.isLoading && provider.stories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: Text(context.tr('No stories published yet.'))),
      );
    }

    return const SizedBox.shrink();
  }
}
