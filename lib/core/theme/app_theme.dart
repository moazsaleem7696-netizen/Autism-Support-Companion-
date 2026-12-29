import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Calming, sensory-friendly Material You design tokens derived from the
/// Stitch "Autism Support Companion" design system.
class AppColors {
  AppColors._();

  // Brand & Core Surfaces
  static const Color warmCream = Color(0xFFF9F9F6);
  static const Color paperWhite = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFEAEAE3);
  static const Color surfaceContainerLow = Color(0xFFF3F4EF);
  static const Color surfaceContainer = Color(0xFFECEEE7);
  static const Color surfaceContainerHigh = Color(0xFFE3E6DE);

  // Primary & Secondary Accents
  static const Color lightPrimary = Color(0xFF2D666B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFDCEFED);
  static const Color onPrimaryContainer = Color(0xFF14383B);

  static const Color sageGreen = Color(0xFF4E878C);
  static const Color skyBlue = Color(0xFF68B0AB);
  static const Color deepTeal = Color(0xFF1B494E);
  static const Color lightSecondary = Color(0xFF3A7A76);
  static const Color secondaryContainer = Color(0xFFE3F3F1);
  static const Color onSecondaryContainer = Color(0xFF163B38);

  // Text & Borders
  static const Color charcoalSlate = Color(0xFF1E293B);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color dustySlate = Color(0xFF708090);
  static const Color outlineVariant = Color(0xFFCBD5E1);

  // Muted Emotional & Sensory Palette
  static const Color calmGreen = Color(0xFF4E878C);
  static const Color calmGreenContainer = Color(0xFFE2F1EF);
  static const Color onCalmGreenContainer = Color(0xFF163A3D);

  static const Color energeticYellow = Color(0xFFE9C46A);
  static const Color energeticYellowContainer = Color(0xFFFDF5DF);
  static const Color onEnergeticYellowContainer = Color(0xFF4A380D);

  static const Color sadBlue = Color(0xFF7EA1C4);
  static const Color sadBlueContainer = Color(0xFFEBF2F8);
  static const Color onSadBlueContainer = Color(0xFF1E3448);

  static const Color overwhelmedOrange = Color(0xFFE29D6C);
  static const Color overwhelmedOrangeContainer = Color(0xFFFBF0E6);
  static const Color onOverwhelmedOrangeContainer = Color(0xFF4A2810);

  static const Color coralSoft = Color(0xFFD4817A);
  static const Color coralSoftContainer = Color(0xFFFAECEA);
  static const Color onCoralSoftContainer = Color(0xFF4E1E1A);

  static const Color errorSoft = Color(0xFFA94442);
  static const Color errorContainer = Color(0xFFF9E6E5);
}

class AppTheme {
  AppTheme._();

  static const double radiusSm = 8;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;

  static ThemeData build({
    bool highContrast = false,
    bool useGoogleFonts = true,
  }) {
    final Color surface = highContrast ? AppColors.paperWhite : AppColors.warmCream;
    final Color ink = highContrast ? const Color(0xFF0F172A) : AppColors.charcoalSlate;
    final Color border = highContrast ? AppColors.charcoalSlate : AppColors.outlineVariant;
    final Color primary = highContrast ? AppColors.deepTeal : AppColors.lightPrimary;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: const Color(0xFF556475),
      onTertiary: AppColors.onPrimary,
      tertiaryContainer: const Color(0xFFE8EDF2),
      onTertiaryContainer: const Color(0xFF24303C),
      error: AppColors.errorSoft,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: const Color(0xFF5C1E1C),
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: highContrast ? ink : AppColors.onSurfaceVariant,
      outline: border,
      outlineVariant: border,
    );

    final baseTextTheme = ThemeData.light().textTheme;
    TextTheme lexendTextTheme;
    if (useGoogleFonts) {
      try {
        lexendTextTheme = GoogleFonts.lexendTextTheme(baseTextTheme);
      } catch (_) {
        lexendTextTheme = baseTextTheme;
      }
    } else {
      lexendTextTheme = baseTextTheme;
    }

    final textTheme = lexendTextTheme.copyWith(
      displaySmall: lexendTextTheme.displaySmall?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        color: ink,
      ),
      headlineMedium: lexendTextTheme.headlineMedium?.copyWith(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      headlineSmall: lexendTextTheme.headlineSmall?.copyWith(
        fontSize: 22,
        height: 30 / 22,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleLarge: lexendTextTheme.titleLarge?.copyWith(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleMedium: lexendTextTheme.titleMedium?.copyWith(
        fontSize: 18,
        height: 26 / 18,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: lexendTextTheme.bodyLarge?.copyWith(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w400,
        color: ink,
      ),
      bodyMedium: lexendTextTheme.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: highContrast ? ink : AppColors.onSurfaceVariant,
      ),
      labelLarge: lexendTextTheme.labelLarge?.copyWith(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelMedium: lexendTextTheme.labelMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: highContrast ? ink : AppColors.onSurfaceVariant,
      ),
      labelSmall: lexendTextTheme.labelSmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        color: highContrast ? ink : AppColors.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.paperWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXl),
          side: BorderSide(color: border, width: highContrast ? 1.5 : 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paperWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(48, 56),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          backgroundColor: AppColors.paperWhite,
          minimumSize: const Size(48, 56),
          side: BorderSide(color: border, width: highContrast ? 1.5 : 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusLg),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
    );
  }
}
