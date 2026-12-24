import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/remittance/data/kyc_model.dart';
import 'package:eurocloud/features/remittance/domain/remittance_validators.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:eurocloud/features/remittance/presentation/widgets/kyc_id_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 3-Step Payout Wizard matching `remittance_payout_wizard_alabaster`.
class PayoutWizardScreen extends ConsumerStatefulWidget {
  const PayoutWizardScreen({super.key, this.generalNo = 'EC2026-8849201'});

  final String generalNo;

  @override
  ConsumerState<PayoutWizardScreen> createState() => _PayoutWizardScreenState();
}

class _PayoutWizardScreenState extends ConsumerState<PayoutWizardScreen> {
  int _wizardStep = 0; // 0=Details, 1=Preview, 2=Completed
  int _subTab = 0; // 0=Summary, 1=KYC, 2=Disburse
  KycDetails _kyc = const KycDetails();
  String _method = 'In Cash';
  String _vault = 'صندوق محلي — Local Cashbox';
  late final TextEditingController _amountCtrl;
  double _payoutAmount = 1500.0;

  @override
  void initState() {
    super.initState();
    final queue = ref.read(payoutQueueProvider).payoutQueue;
    final match = queue.where((e) => e.generalNo == widget.generalNo).firstOrNull;
    final initialAmt = (match != null && match.remainingAmount > 0)
        ? match.remainingAmount
        : 1500.0;
    _payoutAmount = initialAmt;
    _amountCtrl = TextEditingController(text: initialAmt.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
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
                AppSpacing.sm,
              ),
              child: Column(
                children: [
                  AlabasterPageHeader(
                    title: 'Payout Wizard',
                    subtitle: widget.generalNo,
                    onBack: () {
                      if (_wizardStep == 1) {
                        setState(() => _wizardStep = 0);
                      } else {
                        context.pop();
                      }
                    },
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
                  ThreeStepWizardProgress(currentStep: _wizardStep),
                  if (_wizardStep == 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SlidingPillTabs(
                      tabs: const ['Summary', 'KYC', 'Disburse'],
                      selectedIndex: _subTab,
                      onChanged: (i) => setState(() => _subTab = i),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_wizardStep == 0)
                    _buildDetailsTab(context)
                  else if (_wizardStep == 1)
                    _buildPreview(context)
                  else
                    _buildCompleted(context),
                ],
              ),
            ),
            if (_wizardStep == 0)
              Container(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  border: Border(top: BorderSide(color: colors.outline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Payout Total', style: textTheme.bodySmall),
                          Text(
                            '\$${_payoutAmount.toStringAsFixed(2)}',
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (_subTab < 2) {
                          setState(() => _subTab++);
                        } else {
                          final queue = ref.read(payoutQueueProvider).payoutQueue;
                          final match = queue
                              .where((e) => e.generalNo == widget.generalNo)
                              .firstOrNull;
                          final remaining = (match != null && match.remainingAmount > 0)
                              ? match.remainingAmount
                              : 1500.0;
                          final err =
                              RemittanceValidators.validatePartialPayout(
                                payoutAmount: _payoutAmount,
                                remainingAmount: remaining,
                              );
                          if (err != null) {
                            showAlabasterToast(context, err);
                            return;
                          }
                          setState(() => _wizardStep = 1);
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(148, 48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Continue →'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    switch (_subTab) {
      case 0: // Summary
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.royalViolet,
                    AppColors.electricViolet,
                    AppColors.softLilac,
                  ],
                ),
                borderRadius: AppRadii.cardRadius,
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
                          'Remaining Amount',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const StatusBadge(
                        label: 'Partial Ready',
                        tone: StatusBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    r'$1,500.00',
                    style: textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _MiniWhiteStat('General No.', widget.generalNo),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Expanded(
                        child: _MiniWhiteStat('Date', 'Dec 21, 2026'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _MiniWhiteStat('Total Paid', r'$1,000.00'),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(child: _MiniWhiteStat('Status', 'Approved')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Participants', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Sender: Khaled Omar Al-Halabi',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Beneficiary: ${_kyc.beneficiaryName}',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );

      case 1: // KYC
        return KycIdForm(
          kyc: _kyc,
          onChanged: (next) => setState(() => _kyc = next),
        );

      default: // Disburse
        return AlabasterCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recipient Currency', style: textTheme.labelLarge),
                  const StatusBadge(
                    label: 'USD',
                    tone: StatusBadgeTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Disbursement Method', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: ['In Cash', 'Check', 'ATM Deposit'].map((m) {
                  return ChoiceChip(
                    label: Text(m),
                    selected: _method == m,
                    onSelected: (_) => setState(() => _method = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _vault,
                decoration: const InputDecoration(labelText: 'Vault / Cashbox'),
                items: const [
                  DropdownMenuItem(
                    value: 'صندوق محلي — Local Cashbox',
                    child: Text('صندوق محلي — Local Cashbox'),
                  ),
                  DropdownMenuItem(
                    value: 'خزينة كندا — Canada Treasury',
                    child: Text('خزينة كندا — Canada Treasury'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _vault = v);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Exchange Rate: 1 USD = 1.00 USD',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Payout Amount (Partial Supported)',
                ),
                onChanged: (v) =>
                    setState(() => _payoutAmount = double.tryParse(v) ?? 0),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildPreview(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlabasterCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Confirm Disbursement', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Payment', style: textTheme.bodyMedium),
              Text(
                '\$${_payoutAmount.toStringAsFixed(2)}',
                style: AppTypography.monoMd(color: context.appColors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grand Total', style: textTheme.titleMedium),
              Text(
                '\$${_payoutAmount.toStringAsFixed(2)}',
                style: AppTypography.monoLg(color: context.appColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () {
              final queue = ref.read(payoutQueueProvider).payoutQueue;
              final match = queue
                  .where((e) => e.generalNo == widget.generalNo)
                  .firstOrNull;
              final curr = match?.currencyCode ?? 'USD';
              ref
                  .read(payoutQueueProvider.notifier)
                  .disburseItem(widget.generalNo);
              ref
                  .read(accountingEngineProvider.notifier)
                  .postOperation(
                    voucherPrefix: 'PAY',
                    title: 'Payout • ${match?.beneficiary ?? widget.generalNo}',
                    routeSubtitle: '${widget.generalNo} • $_method',
                    debitAccount: '2110 • Pending Remittances',
                    creditAccount: '1010 • $_vault',
                    currency: curr,
                    amount: _payoutAmount,
                    isIncoming: false,
                    operationType: 'Payment',
                  );
              setState(() => _wizardStep = 2);
            },
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Disburse Cash'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleted(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlabasterCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: context.appColors.positiveTint,
            child: const Icon(
              LucideIcons.circleCheck,
              size: 32,
              color: AppColors.mintEmerald,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Cash Disbursed', style: textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${widget.generalNo} • \$${_payoutAmount.toStringAsFixed(2)}',
            style: AppTypography.monoMd(
              color: context.appColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => setState(() {
              _wizardStep = 0;
              _subTab = 0;
            }),
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _MiniWhiteStat extends StatelessWidget {
  const _MiniWhiteStat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: Colors.white60),
        ),
        Text(value, style: textTheme.labelLarge?.copyWith(color: Colors.white)),
      ],
    );
  }
}
