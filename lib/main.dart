import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/network/secure_token_storage.dart';
import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/core/theme/theme_mode_provider.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:vgreen_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vgreen_mobile/features/onboarding/data/onboarding_storage.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vgreen_mobile/features/splash/presentation/pages/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
        return (_) => const DashboardPage();
      }
    }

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
