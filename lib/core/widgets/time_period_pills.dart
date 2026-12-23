import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal scrollable time-period selector (`Today`, `7 Days`, `This Month`, etc.).
class TimePeriodPills extends StatelessWidget {
  const TimePeriodPills({
    required this.periods,
    required this.selectedPeriod,
    required this.onSelected,
    super.key,
  });

  static const List<String> standardPeriods = [
    'Today',
    'Yesterday',
    'Last 7 days',
    '15 Days',
    'This Month',
    '60 Days',
    '90 Days',
    '180 Days',
  ];

  static const List<String> monitorPeriods = [
    'Today',
    'Yesterday',
    'Last 7 days',
    '15 Days',
    'This Month',
    '60 Days',
    '90 Days',
    '180 Days',
  ];

  final List<String> periods;
  final String selectedPeriod;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: periods.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final period = periods[index];
          final active = period == selectedPeriod;
          return InkWell(
            onTap: () => onSelected(period),
            borderRadius: AppRadii.pillRadius,
            child: AnimatedContainer(
              duration: MotionTokens.tapPress,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: active ? colors.primary : colors.surfaceCard,
                borderRadius: AppRadii.pillRadius,
                border: Border.all(
                  color: active ? colors.primary : colors.outline,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                period,
                style: textTheme.labelSmall?.copyWith(
                  color: active ? colors.onPrimary : colors.onSurfaceMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
