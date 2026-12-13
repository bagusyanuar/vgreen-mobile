import 'package:vgreen_mobile/features/stations/domain/entities/station.dart';

/// Aggregated station counts per lifecycle status from `/assignments`.
class StationStatusCounts {
  const StationStatusCounts({
    required this.total,
    required this.live,
    required this.inProgress,
    required this.onHold,
  });

  final int total;
  final int live;
  final int inProgress;
  final int onHold;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationStatusCounts &&
          runtimeType == other.runtimeType &&
          total == other.total &&
          live == other.live &&
          inProgress == other.inProgress &&
          onHold == other.onHold;

  @override
  int get hashCode => Object.hash(total, live, inProgress, onHold);
}

/// Paginated station assignments returned by [StationsRepository].
class AssignmentsResult {
  const AssignmentsResult({
    required this.stations,
    required this.statusCounts,
    required this.currentPage,
    required this.lastPage,
  });

  final List<Station> stations;
  final StationStatusCounts statusCounts;
  final int currentPage;
  final int lastPage;
}
