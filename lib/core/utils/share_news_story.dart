import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/news_model.dart';
import '../../providers/language_provider.dart';
import 'localization.dart';
import 'published_time.dart';

/// Opens the platform share sheet so readers can choose WhatsApp, Instagram,
/// Messages, email, or any other installed app that accepts shared text.
Future<void> shareNewsStory(BuildContext context, NewsModel story) async {
  final languageCode = context.read<LanguageProvider>().languageCode;
  final title = context.tr(story.displayTitle(languageCode));
  final summary = story.displaySummary(languageCode).trim();
  final body = story.displayBody(languageCode).trim();
  final details = body.isNotEmpty ? body : summary;
  final location = context.tr(story.location);
  final authorLine = story.reporterId.isEmpty
      ? context.tr(story.author)
      : '${context.tr(story.author)} • ${context.tr('Reporter ID')}: ${story.reporterId}';
  final storyLink = story.shareUrl.trim();
  final photoLink = story.imageUrl.trim();

  final shareText = [
    title,
    if (details.isNotEmpty) details,
    if (location.isNotEmpty) '${context.tr('Location')}: $location',
    authorLine,
    newsPublishedLabel(context, story),
    if (storyLink.isNotEmpty) '${context.tr('Read more')}: $storyLink',
    if (storyLink.isEmpty && photoLink.isNotEmpty)
      '${context.tr('Photo')}: $photoLink',
    'MSR News',
  ].join('\n\n');

  final renderObject = context.findRenderObject();
  final origin = renderObject is RenderBox && renderObject.hasSize
      ? renderObject.localToGlobal(Offset.zero) & renderObject.size
      : null;

  try {
    await SharePlus.instance.share(
      ShareParams(
        title: title,
        text: shareText,
        sharePositionOrigin: origin,
      ),
    );
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('Could not open the share menu.'))),
    );
  }
}
