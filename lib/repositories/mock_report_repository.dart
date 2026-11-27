import '../mock_data/mock_reports.dart';
import '../models/report_model.dart';
import 'report_repository.dart';

class MockReportRepository implements ReportRepository {
  final List<ReportModel> _reports = List<ReportModel>.of(mockReports);

  @override
  Future<List<ReportModel>> fetchReports() async {
    final now = DateTime.now();
    return List.unmodifiable(
      _reports.where((report) => !report.isExpiredAt(now)),
    );
  }

  @override
  Future<List<ReportModel>> fetchExpiredReviewReports() async {
    final now = DateTime.now();
    return List.unmodifiable(
      _reports.where((report) => report.isReviewOverdueAt(now)),
    );
  }

  @override
  Future<void> submitReport(ReportModel report) async {
    _reports.insert(0, report);
  }
}
