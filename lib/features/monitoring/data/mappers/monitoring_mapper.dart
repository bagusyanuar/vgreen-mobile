import 'package:vgreen_mobile/features/monitoring/data/models/monitoring_models.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_submission.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';

/// ACL mapper translating [StationMachineModel] to [StationMachine].
extension StationMachineModelMapper on StationMachineModel {
  StationMachine toEntity() {
    final trimmedName = name?.trim();
    final trimmedStatus = status?.trim();
    return StationMachine(
      id: (id ?? '').trim(),
      name: (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : 'Mesin Charger',
      brand: _nullIfBlank(brand),
      modelSeries: _nullIfBlank(modelSeries),
      serialNumber: _nullIfBlank(serialNumber),
      powerCapacityKw: powerCapacityKw,
      socketTypes: _nullIfBlank(socketTypes),
      slotOrGunCount: slotOrGunCount ?? 1,
      status: (trimmedStatus != null && trimmedStatus.isNotEmpty)
          ? trimmedStatus
          : 'OPERATIONAL',
    );
  }
}

/// ACL mapper translating [StationDetailModel] to [StationDetailInfo].
extension StationDetailModelMapper on StationDetailModel {
  StationDetailInfo toEntity() {
    final rawStatusId = (statusId ?? '').trim().toUpperCase();
    final mappedStatusName =
        _nullIfBlank(statusName) ??
        switch (rawStatusId) {
          'OPERATIONAL' => 'Go Live',
          'ONSITE' => 'On Site',
          'CONSTRUCTION' => 'On Site',
          'ON_HOLD' => 'On Hold',
          _ => '-',
        };

    return StationDetailInfo(
      id: (id ?? '').trim(),
      code: (code ?? '').trim(),
      name: _nullIfBlank(name) ?? 'Stasiun VGreen',
      statusId: rawStatusId,
      statusName: mappedStatusName,
      facilityTypeId: _nullIfBlank(facilityTypeId),
      facilityTypeName: _nullIfBlank(facilityTypeName),
      landlordTypeId: _nullIfBlank(landlordTypeId),
      landlordTypeName: _nullIfBlank(landlordTypeName),
      powerCapacityKw: powerCapacityKw,
      socketTypes: _nullIfBlank(socketTypes),
      slotCount: slotCount,
      address: _nullIfBlank(address),
      province: _nullIfBlank(province),
      city: _nullIfBlank(city),
      postalCode: _nullIfBlank(postalCode),
      latitude: latitude,
      longitude: longitude,
      landlordName: _nullIfBlank(landlordName),
      landlordPhone: _nullIfBlank(landlordPhone),
      machines: machines
          .where((m) => (m.id ?? '').trim().isNotEmpty)
          .map((m) => m.toEntity())
          .toList(growable: false),
    );
  }
}

/// ACL mapper translating [ChecklistSlotModel] to [MonitoringPhotoSlot].
extension ChecklistSlotModelMapper on ChecklistSlotModel {
  MonitoringPhotoSlot toPhotoSlot() {
    final slotId = (id ?? '').trim().toUpperCase();
    final title = (label?.trim().isNotEmpty == true) ? label!.trim() : slotId;
    final desc = _nullIfBlank(description);
    return MonitoringPhotoSlot(
      id: slotId,
      category: _mapCategory(category, slotId),
      title: title,
      angleLabel: desc ?? 'Sudut: $title',
      isRequired: isRequired ?? true,
    );
  }

