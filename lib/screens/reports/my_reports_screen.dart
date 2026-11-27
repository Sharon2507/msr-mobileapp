import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/reports_provider.dart';
import 'package:provider/provider.dart';
import '../../models/report_model.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/stat_card.dart';
import '../submit_news/submit_news_screen.dart';
import '../../core/utils/localization.dart';
import '../../widgets/news_image.dart';

class MyReportsScreen extends StatefulWidget {
  final bool isReporter;
  final String? reporterId;
  const MyReportsScreen({super.key, this.isReporter = false, this.reporterId});
  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String filter = 'All Reports';
  final filters = ['All Reports', 'Pending', 'Approved', 'Rejected'];
  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.sizeOf(context).width >= 700 ? 4 : 2;
    final allReports = context.watch<ReportsProvider>().reports;
    final reports = allReports
        .where((r) => filter == 'All Reports' || r.status == filter)
        .toList();
    final filedCount = allReports.length;
    final approvedCount = allReports.where((r) => r.status == 'Approved').length;
    final pendingCount = allReports.where((r) => r.status == 'Pending').length;
    final rejectedCount = allReports.where((r) => r.status == 'Rejected').length;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('DESK AUDIT'),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.tr('Bureau Reports Portal'),
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => context.read<ReportsProvider>().refresh(),
              icon: const Icon(Icons.sync),
              label: Text(context.tr('Sync Feed')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.navy.withOpacity(.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            context.tr('Live sync with Vizianagaram Desk Chief • Zone 4'),
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          childAspectRatio: columns == 2 ? 1.25 : .95,
          crossAxisSpacing: 6,
          children: [
            StatCard(
              label: context.tr('Filed'),
              value: '$filedCount',
              color: AppColors.navy,
              icon: Icons.folder,
            ),
            StatCard(
              label: context.tr('Approved'),
              value: '$approvedCount',
              color: AppColors.green,
              icon: Icons.check_circle,
            ),
            StatCard(
              label: context.tr('Pending'),
              value: '$pendingCount',
              color: AppColors.amber,
              icon: Icons.access_time,
            ),
            StatCard(
              label: context.tr('Rejected'),
              value: '$rejectedCount',
              color: AppColors.red,
              icon: Icons.cancel,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(context.tr(f)),
                      selected: filter == f,
                      onSelected: (_) => setState(() => filter = f),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        ...reports.map((r) => _ReportCard(report: r)),
        if (reports.isEmpty) Text(context.tr('No reports found for this filter.')),
        if (widget.isReporter)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FloatingActionButton.extended(
              onPressed: () async {
                final submitted = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => SubmitNewsScreen(reporterId: widget.reporterId)),
                );
                if (submitted == true && mounted) setState(() {});
              },
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Submit News')),
            ),
          ),
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ReportModel report;
  const _ReportCard({required this.report});
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (report.attachmentBytes != null || report.imageUrl.trim().isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: report.attachmentBytes != null
                  ? Image.memory(report.attachmentBytes!, height: 145, width: double.infinity, fit: BoxFit.cover)
                  : NewsImage(source: report.imageUrl, height: 145),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              const CircleAvatar(child: Text('NK')),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.reporter,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${report.reporterId} • ${context.tr(report.location)}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(status: report.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(report.title),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            '${context.tr(report.category)} • ${report.date} • '
            '${context.tr(report.isAwaitingAdminReview ? 'Admin review due' : 'Expires')} '
            '${MaterialLocalizations.of(context).formatMediumDate(report.isAwaitingAdminReview ? report.reviewDeadlineAt! : report.expiresAt)}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          if (report.storyDetails.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                context.tr(report.storyDetails),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (report.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${context.tr('Bureau Notes')}: ${context.tr(report.notes)}'),
            ),
        ],
      ),
    ),
  );
}
