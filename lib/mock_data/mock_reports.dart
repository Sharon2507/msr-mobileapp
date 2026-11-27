import '../models/report_model.dart';

final _mockReportClock = DateTime.now();

String _mockReportDate(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')} • '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

final mockReports = <ReportModel>[
  ReportModel(
    id: 'report-mock-traffic-001',
    title: 'Smart traffic sensors deployed across 8 junctions in Cantonment',
    location: 'Cantonment Ward',
    date: _mockReportDate(_mockReportClock.subtract(const Duration(minutes: 42))),
    status: 'Pending',
    category: 'CITY / TRAFFIC',
    reporter: 'Nageswar Kallikiri',
    reporterId: 'REP1029',
    postedAt: _mockReportClock.subtract(const Duration(minutes: 42)),
    notes: 'Under verification by Desk Chief',
    imageUrl: 'https://images.unsplash.com/photo-1522613658408-7cb704f49eb7?auto=format&fit=crop&w=1200&q=80',
  ),
  ReportModel(
    id: 'report-mock-agriculture-001',
    title: 'Farmers briefing on Rabi crop insurance completed',
    location: 'Gajapathinagaram Mandal',
    date: _mockReportDate(_mockReportClock.subtract(const Duration(hours: 3))),
    status: 'Approved',
    category: 'AGRICULTURE',
    reporter: 'Nageswar Kallikiri',
    reporterId: 'REP1029',
    postedAt: _mockReportClock.subtract(const Duration(hours: 3)),
    imageUrl: 'https://images.unsplash.com/photo-1708513520656-dd5d6d8a71fb?auto=format&fit=crop&w=1200&q=80',
  ),
  ReportModel(
    id: 'report-mock-civic-001',
    title: 'Drainage repair works delayed in Ward 14',
    location: 'Ward 14, Ring Road',
    date: _mockReportDate(_mockReportClock.subtract(const Duration(days: 1))),
    status: 'Rejected',
    category: 'CIVIC',
    reporter: 'Nageswar Kallikiri',
    reporterId: 'REP1029',
    postedAt: _mockReportClock.subtract(const Duration(days: 1)),
    notes: 'Please attach a clearer location photograph',
    imageUrl: 'https://images.unsplash.com/photo-1593436878396-e943a3cac98f?auto=format&fit=crop&w=1200&q=80',
  ),
];
