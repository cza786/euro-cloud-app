import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/domain/accounting_validators.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Payment / Receipt Voucher Wizard matching `payment_receipt_voucher_wizard_alabaster`.
class PaymentVoucherScreen extends ConsumerStatefulWidget {
  const PaymentVoucherScreen({super.key, this.initialReceiptMode = false});

  final bool initialReceiptMode;

  @override
  ConsumerState<PaymentVoucherScreen> createState() =>
      _PaymentVoucherScreenState();
}

class _PaymentVoucherScreenState extends ConsumerState<PaymentVoucherScreen> {
  int _wizardStep = 0;
  late int _modeIndex = widget.initialReceiptMode ? 1 : 0;
  String _currency = 'USD';
  String _method = 'In Cash';
  String _discountAccount = 'Allowed Discounts GL';
  String _commKind = 'Collected';
  bool _commFromAmount = true;
  int _unitIdx = 0; // 0=%, 1=‰
  bool _accordionOpen = true;
  String? _currWarning;

  late final TextEditingController _amountCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: '3200.00');
    _discountCtrl = TextEditingController(text: '0.00');
    _rateCtrl = TextEditingController(text: '1.5');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _discountCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountCtrl.text) ?? 0;
  double get _rate => double.tryParse(_rateCtrl.text) ?? 0;
  double get _calculatedComm =>
      _amount * (_rate / (_unitIdx == 0 ? 100 : 1000));

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isPayment = _modeIndex == 0;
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
                    title: isPayment ? 'Payment Voucher' : 'Receipt Voucher',
                    subtitle: 'Accounting voucher • Aleppo HQ',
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
                      tabs: const ['Payment Voucher', 'Receipt Voucher'],
                      selectedIndex: _modeIndex,
                      darkThumb: true,
                      onChanged: (i) => setState(() => _modeIndex = i),
                    ),
                  ],
                ],
              ),
            ),

            if (_currWarning != null)
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.xs,
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: AppColors.terracottaRose,
                  borderRadius: AppRadii.inputRadius,
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.triangleAlert,
                      size: 18,
                      color: Colors.white,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        _currWarning!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_wizardStep == 0) ...[
                    // Flow Card
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPayment
                                ? 'From (Cashbox)'
                                : 'From Receipt Account',
                            style: textTheme.labelSmall,
                          ),
                          Text(
                            isPayment
                                ? 'Aleppo Cashbox #01'
                                : 'Al-Noor Trading Co.',
                            style: textTheme.titleMedium,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 2,
                                  height: 18,
                                  color: AppColors.mintEmerald,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                const Icon(
                                  LucideIcons.arrowDown,
                                  size: 16,
                                  color: AppColors.mintEmerald,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            isPayment ? 'To Payment Account' : 'To (Cashbox)',
                            style: textTheme.labelSmall,
                          ),
                          Text(
                            isPayment
                                ? 'Al-Noor Trading Co.'
                                : 'Aleppo Cashbox #01',
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Amount & Method
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                    labelText: 'Voucher Amount',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _currency,
                                  isExpanded: true,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'USD',
                                      child: Text('USD'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'TRY',
                                      child: Text('TRY'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'SYP',
                                      child: Text('SYP'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'EUR',
                                      child: Text('EUR (Disabled)'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() {
                                        _currency = v;
                                        _currWarning =
                                            AccountingValidators.validateVoucherCurrency(
                                              v,
                                            );
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Method', style: textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children: ['In Cash', 'Check', 'ATM Deposit'].map((
                              m,
                            ) {
                              return ChoiceChip(
                                label: Text(m),
                                selected: _method == m,
                                onSelected: (_) => setState(() => _method = m),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Discount & Commission Accordion
                    AlabasterCard(
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => setState(
                              () => _accordionOpen = !_accordionOpen,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Discount & Commission',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                Icon(
                                  _accordionOpen
                                      ? LucideIcons.chevronUp
                                      : LucideIcons.chevronDown,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                          if (_accordionOpen) ...[
                            const SizedBox(height: AppSpacing.md),
                            DropdownButtonFormField<String>(
                              initialValue: _discountAccount,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Discount Account',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Allowed Discounts GL',
                                  child: Text('Allowed Discounts GL'),
                                ),
                                DropdownMenuItem(
                                  value: 'Trade Rebate GL',
                                  child: Text('Trade Rebate GL'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _discountAccount = v);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _discountCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Discount Value',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: ['Collected', 'We Pay'].map((kind) {
                                return ChoiceChip(
                                  label: Text(kind),
                                  selected: _commKind == kind,
                                  onSelected: (_) =>
                                      setState(() => _commKind = kind),
                                );
                              }).toList(),
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Commission from amount',
                                style: textTheme.labelLarge,
                              ),
                              value: _commFromAmount,
                              onChanged: (v) =>
                                  setState(() => _commFromAmount = v),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _rateCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      labelText: 'Rate',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                SizedBox(
                                  width: 100,
                                  child: SlidingPillTabs(
                                    tabs: const ['%', '‰'],
                                    selectedIndex: _unitIdx,
                                    onChanged: (i) =>
                                        setState(() => _unitIdx = i),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.positiveTint,
                                    borderRadius: AppRadii.inputRadius,
                                  ),
                                  child: Text(
                                    '\$${_calculatedComm.toStringAsFixed(2)}',
                                    style: AppTypography.monoMd(
                                      color: colors.positive,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else if (_wizardStep == 1) ...[
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Confirm Voucher',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Net Posting', style: textTheme.bodyMedium),
                              Text(
                                '\$${_amount.toStringAsFixed(2)}',
                                style: AppTypography.monoLg(
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () {
                              final voucherNo = ref
                                  .read(accountingEngineProvider.notifier)
                                  .postOperation(
                                    voucherPrefix: isPayment ? 'PV' : 'RV',
                                    title: isPayment
                                        ? 'Payment Voucher ($_method)'
                                        : 'Receipt Voucher ($_method)',
                                    routeSubtitle: 'Al-Noor Trading Co. • $_currency',
                                    debitAccount: isPayment
                                        ? '2040 • Al-Noor Trading Co.'
                                        : '1010 • Aleppo Cashbox #01',
                                    creditAccount: isPayment
                                        ? '1010 • Aleppo Cashbox #01'
                                        : '14101 • Al-Noor Trading Co.',
                                    currency: _currency,
                                    amount: _amount,
                                    isIncoming: !isPayment,
                                    operationType:
                                        isPayment ? 'Payment' : 'Receipt',
                                    feeUsd: _calculatedComm,
                                  );
                              showAlabasterToast(
                                context,
                                '${isPayment ? 'Payment' : 'Receipt'} $voucherNo posted',
                              );
                              setState(() => _wizardStep = 2);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Post Voucher'),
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
                            'Voucher Posted',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () => setState(() => _wizardStep = 0),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('New Voucher'),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                          Text('Net Voucher', style: textTheme.bodySmall),
                          Text(
                            '\$${_amount.toStringAsFixed(2)}',
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () {
                        final err =
                            AccountingValidators.validateVoucherCurrency(
                              _currency,
                            );
                        if (err != null) {
                          setState(() => _currWarning = err);
                          return;
                        }
                        setState(() {
                          _currWarning = null;
                          _wizardStep = 1;
                        });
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
}
