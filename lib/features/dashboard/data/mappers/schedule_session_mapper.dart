import 'package:vgreen_mobile/core/network/api_response.dart';
import 'package:vgreen_mobile/features/dashboard/data/mappers/schedule_mapper.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/data/models/schedule_session_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/schedule_session.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';

/// Maps [ScheduleSessionModel] DTOs to domain [ScheduleSessionItem] entities.
extension ScheduleSessionModelMapper on ScheduleSessionModel {
  ScheduleSessionItem toEntity() {
    final parsedEndDate = _parseDateOnly(endDate ?? scheduleDate);
    final parsedStartDate = _parseOptionalDateOnly(startDate) ?? parsedEndDate;
    final resolvedArea = (areaName ?? '').trim();
    final stationAdapter = ScheduleStationModel(
      summary: station ?? const StationSummaryModel(),
      scheduledReport: report,
    );
    final task = stationAdapter.toEntity(
      scheduledDate: parsedEndDate,
      startDate: parsedStartDate,
      endDate: parsedEndDate,
      daysOverdue: daysOverdue,
      areaName: resolvedArea.isNotEmpty ? resolvedArea : null,
      scheduleId: scheduleId,
    );

    return ScheduleSessionItem(
      key: (key ?? '${scheduleId ?? ''}:${task.id}').trim(),
      scheduleId: (scheduleId ?? '').trim(),
      scheduleDate: parsedEndDate,
      startDate: parsedStartDate,
      endDate: parsedEndDate,
      vendorOrganization: (vendorOrganization ?? '').trim(),
      areaName: resolvedArea,
      daysOverdue: daysOverdue,
      task: task,
    );
  }

  static DateTime _parseDateOnly(String? rawDate) {
    final parsed = rawDate != null ? DateTime.tryParse(rawDate.trim()) : null;
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static DateTime? _parseOptionalDateOnly(String? rawDate) {
    final parsed = rawDate != null ? DateTime.tryParse(rawDate.trim()) : null;
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}

/// Maps [PaginationMeta] `statusCounts` (parsed from `meta.counts`) to
/// [ScheduleSessionCounts].
extension ScheduleSessionCountsMapper on PaginationMeta? {
  ScheduleSessionCounts toScheduleSessionCounts() {
    final counts = this?.statusCounts;
    if (counts == null) return const ScheduleSessionCounts();
    return ScheduleSessionCounts(
      all: counts['all'] ?? 0,
      waiting: counts['waiting'] ?? 0,
      pendingReview: counts['pending_review'] ?? 0,
      revisionRequired: counts['revision_required'] ?? 0,
      approved: counts['approved'] ?? 0,
    );
  }
}
