import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/agents/data/agent_tx_model.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Agent Transactions timeline screen matching `agent_transactions_alabaster`.
class AgentTransactionsScreen extends ConsumerStatefulWidget {
  const AgentTransactionsScreen({super.key});

  @override
  ConsumerState<AgentTransactionsScreen> createState() =>
      _AgentTransactionsScreenState();
}

class _AgentTransactionsScreenState
    extends ConsumerState<AgentTransactionsScreen> {
  String _selectedPeriod = 'This Month';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Agent Transactions',
              subtitle: 'Correspondent Feed • USD',
              onBack: () => context.pop(),
              trailing: [
                AlabasterCircleButton(
                  icon: LucideIcons.slidersHorizontal,
                  tooltip: 'Filter Agents',
                  onTap: () =>
                      showAlabasterToast(context, 'Filter: All Agents • USD'),
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: LucideIcons.download,
                  dark: true,
                  tooltip: 'Export PDF/Excel',
                  onTap: () => showExportPreviewSheet(
                    context,
                    title: 'Agent Transactions Export',
                    subtitle: '$_selectedPeriod • USD Settlement',
                    summaryRows: kMockAgentTransactions
                        .take(5)
                        .map((tx) => (tx.agentName, tx.formattedAmount))
                        .toList(),
                    exportText: kMockAgentTransactions
                        .map(
                          (tx) =>
                              '${tx.id},${tx.date},${tx.agentName},${tx.route},${tx.formattedAmount},${tx.status}',
                        )
                        .join('\n'),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                  onTap: () => ref
                      .read(activeAccountProvider.notifier)
                      .toggleLightDark(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TimePeriodPills(
              periods: TimePeriodPills.standardPeriods,
              selectedPeriod: _selectedPeriod,
              onSelected: (p) => setState(() => _selectedPeriod = p),
            ),
            const SizedBox(height: AppSpacing.md),
            ...kMockAgentTransactions.map((tx) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${tx.id} • ${tx.date}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoMd(
                                color: colors.onSurfaceMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          StatusBadge.fromStatus(tx.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx.agentName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  tx.route,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            tx.formattedAmount,
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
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
