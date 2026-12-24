import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/currency_flag_picker.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/remittance/domain/remittance_validators.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Remittance Deposit 3-step wizard (PDF p. 108 under Remittance Operations).
class RemittanceDepositScreen extends ConsumerStatefulWidget {
  const RemittanceDepositScreen({super.key});

  @override
  ConsumerState<RemittanceDepositScreen> createState() =>
      _RemittanceDepositScreenState();
}

class _RemittanceDepositScreenState
    extends ConsumerState<RemittanceDepositScreen> {
  int _step = 0;
  String _currencyCode = 'USD';
  String _depositAccount = 'Aleppo HQ — USD Cashbox #01';
  String _commKind = 'Collected';
  late final TextEditingController _generalNoCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _commCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _generalNoCtrl = TextEditingController(text: 'EC2026-8849201');
    _amountCtrl = TextEditingController(text: '2500.00');
    _commCtrl = TextEditingController(text: '10.00');
    _notesCtrl = TextEditingController(
      text: 'Deposit incoming remittance directly into branch ledger',
    );
  }

  @override
  void dispose() {
    _generalNoCtrl.dispose();
    _amountCtrl.dispose();
    _commCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountCtrl.text) ?? 0;
  double get _comm => double.tryParse(_commCtrl.text) ?? 0;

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
                    title: 'Remittance Deposit',
                    subtitle: 'Credit remittance directly to account',
                    onBack: () {
                      if (_step == 1) {
                        setState(() => _step = 0);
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
                  ThreeStepWizardProgress(currentStep: _step),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_step == 0)
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _generalNoCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Remittance General No.',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          DropdownButtonFormField<String>(
                            initialValue: _depositAccount,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Deposit To Account',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Aleppo HQ — USD Cashbox #01',
                                child: Text('Aleppo HQ — USD Cashbox #01'),
                              ),
                              DropdownMenuItem(
                                value: '14101002 • Al-Noor Exchange Co.',
                                child: Text('14101002 • Al-Noor Exchange Co.'),
                              ),
                              DropdownMenuItem(
                                value: 'Damascus Vault USD',
                                child: Text('Damascus Vault USD'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _depositAccount = v);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _amountCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: AppTypography.monoMd(
                                    color: colors.onSurface,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Deposit Amount',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    final picked = await showCurrencyFlagPicker(
                                      context,
                                      selectedCode: _currencyCode,
                                    );
                                    if (picked != null) {
                                      setState(
                                        () => _currencyCode = picked.code,
                                      );
                                    }
                                  },
                                  borderRadius: AppRadii.inputRadius,
                                  child: Container(
                                    height: 56,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.surfaceInput,
                                      borderRadius: AppRadii.inputRadius,
                                      border: Border.all(color: colors.outline),
                                    ),
                                    child: Text(
                                      _currencyCode,
                                      style: textTheme.labelLarge,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Commission Kind', style: textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children: ['Unknown', 'Collected', 'We Pay'].map((
                              kind,
                            ) {
                              return ChoiceChip(
                                label: Text(kind),
                                selected: _commKind == kind,
                                onSelected: (_) =>
                                    setState(() => _commKind = kind),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _commCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Commission Amount',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _notesCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Notes',
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_step == 1)
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Confirm Deposit',
                                style: textTheme.headlineMedium,
                              ),
                              StatusBadge(
                                label: _generalNoCtrl.text,
                                tone: StatusBadgeTone.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Account: $_depositAccount',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Amount: $_currencyCode ${_amount.toStringAsFixed(2)} (Comm: ${_comm.toStringAsFixed(2)})',
                            style: AppTypography.monoMd(color: colors.primary),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () {
                              ref
                                  .read(payoutQueueProvider.notifier)
                                  .recordDepositOperation(
                                    generalNo: _generalNoCtrl.text.trim(),
                                    currencyCode: _currencyCode,
                                    amount: _amount,
                                    depositAccount: _depositAccount,
                                  );
                              ref
                                  .read(accountingEngineProvider.notifier)
                                  .postOperation(
                                    voucherPrefix: 'DEP',
                                    title:
                                        'Remit Deposit • ${_generalNoCtrl.text.trim()}',
                                    routeSubtitle: 'Credited to $_depositAccount',
                                    debitAccount: _depositAccount,
                                    creditAccount: '2110 • Incoming Remittances',
                                    currency: _currencyCode,
                                    amount: _amount,
                                    isIncoming: true,
                                    operationType: 'Receipt',
                                    feeUsd: _comm,
                                  );
                              setState(() => _step = 2);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Post Remittance Deposit'),
                          ),
                        ],
                      ),
                    )
                  else
                    AlabasterCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: colors.positiveTint,
                            child: const Icon(
                              LucideIcons.circleCheck,
                              size: 32,
                              color: AppColors.mintEmerald,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Remittance Deposited',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_generalNoCtrl.text} credited to $_depositAccount',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () => setState(() => _step = 0),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('New Deposit'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_step == 0)
              Container(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  border: Border(top: BorderSide(color: colors.outline)),
                ),
                child: FilledButton(
                  onPressed: () {
                    final err = RemittanceValidators.validateSendAmount(
                      _amount,
                      _comm,
                    );
                    if (err != null) {
                      showAlabasterToast(context, err);
                      return;
                    }
                    setState(() => _step = 1);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Continue →'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
