import 'dart:math' as math;

/// Field monitoring lifecycle stage selected by the field officer.
enum MonitoringFieldStage {
  initialMonitoring(
    label: 'Monitoring Awal',
    subtitle: 'Kesiapan Lokasi & Lahan',
  ),
  construction(label: 'Konstruksi', subtitle: 'Progres Pemasangan Fisik'),
  commissioning(label: 'Komisioning', subtitle: 'Uji Fungsi Akhir (Go-Live)'),
  periodicRoutine(label: 'Rutin Berkala', subtitle: 'Audit Fisik 4 Bulanan');

  const MonitoringFieldStage({required this.label, required this.subtitle});

  final String label;
  final String subtitle;
}

/// Physical & electrical condition rating for the EV station site.
enum PhysicalCondition {
  prime(label: 'Prima / Baik', subtitle: 'Laik Operasi Penuh'),
  fair(label: 'Cukup', subtitle: 'Berfungsi Normal'),
  minorDamage(label: 'Rusak Ringan', subtitle: 'Perlu Servis Minor'),
  majorDamage(label: 'Rusak Berat', subtitle: 'Bahaya / Kritis');

  const PhysicalCondition({required this.label, required this.subtitle});

  final String label;
  final String subtitle;
}

/// Category of a required 7-angle field documentation photo.
enum PhotoCategory {
  lahan(label: 'Lahan', countLabel: '3 foto'),
  mesin(label: 'Mesin Charger', countLabel: '2 foto'),
  panelTiang(label: 'Panel & Tiang', countLabel: '2 foto');

  const PhotoCategory({required this.label, required this.countLabel});

  final String label;
  final String countLabel;
}

/// Single required photo angle slot in the 7-angle monitoring checklist.
class MonitoringPhotoSlot {
  const MonitoringPhotoSlot({
    required this.id,
    required this.category,
    required this.title,
    required this.angleLabel,
    this.isRequired = true,
    this.localPath,
    this.latitude,
    this.longitude,
    this.takenAtUtc,
    this.fileSizeBytes,
  });

  final String id;
  final PhotoCategory category;
  final String title;
  final String angleLabel;
  final bool isRequired;
  final String? localPath;
  final double? latitude;
  final double? longitude;
  final DateTime? takenAtUtc;
  final int? fileSizeBytes;

  bool get isFilled => localPath != null && localPath!.isNotEmpty;

  bool get hasLocalFile => isFilled && !localPath!.startsWith('mock://');

  MonitoringPhotoSlot copyWith({
    String? localPath,
    double? latitude,
    double? longitude,
    DateTime? takenAtUtc,
    int? fileSizeBytes,
    bool clearPhoto = false,
  }) {
    return MonitoringPhotoSlot(
      id: id,
      category: category,
      title: title,
      angleLabel: angleLabel,
      isRequired: isRequired,
      localPath: clearPhoto ? null : (localPath ?? this.localPath),
      latitude: clearPhoto ? null : (latitude ?? this.latitude),
      longitude: clearPhoto ? null : (longitude ?? this.longitude),
      takenAtUtc: clearPhoto ? null : (takenAtUtc ?? this.takenAtUtc),
      fileSizeBytes: clearPhoto ? null : (fileSizeBytes ?? this.fileSizeBytes),
    );
  }
}

/// Generates a random RFC 4122 v4 UUID string for form draft `client_ref`.
String generateClientRefUuid([math.Random? random]) {
  final rng = random ?? math.Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int start, int end) => bytes
      .sublist(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();

  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

/// Generates the standard 7-angle field photo checklist.
List<MonitoringPhotoSlot> createDefaultPhotoSlots({bool prefillAll = false}) {
  final slots = const [
    MonitoringPhotoSlot(
      id: 'lahan_access',
      category: PhotoCategory.lahan,
      title: 'Akses Masuk Kendaraan',
      angleLabel: 'Sudut: Akses Masuk',
    ),
    MonitoringPhotoSlot(
      id: 'lahan_front',
      category: PhotoCategory.lahan,
      title: 'Lahan – Tampak Depan',
      angleLabel: 'Sudut: Depan',
    ),
    MonitoringPhotoSlot(
      id: 'lahan_side',
      category: PhotoCategory.lahan,
      title: 'Lahan – Tampak Samping',
      angleLabel: 'Sudut: Samping',
    ),
    MonitoringPhotoSlot(
      id: 'mesin_front',
      category: PhotoCategory.mesin,
      title: 'Mesin Charger – Tampak Depan',
      angleLabel: 'Sudut: Depan',
    ),
    MonitoringPhotoSlot(
      id: 'mesin_back',
      category: PhotoCategory.mesin,
      title: 'Mesin Charger – Tampak Belakang',
      angleLabel: 'Sudut: Belakang',
    ),
    MonitoringPhotoSlot(
      id: 'panel_front',
      category: PhotoCategory.panelTiang,
      title: 'Panel & Tiang – Tampak Depan',
      angleLabel: 'Sudut: Depan',
    ),
    MonitoringPhotoSlot(
      id: 'panel_back',
      category: PhotoCategory.panelTiang,
      title: 'Panel & Tiang – Tampak Belakang',
      angleLabel: 'Sudut: Belakang',
    ),
  ];

  if (!prefillAll) return slots;
  return slots
      .map((s) => s.copyWith(localPath: 'mock://camera/${s.id}.jpg'))
      .toList();
}
