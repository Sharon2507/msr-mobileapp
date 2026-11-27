import 'package:flutter/material.dart';

import '../../models/news_model.dart';
import 'localization.dart';

String formatPublishedAt(BuildContext context, DateTime value) {
  final localizations = MaterialLocalizations.of(context);
  final time = TimeOfDay.fromDateTime(value);
  return '${localizations.formatMediumDate(value)} ${localizations.formatTimeOfDay(time)}';
}

String newsPublishedLabel(BuildContext context, NewsModel story) {
  final postedAt = story.postedAt;
  if (postedAt == null) return context.tr(story.time);
  return '${context.tr('Posted')} ${formatPublishedAt(context, postedAt)}';
}
