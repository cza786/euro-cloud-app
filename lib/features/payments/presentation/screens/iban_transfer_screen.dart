import 'package:eurocloud/core/security/mfa_verification_sheet.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/payments/domain/iban_validator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 3-Step IBAN & Bank Transfer Wizard.
class IbanTransferScreen extends ConsumerStatefulWidget {
  const IbanTransferScreen({super.key});

  @override
  ConsumerState<IbanTransferScreen> createState() => _IbanTransferScreenState();
}

class _IbanTransferScreenState extends ConsumerState<IbanTransferScreen> {
  int _step = 0;
  String _rail = 'SWIFT Wire';
  String _currency = 'EUR';
  String _sourceVault = 'EUR Settlement Vault';
  String? _postedRef;

  late final TextEditingController _beneficiaryCtrl;
  late final TextEditingController _ibanCtrl;
  late final TextEditingController _bicCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _refCtrl;

  static const _ibanPresets = [
    ('🇩🇪 DE EuroBank', 'DE89 3704 0044 0532 0130 00', 'COBADEFFXXX', 'EUR'),
    ('🇹🇷 TR Ziraat', 'TR33 0006 1005 1978 6457 8413 26', 'TCZBTR2AXXX', 'TRY'),
    ('🇬🇧 GB Clearing', 'GB29 NWBK 6016 1331 9268 19', 'NWBKGB2LXXX', 'USD'),
  ];

  @override
  void initState() {
    super.initState();
    _beneficiaryCtrl = TextEditingController(text: 'Rheinland Trading GmbH');
    _ibanCtrl = TextEditingController(text: 'DE89 3704 0044 0532 0130 00');
    _bicCtrl = TextEditingController(text: 'COBADEFFXXX');
    _amountCtrl = TextEditingController(text: '1250.00');
    _feeCtrl = TextEditingController(text: '12.50');
    _refCtrl = TextEditingController(text: 'INV-2026-EUROCLOUD-09');
  }

  @override
  void dispose() {
    _beneficiaryCtrl.dispose();
    _ibanCtrl.dispose();
    _bicCtrl.dispose();
    _amountCtrl.dispose();
    _feeCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountCtrl.text) ?? 0;
  double get _fee => double.tryParse(_feeCtrl.text) ?? 0;
  double get _total => _amount + _fee;

  void _continueToReview() {
    final ibanErr = IbanValidator.validate(_ibanCtrl.text);
    if (ibanErr != null) {
      showAlabasterToast(context, ibanErr);
      return;
    }
    if (_beneficiaryCtrl.text.trim().isEmpty) {
      showAlabasterToast(context, 'Enter beneficiary account holder name');
      return;
    }
    if (_amount <= 0) {
      showAlabasterToast(context, 'Enter a transfer amount greater than 0');
      return;
    }
    setState(() => _step = 1);
  }

