/// DTO representing a charger machine in `GET /api/v1/stations/{id}`.
class StationMachineModel {
  const StationMachineModel({
    this.id,
    this.name,
    this.brand,
    this.modelSeries,
    this.serialNumber,
    this.powerCapacityKw,
    this.socketTypes,
    this.slotOrGunCount,
    this.status,
  });

  factory StationMachineModel.fromJson(Map<String, dynamic> json) {
    return StationMachineModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      brand: json['brand']?.toString(),
      modelSeries: json['model_series']?.toString(),
      serialNumber: json['serial_number']?.toString(),
      powerCapacityKw: (json['power_capacity_kw'] as num?)?.toInt(),
      socketTypes: json['socket_types']?.toString(),
      slotOrGunCount: (json['slot_or_gun_count'] as num?)?.toInt(),
      status: json['status']?.toString(),
    );
  }

  final String? id;
  final String? name;
  final String? brand;
  final String? modelSeries;
  final String? serialNumber;
  final int? powerCapacityKw;
  final String? socketTypes;
  final int? slotOrGunCount;
  final String? status;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'brand': brand,
      'model_series': modelSeries,
      'serial_number': serialNumber,
      'power_capacity_kw': powerCapacityKw,
      'socket_types': socketTypes,
      'slot_or_gun_count': slotOrGunCount,
      'status': status,
    };
  }
}

/// DTO for `GET /api/v1/stations/{id}` (`StationDetail`).
///
/// Never log [landlordName] or [landlordPhone].
class StationDetailModel {
  const StationDetailModel({
    this.id,
    this.code,
    this.name,
    this.statusId,
    this.statusName,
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
    this.machines = const <StationMachineModel>[],
  });

  factory StationDetailModel.fromJson(Map<String, dynamic> json) {
    final rawMachines = json['machines'];
    final machines = rawMachines is List
        ? rawMachines
              .whereType<Map>()
              .map(
                (item) => StationMachineModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <StationMachineModel>[];

    final status = json['status'] is Map
        ? Map<String, dynamic>.from(json['status'] as Map)
        : null;
    final facility = json['facility_type'] is Map
        ? Map<String, dynamic>.from(json['facility_type'] as Map)
        : null;
    final landlordType = json['landlord_type'] is Map
        ? Map<String, dynamic>.from(json['landlord_type'] as Map)
        : null;
    final coordinates = json['coordinates'] is Map
        ? Map<String, dynamic>.from(json['coordinates'] as Map)
        : null;

    return StationDetailModel(
      id: json['id']?.toString(),
      code: json['code']?.toString(),
      name: json['name']?.toString(),
      statusId: status?['id']?.toString(),
      statusName: status?['name']?.toString(),
      facilityTypeId: facility?['id']?.toString(),
      facilityTypeName: facility?['name']?.toString(),
      landlordTypeId: landlordType?['id']?.toString(),
      landlordTypeName: landlordType?['name']?.toString(),
      powerCapacityKw: (json['power_capacity_kw'] as num?)?.toInt(),
      socketTypes: json['socket_types']?.toString(),
      slotCount: (json['slot_count'] as num?)?.toInt(),
      address: json['address']?.toString(),
      province: json['province']?.toString(),
      city: json['city']?.toString(),
      postalCode: json['postal_code']?.toString(),
      latitude: (coordinates?['latitude'] as num?)?.toDouble(),
      longitude: (coordinates?['longitude'] as num?)?.toDouble(),
      landlordName: json['landlord_name']?.toString(),
      landlordPhone: json['landlord_phone']?.toString(),
      machines: machines,
    );
  }

  final String? id;
  final String? code;
  final String? name;
  final String? statusId;
  final String? statusName;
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
  final List<StationMachineModel> machines;
}

/// DTO representing a required photo slot from `GET /api/v1/checklist-slots`.
class ChecklistSlotModel {
  const ChecklistSlotModel({
    this.id,
    this.category,
    this.label,
    this.description,
    this.isRequired,
  });

  factory ChecklistSlotModel.fromJson(Map<String, dynamic> json) {
    return ChecklistSlotModel(
      id: json['id']?.toString(),
      category: json['category']?.toString(),
      label: json['label']?.toString(),
      description: json['description']?.toString(),
      isRequired: json['is_required'] as bool?,
    );
  }

  final String? id;
  final String? category;
  final String? label;
  final String? description;
  final bool? isRequired;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'category': category,
      'label': label,
      'description': description,
      'is_required': isRequired,
    };
  }
}

