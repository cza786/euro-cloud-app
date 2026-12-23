import 'package:material_ui/material_ui.dart';

/// Brand and semantic color tokens for Electric Violet Alabaster Light & Obsidian Dark themes.
abstract final class AppColors {
  // Brand & Primary Accent (Electric Violet / Soft Lilac)
  static const Color electricViolet = Color(0xFF7B4DFF);
  static const Color royalViolet = Color(0xFF6636EB);
  static const Color softLilac = Color(0xFF9E7BFF);
  static const Color lavenderTint = Color(0xFFF2EEFF);

  // Matte Carbon Accents (for mini dark cards & contrast pills)
  static const Color matteCarbon = Color(0xFF1B1B22);
  static const Color carbonDeep = Color(0xFF111117);
  static const Color carbonElevated = Color(0xFF282834);

  // Secondary Accents
  static const Color skyBlue = Color(0xFF2563EB);
  static const Color skyBlueTint = Color(0xFFEAF2FF);
  static const Color pinkRose = Color(0xFFEC4899);
  static const Color pinkTint = Color(0xFFFFEEF6);

  // Semantic Status
  static const Color mintEmerald = Color(0xFF0EA58D);
  static const Color mintTint = Color(0xFFE2F8F3);
  static const Color terracottaRose = Color(0xFFE11D48);
  static const Color roseTint = Color(0xFFFFEEF2);
  static const Color warmAmber = Color(0xFFD97706);
  static const Color amberTint = Color(0xFFFFF7E6);
  static const Color pinCobalt = Color(0xFF2563EB);
  static const Color cryptoIndigo = Color(0xFF5B4CFF);
  static const Color cryptoIndigoTint = Color(0xFFEEEDFF);

  // Crisp Alabaster Light Palette
  static const Color lightPrimary = electricViolet;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF7F7FA);
  static const Color lightOnSurface = Color(0xFF14141F);
  static const Color lightSurfaceCard = Color(0xFFFFFFFF);
  static const Color lightOnSurfaceCard = Color(0xFF14141F);
  static const Color lightSurfaceInput = Color(0xFFF1F1F6);
  static const Color lightOnSurfaceInput = Color(0xFF14141F);
  static const Color lightOnSurfaceMuted = Color(0xFF8A8A98);
  static const Color lightOutline = Color(0xFFECECF2);

  // Matte Carbon / Obsidian Violet Dark Palette
  static const Color darkPrimary = Color(0xFF916BFF);
  static const Color darkOnPrimary = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF0E0E14);
  static const Color darkOnSurface = Color(0xFFF4F4F8);
  static const Color darkSurfaceCard = Color(0xFF171721);
  static const Color darkOnSurfaceCard = Color(0xFFF4F4F8);
  static const Color darkSurfaceInput = Color(0xFF222230);
  static const Color darkOnSurfaceInput = Color(0xFFF4F4F8);
  static const Color darkOnSurfaceMuted = Color(0xFF9B9BAE);
  static const Color darkOutline = Color(0xFF29293A);
}

/// ThemeExtension exposing semantic surface, border, brand, and status colors.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.surface,
    required this.surfaceCard,
    required this.surfaceInput,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.outline,
    required this.primary,
    required this.onPrimary,
    required this.primaryTint,
    required this.accentSecondary,
    required this.positive,
    required this.positiveTint,
    required this.negative,
    required this.negativeTint,
    required this.warning,
    required this.warningTint,
    required this.info,
    required this.infoTint,
    required this.cardShadow,
  });

  final Color surface;
  final Color surfaceCard;
  final Color surfaceInput;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color outline;
  final Color primary;
  final Color onPrimary;
  final Color primaryTint;
  final Color accentSecondary;
  final Color positive;
  final Color positiveTint;
  final Color negative;
  final Color negativeTint;
  final Color warning;
  final Color warningTint;
  final Color info;
  final Color infoTint;
  final Color cardShadow;

  static const AppThemeColors light = AppThemeColors(
    surface: AppColors.lightSurface,
    surfaceCard: AppColors.lightSurfaceCard,
    surfaceInput: AppColors.lightSurfaceInput,
    onSurface: AppColors.lightOnSurface,
    onSurfaceMuted: AppColors.lightOnSurfaceMuted,
    outline: AppColors.lightOutline,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryTint: AppColors.lavenderTint,
    accentSecondary: AppColors.softLilac,
    positive: AppColors.mintEmerald,
    positiveTint: AppColors.mintTint,
    negative: AppColors.terracottaRose,
    negativeTint: AppColors.roseTint,
    warning: AppColors.warmAmber,
    warningTint: AppColors.amberTint,
    info: AppColors.skyBlue,
    infoTint: AppColors.skyBlueTint,
    cardShadow: Color(0x0B141428),
  );

  static const AppThemeColors dark = AppThemeColors(
    surface: AppColors.darkSurface,
    surfaceCard: AppColors.darkSurfaceCard,
    surfaceInput: AppColors.darkSurfaceInput,
    onSurface: AppColors.darkOnSurface,
    onSurfaceMuted: AppColors.darkOnSurfaceMuted,
    outline: AppColors.darkOutline,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryTint: Color(0x24916BFF),
    accentSecondary: AppColors.softLilac,
    positive: Color(0xFF14B8A6),
    positiveTint: Color(0x2214B8A6),
    negative: Color(0xFFFB7185),
    negativeTint: Color(0x22FB7185),
    warning: Color(0xFFFBBF24),
    warningTint: Color(0x22FBBF24),
    info: Color(0xFF60A5FA),
    infoTint: Color(0x2260A5FA),
    cardShadow: Color(0x4D000000),
  );

  @override
  AppThemeColors copyWith({
    Color? surface,
    Color? surfaceCard,
    Color? surfaceInput,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? outline,
    Color? primary,
    Color? onPrimary,
    Color? primaryTint,
    Color? accentSecondary,
    Color? positive,
    Color? positiveTint,
    Color? negative,
    Color? negativeTint,
    Color? warning,
    Color? warningTint,
    Color? info,
    Color? infoTint,
    Color? cardShadow,
  }) {
    return AppThemeColors(
      surface: surface ?? this.surface,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceInput: surfaceInput ?? this.surfaceInput,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      outline: outline ?? this.outline,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryTint: primaryTint ?? this.primaryTint,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      positive: positive ?? this.positive,
      positiveTint: positiveTint ?? this.positiveTint,
      negative: negative ?? this.negative,
      negativeTint: negativeTint ?? this.negativeTint,
      warning: warning ?? this.warning,
      warningTint: warningTint ?? this.warningTint,
      info: info ?? this.info,
      infoTint: infoTint ?? this.infoTint,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppThemeColors lerp(
    covariant ThemeExtension<AppThemeColors>? other,
    double t,
  ) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceMuted: Color.lerp(onSurfaceMuted, other.onSurfaceMuted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveTint: Color.lerp(positiveTint, other.positiveTint, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeTint: Color.lerp(negativeTint, other.negativeTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}

extension AppThemeColorsContextX on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
}
