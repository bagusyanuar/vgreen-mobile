import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Filter status values accepted by `GET /api/v1/schedule-sessions`.
enum ScheduleSessionStatus {
  waiting('WAITING'),
  pendingReview('PENDING_REVIEW'),
  revisionRequired('REVISION_REQUIRED'),
  approved('APPROVED');

  const ScheduleSessionStatus(this.apiValue);

  final String apiValue;
}

/// Tab badge counts returned in `meta.counts` by `GET /api/v1/schedule-sessions`.
class ScheduleSessionCounts {
  const ScheduleSessionCounts({
    this.all = 0,
    this.waiting = 0,
    this.pendingReview = 0,
    this.revisionRequired = 0,
    this.approved = 0,
  });

  final int all;
  final int waiting;
  final int pendingReview;
  final int revisionRequired;
  final int approved;
}

/// Domain item representing one scheduled station entry from
/// `GET /api/v1/schedule-sessions`.
class ScheduleSessionItem {
  const ScheduleSessionItem({
    required this.key,
    required this.scheduleId,
    required this.scheduleDate,
    this.startDate,
    this.endDate,
    required this.vendorOrganization,
    required this.areaName,
    required this.task,
    this.daysOverdue,
  });

  final String key;
  final String scheduleId;
  final DateTime scheduleDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final String vendorOrganization;
  final String areaName;
  final int? daysOverdue;
  final StationTask task;
}

/// Paginated result for `GET /api/v1/schedule-sessions`.
class ScheduleSessionPage {
  const ScheduleSessionPage({
    required this.items,
    required this.counts,
    this.page = 1,
    this.totalPages = 1,
    this.total = 0,
  });

  final List<ScheduleSessionItem> items;
  final ScheduleSessionCounts counts;
  final int page;
  final int totalPages;
  final int total;

  bool get hasMore => page < totalPages;
}
