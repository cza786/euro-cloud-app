import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Typography scale using Plus Jakarta Sans, IBM Plex Sans Arabic, and tabular JetBrains Mono.
abstract final class AppTypography {
  static TextStyle _baseStyle({
    required double fontSize,
    required double height,
    required FontWeight fontWeight,
    double letterSpacing = 0,
    Color? color,
    bool useGoogleFonts = true,
    bool isMono = false,
    bool isArabic = false,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      height: height / fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: isMono ? const [FontFeature.tabularFigures()] : null,
    );

    if (!useGoogleFonts) {
      return base.copyWith(
        fontFamily: isMono
            ? 'JetBrains Mono'
            : isArabic
            ? 'IBM Plex Sans Arabic'
            : 'Plus Jakarta Sans',
      );
    }

    if (isMono) {
      return GoogleFonts.jetBrainsMono(textStyle: base);
    }
    if (isArabic) {
      return GoogleFonts.ibmPlexSansArabic(textStyle: base);
    }
    return GoogleFonts.plusJakartaSans(textStyle: base);
  }

  static TextTheme textTheme({
    required Color onSurface,
    required Color onSurfaceMuted,
    bool useGoogleFonts = true,
    bool isArabicLocale = false,
  }) {
    return TextTheme(
      displayLarge: _baseStyle(
        fontSize: 34,
        height: 42,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      displayMedium: _baseStyle(
        fontSize: 26,
        height: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      headlineLarge: _baseStyle(
        fontSize: 24,
        height: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      headlineMedium: _baseStyle(
        fontSize: 20,
        height: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      titleMedium: _baseStyle(
        fontSize: 16,
        height: 24,
        fontWeight: FontWeight.w600,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      bodyMedium: _baseStyle(
        fontSize: 14,
        height: 20,
        fontWeight: FontWeight.w400,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      bodySmall: _baseStyle(
        fontSize: 12,
        height: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: onSurfaceMuted,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      labelLarge: _baseStyle(
        fontSize: 14,
        height: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
      labelSmall: _baseStyle(
        fontSize: 12,
        height: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: onSurfaceMuted,
        useGoogleFonts: useGoogleFonts,
        isArabic: isArabicLocale,
      ),
    );
  }

  static TextStyle monoLg({Color? color, bool useGoogleFonts = false}) =>
      _baseStyle(
        fontSize: 20,
        height: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: color,
        useGoogleFonts: useGoogleFonts,
        isMono: true,
      );

  static TextStyle monoMd({Color? color, bool useGoogleFonts = false}) =>
      _baseStyle(
        fontSize: 14,
        height: 20,
        fontWeight: FontWeight.w600,
        color: color,
        useGoogleFonts: useGoogleFonts,
        isMono: true,
      );

  static TextStyle arabicMd({Color? color, bool useGoogleFonts = false}) =>
      _baseStyle(
        fontSize: 15,
        height: 22,
        fontWeight: FontWeight.w600,
        color: color,
        useGoogleFonts: useGoogleFonts,
        isArabic: true,
      );
}
