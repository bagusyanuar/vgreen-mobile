import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/core/network/http_error_mapper.dart';
import 'package:vgreen_mobile/features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import 'package:vgreen_mobile/features/monitoring/data/mappers/monitoring_mapper.dart';
import 'package:vgreen_mobile/features/monitoring/data/models/monitoring_models.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/monitoring/domain/repositories/monitoring_repository.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';

/// Concrete [MonitoringRepository] mapping DTOs and errors safely.
class MonitoringRepositoryImpl implements MonitoringRepository {
  const MonitoringRepositoryImpl(this._remoteDataSource);

  final MonitoringRemoteDataSource _remoteDataSource;

  @override
  Future<Result<StationDetailInfo>> fetchStationDetail(String stationId) async {
    try {
      final model = await _remoteDataSource.fetchStationDetail(stationId);
      return Success(model.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<MonitoringFormBootstrap>> fetchFormBootstrap(
    String stationId, {
    String? reportId,
  }) async {
    try {
      final trimmedReportId = reportId?.trim();
      final shouldFetchDetail =
          trimmedReportId != null && trimmedReportId.isNotEmpty;

      final futures = <Future<Object>>[
        _remoteDataSource.fetchStationDetail(stationId),
        _remoteDataSource.fetchChecklistSlots(),
        if (shouldFetchDetail)
          _remoteDataSource.fetchInspectionDetail(trimmedReportId),
      ];
      final results = await Future.wait<Object>(futures);

      final stationDetail = results[0] as StationDetailModel;
      final slotModels = results[1] as List<ChecklistSlotModel>;
      final detailModel = shouldFetchDetail
          ? results[2] as InspectionDetailModel
          : null;

      final mappedDetail = stationDetail.toEntity();
      final slots = slotModels
          .where((s) => (s.id ?? '').trim().isNotEmpty)
          .map((s) => s.toPhotoSlot())
          .toList(growable: false);

      return Success(
        MonitoringFormBootstrap(
          machines: mappedDetail.machines,
          slots: slots,
          stationDetail: mappedDetail,
          existingReport: detailModel?.toEntity(),
        ),
      );
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<SubmittedInspection>> submitInspection(
    InspectionSubmitParams params,
  ) async {
    try {
      final model = await _remoteDataSource.submitInspection(params);
      return Success(model.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }

  @override
  Future<Result<SubmittedInspection>> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) async {
    try {
      final model = await _remoteDataSource.resubmitInspection(
        reportId: reportId,
        params: params,
      );
      return Success(model.toEntity());
    } catch (error) {
      return Err(HttpErrorMapper.toFailure(error));
    }
  }
}
