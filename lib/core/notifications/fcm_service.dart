import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';

/// Default Android notification channel ID matching `AndroidManifest.xml`.
const String kVGreenNotificationChannelId = 'vgreen_notifications';
const String kVGreenNotificationChannelName = 'Notifikasi VGreen';
const String kVGreenNotificationChannelDescription =
    'Notifikasi penugasan stasiun, jadwal, dan status laporan monitoring.';

/// Top-level background message handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (error) {
    debugPrint('FCM background init skipped: $error');
  }
}

/// Manages Firebase Cloud Messaging initialization, permissions, tokens,
/// foreground local notifications, and notification tap streams.
class FcmService {
  FcmService({
    this._messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging? _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  final StreamController<FcmNotificationPayload> _foregroundController =
      StreamController<FcmNotificationPayload>.broadcast();
  final StreamController<FcmNotificationPayload> _tapController =
      StreamController<FcmNotificationPayload>.broadcast();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;
  String? _currentToken;
  bool _initialized = false;

  /// Latest FCM registration token, if retrieved or refreshed.
  String? get currentToken => _currentToken;

  /// Stream of notifications received while the app is in the foreground.
  Stream<FcmNotificationPayload> get onForegroundMessage =>
      _foregroundController.stream;

  /// Stream of notifications tapped by the user (from background or terminated).
  Stream<FcmNotificationPayload> get onNotificationTap => _tapController.stream;

  FirebaseMessaging? get _resolvedMessaging {
    if (_messaging != null) return _messaging;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseMessaging.instance;
  }

  /// Initializes local notifications, requests permission, and binds FCM listeners.
  ///
  /// Safe to call even when Firebase is not yet configured (e.g. before
  /// `google-services.json` is added); in that case initialization is skipped
  /// gracefully.
  Future<void> initialize() async {
    if (_initialized) return;

    final messaging = _resolvedMessaging;
    if (messaging == null) {
      debugPrint('[FCM] Firebase not initialized; skipping FCM setup.');
      return;
    }

    debugPrint('[FCM] Initializing FcmService...');
    await _initLocalNotifications();
    await _requestPermissions(messaging);

    // Classic FCM registration token is required by the backend (/devices)
    // and Firebase Console test messaging, whereas v17's register() returns FID.
    // ignore: deprecated_member_use
    _onTokenRefreshSub = messaging.onTokenRefresh.listen((token) {
      _currentToken = token;
      debugPrint('[FCM] Refreshed FCM token: $token');
    });
    _onMessageSub = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );
    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleNotificationTap,
    );

    try {
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      _currentToken = token;
      debugPrint('[FCM] FCM token: $token');
    } catch (error) {
      debugPrint('[FCM] Failed to get FCM token: $error');
    }

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    _initialized = true;
  }

  /// Returns the current FCM registration token, or `null` if unavailable.
  Future<String?> getToken() async {
    final messaging = _resolvedMessaging;
    if (messaging == null) return null;
    // ignore: deprecated_member_use
    final token = await messaging.getToken();
    _currentToken = token;
    return token;
  }

  /// Emits a new FCM registration token whenever Firebase rotates it.
  Stream<String> get onTokenRefresh {
    final messaging = _resolvedMessaging;
    if (messaging == null) return const Stream<String>.empty();
    // ignore: deprecated_member_use
    return messaging.onTokenRefresh;
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        final rawPayload = response.payload;
        if (rawPayload == null || rawPayload.isEmpty) return;
        try {
          _tapController.add(FcmNotificationPayload.fromJsonString(rawPayload));
        } catch (error) {
          debugPrint(
            'FcmService: Failed to decode local notification tap: $error',
          );
        }
      },
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kVGreenNotificationChannelId,
        kVGreenNotificationChannelName,
        description: kVGreenNotificationChannelDescription,
        importance: Importance.high,
      ),
    );
  }

  Future<void> _requestPermissions(FirebaseMessaging messaging) async {
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final payload = FcmNotificationPayload.fromRemoteMessage(message);
    if (!_foregroundController.isClosed) {
      _foregroundController.add(payload);
    }

    final title = payload.title;
    final body = payload.body;
    if (title == null && body == null) return;

    await _localNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          kVGreenNotificationChannelId,
          kVGreenNotificationChannelName,
          channelDescription: kVGreenNotificationChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: payload.toJsonString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    if (_tapController.isClosed) return;
    _tapController.add(FcmNotificationPayload.fromRemoteMessage(message));
  }

  /// Releases active stream subscriptions and controllers.
  Future<void> dispose() async {
    await _onTokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    await _foregroundController.close();
    await _tapController.close();
  }
}

/// Global [FcmService] provider for the application.
final fcmServiceProvider = Provider<FcmService>((ref) {
  final service = FcmService();
  ref.onDispose(service.dispose);
  return service;
});