  static PhotoCategory _mapCategory(String? rawCategory, String slotId) {
    final key = (rawCategory ?? '').trim().toUpperCase();
    if (key.contains('MESIN') || slotId.startsWith('MESIN_')) {
      return PhotoCategory.mesin;
    }
    if (key.contains('PANEL') ||
        key.contains('TIANG') ||
        slotId.startsWith('PANEL_')) {
      return PhotoCategory.panelTiang;
    }
    return PhotoCategory.lahan;
  }
}

/// ACL mapper translating [InspectionSummaryModel] to [SubmittedInspection].
extension InspectionSummaryModelMapper on InspectionSummaryModel {
  SubmittedInspection toEntity() {
    return SubmittedInspection(
      id: (id ?? '').trim(),
      stationId: (stationId ?? '').trim(),
      scheduleId: _nullIfBlank(scheduleId),
      clientRef: _nullIfBlank(clientRef),
      approvalStatusCode: _nullIfBlank(approvalStatusId),
      alreadySubmitted: alreadySubmitted,
    );
  }
}

/// API enum mapping for [MonitoringFieldStage].
extension MonitoringFieldStageApi on MonitoringFieldStage {
  String get apiValue {
    return switch (this) {
      MonitoringFieldStage.initialMonitoring => 'INITIAL_SURVEY',
      MonitoringFieldStage.construction => 'CONSTRUCTION_PROGRESS',
      MonitoringFieldStage.commissioning => 'COMMISSIONING',
      MonitoringFieldStage.periodicRoutine => 'ROUTINE_PERIODIC',
    };
  }

  static MonitoringFieldStage fromApiValue(String? raw) {
    return switch (raw?.trim().toUpperCase()) {
      'CONSTRUCTION_PROGRESS' => MonitoringFieldStage.construction,
      'COMMISSIONING' => MonitoringFieldStage.commissioning,
      'ROUTINE_PERIODIC' => MonitoringFieldStage.periodicRoutine,
      _ => MonitoringFieldStage.initialMonitoring,
    };
  }
}

/// API enum mapping for [PhysicalCondition].
extension PhysicalConditionApi on PhysicalCondition {
  String get apiValue {
    return switch (this) {
      PhysicalCondition.prime => 'BAIK',
      PhysicalCondition.fair => 'CUKUP',
      PhysicalCondition.minorDamage => 'RUSAK_RINGAN',
      PhysicalCondition.majorDamage => 'RUSAK_BERAT',
    };
  }

  static PhysicalCondition? fromApiValue(String? raw) {
    return switch (raw?.trim().toUpperCase()) {
      'BAIK' => PhysicalCondition.prime,
      'CUKUP' => PhysicalCondition.fair,
      'RUSAK_RINGAN' => PhysicalCondition.minorDamage,
      'RUSAK_BERAT' => PhysicalCondition.majorDamage,
      _ => null,
    };
  }
}

/// ACL mapper translating [InspectionDetailModel] to [InspectionDetail].
extension InspectionDetailModelMapper on InspectionDetailModel {
  InspectionDetail toEntity() {
    final savedMachines = machineConditions
        .where((m) => (m.machineId ?? '').trim().isNotEmpty)
        .map(
          (m) => SavedMachineCondition(
            machineId: m.machineId!.trim(),
            condition: PhysicalConditionApi.fromApiValue(m.condition),
            notes: (m.notes ?? '').trim(),
          ),
        )
        .toList(growable: false);

    final savedPhotos = photos
        .where(
          (p) =>
              (p.slotId ?? '').trim().isNotEmpty &&
              (p.photoUrl ?? '').trim().isNotEmpty,
        )
        .map(
          (p) => SavedInspectionPhoto(
            slotId: p.slotId!.trim().toUpperCase(),
            photoUrl: p.photoUrl!.trim(),
            slotLabel: _nullIfBlank(p.slotLabel),
            latitude: p.latitude,
            longitude: p.longitude,
            takenAtUtc: p.takenAt != null
                ? DateTime.tryParse(p.takenAt!.trim())?.toUtc()
                : null,
          ),
        )
        .toList(growable: false);

    return InspectionDetail(
      id: (id ?? '').trim(),
      scheduleId: _nullIfBlank(scheduleId),
      stage: MonitoringFieldStageApi.fromApiValue(stage),
      overallCondition:
          PhysicalConditionApi.fromApiValue(overallCondition) ??
          PhysicalCondition.prime,
      notes: (notes ?? '').trim(),
      rejectionReason: _nullIfBlank(rejectionReason),
      reviewedBy: _nullIfBlank(reviewedBy),
      submittedByName: _nullIfBlank(submittedByName),
      machineConditions: savedMachines,
      photos: savedPhotos,
    );
  }
}

String? _nullIfBlank(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}
