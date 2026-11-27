import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/localization.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/news_image.dart';

class FeedStatusScreen extends StatelessWidget {
  const FeedStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<ReportsProvider>().reports;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Feed Status'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.sync, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Reporter feed'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text(context.tr('New submissions are pending admin verification and expire after 30 days'), style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (reports.isEmpty)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.inbox_outlined),
                title: Text(context.tr('No feed items yet')),
                subtitle: Text(context.tr('Submitted reports and review updates will appear here.')),
              ),
            ),
          ...reports.map(
            (report) => Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: report.attachmentBytes != null || report.imageUrl.trim().isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: report.attachmentBytes != null
                            ? Image.memory(report.attachmentBytes!, width: 56, height: 56, fit: BoxFit.cover)
                            : NewsImage(source: report.imageUrl, width: 56, height: 56),
                      )
                    : const CircleAvatar(
                        backgroundColor: AppColors.navy,
                        child: Icon(Icons.article_outlined, color: Colors.white),
                      ),
                title: Text(context.tr(report.title), maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${report.reporter} • ${report.reporterId}\n'
                  '${context.tr(report.category)} • ${context.tr(report.location)}\n'
                  '${context.tr('Posted')} ${_formatTimestamp(context, report.postedAt)} • '
                  '${context.tr(report.isAwaitingAdminReview ? 'Admin review due' : 'Expires')} '
                  '${MaterialLocalizations.of(context).formatMediumDate(report.isAwaitingAdminReview ? report.reviewDeadlineAt! : report.expiresAt)}',
                ),
                trailing: StatusChip(status: report.status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final time = TimeOfDay.fromDateTime(value);
    return '${localizations.formatMediumDate(value)} ${localizations.formatTimeOfDay(time)}';
  }
}
