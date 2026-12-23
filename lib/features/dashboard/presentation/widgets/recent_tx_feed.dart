import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/motion_widgets.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/dashboard/data/cash_fund_model.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a transaction detail bottom sheet.
Future<void> showTransactionDetailSheet(BuildContext context, RecentTxItem tx) {
  final colors = context.appColors;
  final textTheme = Theme.of(context).textTheme;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tx.formattedAmount,
                    style: AppTypography.monoLg(
                      color: tx.isIncoming ? colors.positive : colors.negative,
                    ),
                  ),
                  StatusBadge(
                    label: tx.isIncoming ? 'Incoming' : 'Outgoing',
                    tone: tx.isIncoming
                        ? StatusBadgeTone.positive
                        : StatusBadgeTone.negative,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(tx.title, style: textTheme.headlineMedium),
              Text(tx.timeLabel, style: textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceInput,
                  borderRadius: AppRadii.inputRadius,
                ),
                child: Text(tx.routeSubtitle, style: textTheme.bodyMedium),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  context.push('/reports/journal');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Open in Journal'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Recent Transactions feed matching the reference crisp white cards & soft circular icons.
class RecentTxFeed extends StatelessWidget {
  const RecentTxFeed({
    required this.transactions,
    required this.onSeeAll,
    super.key,
  });

  final List<RecentTxItem> transactions;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return AlabasterCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.recentTransactions,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: onSeeAll,
                borderRadius: AppRadii.pillRadius,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.surfaceInput,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.maximize2,
                    size: 15,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ...List.generate(transactions.length, (i) {
            final tx = transactions[i];
            return StaggeredEntrance(
              index: i,
              offsetY: 10,
              child: Column(
                children: [
                  if (i > 0) const Divider(),
                  InkWell(
                    onTap: () => showTransactionDetailSheet(context, tx),
                    borderRadius: AppRadii.smRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: tx.isIncoming
                                  ? colors.primaryTint
                                  : colors.negativeTint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              tx.isIncoming
                                  ? LucideIcons.arrowDownLeft
                                  : LucideIcons.arrowUpRight,
                              size: 18,
                              color: tx.isIncoming
                                  ? colors.primary
                                  : colors.negative,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelLarge,
                                ),
                                Text(
                                  tx.routeSubtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                tx.formattedAmount,
                                style: AppTypography.monoMd(
                                  color: tx.isIncoming
                                      ? colors.positive
                                      : colors.onSurface,
                                ),
                              ),
                              Text(tx.timeLabel, style: textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
