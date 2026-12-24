import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Journal Report feed matching `journal_report_alabaster`.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  String _period = 'This Month';
  ReportFilterState _filter = const ReportFilterState();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final records = ref.watch(accountingEngineProvider).journalRecords;
    final filtered = records.where((r) {
      if (_filter.currencies.isNotEmpty &&
          !_filter.currencies.contains(r.currency)) {
        return false;
      }
      if (_filter.branches.isNotEmpty &&
          !_filter.branches.contains(r.branch)) {
        return false;
      }
      if (_filter.operations.isNotEmpty &&
          !_filter.operations.contains(r.operationType)) {
        return false;
      }
      if (_period == 'Today' && r.dateIso != '2026-12-24' && r.dateIso != '2026-12-22') {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Journal',
              subtitle: 'General Ledger Feed • ${_filter.valuationCurrency}',
              onBack: () => context.pop(),
              trailing: [
                AlabasterCircleButton(
                  icon: LucideIcons.slidersHorizontal,
                  onTap: () async {
                    final next = await showReportFilterSheet(
                      context,
                      initial: _filter,
                    );
                    if (next != null) setState(() => _filter = next);
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: LucideIcons.download,
                  dark: true,
                  onTap: () => showExportPreviewSheet(
                    context,
                    title: 'General Journal Export',
                    subtitle: '${filtered.length} entries • $_period',
                    summaryRows: filtered
                        .take(5)
                        .map(
                          (r) => (r.entry.voucherNo, r.entry.formattedAmount),
                        )
                        .toList(),
                    exportText: filtered
                        .map(
                          (r) =>
                              '${r.entry.voucherNo},${r.entry.date},${r.entry.debitAccount},${r.entry.creditAccount},${r.entry.formattedAmount},${r.entry.status}',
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
              selectedPeriod: _period,
              onSelected: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: AppSpacing.md),
            ...filtered.map((rec) {
              final entry = rec.entry;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: StatusBadge(
                                    label: entry.voucherNo,
                                    tone: StatusBadgeTone.neutral,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    entry.date,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          StatusBadge.fromStatus(entry.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DR ${entry.debitAccount}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium,
                                ),
                                Text(
                                  'CR ${entry.creditAccount}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            entry.formattedAmount,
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
