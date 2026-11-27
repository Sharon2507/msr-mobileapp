import '../models/report_model.dart';

/// API boundary for reports. Implementations can map these methods to HTTP.
abstract interface class ReportRepository {
  /// Return active report records for the authenticated reporter.
  Future<List<ReportModel>> fetchReports();

  /// Return retained review-timeout notices even after their report is deleted.
  Future<List<ReportModel>> fetchExpiredReviewReports();

  Future<void> submitReport(ReportModel report);
}
