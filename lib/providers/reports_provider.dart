import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/report_model.dart';
import '../repositories/mock_report_repository.dart';
import '../repositories/report_repository.dart';

/// Feed state and expiry notices for the reporter frontend.
/// The backend should enforce a 15-day review deadline and 30-day content TTL.
class ReportsProvider extends ChangeNotifier {
  ReportsProvider({ReportRepository? repository})
    : _repository = repository ?? MockReportRepository() {
    _expiryTimer = Timer.periodic(const Duration(minutes: 1), (_) => _expire());
  }

  final ReportRepository _repository;
  Timer? _expiryTimer;
  List<ReportModel> _reports = [];
  final List<ReportModel> _expiredReviewReports = [];
  bool isLoading = false;
  String? errorMessage;

  List<ReportModel> get reports {
    final now = DateTime.now();
    return List.unmodifiable(_reports.where((report) => !report.isExpiredAt(now)));
  }

  List<ReportModel> get expiredReviewReports =>
      List.unmodifiable(_expiredReviewReports);

  Future<void> refresh() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _addReviewExpiryNotices(
        await _repository.fetchExpiredReviewReports(),
      );
      _reports = await _repository.fetchReports();
      _expire();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submit(ReportModel report) async {
    await _repository.submitReport(report);
    _reports = [report, ..._reports.where((item) => item.id != report.id)];
    notifyListeners();
  }

  void _expire() {
    final now = DateTime.now();
    final originalCount = _reports.length;
    _addReviewExpiryNotices(
      _reports.where((item) => item.isReviewOverdueAt(now)),
    );
    _reports.removeWhere((report) => report.isExpiredAt(now));
    if (_reports.length != originalCount) notifyListeners();
  }

  void _addReviewExpiryNotices(Iterable<ReportModel> reports) {
    for (final report in reports) {
      final alreadyNotified = _expiredReviewReports.any(
        (item) => item.id == report.id && item.reporterId == report.reporterId,
      );
      if (!alreadyNotified) _expiredReviewReports.add(report);
    }
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }
}
