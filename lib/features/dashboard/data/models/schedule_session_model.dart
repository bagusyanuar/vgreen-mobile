import 'package:vgreen_mobile/features/dashboard/data/models/schedule_model.dart';
import 'package:vgreen_mobile/features/stations/data/models/assignment_model.dart';

/// Pure backend DTO for one item in `GET /api/v1/schedule-sessions`.
class ScheduleSessionModel {
  const ScheduleSessionModel({
    this.key,
    this.scheduleId,
    this.scheduleDate,
    this.startDate,
    this.endDate,
    this.vendorOrganization,
    this.areaName,
    this.station,
    this.daysOverdue,
    this.report,
  });

  factory ScheduleSessionModel.fromJson(Map<String, dynamic> json) {
    final rawStation = json['station'];
    final rawReport = json['report'];

    return ScheduleSessionModel(
      key: json['key']?.toString(),
      scheduleId: json['schedule_id']?.toString(),
      scheduleDate: json['schedule_date']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      vendorOrganization: json['vendor_organization']?.toString(),
      areaName: json['area_name']?.toString(),
      station: rawStation is Map<String, dynamic>
          ? StationSummaryModel.fromJson(rawStation)
          : (rawStation is Map
                ? StationSummaryModel.fromJson(
                    Map<String, dynamic>.from(rawStation),
                  )
                : null),
      daysOverdue: (json['days_overdue'] as num?)?.toInt(),
      report: rawReport is Map<String, dynamic>
          ? ScheduledReportModel.fromJson(rawReport)
          : (rawReport is Map
                ? ScheduledReportModel.fromJson(
                    Map<String, dynamic>.from(rawReport),
                  )
                : null),
    );
  }

  final String? key;
  final String? scheduleId;
  final String? scheduleDate;
  final String? startDate;
  final String? endDate;
  final String? vendorOrganization;
  final String? areaName;
  final StationSummaryModel? station;
  final int? daysOverdue;
  final ScheduledReportModel? report;
}
