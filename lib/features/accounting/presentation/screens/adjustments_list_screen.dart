import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Adjustments List screen (PDF pp. 11–12) leading to the 3-step FX Adjustment Wizard.
class AdjustmentsListScreen extends ConsumerStatefulWidget {
  const AdjustmentsListScreen({super.key});

  @override
  ConsumerState<AdjustmentsListScreen> createState() =>
      _AdjustmentsListScreenState();
}

class _AdjustmentsListScreenState extends ConsumerState<AdjustmentsListScreen> {
  String _search = '';
  String _period = 'Today';
  ReportFilterState _filter = const ReportFilterState();

  static const _adjustments = [
    (
      'FX-2026-0231',
      'Buy',
      'Aleppo HQ — USD Vault → Istanbul Desk — TRY',
      r'$5,000.00 → ₺172,250.00',
      'Posted',
      '22 Dec • 14:20',
    ),
    (
      'FX-2026-0225',
      'Sale',
      'Damascus Vault — EUR → Aleppo Cashbox — USD',
      r'€10,000.00 → $10,850.00',
      'Posted',
      '21 Dec • 11:05',
    ),
    (
      'FX-2026-0219',
      'Deposit',
      'Gaziantep Desk — TRY → Main Treasury',
      '₺210,000.00',
      'Pending',
      '20 Dec • 16:40',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.toLowerCase();

    final filtered = _adjustments.where((a) {
      if (q.isEmpty) return true;
      return a.$1.toLowerCase().contains(q) ||
          a.$2.toLowerCase().contains(q) ||
          a.$3.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Adjustment',
              subtitle: 'FX conversions & treasury swaps',
              onBack: () => context.pop(),
              trailing: [
                AlabasterCircleButton(
                  icon: LucideIcons.slidersHorizontal,
                  tooltip: 'Filter Adjustments',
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
                  icon: LucideIcons.plus,
                  dark: true,
                  tooltip: 'New Adjustment',
                  onTap: () => context.push('/accounting/fx-adjustment'),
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
                hintText: 'Search voucher no., account, or mode...',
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
            const SizedBox(height: AppSpacing.sm),
            TimePeriodPills(
              periods: TimePeriodPills.standardPeriods,
              selectedPeriod: _period,
              onSelected: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: AppSpacing.md),
            ...filtered.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  onTap: () => context.push('/accounting/fx-adjustment'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                StatusBadge(
                                  label: item.$1,
                                  tone: StatusBadgeTone.neutral,
                                ),
                                StatusBadge(
                                  label: item.$2,
                                  tone: StatusBadgeTone.obsidianGold,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          StatusBadge.fromStatus(item.$5),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.$3, style: textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.$4,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoMd(
                                color: colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(item.$6, style: textTheme.bodySmall),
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
