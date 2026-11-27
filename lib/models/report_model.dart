import 'dart:typed_data';

bool _awaitingAdminReview(String status) {
  final normalized = status.toLowerCase();
  return normalized == 'pending' ||
      normalized == 'in review' ||
      normalized == 'under review';
}

/// Frontend/API representation of a reporter submission.
///
/// `postedAt` and `expiresAt` are sent as ISO-8601 timestamps. The backend
/// should use `expiresAt` for its 30-day TTL/index so expiry works even when
/// clients are offline. `attachmentBytes` is transient upload data; send it as
/// a multipart file and persist the resulting `imageUrl`/file key.
class ReportModel {
  final String id;
  final String title;
  final String location;
  final String date;
  final String status;
  final String category;
  final String reporter;
  final String reporterId;
  final String imageUrl;
  final String attachmentFileName;
  final String notes;
  final String storyDetails;
  final DateTime postedAt;
  final DateTime expiresAt;
  final DateTime? reviewDeadlineAt;
  final Uint8List? attachmentBytes;

  ReportModel({
    this.id = '',
    required this.title,
    required this.location,
    required this.date,
    required this.status,
    required this.category,
    required this.reporter,
    required this.reporterId,
    this.imageUrl = '',
    this.attachmentFileName = '',
    this.notes = '',
    this.storyDetails = '',
    DateTime? postedAt,
    DateTime? expiresAt,
    DateTime? reviewDeadlineAt,
    this.attachmentBytes,
  }) : postedAt = postedAt ?? DateTime.now(),
       expiresAt = expiresAt ??
           (postedAt ?? DateTime.now()).add(const Duration(days: 30)),
       reviewDeadlineAt = reviewDeadlineAt ??
           (_awaitingAdminReview(status)
               ? (postedAt ?? DateTime.now()).add(const Duration(days: 15))
               : null);

  bool get isAwaitingAdminReview => _awaitingAdminReview(status);

  bool isReviewOverdueAt(DateTime now) =>
      isAwaitingAdminReview &&
      reviewDeadlineAt != null &&
      !reviewDeadlineAt!.isAfter(now);

  bool isExpiredAt(DateTime now) =>
      isReviewOverdueAt(now) || !expiresAt.isAfter(now);

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    final postedAt = DateTime.tryParse(
      (json['postedAt'] ?? json['posted_at'] ?? json['submittedAt'] ??
              json['createdAt'] ?? json['created_at'] ?? '')
          .toString(),
    ) ?? DateTime.now();
    return ReportModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      category: (json['category'] ?? '').toString(),
      reporter: (json['reporter'] ?? json['reporterName'] ?? '').toString(),
      reporterId: (json['reporterId'] ?? json['reporter_id'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '').toString(),
      attachmentFileName:
          (json['attachmentFileName'] ?? json['attachment_file_name'] ?? '')
              .toString(),
      notes: (json['notes'] ?? '').toString(),
      storyDetails: (json['storyDetails'] ?? json['story_details'] ?? '')
          .toString(),
      postedAt: postedAt,
      expiresAt: DateTime.tryParse(
        (json['expiresAt'] ?? json['expires_at'] ?? '').toString(),
      ) ?? postedAt.add(const Duration(days: 30)),
      reviewDeadlineAt: DateTime.tryParse(
        (json['reviewDeadlineAt'] ?? json['review_deadline_at'] ?? '').toString(),
      ),
    );
  }

  /// JSON metadata for the API. Upload [attachmentBytes] separately as multipart.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'location': location,
    'date': date,
    'status': status,
    'category': category,
    'reporter': reporter,
    'reporterId': reporterId,
    'imageUrl': imageUrl,
    'attachmentFileName': attachmentFileName,
    'notes': notes,
    'storyDetails': storyDetails,
    'postedAt': postedAt.toUtc().toIso8601String(),
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'reviewDeadlineAt': reviewDeadlineAt?.toUtc().toIso8601String(),
  };
}
