/// Pure backend DTO for `{ "id": ..., "name": ... }` reference objects.
class RefModel {
  const RefModel({this.id, this.name});

  factory RefModel.fromJson(Map<String, dynamic> json) {
    return RefModel(id: json['id']?.toString(), name: json['name']?.toString());
  }

  final String? id;
  final String? name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Pure backend DTO for station latitude/longitude coordinates.
class CoordinatesModel {
  const CoordinatesModel({this.latitude, this.longitude});

  factory CoordinatesModel.fromJson(Map<String, dynamic> json) {
    return CoordinatesModel(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };
}

/// Pure backend DTO for `StationSummary` from `GET /api/v1/assignments`.
class StationSummaryModel {
  const StationSummaryModel({
    this.id,
    this.code,
    this.name,
    this.facilityType,
    this.status,
    this.coordinates,
    this.address,
    this.provinceId,
    this.cityId,
    this.province,
    this.city,
    this.powerCapacityKw,
    this.socketTypes,
    this.slotCount,
    this.operationalHours,
    this.vendorName,
    this.landlordType,
  });

  factory StationSummaryModel.fromJson(Map<String, dynamic> json) {
    return StationSummaryModel(
      id: json['id']?.toString(),
      code: json['code']?.toString(),
      name: json['name']?.toString(),
      facilityType: _parseRef(json['facility_type']),
      status: _parseRef(json['status']),
      coordinates: _parseCoordinates(json['coordinates']),
      address: json['address']?.toString(),
      provinceId: json['province_id']?.toString(),
      cityId: json['city_id']?.toString(),
      province: json['province']?.toString(),
      city: json['city']?.toString(),
      powerCapacityKw: (json['power_capacity_kw'] as num?)?.toDouble(),
      socketTypes: json['socket_types']?.toString(),
      slotCount: (json['slot_count'] as num?)?.toInt(),
      operationalHours: json['operational_hours']?.toString(),
      vendorName: json['vendor_name']?.toString(),
      landlordType: _parseRef(json['landlord_type']),
    );
  }

  final String? id;
  final String? code;
  final String? name;
  final RefModel? facilityType;
  final RefModel? status;
  final CoordinatesModel? coordinates;
  final String? address;
  final String? provinceId;
  final String? cityId;
  final String? province;
  final String? city;
  final double? powerCapacityKw;
  final String? socketTypes;
  final int? slotCount;
  final String? operationalHours;
  final String? vendorName;
  final RefModel? landlordType;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'facility_type': facilityType?.toJson(),
      'status': status?.toJson(),
      'coordinates': coordinates?.toJson(),
      'address': address,
      'province_id': provinceId,
      'city_id': cityId,
      'province': province,
      'city': city,
      'power_capacity_kw': powerCapacityKw,
      'socket_types': socketTypes,
      'slot_count': slotCount,
      'operational_hours': operationalHours,
      'vendor_name': vendorName,
      'landlord_type': landlordType?.toJson(),
    };
  }

  static RefModel? _parseRef(Object? raw) {
    if (raw is Map<String, dynamic>) return RefModel.fromJson(raw);
    if (raw is Map) return RefModel.fromJson(Map<String, dynamic>.from(raw));
    return null;
  }

  static CoordinatesModel? _parseCoordinates(Object? raw) {
    if (raw is Map<String, dynamic>) return CoordinatesModel.fromJson(raw);
    if (raw is Map) {
      return CoordinatesModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }
}

/// Combined DTO page returned by [StationsRemoteDataSource.fetchAssignments].
class AssignmentsPageModel {
  const AssignmentsPageModel({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.statusCounts,
  });

  final List<StationSummaryModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final Map<String, int> statusCounts;
}
