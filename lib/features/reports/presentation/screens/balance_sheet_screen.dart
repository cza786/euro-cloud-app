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

/// General Balance Sheet matching `general_balance_sheet_alabaster`.
class BalanceSheetScreen extends ConsumerStatefulWidget {
  const BalanceSheetScreen({super.key});

  @override
  ConsumerState<BalanceSheetScreen> createState() => _BalanceSheetScreenState();
}

class _BalanceSheetScreenState extends ConsumerState<BalanceSheetScreen> {
  String _period = 'This Month';
  bool _assetsOpen = true;
  bool _liabOpen = true;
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
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalAssets = ref.watch(accountingEngineProvider).totalAssetsUsd;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Balance Sheet',
              subtitle: 'Assets vs. Liabilities & Equity',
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
                    title: 'Balance Sheet Export',
                    subtitle: '$_period • ${_filter.valuationCurrency}',
                    summaryRows: [
                      ('Total Assets (Live)', _formatUsd(totalAssets)),
                      ('Liabilities', r'$228,900.00'),
                      ('Equity & Reserves', r'$255,300.00'),
                    ],
                    exportText:
                        'Balance Sheet ($_period) | Total Assets: ${_formatUsd(totalAssets)} | Liabilities: 228900.00 | Equity: 255300.00',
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

            // KPI Hero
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Assets',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _formatUsd(totalAssets),
                            style: textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const StatusBadge(
                    label: 'Balanced ✓',
                    tone: StatusBadgeTone.positive,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            _BalanceGroupCard(
              title: 'Assets',
              total: r'$484,200',
              accent: AppColors.mintEmerald,
              isOpen: _assetsOpen,
              onToggle: () => setState(() => _assetsOpen = !_assetsOpen),
              rows: const [
                ('1010 • Cash & Vaults', r'$375,200'),
                ('1410 • Debtors & Receivables', r'$109,000'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _BalanceGroupCard(
              title: 'Liabilities & Equity',
              total: r'$484,200',
              accent: context.appColors.primary,
              isOpen: _liabOpen,
              onToggle: () => setState(() => _liabOpen = !_liabOpen),
              rows: const [
                ('2000 • Current Liabilities', r'$228,900'),
                ('3000 • Capital & Retained', r'$255,300'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceGroupCard extends StatelessWidget {
  const _BalanceGroupCard({
    required this.title,
    required this.total,
    required this.accent,
    required this.isOpen,
    required this.onToggle,
    required this.rows,
  });

  final String title;
  final String total;
  final Color accent;
  final bool isOpen;
  final VoidCallback onToggle;
  final List<(String name, String amount)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AlabasterCard(
      accentLeftColor: accent,
      onTap: onToggle,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: textTheme.titleMedium)),
              Text(total, style: AppTypography.monoMd(color: colors.onSurface)),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('Opening \$420,000', style: textTheme.bodySmall),
              Text('Movement +\$64,200', style: textTheme.bodySmall),
              Text('Ending \$484,200', style: textTheme.bodySmall),
            ],
          ),
          if (isOpen) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            ...rows.map((r) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        r.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      r.$2,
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
