import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';

/// Pure backend DTO for `scheduled_report` inside a `ScheduleStation`.
class ScheduledReportModel {
  const ScheduledReportModel({
    this.id,
    this.approvalStatus,
    this.submittedAt,
    this.firstSubmittedAt,
    this.reviewedAt,
    this.rejectionReason,
  });

  factory ScheduledReportModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['approval_status'];
    return ScheduledReportModel(
      id: json['id']?.toString(),
      approvalStatus: rawStatus is Map<String, dynamic>
          ? RefModel.fromJson(rawStatus)
          : (rawStatus is Map
                ? RefModel.fromJson(Map<String, dynamic>.from(rawStatus))
                : null),
      submittedAt: json['submitted_at']?.toString(),
      firstSubmittedAt: json['first_submitted_at']?.toString(),
      reviewedAt: json['reviewed_at']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }

  final String? id;
  final RefModel? approvalStatus;
  final String? submittedAt;
  final String? firstSubmittedAt;
  final String? reviewedAt;
  final String? rejectionReason;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'approval_status': approvalStatus?.toJson(),
      'submitted_at': submittedAt,
      'first_submitted_at': firstSubmittedAt,
      'reviewed_at': reviewedAt,
      'rejection_reason': rejectionReason,
    };
  }
}

/// Pure backend DTO for `ScheduleStation` inside `GET /api/v1/schedules`.
class ScheduleStationModel {
  const ScheduleStationModel({required this.summary, this.scheduledReport});

  factory ScheduleStationModel.fromJson(Map<String, dynamic> json) {
    final rawReport = json['scheduled_report'];
    return ScheduleStationModel(
      summary: StationSummaryModel.fromJson(json),
      scheduledReport: rawReport is Map<String, dynamic>
          ? ScheduledReportModel.fromJson(rawReport)
          : (rawReport is Map
                ? ScheduledReportModel.fromJson(
                    Map<String, dynamic>.from(rawReport),
                  )
                : null),
    );
  }

  final StationSummaryModel summary;
  final ScheduledReportModel? scheduledReport;

  Map<String, dynamic> toJson() {
    return {...summary.toJson(), 'scheduled_report': scheduledReport?.toJson()};
  }
}

/// Pure backend DTO for `Schedule` progress metrics.
class ScheduleProgressModel {
  const ScheduleProgressModel({this.total, this.reported});

  factory ScheduleProgressModel.fromJson(Map<String, dynamic> json) {
    return ScheduleProgressModel(
      total: (json['total'] as num?)?.toInt(),
      reported: (json['reported'] as num?)?.toInt(),
    );
  }

  final int? total;
  final int? reported;

  Map<String, dynamic> toJson() => {'total': total, 'reported': reported};
}

/// Pure backend DTO for a schedule entry from `GET /api/v1/schedules`.
class ScheduleModel {
  const ScheduleModel({
    this.id,
    this.date,
    this.startDate,
    this.endDate,
    this.notes,
    this.area,
    this.progress,
    this.stations = const [],
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    final rawArea = json['area'];
    final rawProgress = json['progress'];
    final rawStations = json['stations'];

    return ScheduleModel(
      id: json['id']?.toString(),
      date: json['date']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      notes: json['notes']?.toString(),
      area: rawArea is Map<String, dynamic>
          ? RefModel.fromJson(rawArea)
          : (rawArea is Map
                ? RefModel.fromJson(Map<String, dynamic>.from(rawArea))
                : null),
      progress: rawProgress is Map<String, dynamic>
          ? ScheduleProgressModel.fromJson(rawProgress)
          : (rawProgress is Map
                ? ScheduleProgressModel.fromJson(
                    Map<String, dynamic>.from(rawProgress),
                  )
                : null),
      stations: rawStations is List
          ? rawStations
                .whereType<Map>()
                .map(
                  (item) => ScheduleStationModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }

  final String? id;
  final String? date;
  final String? startDate;
  final String? endDate;
  final String? notes;
  final RefModel? area;
  final ScheduleProgressModel? progress;
  final List<ScheduleStationModel> stations;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'start_date': startDate,
      'end_date': endDate,
      'notes': notes,
      'area': area?.toJson(),
      'progress': progress?.toJson(),
      'stations': stations.map((s) => s.toJson()).toList(growable: false),
    };
  }
}
