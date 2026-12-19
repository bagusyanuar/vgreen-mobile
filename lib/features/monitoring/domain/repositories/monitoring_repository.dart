import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';

/// Repository contract for station detail, monitoring form bootstrap,
/// detail review, submission, and revision resubmission.
abstract interface class MonitoringRepository {
  Future<Result<StationDetailInfo>> fetchStationDetail(String stationId);

  Future<Result<MonitoringFormBootstrap>> fetchFormBootstrap(
    String stationId, {
    String? reportId,
  });

  Future<Result<SubmittedInspection>> submitInspection(
    InspectionSubmitParams params,
  );

  Future<Result<SubmittedInspection>> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  });
}
