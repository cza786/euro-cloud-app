import 'package:eurocloud/core/security/mfa_verification_sheet.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/time_period_pills.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Remittance Operations Monitor (All / Incoming / Outgoing / Deposit / Approval).
class OperationsMonitorScreen extends ConsumerStatefulWidget {
  const OperationsMonitorScreen({super.key, this.initialMode = 'All'});

  final String initialMode;

  @override
  ConsumerState<OperationsMonitorScreen> createState() =>
      _OperationsMonitorScreenState();
}

class _OperationsMonitorScreenState
    extends ConsumerState<OperationsMonitorScreen> {
  static const _modes = ['All', 'Incoming', 'Outgoing', 'Deposit', 'Approval'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref
            .read(payoutQueueProvider.notifier)
            .setMonitorMode(widget.initialMode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(payoutQueueProvider);
    final notifier = ref.read(payoutQueueProvider.notifier);
    final items = state.filteredMonitor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = switch (state.monitorMode) {
      'Incoming' => 'Incoming Remittances',
      'Outgoing' => 'Outgoing Remittances',
      'Approval' => 'Remittance Approval',
      _ => 'Operations Monitor',
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: title,
              subtitle: 'Live ledger & compliance queue',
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

            // 5 Operation Mode Tabs
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _modes.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final mode = _modes[index];
                  final active = state.monitorMode == mode;
                  return InkWell(
                    onTap: () => notifier.setMonitorMode(mode),
                    borderRadius: AppRadii.pillRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? colors.primary
                            : colors.surfaceInput,
                        borderRadius: AppRadii.pillRadius,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        mode,
                        style: textTheme.labelSmall?.copyWith(
                          color: active ? Colors.white : colors.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // 8 Time-Period Pills
            TimePeriodPills(
              periods: TimePeriodPills.monitorPeriods,
              selectedPeriod: state.monitorPeriod,
              onSelected: notifier.setMonitorPeriod,
            ),
            const SizedBox(height: AppSpacing.sm),

            TextField(
              onChanged: notifier.setMonitorSearch,
              decoration: InputDecoration(
                hintText: 'Search General No., sender, or center',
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

            ...items.map((item) {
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
                              item.generalNo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoMd(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          StatusBadge.fromStatus(item.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.formattedAmount,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          StatusBadge(
                            label: item.mode,
                            tone: StatusBadgeTone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(item.corridor, style: textTheme.bodyMedium),
                      Text(item.timestamp, style: textTheme.bodySmall),
                      if (item.flagWarning != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: colors.warningTint,
                            borderRadius: AppRadii.inputRadius,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.triangleAlert,
                                size: 16,
                                color: AppColors.warmAmber,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  item.flagWarning!,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  notifier.rejectMonitorItem(item.generalNo);
                                  showAlabasterToast(
                                    context,
                                    'Rejected ${item.generalNo}',
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.negativeTint,
                                  foregroundColor: colors.negative,
                                ),
                                child: const Text('Reject'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  final mfaRequired = ref
                                      .read(activeAccountProvider)
                                      .mfaEnabled;
                                  if (mfaRequired) {
                                    final ok = await showMfaVerificationSheet(
                                      context,
                                      actionTitle:
                                          'Authorize ${item.generalNo}',
                                      subtitle:
                                          'Confirm 2FA before releasing ${item.formattedAmount}.',
                                    );
                                    if (!ok || !context.mounted) return;
                                  }
                                  notifier.approveMonitorItem(item.generalNo);
                                  showAlabasterToast(
                                    context,
                                    'Approved ${item.generalNo}',
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Approve'),
                              ),
                            ),
                          ],
                        ),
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
