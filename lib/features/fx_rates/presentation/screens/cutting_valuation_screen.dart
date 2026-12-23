import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/fx_rates/data/valuation_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Cutting Valuation & FX Revaluation screen matching `cutting_valuation_fx_revaluation_alabaster`.
class CuttingValuationScreen extends ConsumerStatefulWidget {
  const CuttingValuationScreen({super.key});

  @override
  ConsumerState<CuttingValuationScreen> createState() =>
      _CuttingValuationScreenState();
}

class _CuttingValuationScreenState
    extends ConsumerState<CuttingValuationScreen> {
  String _selectedBranchKey = 'all';
  String _selectedCostCenter = 'All Cost Centers';
  String _valuationCurrency = 'SYP';
  String _search = '';
  bool _posted = false;

  Future<void> _openValuationFilterSheet() async {
    String tempBranch = _selectedBranchKey;
    String tempCostCenter = _selectedCostCenter;
    String tempCurr = _valuationCurrency;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Valuation Filters',
                          style: Theme.of(modalCtx).textTheme.headlineMedium,
                        ),
                        AlabasterCircleButton(
                          icon: LucideIcons.x,
                          onTap: () => Navigator.of(modalCtx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: tempCurr,
                      decoration: const InputDecoration(
                        labelText: 'Currency Valuation',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'SYP',
                          child: Text('🇸🇾 Syrian Pound (SYP)'),
                        ),
                        DropdownMenuItem(
                          value: 'USD',
                          child: Text('🇺🇸 US Dollar (USD)'),
                        ),
                        DropdownMenuItem(
                          value: 'TRY',
                          child: Text('🇹🇷 Turkish Lira (TRY)'),
                        ),
                        DropdownMenuItem(
                          value: 'EUR',
                          child: Text('🇪🇺 Euro (EUR)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => tempCurr = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: tempBranch,
                      decoration: const InputDecoration(labelText: 'Branches'),
                      items: kValuationScenarios.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => tempBranch = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: tempCostCenter,
                      decoration: const InputDecoration(
                        labelText: 'Cost Center',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'All Cost Centers',
                          child: Text('All Cost Centers'),
                        ),
                        DropdownMenuItem(
                          value: 'CC-01 • General Treasury',
                          child: Text('CC-01 • General Treasury'),
                        ),
                        DropdownMenuItem(
                          value: 'CC-02 • Remittance Ops',
                          child: Text('CC-02 • Remittance Ops'),
                        ),
                        DropdownMenuItem(
                          value: 'CC-03 • FX Desk',
                          child: Text('CC-03 • FX Desk'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => tempCostCenter = v);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _selectedBranchKey = tempBranch;
                          _selectedCostCenter = tempCostCenter;
                          _valuationCurrency = tempCurr;
                        });
                        Navigator.of(modalCtx).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: context.appColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Apply Valuation Filters'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final scenario = kValuationScenarios[_selectedBranchKey]!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.xs,
              ),
              child: Column(
                children: [
                  AlabasterPageHeader(
                    title: 'Cutting Valuation',
                    subtitle: 'FX Revaluation • Treasury',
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
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceCard,
                                borderRadius: AppRadii.pillRadius,
                                border: Border.all(color: colors.outline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.calendar,
                                    size: 14,
                                    color: colors.onSurfaceMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '22 Dec 2026',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: 'Base: $_valuationCurrency',
                              tone: StatusBadgeTone.obsidianGold,
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: _openValuationFilterSheet,
                          icon: const Icon(
                            LucideIcons.slidersHorizontal,
                            size: 16,
                          ),
                          label: const Text('Filter'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_posted) ...[
                    AlabasterCard(
                      backgroundColor: colors.positiveTint,
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.circleCheck,
                            color: AppColors.mintEmerald,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FX Revaluation Posted',
                                  style: textTheme.labelLarge,
                                ),
                                Text(
                                  'Adjusting voucher generated for SYP ledger',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search currency code or name...',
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

                  // Vibrant Violet Hero Card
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
                            Expanded(
                              child: Text(
                                'Total Revalued Equity',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            StatusBadge(
                              label: scenario.label,
                              tone: StatusBadgeTone.metal,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '${scenario.totalRevaluedSyp} SYP',
                            style: textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Portfolio Composition',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '100.0%',
                              style: AppTypography.monoMd(color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: AppRadii.pillRadius,
                          child: SizedBox(
                            height: 10,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: scenario.mainPercent.round(),
                                  child: Container(
                                    color: Colors.white,
                                  ),
                                ),
                                Expanded(
                                  flex: scenario.fxPercent.round(),
                                  child: Container(
                                    color: AppColors.mintTint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Main (SYP) ${scenario.mainPercent}%',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                'Foreign FX ${scenario.fxPercent}%',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.mintTint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Unrealized Profit / Loss',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            StatusBadge(
                              label: scenario.unrealizedPnl,
                              tone: scenario.isProfit
                                  ? StatusBadgeTone.positive
                                  : StatusBadgeTone.negative,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Currency Breakdown',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(
                        label: '${scenario.currencies.length} Currencies',
                        tone: StatusBadgeTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  ...scenario.currencies
                      .where((row) {
                        if (_search.isEmpty) return true;
                        final q = _search.toLowerCase();
                        return row.code.toLowerCase().contains(q) ||
                            row.name.toLowerCase().contains(q);
                      })
                      .map((row) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AlabasterCard(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            row.flagEmoji,
                                            style: const TextStyle(
                                              fontSize: 22,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  row.code,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.titleMedium,
                                                ),
                                                Text(
                                                  row.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    StatusBadge(
                                      label: row.pnlDelta,
                                      tone: row.isProfit
                                          ? StatusBadgeTone.positive
                                          : StatusBadgeTone.negative,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Divider(),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _ValMetric(
                                        'Native Bal.',
                                        row.nativeBalance,
                                      ),
                                    ),
                                    Expanded(
                                      child: _ValMetric(
                                        'Val. Rate',
                                        row.valuationRate,
                                      ),
                                    ),
                                    Expanded(
                                      child: _ValMetric(
                                        'Adj. Bal.',
                                        row.adjustedBalance,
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

            Container(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: FilledButton.icon(
                onPressed: () {
                  setState(() => _posted = true);
                  showAlabasterToast(
                    context,
                    'Cutting valuation entry posted for ${scenario.label}',
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(
                  LucideIcons.sparkles,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text('Post Cutting Valuation Entry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValMetric extends StatelessWidget {
  const _ValMetric(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.monoMd(color: context.appColors.onSurface),
        ),
      ],
    );
  }
}
