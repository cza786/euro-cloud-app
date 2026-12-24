import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/reports/data/ledger_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Trial Balance tree screen matching `trial_balance_alabaster` & `advanced_report_filter_sheet_alabaster`.
class TrialBalanceScreen extends ConsumerStatefulWidget {
  const TrialBalanceScreen({super.key});

  @override
  ConsumerState<TrialBalanceScreen> createState() => _TrialBalanceScreenState();
}

class _TrialBalanceScreenState extends ConsumerState<TrialBalanceScreen> {
  String _period = 'This Month';
  ReportFilterState _filter = const ReportFilterState();
  final Set<String> _expandedCodes = {'1000'};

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
              title: 'Trial Balance',
              subtitle: 'Account Tree • ${_filter.valuationCurrency} Valuation',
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
                    title: 'Trial Balance Export',
                    subtitle: '$_period • ${_filter.valuationCurrency}',
                    summaryRows: kMockTrialBalanceGroups
                        .map((g) => ('${g.code} ${g.title}', g.ending))
                        .toList(),
                    exportText: kMockTrialBalanceGroups
                        .map(
                          (g) =>
                              '${g.code},${g.title},${g.opening},${g.movement},${g.ending}',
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
            const SizedBox(height: AppSpacing.sm),
            AlabasterCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Active Scope', style: textTheme.labelSmall),
                        Text(
                          _filter.summaryScope,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final next = await showReportFilterSheet(
                        context,
                        initial: _filter,
                      );
                      if (next != null) setState(() => _filter = next);
                    },
                    child: const Text('Filter'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TimePeriodPills(
              periods: TimePeriodPills.standardPeriods,
              selectedPeriod: _period,
              onSelected: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: AppSpacing.md),

            ...kMockTrialBalanceGroups.map((group) {
              final expanded = _expandedCodes.contains(group.code);
              final accent = switch (group.tone) {
                'rose' => AppColors.terracottaRose,
                'gold' => AppColors.electricViolet,
                _ => AppColors.mintEmerald,
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  accentLeftColor: accent,
                  onTap: () => setState(() {
                    if (expanded) {
                      _expandedCodes.remove(group.code);
                    } else {
                      _expandedCodes.add(group.code);
                    }
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${group.code} • ${group.title}',
                              style: textTheme.titleMedium,
                            ),
                          ),
                          Icon(
                            expanded
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _ThreeColMetrics(
                        opening: group.opening,
                        movement: group.movement,
                        ending: group.ending,
                        bold: true,
                      ),
                      if (expanded) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const Divider(),
                        ...group.children.map((child) {
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${child.code} • ${child.name}',
                                  style: textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                _ThreeColMetrics(
                                  opening: child.opening,
                                  movement: child.movement,
                                  ending: child.ending,
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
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

class _ThreeColMetrics extends StatelessWidget {
  const _ThreeColMetrics({
    required this.opening,
    required this.movement,
    required this.ending,
    this.bold = false,
  });

  final String opening;
  final String movement;
  final String ending;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Opening', style: textTheme.bodySmall),
              Text(
                opening,
                style: AppTypography.monoMd(
                  color: bold ? colors.onSurface : colors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Movement', style: textTheme.bodySmall),
              Text(
                movement,
                style: AppTypography.monoMd(color: colors.primary),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Ending', style: textTheme.bodySmall),
              Text(
                ending,
                style: AppTypography.monoMd(color: colors.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
