import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shared screen top bar with Back button, Title/Subtitle, and trailing actions.
class AlabasterPageHeader extends StatelessWidget {
  const AlabasterPageHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget>? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        if (onBack != null) ...[
          InkWell(
            onTap: onBack,
            borderRadius: AppRadii.pillRadius,
            child: Container(
              width: AppSpacing.minTapTarget,
              height: AppSpacing.minTapTarget,
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                shape: BoxShape.circle,
                border: Border.all(color: colors.outline),
                boxShadow: [
                  BoxShadow(
                    color: colors.cardShadow,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                LucideIcons.arrowLeft,
                size: 20,
                color: colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        ),
        ...?trailing,
      ],
    );
  }
}

/// Circular 48x48 icon button matching the crisp Alabaster & Electric Violet top bar.
class AlabasterCircleButton extends StatelessWidget {
  const AlabasterCircleButton({
    required this.icon,
    required this.onTap,
    super.key,
    this.tooltip,
    this.dark = false,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool dark;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final btn = InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Container(
        width: AppSpacing.minTapTarget,
        height: AppSpacing.minTapTarget,
        decoration: BoxDecoration(
          color: dark ? colors.primary : colors.surfaceCard,
          shape: BoxShape.circle,
          border: Border.all(color: dark ? colors.primary : colors.outline),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? colors.primary.withValues(alpha: 0.25)
                  : colors.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 19,
          color: iconColor ?? (dark ? Colors.white : colors.onSurface),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

/// Shows an Electric Violet / Carbon floating toast banner.
void showAlabasterToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.matteCarbon,
        shape: const StadiumBorder(),
        duration: const Duration(milliseconds: 2200),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.circleCheck,
              size: 18,
              color: AppColors.softLilac,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}
