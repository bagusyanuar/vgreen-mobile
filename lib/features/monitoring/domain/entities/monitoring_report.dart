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
    this.mockPhotoPath,
  });

  final String id;
  final PhotoCategory category;
  final String title;
  final String angleLabel;
  final bool isRequired;
  final String? mockPhotoPath;

  bool get isFilled => mockPhotoPath != null && mockPhotoPath!.isNotEmpty;

  MonitoringPhotoSlot copyWith({
    String? mockPhotoPath,
    bool clearPhoto = false,
  }) {
    return MonitoringPhotoSlot(
      id: id,
      category: category,
      title: title,
      angleLabel: angleLabel,
      isRequired: isRequired,
      mockPhotoPath: clearPhoto ? null : (mockPhotoPath ?? this.mockPhotoPath),
    );
  }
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
      .map((s) => s.copyWith(mockPhotoPath: 'mock://camera/${s.id}.jpg'))
      .toList();
}
