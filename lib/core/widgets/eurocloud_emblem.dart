import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Monexis geometric M emblem paired with optional wordmark and subtitle lockup.
class EuroCloudEmblem extends StatelessWidget {
  const EuroCloudEmblem({super.key, this.showLabel = true, this.size = 44});

  final bool showLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadii.inputRadius,
            border: Border.all(color: colors.outline),
            boxShadow: [
              BoxShadow(
                color: AppColors.electricViolet.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/monexis_mark.png',
            fit: BoxFit.contain,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConfig.appName,
                style: textTheme.titleMedium?.copyWith(
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: colors.onSurface,
                ),
              ),
              Text(
                AppConfig.appSubtitle,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.4,
                  color: colors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
