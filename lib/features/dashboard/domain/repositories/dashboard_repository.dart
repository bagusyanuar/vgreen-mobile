import 'package:vgreen_mobile/features/dashboard/domain/entities/station_task.dart';

/// Contract for fetching field-officer dashboard overview data.
abstract interface class DashboardRepository {
  Future<DashboardOverview> fetchOverview();
}
