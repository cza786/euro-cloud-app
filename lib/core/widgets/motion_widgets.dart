import 'dart:math' as math;

import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Staggered fade + slide + subtle scale entrance using a timer-free Interval curve.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    required this.child,
    super.key,
    this.index = 0,
    this.offsetY = 16,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    final clamped = index.clamp(0, 8);
    final start = clamped * 0.055;
    final duration = Duration(milliseconds: 340 + clamped * 45);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: Interval(start, 1, curve: MotionTokens.easeOutExpo),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * offsetY),
            child: Transform.scale(
              scale: 0.97 + (0.03 * value),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Interactive press spring scale wrapper for cards and action pills.
class SpringTapScale extends StatefulWidget {
  const SpringTapScale({
    required this.child,
    required this.onTap,
    super.key,
    this.scaleDown = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  @override
  State<SpringTapScale> createState() => _SpringTapScaleState();
}

class _SpringTapScaleState extends State<SpringTapScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: _pressed ? MotionTokens.tapPress : MotionTokens.spring,
        curve: _pressed ? Curves.easeOut : MotionTokens.springBack,
        child: widget.child,
      ),
    );
  }
}

/// Signature balance display: bold dark integer + muted light-gray decimal part
/// with smooth animated switcher transitions.
class SplitBalanceDisplay extends StatelessWidget {
  const SplitBalanceDisplay({
    required this.formattedBalance,
    super.key,
    this.deltaText,
    this.isPositive = true,
    this.fontSize = 34,
  });

  final String formattedBalance;
  final String? deltaText;
  final bool isPositive;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final dotIndex = formattedBalance.lastIndexOf('.');
    final hasDecimals =
        dotIndex > 0 && dotIndex >= formattedBalance.length - 4;
    final wholePart = hasDecimals
        ? formattedBalance.substring(0, dotIndex)
        : formattedBalance;
    final decimalPart = hasDecimals ? formattedBalance.substring(dotIndex) : '';

