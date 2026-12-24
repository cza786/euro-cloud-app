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
import 'package:eurocloud/features/payments/presentation/widgets/qr_matrix_widget.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class _ParsedQrPayload {
  const _ParsedQrPayload({
    required this.recipient,
    required this.desk,
    required this.currency,
    required this.amount,
    required this.reference,
  });

  final String recipient;
  final String desk;
  final String currency;
  final double amount;
  final String reference;

  static _ParsedQrPayload? parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.scheme.toLowerCase() == 'eurocloud') {
      final qp = uri.queryParameters;
      final amt = double.tryParse(qp['amt'] ?? '') ?? 0;
      if (amt <= 0) return null;
      return _ParsedQrPayload(
        recipient: qp['to'] ?? 'EuroCloud Desk',
        desk: qp['desk'] ?? 'Istanbul Hub',
        currency: (qp['curr'] ?? 'USD').toUpperCase(),
        amount: amt,
        reference: qp['ref'] ?? 'QR-POS-01',
      );
    }
    return null;
  }
}

/// QR Code Payments screen supporting Pay via QR and Receive / My QR.
class QrPaymentScreen extends ConsumerStatefulWidget {
  const QrPaymentScreen({super.key});

  @override
  ConsumerState<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends ConsumerState<QrPaymentScreen> {
  int _modeIdx = 0; // 0 = Pay via QR, 1 = Receive / My QR
  late final TextEditingController _payloadCtrl;
  late final TextEditingController _reqAmountCtrl;
  late final TextEditingController _memoCtrl;
  String _reqCurrency = 'USD';
  String? _postedVoucherNo;
  _ParsedQrPayload? _lastPaid;

  static const _presets = [
    (
      'Bosphorus Merchant POS',
      'eurocloud://pay?to=Bosphorus%20Trading%20Co.&desk=Istanbul%20Fatih&curr=USD&amt=420.00&ref=POS-9912',
    ),
    (
      'MAS Center Settlement',
      'eurocloud://pay?to=MAS%20Center%20Treasury&desk=Aleppo%20HQ&curr=TRY&amt=12500.00&ref=DESK-4421',
    ),
    (
      'EUR Invoice Clearing',
      'eurocloud://pay?to=EuroTrade%20GmbH&desk=Berlin%20Desk&curr=EUR&amt=850.00&ref=INV-2026-88',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _payloadCtrl = TextEditingController(text: _presets.first.$2);
    _reqAmountCtrl = TextEditingController(text: '250.00');
    _memoCtrl = TextEditingController(text: 'Aleppo HQ Desk Collection');
  }

  @override
  void dispose() {
    _payloadCtrl.dispose();
    _reqAmountCtrl.dispose();
    _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _executeQrPayment(_ParsedQrPayload parsed) async {
    final mfaEnabled = ref.read(activeAccountProvider).mfaEnabled;
    if (mfaEnabled && parsed.amount >= 500) {
      final ok = await showMfaVerificationSheet(
        context,
        actionTitle: 'Confirm QR Payment',
        subtitle:
            'Authorize ${parsed.currency} ${parsed.amount.toStringAsFixed(2)} to ${parsed.recipient}.',
      );
      if (!ok || !mounted) return;
    }

    final voucher = ref
        .read(accountingEngineProvider.notifier)
        .postOperation(
          voucherPrefix: 'QR',
          title: 'QR Pay • ${parsed.recipient}',
          routeSubtitle: '${parsed.desk} • Ref ${parsed.reference}',
          debitAccount: '2040 • Merchant / Desk Payable',
          creditAccount: '1010 • Branch Cashbox ${parsed.currency}',
          currency: parsed.currency,
          amount: parsed.amount,
          isIncoming: false,
          operationType: 'Payment',
        );

    setState(() {
      _postedVoucherNo = voucher;
      _lastPaid = parsed;
    });
    if (mounted) {
      showAlabasterToast(context, 'QR payment posted ($voucher)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final account = ref.watch(activeAccountProvider).activeAccount;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final parsed = _ParsedQrPayload.parse(_payloadCtrl.text);

    final reqAmt = double.tryParse(_reqAmountCtrl.text) ?? 0;
    final myQrPayload =
        'eurocloud://pay?to=${Uri.encodeComponent(account.name)}&desk=${Uri.encodeComponent(account.defaultBranch)}&curr=$_reqCurrency&amt=${reqAmt.toStringAsFixed(2)}&ref=${Uri.encodeComponent(_memoCtrl.text.trim())}';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'QR Code Payments',
              subtitle: 'Instant POS & desk settlement',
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
              tabs: const ['Pay via QR', 'Receive / My QR'],
              selectedIndex: _modeIdx,
              darkThumb: true,
              onChanged: (i) => setState(() {
                _modeIdx = i;
                _postedVoucherNo = null;
              }),
            ),
            const SizedBox(height: AppSpacing.md),

            if (_modeIdx == 0) ...[
              if (_postedVoucherNo != null && _lastPaid != null)
                AlabasterCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: colors.positiveTint,
                        child: const Icon(
                          LucideIcons.circleCheck,
                          size: 30,
                          color: AppColors.mintEmerald,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'QR Payment Complete',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      StatusBadge(
                        label: _postedVoucherNo!,
                        tone: StatusBadgeTone.positive,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${_lastPaid!.currency} ${_lastPaid!.amount.toStringAsFixed(2)} → ${_lastPaid!.recipient}',
                        textAlign: TextAlign.center,
                        style: AppTypography.monoMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton(
                        onPressed: () => setState(() {
                          _postedVoucherNo = null;
                          _lastPaid = null;
                        }),
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('New QR Payment'),
                      ),
                    ],
                  ),
                )
              else ...[
                AlabasterCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Scan or Paste QR',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Flexible(
                            child: StatusBadge(
                              label: 'Camera Sim',
                              tone: StatusBadgeTone.neutral,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: _presets.map((p) {
                          final active = _payloadCtrl.text == p.$2;
                          return ChoiceChip(
                            label: Text(p.$1),
                            selected: active,
                            onSelected: (_) =>
                                setState(() => _payloadCtrl.text = p.$2),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _payloadCtrl,
                        maxLines: 2,
                        style: AppTypography.monoMd(color: colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'QR Payload URI',
                          prefixIcon: Icon(LucideIcons.qrCode, size: 18),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (parsed != null)
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Payment Preview',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: StatusBadge(
                                label: parsed.currency,
                                tone: StatusBadgeTone.positive,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(parsed.recipient, style: textTheme.headlineMedium),
                        Text(
                          '${parsed.desk} • Ref: ${parsed.reference}',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.surfaceInput,
                            borderRadius: AppRadii.inputRadius,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Amount Due',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelLarge,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${parsed.currency} ${parsed.amount.toStringAsFixed(2)}',
                                    style: AppTypography.monoLg(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton.icon(
                          onPressed: () => _executeQrPayment(parsed),
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(48),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(LucideIcons.scanLine, size: 18),
                          label: const Text('Pay & Post to Ledger'),
                        ),
                      ],
                    ),
                  )
                else
                  AlabasterCard(
                    backgroundColor: colors.warningTint,
                    child: Text(
                      'Enter a valid eurocloud://pay?... QR payload or pick a preset above.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.warning,
                      ),
                    ),
                  ),
              ],
            ] else ...[
              AlabasterCard(
                child: Column(
                  children: [
                    Text(account.name, style: textTheme.titleMedium),
                    Text(account.defaultBranch, style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.md),
                    QrMatrixWidget(
                      payload: myQrPayload,
                      size: 184,
                      foregroundColor: AppColors.royalViolet,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _reqAmountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Request Amount',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _reqCurrency,
                            decoration: const InputDecoration(
                              labelText: 'Curr',
                            ),
                            items: const ['USD', 'EUR', 'TRY', 'SYP']
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _reqCurrency = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _memoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Reference / Desk Memo',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: myQrPayload),
                              );
                              showAlabasterToast(
                                context,
                                'QR payment link copied',
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(LucideIcons.copy, size: 16),
                            label: const Text('Copy URI'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              if (reqAmt <= 0) {
                                showAlabasterToast(
                                  context,
                                  'Enter an amount greater than 0',
                                );
                                return;
                              }
                              final voucher = ref
                                  .read(accountingEngineProvider.notifier)
                                  .postOperation(
                                    voucherPrefix: 'QR-IN',
                                    title: 'QR Collection ($_reqCurrency)',
                                    routeSubtitle: _memoCtrl.text.trim(),
                                    debitAccount:
                                        '1010 • Branch Cashbox $_reqCurrency',
                                    creditAccount: '4100 • QR Desk Collections',
                                    currency: _reqCurrency,
                                    amount: reqAmt,
                                    isIncoming: true,
                                    operationType: 'Receipt',
                                  );
                              showAlabasterToast(
                                context,
                                'Simulated QR payment received ($voucher)',
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(46),
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(LucideIcons.arrowDownLeft, size: 16),
                            label: const Text('Simulate Pay-In'),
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
    );
  }
}
