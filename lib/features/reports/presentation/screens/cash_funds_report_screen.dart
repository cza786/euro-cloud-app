import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Cash Funds Report screen (PDF p. 103 under Accounting Reports).
class CashFundsReportScreen extends ConsumerStatefulWidget {
  const CashFundsReportScreen({super.key});

  @override
  ConsumerState<CashFundsReportScreen> createState() =>
      _CashFundsReportScreenState();
}

class _CashFundsReportScreenState extends ConsumerState<CashFundsReportScreen> {
  String _search = '';
  ReportFilterState _filter = const ReportFilterState();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.toLowerCase();
    final vaults = ref.watch(accountingEngineProvider).vaults;

    final filtered = vaults.where((f) {
      if (_filter.currencies.isNotEmpty &&
          !_filter.currencies.contains(f.currencyCode) &&
          !f.isMetal) {
        return false;
      }
      if (q.isEmpty) return true;
      return f.currencyCode.toLowerCase().contains(q) ||
          f.cashboxName.toLowerCase().contains(q) ||
          f.label.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Cash Funds',
              subtitle: 'Vault Liquidity Report • ${_filter.valuationCurrency}',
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
                    title: 'Cash Funds Report',
                    subtitle: '${filtered.length} vaults • ${_filter.valuationCurrency}',
                    summaryRows: filtered
                        .map((f) => (f.cashboxName, f.formattedCurrent))
                        .toList(),
                    exportText: filtered
                        .map(
                          (f) =>
                              '${f.currencyCode},${f.cashboxName},${f.formattedOpening},${f.formattedInflows},${f.formattedOutflows},${f.formattedCurrent}',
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
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search cashbox or currency...',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                border: OutlineInputBorder(
                  borderRadius: AppRadii.pillRadius,
                  borderSide: BorderSide(color: colors.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadii.pillRadius,
                  borderSide: BorderSide(color: colors.outline),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...filtered.map((f) {
              final statusLabel = f.isPositive ? 'Credit' : 'Debit';
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  accentLeftColor: f.isPositive
                      ? AppColors.mintEmerald
                      : AppColors.terracottaRose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(f.flagEmoji, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.cashboxName, style: textTheme.titleMedium),
                                Text(f.currencyCode, style: textTheme.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge.fromStatus(statusLabel),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        f.formattedCurrent,
                        style: AppTypography.monoLg(color: colors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(child: _FundCol('Opening', f.formattedOpening)),
                          Expanded(child: _FundCol('Inflow', f.formattedInflows)),
                          Expanded(child: _FundCol('Outflow', f.formattedOutflows)),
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

class _FundCol extends StatelessWidget {
  const _FundCol(this.label, this.val);
  final String label;
  final String val;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          val,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.monoMd(color: context.appColors.onSurface),
        ),
      ],
    );
  }
}
