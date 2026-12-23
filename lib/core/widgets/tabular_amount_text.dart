import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Animated tabular-numeral odometer display for balances and FX rates.
class TabularAmountText extends StatelessWidget {
  const TabularAmountText(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.titleMedium!)
        .copyWith(
          color: color ?? style?.color ?? context.appColors.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    return AnimatedSwitcher(
      duration: MotionTokens.odometerRoll,
      switchInCurve: MotionTokens.easeOutExpo,
      switchOutCurve: MotionTokens.easeOutExpo,
      transitionBuilder: (child, animation) {
        final offsetAnim = Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offsetAnim, child: child),
        );
      },
      child: Text(
        text,
        key: ValueKey(text),
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
