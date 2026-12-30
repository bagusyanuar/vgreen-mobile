import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Anti-Corruption Layer (ACL) mapping [ScheduleModel] lists to [StationTask].
extension ScheduleModelMapper on ScheduleModel {
  List<StationTask> toStationTasks() {
    final parsedEndDate = _parseDateOnly(endDate ?? date);
    final parsedStartDate = _parseOptionalDateOnly(startDate);
    final resolvedArea = area?.name?.trim();
    return stations
        .map(
          (station) => station.toEntity(
            scheduledDate: parsedEndDate,
            startDate: parsedStartDate,
            endDate: parsedEndDate,
            areaName: resolvedArea?.isNotEmpty == true ? resolvedArea : null,
            scheduleId: id,
          ),
        )
        .toList(growable: false);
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

/// Anti-Corruption Layer (ACL) mapping [ScheduleStationModel] to [StationTask].
extension ScheduleStationMapper on ScheduleStationModel {
  StationTask toEntity({
    required DateTime scheduledDate,
    DateTime? startDate,
    DateTime? endDate,
    int? daysOverdue,
    String? areaName,
    String? scheduleId,
  }) {
    final rawAddress = (summary.address ?? '').trim();
    final locationParts = [
      summary.city?.trim(),
      summary.province?.trim(),
    ].whereType<String>().where((part) => part.isNotEmpty).join(', ');

    final report = scheduledReport;
    final status = _mapSurveyStatus(report);
    final rawRejection = report?.rejectionReason?.trim();
    final reviewNote =
        status == StationSurveyStatus.needsRevision &&
            rawRejection != null &&
            rawRejection.isNotEmpty
        ? rawRejection
        : null;

    return StationTask(
      id: (summary.id ?? '').trim(),
      code: (summary.code ?? '').trim(),
      name: (summary.name ?? '').trim().isNotEmpty
          ? summary.name!.trim()
          : 'Stasiun VGreen',
      address: rawAddress.isNotEmpty
          ? rawAddress
          : (locationParts.isNotEmpty ? locationParts : '-'),
      vehicleType: _mapVehicleType(summary.facilityType?.id),
      status: status,
      hasPhotoDocumentation: report != null,
      scheduledDate: scheduledDate,
      startDate: startDate,
      endDate: endDate,
      daysOverdue: daysOverdue,
      areaName: areaName,
      reviewNote: reviewNote,
      scheduleId: scheduleId?.trim().isNotEmpty == true
          ? scheduleId!.trim()
          : null,
      reportId: report?.id?.trim().isNotEmpty == true
          ? report!.id!.trim()
          : null,
      latitude: summary.coordinates?.latitude,
      longitude: summary.coordinates?.longitude,
    );
  }

  static StationVehicleType _mapVehicleType(String? facilityId) {
    return switch (facilityId?.trim().toUpperCase()) {
      'EVCS' => StationVehicleType.car,
      'BSS' => StationVehicleType.motor,
      'COMBINED' => StationVehicleType.hybrid,
      _ => StationVehicleType.car,
    };
  }

  static StationSurveyStatus _mapSurveyStatus(ScheduledReportModel? report) {
    if (report == null) return StationSurveyStatus.needsSurvey;
    return switch (report.approvalStatus?.id?.trim().toUpperCase()) {
      'REVISION_REQUIRED' => StationSurveyStatus.needsRevision,
      'APPROVED' => StationSurveyStatus.approved,
      'PENDING_REVIEW' => StationSurveyStatus.pendingReview,
      _ => StationSurveyStatus.pendingReview,
    };
  }
}

/// Converts a list of [ScheduleModel] entries into a flat list of [StationTask].
extension ScheduleListMapper on List<ScheduleModel> {
  List<StationTask> toStationTasks() {
    return expand((schedule) => schedule.toStationTasks())
        .toList(growable: false);
  }
}
