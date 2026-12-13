import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';

/// Provides [MonitoringPhotoService] for camera/gallery capture, watermarking,
/// compression, and local draft storage.
final monitoringPhotoServiceProvider = Provider<MonitoringPhotoService>((ref) {
  return MonitoringPhotoServiceImpl();
});
