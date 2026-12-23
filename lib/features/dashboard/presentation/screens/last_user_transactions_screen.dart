import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/dashboard/data/cash_fund_model.dart';
import 'package:eurocloud/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:eurocloud/features/dashboard/presentation/widgets/recent_tx_feed.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Show Last User Transactions screen matching PDF pages 82, 97, 98.
class LastUserTransactionsScreen extends ConsumerWidget {
  const LastUserTransactionsScreen({super.key});

  static const List<RecentTxItem> _extendedHistory = [
    RecentTxItem(
      id: 'utx-1',
      title: 'Receipt Remittance',
      routeSubtitle: 'حوالة ايمن سويد إلى مروة عبد حاج حسن • 2000 USD',
      formattedAmount: r'-$2,000.00',
      timeLabel: '13 Dec • 13:19',
      isIncoming: false,
    ),
    RecentTxItem(
      id: 'utx-2',
      title: 'Receipt Remittance',
      routeSubtitle: 'حوالة ايمن سويد إلى مروة عبد حاج حسن • Syrian Pound 1000',
      formattedAmount: '-£S 1,000',
      timeLabel: '13 Dec • 13:18',
      isIncoming: false,
    ),
    RecentTxItem(
      id: 'utx-3',
      title: 'Send Remitt - Agent',
      routeSubtitle: 'حوالة إلى حسام الأحمد • 1530 USD',
      formattedAmount: r'-$1,530.00',
      timeLabel: '10 Dec • 19:34',
      isIncoming: false,
    ),
    RecentTxItem(
      id: 'utx-4',
      title: 'Send Remitt - Agent',
      routeSubtitle: 'حوالة إلى احمد سويد • 1580 USD',
      formattedAmount: r'-$1,580.00',
      timeLabel: '10 Dec • 19:33',
      isIncoming: false,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final dashboardTxs = ref.watch(dashboardProvider).transactions;
    final all = [...dashboardTxs, ..._extendedHistory];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Last User Transactions',
              subtitle: 'Recent branch & agent activity',
              onBack: () => context.pop(),
              trailing: [
                AlabasterCircleButton(
                  icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                  onTap: () => ref
                      .read(activeAccountProvider.notifier)
                      .toggleLightDark(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...all.map((tx) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  onTap: () => showTransactionDetailSheet(context, tx),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: tx.isIncoming
                              ? colors.primaryTint
                              : colors.negativeTint,
                          borderRadius: AppRadii.inputRadius,
                        ),
                        child: Icon(
                          tx.isIncoming
                              ? LucideIcons.arrowDownLeft
                              : LucideIcons.send,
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
                            Text(tx.title, style: textTheme.labelLarge),
                            Text(
                              tx.routeSubtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tx.formattedAmount,
                            style: AppTypography.monoMd(
                              color: tx.isIncoming
                                  ? colors.primary
                                  : colors.negative,
                            ),
                          ),
                          Text(tx.timeLabel, style: textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
