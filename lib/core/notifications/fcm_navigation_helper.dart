import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Builds a [StationTask] from an FCM [payload] so notification taps can
/// navigate directly to `MonitoringDetailPage`.
///
/// Returns `null` when `station_id` is missing from `payload.data`, in which
/// case callers should fall back to `NotificationsPage`.
StationTask? buildStationTaskFromNotificationPayload(
  FcmNotificationPayload payload,
) {
  final stationId = payload.data['station_id']?.toString().trim() ?? '';
  if (stationId.isEmpty) return null;

  final rawReportId = payload.data['report_id']?.toString().trim() ?? '';
  final reportId = rawReportId.isEmpty ? null : rawReportId;

  final rawCode = payload.data['station_code']?.toString().trim() ?? '';
  final rawName = payload.data['station_name']?.toString().trim() ?? '';
  final rawRejection =
      payload.data['rejection_reason']?.toString().trim() ?? '';

  final status = switch (payload.type.trim()) {
    'inspection_revision_required' => StationSurveyStatus.needsRevision,
    'inspection_approved' => StationSurveyStatus.approved,
    'station_assigned' => StationSurveyStatus.needsSurvey,
    _ =>
      reportId != null
          ? StationSurveyStatus.pendingReview
          : StationSurveyStatus.needsSurvey,
  };

  return StationTask(
    id: stationId,
    code: rawCode,
    name: rawName.isNotEmpty ? rawName : 'Detail Monitoring',
    address: '-',
    vehicleType: StationVehicleType.car,
    status: status,
    hasPhotoDocumentation: reportId != null,
    scheduledDate: DateTime.now(),
    reviewNote:
        status == StationSurveyStatus.needsRevision && rawRejection.isNotEmpty
        ? rawRejection
        : null,
    reportId: reportId,
  );
}
