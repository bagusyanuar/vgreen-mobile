import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';
import 'package:vgreen_mobile/features/stations/domain/entities/station_detail.dart';

/// Previously submitted per-machine condition from `GET /inspections/{id}`.
class SavedMachineCondition {
  const SavedMachineCondition({
    required this.machineId,
    this.condition,
    this.notes = '',
  });

  final String machineId;
  final PhysicalCondition? condition;
  final String notes;
}

/// Previously uploaded photo metadata from `GET /inspections/{id}`.
class SavedInspectionPhoto {
  const SavedInspectionPhoto({
    required this.slotId,
    required this.photoUrl,
    this.slotLabel,
    this.latitude,
    this.longitude,
    this.takenAtUtc,
  });

  final String slotId;
  final String photoUrl;
  final String? slotLabel;
  final double? latitude;
  final double? longitude;
  final DateTime? takenAtUtc;
}

/// Detail of an existing inspection report used for read-only review and
/// pre-filling revision resubmission (`GET /api/v1/inspections/{id}`).
class InspectionDetail {
  const InspectionDetail({
    required this.id,
    required this.stage,
    required this.overallCondition,
    this.scheduleId,
    this.notes = '',
    this.rejectionReason,
    this.reviewedBy,
    this.submittedByName,
    this.machineConditions = const <SavedMachineCondition>[],
    this.photos = const <SavedInspectionPhoto>[],
  });

  final String id;
  final String? scheduleId;
  final MonitoringFieldStage stage;
  final PhysicalCondition overallCondition;
  final String notes;
  final String? rejectionReason;
  final String? reviewedBy;
  final String? submittedByName;
  final List<SavedMachineCondition> machineConditions;
  final List<SavedInspectionPhoto> photos;
}

/// Bootstrapped reference data needed before filling or reviewing the form.
class MonitoringFormBootstrap {
  const MonitoringFormBootstrap({
    required this.machines,
    required this.slots,
    this.stationDetail,
    this.existingReport,
  });

  final List<StationMachine> machines;
  final List<MonitoringPhotoSlot> slots;
  final StationDetailInfo? stationDetail;
  final InspectionDetail? existingReport;
}

/// Payload passed from presentation to submit a new monitoring inspection
/// or resubmit a revision.
class InspectionSubmitParams {
  const InspectionSubmitParams({
    required this.stationId,
    required this.clientRef,
    required this.stage,
    required this.overallCondition,
    required this.machineEntries,
    required this.photoSlots,
    this.scheduleId,
    this.notes,
    this.latitude,
    this.longitude,
  });

  final String stationId;
  final String clientRef;
  final String? scheduleId;
  final MonitoringFieldStage stage;
  final PhysicalCondition overallCondition;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final List<MachineConditionEntry> machineEntries;
  final List<MonitoringPhotoSlot> photoSlots;
}

/// Result returned when an inspection submission succeeds.
class SubmittedInspection {
  const SubmittedInspection({
    required this.id,
    required this.stationId,
    this.scheduleId,
    this.clientRef,
    this.approvalStatusCode,
    this.alreadySubmitted = false,
  });

  final String id;
  final String stationId;
  final String? scheduleId;
  final String? clientRef;
  final String? approvalStatusCode;
  final bool alreadySubmitted;
}
