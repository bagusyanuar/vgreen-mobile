import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Supported image acquisition sources for monitoring documentation.
enum PhotoCaptureSource { camera, gallery }

/// Result of picking, watermarking, compressing, and storing a local draft photo.
class CapturedPhotoResult {
  const CapturedPhotoResult({
    required this.localPath,
    required this.takenAtUtc,
    required this.fileSizeBytes,
    this.latitude,
    this.longitude,
  });

  final String localPath;
  final DateTime takenAtUtc;
  final int fileSizeBytes;
  final double? latitude;
  final double? longitude;
}

/// Service handling camera/gallery capture, watermark rendering, JPEG compression,
/// and local draft storage for monitoring photos.
abstract interface class MonitoringPhotoService {
  Future<CapturedPhotoResult?> captureAndProcess({
    required PhotoCaptureSource source,
    required String draftId,
    required String slotId,
    required String stationCode,
    required String stationName,
    required String slotTitle,
  });

  Future<void> deleteDraftPhoto(String? localPath);

  Future<void> clearDraftDirectory(String draftId);

  Future<({double latitude, double longitude})?> tryGetCurrentCoordinates();
}

/// Device-backed [MonitoringPhotoService] using `image_picker`, `geolocator`,
/// `dart:ui` canvas watermark, `flutter_image_compress`, and `path_provider`.
class MonitoringPhotoServiceImpl implements MonitoringPhotoService {
  MonitoringPhotoServiceImpl({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const int maxLongestSidePx = 1920;
  static const int targetMaxBytes = 1024 * 1024;

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final ImagePicker _picker;

  @override
  Future<CapturedPhotoResult?> captureAndProcess({
    required PhotoCaptureSource source,
    required String draftId,
    required String slotId,
    required String stationCode,
    required String stationName,
    required String slotTitle,
  }) async {
    final picked = await _picker.pickImage(
      source: source == PhotoCaptureSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      requestFullMetadata: true,
    );
    if (picked == null) return null;

    final takenAtUtc = DateTime.now().toUtc();
    final position = await _tryGetCurrentPosition();

    final resizedBytes = await FlutterImageCompress.compressWithFile(
      picked.path,
      minWidth: maxLongestSidePx,
      minHeight: maxLongestSidePx,
      quality: 92,
      format: CompressFormat.jpeg,
      keepExif: false,
    );
    final baseBytes = resizedBytes ?? await picked.readAsBytes();

    final watermarked = await applyWatermarkOverlay(
      imageBytes: baseBytes,
      stationCode: stationCode,
      stationName: stationName,
      slotTitle: slotTitle,
      takenAtUtc: takenAtUtc,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );

    var finalBytes = await FlutterImageCompress.compressWithList(
      watermarked.pngBytes,
      minWidth: watermarked.width,
      minHeight: watermarked.height,
      quality: 82,
      format: CompressFormat.jpeg,
      keepExif: false,
    );

    if (finalBytes.length > targetMaxBytes) {
      finalBytes = await FlutterImageCompress.compressWithList(
        watermarked.pngBytes,
        minWidth: watermarked.width,
        minHeight: watermarked.height,
        quality: 68,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
    }

    final outputFile = await _resolveDraftFile(draftId, slotId);
    await outputFile.writeAsBytes(finalBytes, flush: true);

    return CapturedPhotoResult(
      localPath: outputFile.path,
      takenAtUtc: takenAtUtc,
      fileSizeBytes: finalBytes.length,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );
  }

  @override
  Future<void> deleteDraftPhoto(String? localPath) async {
    if (localPath == null ||
        localPath.isEmpty ||
        localPath.startsWith('mock://')) {
      return;
    }
    final file = File(localPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> clearDraftDirectory(String draftId) async {
    final supportDir = await getApplicationSupportDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory(
      '${supportDir.path}${sep}monitoring_drafts$sep$draftId',
    );
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<File> _resolveDraftFile(String draftId, String slotId) async {
    final supportDir = await getApplicationSupportDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory(
      '${supportDir.path}${sep}monitoring_drafts$sep$draftId',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}$sep$slotId.jpg');
  }

  @override
  Future<({double latitude, double longitude})?>
  tryGetCurrentCoordinates() async {
    final pos = await _tryGetCurrentPosition();
    if (pos == null) return null;
    return (latitude: pos.latitude, longitude: pos.longitude);
  }

  Future<Position?> _tryGetCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 4),
        ),
      );
    } catch (_) {
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  /// Renders a readable semi-transparent station & timestamp watermark onto
  /// [imageBytes] and returns PNG bytes along with image dimensions.
  static Future<({Uint8List pngBytes, int width, int height})>
  applyWatermarkOverlay({
    required Uint8List imageBytes,
    required String stationCode,
    required String stationName,
    required String slotTitle,
    required DateTime takenAtUtc,
    double? latitude,
    double? longitude,
  }) async {
    final codec = await ui.instantiateImageCodec(imageBytes);
    final frame = await codec.getNextFrame();
    final sourceImage = frame.image;
    ui.Image? outputImage;

    try {
      final width = sourceImage.width;
      final height = sourceImage.height;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      );

      canvas.drawImage(sourceImage, Offset.zero, Paint());

      final minSide = math.min(width, height).toDouble();
      final fontSize = (minSide * 0.025).clamp(13.0, 28.0);
      final margin = (minSide * 0.025).clamp(10.0, 32.0);
      final padH = fontSize * 0.75;
      final padV = fontSize * 0.55;
      final maxTextWidth = math.max(120.0, width - (margin * 2) - (padH * 2));

      final wibTime = takenAtUtc.toUtc().add(const Duration(hours: 7));
      final formattedTime = _formatWibTimestamp(wibTime);
      final headerLine = stationCode.trim().isNotEmpty
          ? '${stationCode.trim()} · ${stationName.trim()}'
          : stationName.trim();
      final timeLine = '$formattedTime · ${slotTitle.trim()}';
      final gpsLine = (latitude != null && longitude != null)
          ? 'GPS: ${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}'
          : null;

      final headerPainter = TextPainter(
        text: TextSpan(
          text: headerLine,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: maxTextWidth);

      final bodyText = gpsLine != null ? '$timeLine\n$gpsLine' : timeLine;
      final bodyPainter = TextPainter(
        text: TextSpan(
          text: bodyText,
          style: TextStyle(
            color: const Color(0xFFE5E7EB),
            fontSize: fontSize * 0.85,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: maxTextWidth);

      final contentWidth = math.max(headerPainter.width, bodyPainter.width);
      final boxWidth = contentWidth + padH * 2;
      final boxHeight =
          headerPainter.height +
          (fontSize * 0.2) +
          bodyPainter.height +
          padV * 2;

      final boxRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          margin,
          math.max(margin, height - margin - boxHeight),
          boxWidth,
          boxHeight,
        ),
        Radius.circular(fontSize * 0.5),
      );

      canvas.drawRRect(boxRect, Paint()..color = const Color(0xA60F172A));
      canvas.drawRRect(
        boxRect,
        Paint()
          ..color = const Color(0x40FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      final textStartX = boxRect.left + padH;
      final headerStartY = boxRect.top + padV;
      headerPainter.paint(canvas, Offset(textStartX, headerStartY));
      bodyPainter.paint(
        canvas,
        Offset(
          textStartX,
          headerStartY + headerPainter.height + (fontSize * 0.2),
        ),
      );

      final picture = recorder.endRecording();
      outputImage = await picture.toImage(width, height);
      final byteData = await outputImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        throw StateError('Gagal merender watermark gambar.');
      }

      return (
        pngBytes: byteData.buffer.asUint8List(),
        width: width,
        height: height,
      );
    } finally {
      sourceImage.dispose();
      outputImage?.dispose();
      codec.dispose();
    }
  }

  static String _formatWibTimestamp(DateTime wib) {
    final month = _shortMonths[wib.month - 1];
    final hour = wib.hour.toString().padLeft(2, '0');
    final minute = wib.minute.toString().padLeft(2, '0');
    return '${wib.day} $month ${wib.year}, $hour:$minute WIB';
  }
}
