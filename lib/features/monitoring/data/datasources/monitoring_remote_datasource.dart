import 'package:dio/dio.dart';

import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/monitoring/data/mappers/monitoring_mapper.dart';
import 'package:vgreen_mobile/features/monitoring/data/models/monitoring_models.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';

/// Remote contract for monitoring form bootstrap, detail review, submission,
/// and revision resubmission.
abstract interface class MonitoringRemoteDataSource {
  Future<StationDetailModel> fetchStationDetail(String stationId);

  Future<List<ChecklistSlotModel>> fetchChecklistSlots();

  Future<InspectionDetailModel> fetchInspectionDetail(String reportId);

  Future<InspectionSummaryModel> submitInspection(
    InspectionSubmitParams params,
  );

  Future<InspectionSummaryModel> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  });
}

/// HTTP implementation of [MonitoringRemoteDataSource] backed by [ApiClient].
class MonitoringRemoteDataSourceImpl implements MonitoringRemoteDataSource {
  const MonitoringRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  static const Duration _uploadSendTimeout = Duration(seconds: 90);
  static const Duration _uploadReceiveTimeout = Duration(seconds: 60);

  static bool _isValidIndonesiaLat(double? lat) =>
      lat != null && lat >= -12.0 && lat <= 7.0;

  static bool _isValidIndonesiaLng(double? lng) =>
      lng != null && lng >= 94.0 && lng <= 142.0;

  @override
  Future<StationDetailModel> fetchStationDetail(String stationId) async {
    final response = await _apiClient.get<StationDetailModel>(
      '/stations/$stationId',
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Data detail stasiun tidak valid.',
          );
        }
        return StationDetailModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Data detail stasiun kosong.');
    }
    return data;
  }

  @override
  Future<List<ChecklistSlotModel>> fetchChecklistSlots() async {
    final response = await _apiClient.get<List<ChecklistSlotModel>>(
      '/checklist-slots',
      options: Options(extra: const {AuthInterceptor.skipAuthKey: true}),
      fromJsonT: (json) {
        if (json is! List) {
          throw const ParseException(
            message: 'Daftar slot foto monitoring tidak valid.',
          );
        }
        return json
            .whereType<Map>()
            .map(
              (item) =>
                  ChecklistSlotModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList(growable: false);
      },
    );

    return response.data ?? const <ChecklistSlotModel>[];
  }

  @override
  Future<InspectionDetailModel> fetchInspectionDetail(String reportId) async {
    final response = await _apiClient.get<InspectionDetailModel>(
      '/inspections/$reportId',
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Data detail laporan monitoring tidak valid.',
          );
        }
        return InspectionDetailModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(
        message: 'Data detail laporan monitoring kosong.',
      );
    }
    return data;
  }

  @override
  Future<InspectionSummaryModel> submitInspection(
    InspectionSubmitParams params,
  ) async {
    final fields = await _buildFormFields(params, isResubmit: false);

    final response = await _apiClient.post<InspectionSummaryModel>(
      '/stations/${params.stationId}/inspections',
      data: FormData.fromMap(fields),
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: _uploadSendTimeout,
        receiveTimeout: _uploadReceiveTimeout,
      ),
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Respons pengiriman laporan tidak valid.',
          );
        }
        return InspectionSummaryModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Respons pengiriman laporan kosong.');
    }

    final alreadySubmitted = response.code == 'inspection_already_submitted';
    if (!alreadySubmitted) return data;
    return InspectionSummaryModel(
      id: data.id,
      stationId: data.stationId,
      scheduleId: data.scheduleId,
      clientRef: data.clientRef,
      approvalStatusId: data.approvalStatusId,
      alreadySubmitted: true,
    );
  }

  @override
  Future<InspectionSummaryModel> resubmitInspection({
    required String reportId,
    required InspectionSubmitParams params,
  }) async {
    final fields = await _buildFormFields(params, isResubmit: true);

    final response = await _apiClient.post<InspectionSummaryModel>(
      '/inspections/$reportId/resubmit',
      data: FormData.fromMap(fields),
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: _uploadSendTimeout,
        receiveTimeout: _uploadReceiveTimeout,
      ),
      fromJsonT: (json) {
        if (json is! Map<String, dynamic>) {
          throw const ParseException(
            message: 'Respons kirim ulang revisi tidak valid.',
          );
        }
        return InspectionSummaryModel.fromJson(json);
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ParseException(message: 'Respons kirim ulang revisi kosong.');
    }
    return data;
  }

  Future<Map<String, dynamic>> _buildFormFields(
    InspectionSubmitParams params, {
    required bool isResubmit,
  }) async {
    final fields = <String, dynamic>{
      'stage': params.stage.apiValue,
      'overall_condition': params.overallCondition.apiValue,
    };

    if (!isResubmit) {
      fields['client_ref'] = params.clientRef;
      final scheduleId = params.scheduleId?.trim();
      if (scheduleId != null && scheduleId.isNotEmpty) {
        fields['schedule_id'] = scheduleId;
      }
    }

    final trimmedNotes = params.notes?.trim();
    if (trimmedNotes != null && trimmedNotes.isNotEmpty) {
      fields['notes'] = trimmedNotes;
    }

    if (_isValidIndonesiaLat(params.latitude) &&
        _isValidIndonesiaLng(params.longitude)) {
      fields['latitude'] = params.latitude;
      fields['longitude'] = params.longitude;
    }

    for (var i = 0; i < params.machineEntries.length; i++) {
      final entry = params.machineEntries[i];
      final condition = entry.condition;
      if (condition == null) continue;
      fields['machine_conditions[$i][machine_id]'] = entry.machine.id;
      fields['machine_conditions[$i][condition]'] = condition.apiValue;
      final machineNotes = entry.notes.trim();
      if (machineNotes.isNotEmpty) {
        fields['machine_conditions[$i][notes]'] = machineNotes;
      }
    }

    for (final slot in params.photoSlots) {
      if (!slot.hasLocalFile) continue;
      final localPath = slot.localPath!;
      final slotId = slot.id.trim().toUpperCase();
      fields['photo_$slotId'] = await MultipartFile.fromFile(
        localPath,
        filename: '$slotId.jpg',
      );
      if (_isValidIndonesiaLat(slot.latitude) &&
          _isValidIndonesiaLng(slot.longitude)) {
        fields['lat_$slotId'] = slot.latitude;
        fields['lng_$slotId'] = slot.longitude;
      }
      final takenAtUtc = slot.takenAtUtc;
      if (takenAtUtc != null) {
        fields['taken_at_$slotId'] = takenAtUtc.toUtc().toIso8601String();
      }
    }

    return fields;
  }
}
