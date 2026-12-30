/// Lifecycle stage of an admin-assigned EV charging station for field survey.
enum StationSurveyStatus { needsSurvey, needsRevision, pendingReview, approved }

/// Supported EV vehicle segment for a charging station.
enum StationVehicleType { car, motor, hybrid }

/// Station survey assignment created by Admin for a field officer.
class StationTask {
  const StationTask({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    this.distanceLabel = '',
    required this.vehicleType,
    required this.status,
    required this.hasPhotoDocumentation,
    required this.scheduledDate,
    this.startDate,
    this.endDate,
    this.daysOverdue,
    this.areaName,
    this.reviewNote,
    this.scheduleId,
    this.reportId,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String code;
  final String name;
  final String address;
  final String distanceLabel;
  final StationVehicleType vehicleType;
  final StationSurveyStatus status;
  final bool hasPhotoDocumentation;
  final DateTime scheduledDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? daysOverdue;
  final String? areaName;
  final String? reviewNote;
  final String? scheduleId;
  final String? reportId;
  final double? latitude;
  final double? longitude;
}

/// Summary metrics shown on the officer field dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.completedCount,
    required this.totalAssignedCount,
    required this.newFromAdminCount,
    required this.totalStationsCount,
    required this.liveStationsCount,
    required this.inProgressStationsCount,
    required this.surveyStationsCount,
    required this.priorityStation,
    required this.upcomingStationCodes,
  });

  final int completedCount;
  final int totalAssignedCount;
  final int newFromAdminCount;
  final int totalStationsCount;
  final int liveStationsCount;
  final int inProgressStationsCount;
  final int surveyStationsCount;
  final StationTask priorityStation;
  final List<String> upcomingStationCodes;

  DashboardSummary copyWith({
    int? completedCount,
    int? totalAssignedCount,
    int? newFromAdminCount,
    int? totalStationsCount,
    int? liveStationsCount,
    int? inProgressStationsCount,
    int? surveyStationsCount,
    StationTask? priorityStation,
    List<String>? upcomingStationCodes,
  }) {
    return DashboardSummary(
      completedCount: completedCount ?? this.completedCount,
      totalAssignedCount: totalAssignedCount ?? this.totalAssignedCount,
      newFromAdminCount: newFromAdminCount ?? this.newFromAdminCount,
      totalStationsCount: totalStationsCount ?? this.totalStationsCount,
      liveStationsCount: liveStationsCount ?? this.liveStationsCount,
      inProgressStationsCount:
          inProgressStationsCount ?? this.inProgressStationsCount,
      surveyStationsCount: surveyStationsCount ?? this.surveyStationsCount,
      priorityStation: priorityStation ?? this.priorityStation,
      upcomingStationCodes: upcomingStationCodes ?? this.upcomingStationCodes,
    );
  }
}

/// Combined payload for the field officer dashboard screen.
class DashboardOverview {
  const DashboardOverview({required this.summary, required this.stations});

  final DashboardSummary summary;
  final List<StationTask> stations;
}
