import 'package:material_ui/material_ui.dart';

/// Design-system motion curves, durations, stagger timing, radii, and spacing tokens.
abstract final class MotionTokens {
  static const Duration spring = Duration(milliseconds: 360);
  static const Duration chartReveal = Duration(milliseconds: 620);
  static const Duration tapPress = Duration(milliseconds: 110);
  static const Duration odometerRoll = Duration(milliseconds: 300);
  static const Duration staggerDelay = Duration(milliseconds: 45);
  static const Duration drawerAccordion = Duration(milliseconds: 300);

  static const Curve easeOutExpo = Cubic(0.22, 1, 0.36, 1);
  static const Curve springBack = Cubic(0.175, 0.885, 0.32, 1.15);

  static Duration staggerFor(int index) =>
      Duration(milliseconds: (index.clamp(0, 12)) * 45);
}

abstract final class AppRadii {
  static const double sm = 12;
  static const double input = 16;
  static const double card = 22;
  static const double pill = 999;

  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius inputRadius = BorderRadius.all(
    Radius.circular(input),
  );
  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppSpacing {
  static const double micro = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double pageMargin = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double minTapTarget = 48;
  static const double floatingDockClearance = 104;
}