  Future<void> _submitTransfer() async {
    final mfaRequired = ref.read(activeAccountProvider).mfaEnabled;
    if (mfaRequired) {
      final ok = await showMfaVerificationSheet(
        context,
        actionTitle: 'Authorize IBAN Wire',
        subtitle:
            'Confirm 2FA before dispatching $_currency ${_total.toStringAsFixed(2)} to ${IbanValidator.formatGrouped(_ibanCtrl.text)}.',
      );
      if (!ok || !mounted) return;
    }

    final voucherNo = ref
        .read(accountingEngineProvider.notifier)
        .postOperation(
          voucherPrefix: 'IBAN',
          title: 'IBAN Wire • ${_beneficiaryCtrl.text.trim()}',
          routeSubtitle:
              '$_rail • ${IbanValidator.normalize(_ibanCtrl.text)}',
          debitAccount: '2040 • Bank Clearing Payable',
          creditAccount: '1010 • $_sourceVault',
          currency: _currency,
          amount: _total,
          isIncoming: false,
          operationType: 'Payment',
          feeUsd: _fee,
        );

    setState(() {
      _postedRef = voucherNo;
      _step = 2;
    });
    if (mounted) {
      showAlabasterToast(context, 'IBAN transfer queued ($voucherNo)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ibanError = IbanValidator.validate(_ibanCtrl.text);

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
                    title: 'IBAN & Bank Transfer',
                    subtitle: '$_rail • Cross-border wire',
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
                  if (_step == 0) ...[
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Transfer Rail', style: textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children:
                                ['SWIFT Wire', 'SEPA Instant', 'TR FAST'].map((
                                  r,
                                ) {
                                  return ChoiceChip(
                                    label: Text(r),
                                    selected: _rail == r,
                                    onSelected: (_) => setState(() => _rail = r),
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            initialValue: _sourceVault,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Source Vault / Bank Account',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'EUR Settlement Vault',
                                child: Text('EUR Settlement Vault'),
                              ),
                              DropdownMenuItem(
                                value: 'Aleppo Cashbox USD',
                                child: Text('Aleppo Cashbox USD'),
                              ),
                              DropdownMenuItem(
                                value: 'Istanbul Desk TRY',
                                child: Text('Istanbul Desk TRY'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _sourceVault = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Beneficiary Bank',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: StatusBadge(
                                  label: ibanError == null
                                      ? 'IBAN Valid ✓'
                                      : 'Check IBAN',
                                  tone: ibanError == null
                                      ? StatusBadgeTone.positive
                                      : StatusBadgeTone.warning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: _ibanPresets.map((p) {
                              return ActionChip(
                                label: Text(p.$1),
                                onPressed: () => setState(() {
                                  _ibanCtrl.text = p.$2;
                                  _bicCtrl.text = p.$3;
                                  _currency = p.$4;
                                }),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _beneficiaryCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Beneficiary / Account Holder',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _ibanCtrl,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Recipient IBAN',
                              helperText: ibanError ?? 'ISO 13616 MOD-97 verified',
                              helperStyle: TextStyle(
                                color: ibanError == null
                                    ? colors.positive
                                    : colors.warning,
                              ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _bicCtrl,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'BIC / SWIFT Code',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AlabasterCard(
                      child: Column(
                        children: [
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
                                    labelText: 'Amount',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _currency,
                                  decoration: const InputDecoration(
                                    labelText: 'Curr',
                                  ),
                                  items: const ['EUR', 'USD', 'TRY']
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _currency = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _feeCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: AppTypography.monoMd(
                                    color: colors.onSurface,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Bank Fee',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _refCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Payment Reference',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else if (_step == 1) ...[
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Review Bank Wire',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _WireRow('Rail', _rail),
                          _WireRow('Source Vault', _sourceVault),
                          _WireRow('Beneficiary', _beneficiaryCtrl.text.trim()),
                          _WireRow(
                            'IBAN',
                            IbanValidator.formatGrouped(_ibanCtrl.text),
                            mono: true,
                          ),
                          _WireRow('BIC / SWIFT', _bicCtrl.text.trim(), mono: true),
                          _WireRow('Reference', _refCtrl.text.trim()),
                          const Divider(),
                          _WireRow(
                            'Total Debit (incl. fee)',
                            '$_currency ${_total.toStringAsFixed(2)}',
                            mono: true,
                            highlight: true,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton.icon(
                            onPressed: _submitTransfer,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(LucideIcons.landmark, size: 18),
                            label: const Text('Dispatch IBAN Transfer'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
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
                            'IBAN Wire Dispatched',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          StatusBadge(
                            label: _postedRef ?? 'IBAN-2026',
                            tone: StatusBadgeTone.positive,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            '$_currency ${_total.toStringAsFixed(2)} → ${_beneficiaryCtrl.text.trim()}',
                            textAlign: TextAlign.center,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            IbanValidator.formatGrouped(_ibanCtrl.text),
                            textAlign: TextAlign.center,
                            style: AppTypography.monoMd(
                              color: colors.onSurfaceMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(
                                        text:
                                            'Ref: $_postedRef | IBAN: ${IbanValidator.normalize(_ibanCtrl.text)} | Amount: $_currency ${_total.toStringAsFixed(2)}',
                                      ),
                                    );
                                    showAlabasterToast(
                                      context,
                                      'Wire details copied',
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(46),
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(LucideIcons.copy, size: 16),
                                  label: const Text('Copy Receipt'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => setState(() => _step = 0),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colors.primary,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size.fromHeight(46),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('New Transfer'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total Debit', style: textTheme.bodySmall),
                          Text(
                            '$_currency ${_total.toStringAsFixed(2)}',
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: _continueToReview,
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
}

class _WireRow extends StatelessWidget {
  const _WireRow(
    this.label,
    this.value, {
    this.mono = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodySmall),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: mono
                  ? AppTypography.monoMd(
                      color: highlight ? colors.primary : colors.onSurface,
                    )
                  : textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}