    return AnimatedSwitcher(
      duration: MotionTokens.odometerRoll,
      switchInCurve: MotionTokens.easeOutExpo,
      switchOutCurve: MotionTokens.easeOutExpo,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.18),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: Row(
        key: ValueKey('$formattedBalance-$deltaText'),
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: wholePart,
                      style: textTheme.displayLarge?.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.9,
                        color: colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (decimalPart.isNotEmpty)
                      TextSpan(
                        text: decimalPart,
                        style: textTheme.displayLarge?.copyWith(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.6,
                          color: colors.onSurfaceMuted.withValues(alpha: 0.45),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
          ),
          if (deltaText != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isPositive ? colors.positiveTint : colors.negativeTint,
                borderRadius: AppRadii.pillRadius,
              ),
              child: Text(
                deltaText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: isPositive ? colors.positive : colors.negative,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

@immutable
class CashflowBarPoint {
  const CashflowBarPoint({
    required this.label,
    required this.inflowNormalized,
    required this.outflowNormalized,
    required this.inflowLabel,
    required this.outflowLabel,
  });

  final String label;
  final double inflowNormalized;
  final double outflowNormalized;
  final String inflowLabel;
  final String outflowLabel;
}

/// Interactive animated mirrored bar chart (solid violet above 0, hatched gray below 0).
class MirroredCashflowChart extends StatefulWidget {
  const MirroredCashflowChart({
    required this.points,
    super.key,
    this.inflowTitle = 'Inflow',
    this.outflowTitle = 'Outflow',
    this.yLabels = const ['4k', '2k', '0', '-2k', '-4k'],
    this.height = 128,
  });

  final List<CashflowBarPoint> points;
  final String inflowTitle;
  final String outflowTitle;
  final List<String> yLabels;
  final double height;

  @override
  State<MirroredCashflowChart> createState() => _MirroredCashflowChartState();
}

class _MirroredCashflowChartState extends State<MirroredCashflowChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected =
        _selectedIndex != null && _selectedIndex! < widget.points.length
        ? widget.points[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend + Selected Tooltip
        Row(
          children: [
            _LegendDot(color: colors.primary, label: widget.inflowTitle),
            const SizedBox(width: AppSpacing.md),
            _LegendDot(
              color: isDark
                  ? AppColors.darkSurfaceInput
                  : const Color(0xFFE1E1EA),
              label: widget.outflowTitle,
              hatched: true,
            ),
            const Spacer(),
            if (selected != null)
              Flexible(
                child: AnimatedSwitcher(
                  duration: MotionTokens.tapPress,
                  child: Container(
                    key: ValueKey(selected.label),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryTint,
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      '${selected.label}: +${selected.inflowLabel} / -${selected.outflowLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.monoMd(
                        color: colors.primary,
                      ).copyWith(fontSize: 11),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: widget.height,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(
              widget.points.map((p) => p.inflowNormalized).join(','),
            ),
            tween: Tween<double>(begin: 0, end: 1),
            duration: MotionTokens.chartReveal,
            curve: MotionTokens.easeOutExpo,
            builder: (context, progress, _) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Y-axis labels
                  SizedBox(
                    width: 28,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: widget.yLabels
                            .map(
                              (label) => Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      label,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 10.5,
                                        height: 1.0,
                                        color: colors.onSurfaceMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  // Bars + grid
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const labelHeight = 22.0;
                        final chartHeight =
                            constraints.maxHeight - labelHeight;
                        final halfHeight = chartHeight / 2;

                        return Stack(
                          children: [
                            // Subtle horizontal guide lines
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: chartHeight,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(
                                  5,
                                  (i) => Container(
                                    height: 1,
                                    color: colors.outline.withValues(
                                      alpha: i == 2 ? 0.9 : 0.45,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Columns
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(widget.points.length, (
                                index,
                              ) {
                                final point = widget.points[index];
                                final isSelected = _selectedIndex == index;
                                final topH =
                                    (point.inflowNormalized.clamp(0.1, 0.96) *
                                    (halfHeight - 4) *
                                    progress);
                                final bottomH =
                                    (point.outflowNormalized.clamp(0.1, 0.96) *
                                    (halfHeight - 4) *
                                    progress);

                                return Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() {
                                      _selectedIndex =
                                          _selectedIndex == index ? null : index;
                                    }),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: chartHeight,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              // Above zero (Inflow)
                                              Positioned(
                                                bottom: halfHeight + 1.5,
                                                child: AnimatedContainer(
                                                  duration:
                                                      MotionTokens.tapPress,
                                                  width: isSelected ? 34 : 30,
                                                  height: math.max(4, topH),
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin:
                                                          Alignment.topCenter,
                                                      end:
                                                          Alignment.bottomCenter,
                                                      colors: [
                                                        colors.accentSecondary,
                                                        colors.primary,
                                                      ],
                                                    ),
                                                    borderRadius:
                                                        const BorderRadius.vertical(
                                                          top: Radius.circular(
                                                            10,
                                                          ),
                                                          bottom:
                                                              Radius.circular(
                                                                4,
                                                              ),
                                                        ),
                                                    boxShadow: isSelected
                                                        ? [
                                                            BoxShadow(
                                                              color: colors
                                                                  .primary
                                                                  .withValues(
                                                                    alpha: 0.28,
                                                                  ),
                                                              blurRadius: 12,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    4,
                                                                  ),
                                                            ),
                                                          ]
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              // Below zero (Outflow hatched)
                                              Positioned(
                                                top: halfHeight + 1.5,
                                                child: ClipRRect(
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                        top: Radius.circular(4),
                                                        bottom: Radius.circular(
                                                          10,
                                                        ),
                                                      ),
                                                  child: CustomPaint(
                                                    size: Size(
                                                      isSelected ? 34 : 30,
                                                      math.max(4, bottomH),
                                                    ),
                                                    painter: _HatchedBarPainter(
                                                      fillColor: isDark
                                                          ? AppColors
                                                                .darkSurfaceInput
                                                          : const Color(
                                                              0xFFEAEAF1,
                                                            ),
                                                      stripeColor: isDark
                                                          ? Colors.white
                                                                .withValues(
                                                                  alpha: 0.08,
                                                                )
                                                          : const Color(
                                                              0xFFD8D8E3,
                                                            ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: labelHeight,
                                          child: Center(
                                            child: Text(
                                              point.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontSize: 11,
                                                    fontWeight: isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                    color: isSelected
                                                        ? colors.primary
                                                        : colors.onSurfaceMuted,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.hatched = false,
  });

  final Color color;
  final String label;
  final bool hatched;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: hatched
                ? Border.all(
                    color: context.appColors.outline,
                    width: 1,
                  )
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: context.appColors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HatchedBarPainter extends CustomPainter {
  const _HatchedBarPainter({
    required this.fillColor,
    required this.stripeColor,
  });

  final Color fillColor;
  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = fillColor);

    final stripePaint = Paint()
      ..color = stripeColor
      ..strokeWidth = 1.4;

    const gap = 6.0;
    for (var x = -size.height; x < size.width + size.height; x += gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HatchedBarPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.stripeColor != stripeColor;
}

/// Vibrant Electric Violet gradient promo/action banner with flowing mesh lines.
class VioletWaveBanner extends StatelessWidget {
  const VioletWaveBanner({
    required this.title,
    required this.ctaLabel,
    required this.onTap,
    super.key,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SpringTapScale(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: AppRadii.cardRadius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardRadius,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.royalViolet,
                    AppColors.electricViolet,
                    AppColors.softLilac,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricViolet.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _WaveMeshPainter()),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: AppRadii.smRadius,
                          ),
                          child: Text(
                            ctaLabel,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.matteCarbon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (var i = 0; i < 9; i++) {
      final t = i * 8.0;
      final path = Path()
        ..moveTo(size.width * 0.42 + t, size.height + 10)
        ..cubicTo(
          size.width * 0.58 + t * 0.6,
          size.height * 0.55 - t * 0.4,
          size.width * 0.78 - t * 0.3,
          size.height * 0.72 + t * 0.3,
          size.width + 20,
          size.height * 0.15 + t * 1.4,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
