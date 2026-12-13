import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vgreen_mobile/features/monitoring/data/services/monitoring_photo_service.dart';
import 'package:vgreen_mobile/features/monitoring/domain/entities/monitoring_report.dart';

Future<Uint8List> _createBlankPng(int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  test('generateClientRefUuid returns valid RFC 4122 v4 UUID', () {
    final uuid = generateClientRefUuid();
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(pattern.hasMatch(uuid), isTrue);
  });

  test('MonitoringPhotoServiceImpl.applyWatermarkOverlay renders overlay onto image', () async {
    final sourceBytes = await _createBlankPng(640, 480);

    final result = await MonitoringPhotoServiceImpl.applyWatermarkOverlay(
      imageBytes: sourceBytes,
      stationCode: 'VG-BKS-00001',
      stationName: 'SPKLU Kemang Raya',
      slotTitle: 'Lahan – Tampak Depan',
      takenAtUtc: DateTime.utc(2026, 12, 13, 14, 5),
      latitude: -6.2383,
      longitude: 106.9756,
    );

    expect(result.width, 640);
    expect(result.height, 480);
    expect(result.pngBytes, isNotEmpty);
    expect(result.pngBytes, isNot(equals(sourceBytes)));
  });
}