/// DTO subset for `InspectionSummary` returned after inspection submission.
class InspectionSummaryModel {
  const InspectionSummaryModel({
    this.id,
    this.stationId,
    this.scheduleId,
    this.clientRef,
    this.approvalStatusId,
    this.alreadySubmitted = false,
  });

  factory InspectionSummaryModel.fromJson(
    Map<String, dynamic> json, {
    bool alreadySubmitted = false,
  }) {
    final rawApproval = json['approval_status'];
    String? approvalStatusId;
    if (rawApproval is Map) {
      approvalStatusId = rawApproval['id']?.toString();
    } else if (rawApproval is String) {
      approvalStatusId = rawApproval;
    }

    return InspectionSummaryModel(
      id: json['id']?.toString(),
      stationId: json['station_id']?.toString(),
      scheduleId: json['schedule_id']?.toString(),
      clientRef: json['client_ref']?.toString(),
      approvalStatusId: approvalStatusId,
      alreadySubmitted: alreadySubmitted,
    );
  }

  final String? id;
  final String? stationId;
  final String? scheduleId;
  final String? clientRef;
  final String? approvalStatusId;
  final bool alreadySubmitted;
}

/// DTO for a single saved machine condition in `GET /api/v1/inspections/{id}`.
class SavedMachineConditionModel {
  const SavedMachineConditionModel({
    this.machineId,
    this.condition,
    this.notes,
  });

  factory SavedMachineConditionModel.fromJson(Map<String, dynamic> json) {
    return SavedMachineConditionModel(
      machineId: json['machine_id']?.toString(),
      condition: json['condition']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  final String? machineId;
  final String? condition;
  final String? notes;
}

/// DTO for a saved inspection photo in `GET /api/v1/inspections/{id}`.
class InspectionPhotoModel {
  const InspectionPhotoModel({
    this.slotId,
    this.slotLabel,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.takenAt,
  });

  factory InspectionPhotoModel.fromJson(Map<String, dynamic> json) {
    final gps = json['gps_tag'];
    double? lat;
    double? lng;
    if (gps is Map) {
      lat = (gps['latitude'] as num?)?.toDouble();
      lng = (gps['longitude'] as num?)?.toDouble();
    }

    return InspectionPhotoModel(
      slotId: json['slot_id']?.toString(),
      slotLabel: json['slot_label']?.toString(),
      photoUrl: json['photo_url']?.toString(),
      latitude: lat,
      longitude: lng,
      takenAt: json['taken_at']?.toString(),
    );
  }

  final String? slotId;
  final String? slotLabel;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final String? takenAt;
}

/// DTO for `GET /api/v1/inspections/{id}` (`InspectionDetail`).
class InspectionDetailModel {
  const InspectionDetailModel({
    this.id,
    this.scheduleId,
    this.stage,
    this.overallCondition,
    this.notes,
    this.rejectionReason,
    this.reviewedBy,
    this.submittedByName,
    this.machineConditions = const <SavedMachineConditionModel>[],
    this.photos = const <InspectionPhotoModel>[],
  });

  factory InspectionDetailModel.fromJson(Map<String, dynamic> json) {
    final rawMachines = json['machine_conditions'];
    final machineConditions = rawMachines is List
        ? rawMachines
              .whereType<Map>()
              .map(
                (item) => SavedMachineConditionModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <SavedMachineConditionModel>[];

    final rawPhotos = json['photos'];
    final photos = rawPhotos is List
        ? rawPhotos
              .whereType<Map>()
              .map(
                (item) => InspectionPhotoModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <InspectionPhotoModel>[];

    final rawSubmittedBy = json['submitted_by'];
    final submittedByName = rawSubmittedBy is Map
        ? rawSubmittedBy['name']?.toString()
        : null;

    return InspectionDetailModel(
      id: json['id']?.toString(),
      scheduleId: json['schedule_id']?.toString(),
      stage: json['stage']?.toString(),
      overallCondition: json['overall_condition']?.toString(),
      notes: json['notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      reviewedBy: json['reviewed_by']?.toString(),
      submittedByName: submittedByName,
      machineConditions: machineConditions,
      photos: photos,
    );
  }

  final String? id;
  final String? scheduleId;
  final String? stage;
  final String? overallCondition;
  final String? notes;
  final String? rejectionReason;
  final String? reviewedBy;
  final String? submittedByName;
  final List<SavedMachineConditionModel> machineConditions;
  final List<InspectionPhotoModel> photos;
}
