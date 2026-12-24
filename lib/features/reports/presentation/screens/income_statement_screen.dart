import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/tabular_amount_text.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/reports/data/income_statement_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Income Statement (P&L) matching `income_statement_p_l_alabaster`.
class IncomeStatementScreen extends ConsumerStatefulWidget {
  const IncomeStatementScreen({super.key});

  @override
  ConsumerState<IncomeStatementScreen> createState() =>
      _IncomeStatementScreenState();
}

class _IncomeStatementScreenState extends ConsumerState<IncomeStatementScreen> {
  String _period = 'This Month';
  String _search = '';
  bool _revOpen = true;
  bool _expOpen = true;
  ReportFilterState _filter = const ReportFilterState();

  String _formatUsd(double val) {
    final fixed = val.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '\$$intPart.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final scale = kPnlPeriodScales[_period] ?? 1.0;
    final q = _search.toLowerCase();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final revs = kMockRevenues
        .where(
          (l) =>
              q.isEmpty ||
              l.code.contains(q) ||
              l.title.toLowerCase().contains(q),
        )
        .toList();
    final exps = kMockExpenses
        .where(
          (l) =>
              q.isEmpty ||
              l.code.contains(q) ||
              l.title.toLowerCase().contains(q),
        )
        .toList();

    final revenueDelta = ref.watch(accountingEngineProvider).revenueDeltaUsd;
    final totalRev =
        revs.fold<double>(0, (s, e) => s + e.baseAmount * scale) + revenueDelta;
    final totalExp = exps.fold<double>(0, (s, e) => s + e.baseAmount * scale);
    final netIncome = totalRev - totalExp;
    final margin = totalRev == 0 ? 0.0 : (netIncome / totalRev) * 100;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Income Statement',
              subtitle:
                  'Profit & Loss • ${_filter.valuationCurrency} Valuation',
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

            // Search & Filter Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search account code or title...',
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
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: LucideIcons.slidersHorizontal,
                  tooltip: 'Filter Report',
                  onTap: () async {
                    final next = await showReportFilterSheet(
                      context,
                      initial: _filter,
                    );
                    if (next != null) {
                      setState(() => _filter = next);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            TimePeriodPills(
              periods: kPnlPeriodScales.keys.toList(),
              selectedPeriod: _period,
              onSelected: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: AppSpacing.md),

            // KPI Hero Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardRadius,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.royalViolet,
                    AppColors.electricViolet,
                    AppColors.softLilac,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricViolet.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Net Income',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      StatusBadge(
                        label:
                            '${margin >= 0 ? '+' : ''}${margin.toStringAsFixed(1)}%',
                        tone: StatusBadgeTone.positive,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TabularAmountText(
                    _formatUsd(netIncome),
                    style: textTheme.displayLarge,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: AppRadii.inputRadius,
                            border: Border.all(
                              color: AppColors.mintEmerald.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Revenues',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                _formatUsd(totalRev),
                                style: AppTypography.monoMd(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: AppRadii.inputRadius,
                            border: Border.all(
                              color: AppColors.terracottaRose.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Expenses',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                _formatUsd(totalExp),
                                style: AppTypography.monoMd(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Revenues Accordion
            _PnlAccordionCard(
              title: 'Revenues',
              countLabel: '${revs.length} Accounts',
              totalLabel: _formatUsd(totalRev),
              accentColor: AppColors.mintEmerald,
              isOpen: _revOpen,
              onToggle: () => setState(() => _revOpen = !_revOpen),
              rows: revs
                  .map(
                    (l) => (l.code, l.title, _formatUsd(l.baseAmount * scale)),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // Expenses Accordion
            _PnlAccordionCard(
              title: 'Expenses',
              countLabel: '${exps.length} Accounts',
              totalLabel: _formatUsd(totalExp),
              accentColor: AppColors.terracottaRose,
              isOpen: _expOpen,
              onToggle: () => setState(() => _expOpen = !_expOpen),
              rows: exps
                  .map(
                    (l) => (l.code, l.title, _formatUsd(l.baseAmount * scale)),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PnlAccordionCard extends StatelessWidget {
  const _PnlAccordionCard({
    required this.title,
    required this.countLabel,
    required this.totalLabel,
    required this.accentColor,
    required this.isOpen,
    required this.onToggle,
    required this.rows,
  });

  final String title;
  final String countLabel;
  final String totalLabel;
  final Color accentColor;
  final bool isOpen;
  final VoidCallback onToggle;
  final List<(String code, String title, String amount)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AlabasterCard(
      accentLeftColor: accentColor,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleMedium),
                      Text(countLabel, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                Text(
                  totalLabel,
                  style: AppTypography.monoMd(color: colors.onSurface),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 18,
                  color: colors.onSurfaceMuted,
                ),
              ],
            ),
          ),
          if (isOpen) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            ...rows.map((row) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceInput,
                        borderRadius: AppRadii.smRadius,
                      ),
                      child: Text(
                        row.$1,
                        style: AppTypography.monoMd(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        row.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      row.$3,
                      style: AppTypography.monoMd(color: colors.onSurface),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
