import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/notifications/fcm_service.dart';

const String _kRegisteredDeviceIdKey = 'fcm_registered_device_id';
const String _kRegisteredDeviceTokenKey = 'fcm_registered_device_token';

/// Synchronizes the device's FCM registration token with the V-Green backend
/// (`/api/v1/devices`).
class FcmDeviceRegistrationService {
  FcmDeviceRegistrationService({
    required this._apiClient,
    required this._fcmService,
  });

  final ApiClient _apiClient;
  final FcmService _fcmService;

  /// Registers the current FCM token (if available) with `POST /devices`.
  Future<void> registerCurrentToken() async {
    final token = _fcmService.currentToken;
    if (token == null || token.isEmpty) return;
    await registerToken(token);
  }

  /// Registers [token] with `POST /devices` and persists the returned device ID.
  ///
  /// Errors are logged and swallowed so push registration never blocks login.
  Future<void> registerToken(String token) async {
    if (token.isEmpty) return;

    try {
      final prefs = await _safePrefs();
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/devices',
        data: <String, dynamic>{'token': token, 'platform': _platformName},
        fromJsonT: (json) =>
            json is Map<String, dynamic> ? json : <String, dynamic>{},
      );

      final rawId = response.data?['id'];
      final deviceId = rawId is int ? rawId : int.tryParse('$rawId');
      if (deviceId != null && prefs != null) {
        await prefs.setInt(_kRegisteredDeviceIdKey, deviceId);
        await prefs.setString(_kRegisteredDeviceTokenKey, token);
      }
    } catch (error) {
      debugPrint('FcmDeviceRegistrationService.registerToken failed: $error');
    }
  }

  /// Unregisters the stored device ID via `DELETE /devices/{id}` on logout.
  ///
  /// Always clears local registration metadata even if the network call fails.
  Future<void> unregisterDevice() async {
    final prefs = await _safePrefs();
    final deviceId = prefs?.getInt(_kRegisteredDeviceIdKey);
    if (deviceId == null) return;

    try {
      await _apiClient.delete<void>('/devices/$deviceId');
    } catch (error) {
      debugPrint(
        'FcmDeviceRegistrationService.unregisterDevice($deviceId) failed: $error',
      );
    } finally {
      await prefs?.remove(_kRegisteredDeviceIdKey);
      await prefs?.remove(_kRegisteredDeviceTokenKey);
    }
  }

  String get _platformName {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'ios';
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return 'android';
    }
  }

  Future<SharedPreferences?> _safePrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}

/// Provides the app-wide [FcmDeviceRegistrationService].
final fcmDeviceRegistrationServiceProvider =
    Provider<FcmDeviceRegistrationService>((ref) {
      return FcmDeviceRegistrationService(
        apiClient: ref.watch(apiClientProvider),
        fcmService: ref.watch(fcmServiceProvider),
      );
    });
