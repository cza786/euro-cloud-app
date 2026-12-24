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
import 'package:eurocloud/features/fx_rates/data/rate_pair_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Buy & Sell Currency & Precious Metals Execution Desk.
class CurrencyMetalTradeScreen extends ConsumerStatefulWidget {
  const CurrencyMetalTradeScreen({this.initialPair, super.key});

  final String? initialPair;

  @override
  ConsumerState<CurrencyMetalTradeScreen> createState() =>
      _CurrencyMetalTradeScreenState();
}

class _CurrencyMetalTradeScreenState
    extends ConsumerState<CurrencyMetalTradeScreen> {
  int _sideIdx = 0; // 0 = Buy Base, 1 = Sell Base
  late RatePair _selectedPair;
  late final TextEditingController _qtyCtrl;
  String? _postedVoucher;

  @override
  void initState() {
    super.initState();
    _selectedPair = kMockRatePairs.firstWhere(
      (p) => p.pair == widget.initialPair,
      orElse: () => kMockRatePairs.firstWhere((p) => p.isMetal),
    );
    _qtyCtrl = TextEditingController(
      text: _selectedPair.isMetal ? '1.500' : '1000.00',
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  double get _qty => double.tryParse(_qtyCtrl.text) ?? 0;
  bool get _isBuy => _sideIdx == 0;
  double get _appliedRate =>
      _isBuy ? _selectedPair.exchangeSale : _selectedPair.exchangeBuy;
  double get _quoteTotal => _qty * _appliedRate;

  Future<void> _executeTrade() async {
    if (_qty <= 0) {
      showAlabasterToast(context, 'Enter a quantity greater than zero');
      return;
    }

    final mfaRequired = ref.read(activeAccountProvider).mfaEnabled;
    if (mfaRequired && (_selectedPair.isMetal || _qty >= 5000)) {
      final ok = await showMfaVerificationSheet(
        context,
        actionTitle:
            'Authorize ${_isBuy ? 'Buy' : 'Sell'} ${_selectedPair.pair}',
        subtitle:
            'Confirm 2FA to settle ${_qty.toStringAsFixed(_selectedPair.isMetal ? 3 : 2)} ${_selectedPair.baseCode} at ${_appliedRate.toStringAsFixed(4)}.',
      );
      if (!ok || !mounted) return;
    }

    final base = _selectedPair.baseCode;
    final quote = _selectedPair.quoteCode;
    final payCurr = _isBuy ? quote : base;
    final payAmt = _isBuy ? _quoteTotal : _qty;
    final recCurr = _isBuy ? base : quote;
    final recAmt = _isBuy ? _qty : _quoteTotal;

    final voucher = ref
        .read(accountingEngineProvider.notifier)
        .postSwapOrTrade(
          voucherPrefix: _selectedPair.isMetal ? 'MTL' : 'FX',
          mode: _isBuy ? 'Buy' : 'Sale',
          title:
              '${_selectedPair.isMetal ? 'Metal' : 'FX'} ${_isBuy ? 'Buy' : 'Sell'} • ${_selectedPair.pair}',
          fromAccount: 'Vault $payCurr',
          toAccount: 'Vault $recCurr',
          payCurrency: payCurr,
          payAmount: payAmt,
          receiveCurrency: recCurr,
          receiveAmount: recAmt,
        );

    setState(() => _postedVoucher = voucher);
    if (mounted) {
      showAlabasterToast(context, 'Trade executed ($voucher)');
    }
  }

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
              title: 'FX & Metals Desk',
              subtitle: 'Buy & Sell Currencies & Bullion',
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
            SlidingPillTabs(
              tabs: [
                'Buy ${_selectedPair.baseCode}',
                'Sell ${_selectedPair.baseCode}',
              ],
              selectedIndex: _sideIdx,
              darkThumb: true,
              onChanged: (i) => setState(() {
                _sideIdx = i;
                _postedVoucher = null;
              }),
            ),
            const SizedBox(height: AppSpacing.md),

            // Instrument selector
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Instrument / Pair',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: StatusBadge(
                          label: _selectedPair.isMetal
                              ? 'Precious Metal'
                              : 'Currency FX',
                          tone: _selectedPair.isMetal
                              ? StatusBadgeTone.metal
                              : StatusBadgeTone.positive,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedPair.pair,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Currency or Metal Pair',
                    ),
                    items: kMockRatePairs.map((p) {
                      return DropdownMenuItem(
                        value: p.pair,
                        child: Text(
                          '${p.baseFlag}${p.quoteFlag} ${p.pair}${p.isMetal ? ' (Bullion)' : ''}',
                        ),
                      );
                    }).toList(),
                    onChanged: (pair) {
                      if (pair == null) return;
                      final found = kMockRatePairs.firstWhere(
                        (p) => p.pair == pair,
                      );
                      setState(() {
                        _selectedPair = found;
                        _qtyCtrl.text = found.isMetal ? '1.500' : '1000.00';
                        _postedVoucher = null;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _RateTile(
                          label: 'Desk Buy',
                          value: _selectedPair.exchangeBuy.toStringAsFixed(4),
                          active: !_isBuy,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _RateTile(
                          label: 'Desk Sale',
                          value: _selectedPair.exchangeSale.toStringAsFixed(4),
                          active: _isBuy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Order Box
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTypography.monoLg(color: colors.onSurface),
                    decoration: InputDecoration(
                      labelText: _selectedPair.isMetal
                          ? 'Quantity (${_selectedPair.baseCode} oz)'
                          : 'Amount (${_selectedPair.baseCode})',
                    ),
                    onChanged: (_) => setState(() => _postedVoucher = null),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceInput,
                      borderRadius: AppRadii.inputRadius,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _isBuy ? 'You Pay' : 'You Receive',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${_selectedPair.quoteCode} ${_quoteTotal.toStringAsFixed(2)}',
                                  style: AppTypography.monoLg(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Execution Rate',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '1 ${_selectedPair.baseCode} = ${_appliedRate.toStringAsFixed(4)} ${_selectedPair.quoteCode}',
                                  style: AppTypography.monoMd(
                                    color: colors.onSurfaceMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_postedVoucher != null) ...[
                    AlabasterCard(
                      backgroundColor: colors.positiveTint,
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.circleCheck,
                            color: AppColors.mintEmerald,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Settled in vaults & journal • $_postedVoucher',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.positive,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  FilledButton.icon(
                    onPressed: _executeTrade,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(LucideIcons.arrowLeftRight, size: 18),
                    label: Text(
                      '${_isBuy ? 'Buy' : 'Sell'} ${_selectedPair.baseCode} Now',
                    ),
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

class _RateTile extends StatelessWidget {
  const _RateTile({
    required this.label,
    required this.value,
    required this.active,
  });

  final String label;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: active ? colors.primaryTint : colors.surfaceInput,
        borderRadius: AppRadii.inputRadius,
        border: Border.all(color: active ? colors.primary : colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: active ? colors.primary : colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.monoMd(color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}
