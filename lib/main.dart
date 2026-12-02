import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/app_theme.dart';
import 'package:vgreen_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vgreen_mobile/features/splash/presentation/pages/splash_page.dart';

void main() {
  runApp(const ProviderScope(child: VGreenApp()));
}

/// Root application widget configured with Material 3 Light/Dark themes.
class VGreenApp extends ConsumerWidget {
  const VGreenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'vgreen_mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: SplashPage(
        nextPageBuilder: (_) =>
            OnboardingPage(nextPageBuilder: (_) => const LoginPage()),
      ),
    );
  }
}
