import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/currency_flag_picker.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/data/mock_accounting_repo.dart';
import 'package:eurocloud/features/accounting/domain/accounting_validators.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// FX Adjustment Wizard matching `fx_adjustment_wizard_alabaster`.
class AdjustmentScreen extends ConsumerStatefulWidget {
  const AdjustmentScreen({super.key});

  @override
  ConsumerState<AdjustmentScreen> createState() => _AdjustmentScreenState();
}

class _AdjustmentScreenState extends ConsumerState<AdjustmentScreen> {
  int _wizardStep = 0; // 0=Details, 1=Preview, 2=Completed
  int _modeIdx = 0; // 0=Buy, 1=Sale, 2=Deposit
  double _swapTurns = 0;
  String _fromAccount = 'Aleppo HQ — USD Vault';
  String _contraAccount = 'Istanbul Desk — TRY Cashbox';
  String _srcCurr = 'USD';
  String _dstCurr = 'TRY';
  String _srcCommKind = 'Collected';
  String _dstCommKind = 'We Pay';
  String _costCenter = 'Cost Center: Aleppo HQ Treasury';
  String? _validationError;

  late final TextEditingController _amtCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _srcCommCtrl;
  late final TextEditingController _dstCommCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _amtCtrl = TextEditingController(text: '5000.00');
    _rateCtrl = TextEditingController(text: '34.4500');
    _srcCommCtrl = TextEditingController(text: '25.00');
    _dstCommCtrl = TextEditingController(text: '0.00');
    _notesCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _rateCtrl.dispose();
    _srcCommCtrl.dispose();
    _dstCommCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _srcAmount => double.tryParse(_amtCtrl.text) ?? 0;
  double get _rate => double.tryParse(_rateCtrl.text) ?? 1.0;
  double get _srcComm => double.tryParse(_srcCommCtrl.text) ?? 0;
  double get _outputAmount => _srcAmount * _rate;

  void _stepAmount(double delta) {
    final next = (_srcAmount + delta).clamp(0.0, double.infinity);
    setState(() => _amtCtrl.text = next.toStringAsFixed(2));
  }

  void _swapAccounts() {
    setState(() {
      _swapTurns += 0.5;
      final tmp = _fromAccount;
      _fromAccount = _contraAccount;
      _contraAccount = tmp;
    });
  }

