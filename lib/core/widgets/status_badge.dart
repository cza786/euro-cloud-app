import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic status pill used across Remittance, Journal, Centers, and Settings screens.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.tone,
    super.key,
    this.showPulseDot = false,
  });

  final String label;
  final StatusBadgeTone tone;
  final bool showPulseDot;

  factory StatusBadge.fromStatus(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('paid') ||
        normalized.contains('posted') ||
        normalized.contains('settled') ||
        normalized.contains('verified') ||
        normalized.contains('online') ||
        normalized.contains('balanced') ||
        normalized.contains('approved') ||
        normalized.contains('credit')) {
      return StatusBadge(
        label: status,
        tone: StatusBadgeTone.positive,
        showPulseDot: normalized == 'online',
      );
    }
    if (normalized.contains('ready')) {
      return StatusBadge(label: status, tone: StatusBadgeTone.obsidianGold);
    }
    if (normalized.contains('pending') ||
        normalized.contains('partial') ||
        normalized.contains('transit') ||
        normalized.contains('after')) {
      return StatusBadge(label: status, tone: StatusBadgeTone.warning);
    }
    if (normalized.contains('cancel') ||
        normalized.contains('hold') ||
        normalized.contains('revers') ||
        normalized.contains('debit') ||
        normalized.contains('diff')) {
      return StatusBadge(label: status, tone: StatusBadgeTone.negative);
    }
    return StatusBadge(label: status, tone: StatusBadgeTone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final (bg, fg, border) = switch (tone) {
      StatusBadgeTone.positive => (
        colors.positiveTint,
        colors.positive,
        colors.positive.withValues(alpha: 0.28),
      ),
      StatusBadgeTone.warning => (
        colors.warningTint,
        colors.warning,
        colors.warning.withValues(alpha: 0.30),
      ),
      StatusBadgeTone.negative => (
        colors.negativeTint,
        colors.negative,
        colors.negative.withValues(alpha: 0.28),
      ),
      StatusBadgeTone.obsidianGold => (
        colors.primaryTint,
        colors.primary,
        colors.primary.withValues(alpha: 0.30),
      ),
      StatusBadgeTone.crypto => (
        colors.infoTint,
        colors.info,
        colors.info.withValues(alpha: 0.28),
      ),
      StatusBadgeTone.metal => (
        AppColors.electricViolet,
        Colors.white,
        AppColors.electricViolet,
      ),
      StatusBadgeTone.neutral => (
        colors.surfaceInput,
        colors.onSurfaceMuted,
        colors.outline,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.micro,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulseDot) ...[
            CircleAvatar(radius: 3.5, backgroundColor: colors.positive),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

enum StatusBadgeTone {
  positive,
  warning,
  negative,
  obsidianGold,
  crypto,
  metal,
  neutral,
}
