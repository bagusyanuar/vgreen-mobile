import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/network/secure_token_storage.dart';
import 'package:vgreen_mobile/core/notifications/fcm_device_registration_service.dart';
import 'package:vgreen_mobile/core/notifications/fcm_navigation_helper.dart';
import 'package:vgreen_mobile/core/notifications/fcm_notification_payload.dart';
import 'package:vgreen_mobile/core/notifications/fcm_service.dart';
import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/core/theme/theme_mode_provider.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vgreen_mobile/features/monitoring/presentation/pages/monitoring_detail_page.dart';
import 'package:vgreen_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:vgreen_mobile/features/onboarding/data/onboarding_storage.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vgreen_mobile/features/splash/presentation/pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    debugPrint('[FCM] Firebase.initializeApp() succeeded');
  } catch (error) {
    debugPrint('[FCM] Firebase init skipped (not configured yet): $error');
  }

  runApp(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(SecureTokenStorage()),
        refreshTokenCallbackProvider.overrideWith((ref) {
          final refreshDio = ref.watch(unauthenticatedDioProvider);
          final dataSource = MockFlags.auth
              ? const AuthMockDataSourceImpl()
              : AuthRemoteDataSourceImpl(
                  ApiClient(refreshDio),
                  refreshDio: refreshDio,
                );
          return (refreshToken) async {
            final model = await dataSource.refreshToken(refreshToken);
            return model?.toRefreshedTokens();
          };
        }),
        sessionExpiredCallbackProvider.overrideWith((ref) {
          return () {
            ref.read(authProvider.notifier).expireSession();
          };
        }),
      ],
      child: const VGreenApp(),
    ),
  );
}

/// Root application widget configured with Material 3 Light/Dark themes.
class VGreenApp extends ConsumerStatefulWidget {
  const VGreenApp({super.key});

  @override
  ConsumerState<VGreenApp> createState() => _VGreenAppState();
}

class _VGreenAppState extends ConsumerState<VGreenApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<String>? _fcmTokenSub;
  StreamSubscription<FcmNotificationPayload>? _fcmTapSub;
  FcmNotificationPayload? _pendingNotificationTap;
  bool _initialRouteResolved = false;

  @override
  void initState() {
    super.initState();
    final fcmService = ref.read(fcmServiceProvider);
    _fcmTokenSub = fcmService.onTokenRefresh.listen((token) {
      if (!mounted) return;
      if (ref.read(authProvider).value != null) {
        unawaited(
          ref.read(fcmDeviceRegistrationServiceProvider).registerToken(token),
        );
      }
    });
    _fcmTapSub = fcmService.onNotificationTap.listen(_handleNotificationTap);
    unawaited(fcmService.initialize());
  }

  void _handleNotificationTap(FcmNotificationPayload payload) {
    if (!mounted) return;
    if (!_initialRouteResolved) {
      _pendingNotificationTap = payload;
      return;
    }
    _openNotificationsPage(payload);
  }

  void _openNotificationsPage(FcmNotificationPayload? payload) {
    final stationTask = payload != null
        ? buildStationTaskFromNotificationPayload(payload)
        : null;
    if (stationTask != null) {
      _navigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => MonitoringDetailPage(station: stationTask),
        ),
      );
      return;
    }

    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsPage(initialPayload: payload),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_fcmTokenSub?.cancel());
    unawaited(_fcmTapSub?.cancel());
    super.dispose();
  }

  static const SystemUiOverlayStyle _lightOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static const SystemUiOverlayStyle _darkOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  Future<WidgetBuilder> _resolveInitialRoute() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final accessToken = await tokenStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      final restored = await ref.read(authProvider.notifier).restoreSession();
      if (restored) {
        _initialRouteResolved = true;
        final pending = _pendingNotificationTap;
        _pendingNotificationTap = null;
        if (pending != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _openNotificationsPage(pending);
          });
        }
        return (_) => const DashboardPage();
      }
    }

    _initialRouteResolved = true;
    final onboardingStorage = ref.read(onboardingStorageProvider);
    final hasSeenOnboarding = await onboardingStorage.hasSeenOnboarding();
    if (hasSeenOnboarding) {
      return (_) => const LoginPage();
    }

    return (_) => OnboardingPage(
      onCompleted: onboardingStorage.markOnboardingSeen,
      nextPageBuilder: (_) => const LoginPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(sessionExpiredSignalProvider, (previous, next) {
      if (next > 0 && next != previous) {
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
          (route) => false,
        );
        _scaffoldMessengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Sesi kamu telah berakhir. Silakan masuk kembali.'),
          ),
        );
      }
    });

    final themeMode = ref.watch(themeModeProvider);
    final overlayStyle = themeMode == ThemeMode.dark
        ? _darkOverlayStyle
        : _lightOverlayStyle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MaterialApp(
        title: 'vgreen_mobile',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _scaffoldMessengerKey,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: SplashPage(resolveNextPage: _resolveInitialRoute),
      ),
    );
  }
}
