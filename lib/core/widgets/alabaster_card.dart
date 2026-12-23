import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/motion_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Standard pure-white Alabaster surface card with soft ambient shadow and spring tap feedback.
class AlabasterCard extends StatelessWidget {
  const AlabasterCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.borderRadius = AppRadii.cardRadius,
    this.backgroundColor,
    this.borderColor,
    this.accentLeftColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? accentLeftColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final inner = Padding(padding: padding, child: child);
    final body = accentLeftColor == null
        ? inner
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: accentLeftColor,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
                Expanded(child: inner),
              ],
            ),
          );

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: backgroundColor ?? colors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: borderColor ?? colors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? body
            : InkWell(onTap: onTap, borderRadius: borderRadius, child: body),
      ),
    );

    if (onTap == null) return card;
    return SpringTapScale(onTap: onTap, child: card);
  }
}