  void _handleContinue() {
    final err = AccountingValidators.validateCommissionCap(
      commission: _srcComm,
      transactionAmount: _srcAmount,
    );
    if (err != null) {
      setState(() => _validationError = err);
      return;
    }
    setState(() {
      _validationError = null;
      _wizardStep = 1;
    });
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
                    title: 'FX Adjustment',
                    subtitle: 'Treasury conversion & desk swap',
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
                      tabs: const ['Buy', 'Sale', 'Deposit'],
                      selectedIndex: _modeIdx,
                      darkThumb: true,
                      onChanged: (i) => setState(() => _modeIdx = i),
                    ),
                  ],
                ],
              ),
            ),

            if (_validationError != null)
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.xs,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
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
                        _validationError!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_wizardStep == 0)
                    _buildDetails(context)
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
                          Text('Net Output', style: textTheme.bodySmall),
                          Text(
                            '₺${_outputAmount.toStringAsFixed(2)}',
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: _handleContinue,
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

  Widget _buildDetails(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // Account Routing Card
        AlabasterCard(
          child: Column(
            children: [
              _buildAccountDropdown(
                label: 'From Account',
                value: _fromAccount,
                onChanged: (next) => setState(() => _fromAccount = next),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: InkWell(
                  onTap: _swapAccounts,
                  borderRadius: AppRadii.pillRadius,
                  child: AnimatedRotation(
                    turns: _swapTurns,
                    duration: MotionTokens.spring,
                    curve: MotionTokens.easeOutExpo,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.arrowUpDown,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              _buildAccountDropdown(
                label: 'Contra Account',
                value: _contraAccount,
                onChanged: (next) => setState(() => _contraAccount = next),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // FX Conversion Card
        AlabasterCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Conversion',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const StatusBadge(
                    label: '1 USD = 34.45 TRY',
                    tone: StatusBadgeTone.obsidianGold,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Decrease amount',
                    onPressed: () => _stepAmount(-100),
                    icon: const Icon(LucideIcons.minus, size: 18),
                  ),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _amtCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: AppTypography.monoMd(color: colors.onSurface),
                      decoration: const InputDecoration(labelText: 'Amount'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Increase amount',
                    onPressed: () => _stepAmount(100),
                    icon: const Icon(LucideIcons.plus, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  InkWell(
                    onTap: () async {
                      final picked = await showCurrencyFlagPicker(
                        context,
                        selectedCode: _srcCurr,
                      );
                      if (picked != null) {
                        setState(() => _srcCurr = picked.code);
                      }
                    },
                    borderRadius: AppRadii.inputRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceInput,
                        borderRadius: AppRadii.inputRadius,
                        border: Border.all(color: colors.outline),
                      ),
                      child: Text(_srcCurr, style: textTheme.labelLarge),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: AppTypography.monoMd(color: colors.onSurface),
                decoration: InputDecoration(
                  labelText: 'Price (1 $_srcCurr → $_dstCurr)',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.positiveTint,
                        borderRadius: AppRadii.inputRadius,
                        border: Border.all(
                          color: AppColors.mintEmerald.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _outputAmount.toStringAsFixed(2),
                        style: AppTypography.monoMd(
                          color: colors.positive,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  InkWell(
                    onTap: () async {
                      final picked = await showCurrencyFlagPicker(
                        context,
                        selectedCode: _dstCurr,
                      );
                      if (picked != null) {
                        setState(() => _dstCurr = picked.code);
                      }
                    },
                    borderRadius: AppRadii.inputRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceInput,
                        borderRadius: AppRadii.inputRadius,
                        border: Border.all(color: colors.outline),
                      ),
                      child: Text(_dstCurr, style: textTheme.labelLarge),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Dual Commission Mini-Cards
        Row(
          children: [
            Expanded(
              child: AlabasterCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Source Commission', style: textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<String>(
                      initialValue: _srcCommKind,
                      isExpanded: true,
                      items: const ['Collected', 'We Pay', 'Unknown']
                          .map(
                            (k) => DropdownMenuItem(value: k, child: Text(k)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _srcCommKind = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _srcCommCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: AppTypography.monoMd(color: colors.onSurface),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AlabasterCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Contra Commission', style: textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<String>(
                      initialValue: _dstCommKind,
                      isExpanded: true,
                      items: const ['Collected', 'We Pay', 'Unknown']
                          .map(
                            (k) => DropdownMenuItem(value: k, child: Text(k)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _dstCommKind = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _dstCommCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: AppTypography.monoMd(color: colors.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        AlabasterCard(
          child: Column(
            children: [
              TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  hintText: 'Notes (e.g., Daily liquidity rebalance)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _costCenter,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'Cost Center: Aleppo HQ Treasury',
                    child: Text('Cost Center: Aleppo HQ Treasury'),
                  ),
                  DropdownMenuItem(
                    value: 'Cost Center: Istanbul Desk',
                    child: Text('Cost Center: Istanbul Desk'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _costCenter = v);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlabasterCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Confirm FX Adjustment', style: textTheme.headlineMedium),
              IconButton(
                onPressed: () => setState(() => _wizardStep = 0),
                icon: const Icon(LucideIcons.pencil, size: 18),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('You Pay ($_fromAccount)', style: textTheme.bodySmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Comm: $_srcCommKind', style: textTheme.labelLarge),
              Text(
                '$_srcCurr ${_srcAmount.toStringAsFixed(2)}',
                style: AppTypography.monoMd(color: context.appColors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Text('You Receive ($_contraAccount)', style: textTheme.bodySmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Comm: $_dstCommKind', style: textTheme.labelLarge),
              Text(
                '$_dstCurr ${_outputAmount.toStringAsFixed(2)}',
                style: AppTypography.monoMd(color: context.appColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () {
              final modeLabel = switch (_modeIdx) {
                1 => 'Sale',
                2 => 'Deposit',
                _ => 'Buy',
              };
              final voucherNo = ref
                  .read(accountingEngineProvider.notifier)
                  .postSwapOrTrade(
                    voucherPrefix: 'FX',
                    mode: modeLabel,
                    title: 'FX Adjustment ($modeLabel)',
                    fromAccount: _fromAccount,
                    toAccount: _contraAccount,
                    payCurrency: _srcCurr,
                    payAmount: _srcAmount,
                    receiveCurrency: _dstCurr,
                    receiveAmount: _outputAmount,
                    feeUsd: _srcComm,
                  );
              showAlabasterToast(context, 'Posted $voucherNo');
              setState(() => _wizardStep = 2);
            },
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Post FX Journal Entry'),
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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.appColors.positiveTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.check,
              size: 32,
              color: AppColors.mintEmerald,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('FX Adjustment Posted', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => setState(() => _wizardStep = 0),
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: const Text('New Adjustment'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDropdown({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    final options = MockAccountingRepo.fxAccounts.contains(value)
        ? MockAccountingRepo.fxAccounts
        : [...MockAccountingRepo.fxAccounts, value];

    return DropdownButtonFormField<String>(
      key: ValueKey('fx-account-$label-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: options
          .map(
            (account) => DropdownMenuItem<String>(
              value: account,
              child: Text(
                account,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    );
  }
}
