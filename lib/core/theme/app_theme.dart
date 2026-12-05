import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Brand color tokens for vgreen_mobile.
abstract final class AppColors {
  static const Color brandPrimary = Color(0xFF145DFB);
  static const Color brandPrimaryDark = Color(0xFF3373FF);
  static const Color brandPrimaryContainerDark = Color(0xFF123488);
  static const Color brandOnPrimaryContainerDark = Color(0xFFDCE7FF);
}

/// Material 3 theme configuration for Light and Dark modes.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      brightness: Brightness.light,
    ).copyWith(primary: AppColors.brandPrimary);

    return _buildTheme(colorScheme);
  }

  static ThemeData get dark {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.brandPrimary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.brandPrimaryDark,
          onPrimary: Colors.white,
          primaryContainer: AppColors.brandPrimaryContainerDark,
          onPrimaryContainer: AppColors.brandOnPrimaryContainerDark,
        );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final baseTheme = ThemeData(useMaterial3: true, colorScheme: colorScheme);

    // TODO(tech-debt): Replace runtime google_fonts loading with bundled .ttf
    // font assets under assets/fonts/ for guaranteed offline rendering in the field.
    final bodyTextTheme = GoogleFonts.ibmPlexSansTextTheme(baseTheme.textTheme);
    final displayTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      baseTheme.textTheme,
    );

    final textTheme = bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge,
      displayMedium: displayTextTheme.displayMedium,
      displaySmall: displayTextTheme.displaySmall,
      headlineLarge: displayTextTheme.headlineLarge,
      headlineMedium: displayTextTheme.headlineMedium,
      headlineSmall: displayTextTheme.headlineSmall,
      titleLarge: displayTextTheme.titleLarge,
      titleMedium: displayTextTheme.titleMedium,
      titleSmall: displayTextTheme.titleSmall,
    );

    return baseTheme.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
