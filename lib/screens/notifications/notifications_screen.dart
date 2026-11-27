import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/localization.dart';
import '../../providers/reports_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _read = <int>{};
  final _items = const [
    (Icons.verified, Colors.green, 'Report approved', 'Your agriculture report has been approved.'),
    (Icons.pending_actions, Colors.orange, 'KYC verification in progress', 'Your reporter documents are being reviewed.'),
    (Icons.campaign, Colors.blue, 'Bureau update', 'Desk sync completed successfully.'),
  ];

  @override
  Widget build(BuildContext context) {
    final expiredReports = context.watch<ReportsProvider>().expiredReviewReports;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Notifications')),
        actions: [
          TextButton(
            onPressed: () => setState(
              () => _read.addAll(List.generate(_items.length, (index) => index)),
            ),
            child: Text(
              context.tr('Mark all read'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final report in expiredReports)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFE5E8),
                  child: Icon(Icons.schedule, color: Colors.red),
                ),
                title: Text(
                  context.tr('Report review deadline passed'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${report.title}\n'
                  '${context.tr('Your report was automatically removed because admin approval was not received within 15 days.')}\n'
                  '${report.reporterId}',
                ),
              ),
            ),
          for (var index = 0; index < _items.length; index++)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _items[index].$2.withOpacity(.12),
                  child: Icon(_items[index].$1, color: _items[index].$2),
                ),
                title: Text(
                  context.tr(_items[index].$3),
                  style: TextStyle(
                    fontWeight: _read.contains(index)
                        ? FontWeight.normal
                        : FontWeight.bold,
                  ),
                ),
                subtitle: Text(context.tr(_items[index].$4)),
                trailing: _read.contains(index)
                    ? const Icon(Icons.done, color: Colors.green)
                    : const Icon(Icons.circle, size: 10, color: Colors.red),
                onTap: () {
                  setState(() => _read.add(index));
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(context.tr(_items[index].$3)),
                      content: Text(context.tr(_items[index].$4)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(context.tr('Close')),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
