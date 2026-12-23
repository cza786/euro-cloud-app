import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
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

  static const _funds = [
    (
      '🇺🇸',
      'USD',
      'Aleppo Cashbox USD',
      r'$420,100.00',
      r'+$84,500.00',
      r'-$21,689.55',
      r'$482,910.45',
      'Credit',
    ),
    (
      '🇸🇾',
      'SYP',
      'SYP Local Reserve',
      '£S 162,000,000',
      '+£S 34,200,000',
      '-£S 11,880,000',
      '£S 184,320,000',
      'Credit',
    ),
    (
      '🇹🇷',
      'TRY',
      'Istanbul Desk TRY',
      '₺1,920,000.00',
      '+₺145,200.00',
      '-₺220,000.00',
      '₺1,845,200.00',
      'Debit',
    ),
    (
      '🇪🇺',
      'EUR',
      'EUR Settlement Vault',
      '€285,000.00',
      '+€41,490.80',
      '-€16,000.00',
      '€310,490.80',
      'Credit',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.toLowerCase();

    final filtered = _funds.where((f) {
      if (q.isEmpty) return true;
      return f.$2.toLowerCase().contains(q) || f.$3.toLowerCase().contains(q);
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
                  onTap: () => showAlabasterToast(
                    context,
                    'Cash Funds PDF / Excel ready',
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
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  accentLeftColor: f.$8 == 'Credit'
                      ? AppColors.mintEmerald
                      : AppColors.terracottaRose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(f.$1, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.$3, style: textTheme.titleMedium),
                                Text(f.$2, style: textTheme.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge.fromStatus(f.$8),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        f.$7,
                        style: AppTypography.monoLg(color: colors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(child: _FundCol('Opening', f.$4)),
                          Expanded(child: _FundCol('Inflow', f.$5)),
                          Expanded(child: _FundCol('Outflow', f.$6)),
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
