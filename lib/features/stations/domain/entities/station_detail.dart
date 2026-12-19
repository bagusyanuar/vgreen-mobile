import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';

/// Full station metadata returned by `GET /api/v1/stations/{id}`.
///
/// PII fields ([landlordName], [landlordPhone]) must never be written to logs
/// or crash reports.
class StationDetailInfo {
  const StationDetailInfo({
    required this.id,
    required this.code,
    required this.name,
    required this.statusId,
    required this.statusName,
    this.facilityTypeId,
    this.facilityTypeName,
    this.landlordTypeId,
    this.landlordTypeName,
    this.powerCapacityKw,
    this.socketTypes,
    this.slotCount,
    this.address,
    this.province,
    this.city,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.landlordName,
    this.landlordPhone,
    this.machines = const <StationMachine>[],
  });

  final String id;
  final String code;
  final String name;
  final String statusId;
  final String statusName;
  final String? facilityTypeId;
  final String? facilityTypeName;
  final String? landlordTypeId;
  final String? landlordTypeName;
  final int? powerCapacityKw;
  final String? socketTypes;
  final int? slotCount;
  final String? address;
  final String? province;
  final String? city;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final String? landlordName;
  final String? landlordPhone;
  final List<StationMachine> machines;

  /// Combined regional suffix (`city, province, postalCode`).
  String get regionSummary {
    final parts = <String>[
      if (city != null && city!.trim().isNotEmpty) city!.trim(),
      if (province != null && province!.trim().isNotEmpty) province!.trim(),
      if (postalCode != null && postalCode!.trim().isNotEmpty)
        postalCode!.trim(),
    ];
    return parts.join(', ');
  }
}
