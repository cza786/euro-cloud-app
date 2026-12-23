import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Animated 3-step progress bar (`1. Details -> 2. Preview -> 3. Completed`).
class ThreeStepWizardProgress extends StatelessWidget {
  const ThreeStepWizardProgress({
    required this.currentStep,
    super.key,
    this.labels = const ['1. Details', '2. Preview', '3. Completed'],
    this.progressOverride,
    this.onStepTap,
  });

  /// Zero-indexed step: 0 = Details, 1 = Preview, 2 = Completed.
  final int currentStep;
  final List<String> labels;
  final double? progressOverride;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final effectiveProgress =
        progressOverride ??
        switch (currentStep) {
          0 => 0.3333,
          1 => 0.6666,
          _ => 1.0,
        };
    final isCompleted = currentStep >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(labels.length, (index) {
            final isActive = index == currentStep;
            final isDone = index < currentStep;
            final labelColor = isCompleted && isActive
                ? colors.positive
                : isActive
                ? colors.onSurface
                : isDone
                ? colors.primary
                : colors.onSurfaceMuted;

            return Flexible(
              child: GestureDetector(
                onTap: onStepTap == null ? null : () => onStepTap!(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    labels[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: labelColor,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadii.pillRadius,
          child: Container(
            height: 6,
            color: colors.surfaceInput,
            alignment: AlignmentDirectional.centerStart,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return AnimatedContainer(
                  duration: MotionTokens.spring,
                  curve: MotionTokens.easeOutExpo,
                  width:
                      constraints.maxWidth * effectiveProgress.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [colors.positive, colors.positive]
                          : [AppColors.royalViolet, AppColors.softLilac],
                    ),
                    borderRadius: AppRadii.pillRadius,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Sliding pill segmented tab bar.
class SlidingPillTabs extends StatelessWidget {
  const SlidingPillTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
    this.darkThumb = false,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool darkThumb;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceInput,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: colors.outline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / tabs.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: MotionTokens.spring,
                curve: MotionTokens.easeOutExpo,
                left: selectedIndex * tabWidth,
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: darkThumb ? colors.primary : colors.surfaceCard,
                    borderRadius: AppRadii.pillRadius,
                    boxShadow: [
                      BoxShadow(
                        color: darkThumb
                            ? colors.primary.withValues(alpha: 0.25)
                            : colors.cardShadow,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(tabs.length, (index) {
                  final active = index == selectedIndex;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onChanged(index),
                      borderRadius: AppRadii.pillRadius,
                      child: Center(
                        child: Text(
                          tabs[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: active
                                ? (darkThumb ? Colors.white : colors.onSurface)
                                : colors.onSurfaceMuted,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
