import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/remittance/domain/remittance_validators.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Payout Queue screen matching `remittance_payout_queue_alabaster`.
class PayoutQueueScreen extends ConsumerStatefulWidget {
  const PayoutQueueScreen({super.key});

  @override
  ConsumerState<PayoutQueueScreen> createState() => _PayoutQueueScreenState();
}

class _PayoutQueueScreenState extends ConsumerState<PayoutQueueScreen> {
  final Set<String> _expandedIds = {};
  final Map<String, TextEditingController> _pinControllers = {};

  @override
  void dispose() {
    for (final c in _pinControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _openQrLookupSheet() async {
    final qrCtrl = TextEditingController();
    final queue = ref.read(payoutQueueProvider).payoutQueue;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (sheetCtx) {
        final colors = sheetCtx.appColors;
        final textTheme = Theme.of(sheetCtx).textTheme;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              MediaQuery.viewInsetsOf(sheetCtx).bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Scan Payout QR', style: textTheme.headlineMedium),
                    AlabasterCircleButton(
                      icon: LucideIcons.x,
                      onTap: () => Navigator.of(sheetCtx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Paste a remittance QR receipt or pick a demo ticket to locate it.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: qrCtrl,
                  decoration: const InputDecoration(
                    labelText: 'General No. or QR URI',
                    prefixIcon: Icon(LucideIcons.qrCode, size: 18),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: queue.take(3).map((item) {
                    return ActionChip(
                      label: Text('${item.generalNo} (${item.currencyCode})'),
                      onPressed: () {
                        ref
                            .read(payoutQueueProvider.notifier)
                            .setQueueSearch(item.generalNo);
                        Navigator.of(sheetCtx).pop();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () {
                    final raw = qrCtrl.text.trim();
                    final uri = Uri.tryParse(raw);
                    final extracted =
                        uri?.queryParameters['ref'] ??
                        uri?.queryParameters['no'] ??
                        raw;
                    ref
                        .read(payoutQueueProvider.notifier)
                        .setQueueSearch(extracted);
                    Navigator.of(sheetCtx).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Find Remittance'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  TextEditingController _pinControllerFor(String id) =>
      _pinControllers.putIfAbsent(id, TextEditingController.new);

  Future<void> _openFilterModal() async {
    final current = ref.read(payoutQueueProvider).queueCurrencyFilter;
    String selectedCurr = current;
    final genCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    final benCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final senderCtrl = TextEditingController();
    final incomingCtrl = TextEditingController();
    final amtCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Queue',
                          style: Theme.of(ctx).textTheme.headlineMedium,
                        ),
                        AlabasterCircleButton(
                          icon: LucideIcons.x,
                          onTap: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCurr,
                      decoration: const InputDecoration(
                        labelText: 'Currency Valuation',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'All',
                          child: Text('All Currencies'),
                        ),
                        DropdownMenuItem(value: 'USD', child: Text('USD')),
                        DropdownMenuItem(value: 'TRY', child: Text('TRY')),
                        DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedCurr = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: genCtrl,
                            decoration: const InputDecoration(
                              labelText: 'General No.',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: TextField(
                            controller: pinCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Pin Code',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: benCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Beneficiary',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: TextField(
                            controller: phoneCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Beneficiary Phone',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: senderCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Sender Name',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: TextField(
                            controller: incomingCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Incoming General No.',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: amtCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Amount'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(payoutQueueProvider.notifier)
                                  .setQueueCurrencyFilter('All');
                              ref
                                  .read(payoutQueueProvider.notifier)
                                  .setQueueSearch('');
                              Navigator.of(ctx).pop();
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              final query =
                                  [
                                    genCtrl.text,
                                    benCtrl.text,
                                    phoneCtrl.text,
                                    senderCtrl.text,
                                  ].firstWhere(
                                    (s) => s.trim().isNotEmpty,
                                    orElse: () => '',
                                  );
                              ref
                                  .read(payoutQueueProvider.notifier)
                                  .setQueueCurrencyFilter(selectedCurr);
                              ref
                                  .read(payoutQueueProvider.notifier)
                                  .setQueueSearch(query.trim());
                              Navigator.of(ctx).pop();
                              showAlabasterToast(context, 'Filters applied');
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: context.appColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Search'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(payoutQueueProvider);
    final notifier = ref.read(payoutQueueProvider.notifier);
    final items = state.filteredQueue;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Payout Queue',
              subtitle: '${items.length} transfers ready to disburse',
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: notifier.setQueueSearch,
                    decoration: InputDecoration(
                      hintText: 'General No. or phone',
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
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: LucideIcons.qrCode,
                  tooltip: 'Scan QR',
                  onTap: _openQrLookupSheet,
                ),
                const SizedBox(width: AppSpacing.xs),
                AlabasterCircleButton(
                  icon: LucideIcons.slidersHorizontal,
                  tooltip: 'Filter Queue',
                  onTap: _openFilterModal,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...items.map((item) {
              final expanded = _expandedIds.contains(item.generalNo);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  accentLeftColor: item.status == 'Paid'
                      ? AppColors.mintEmerald
                      : AppColors.warmAmber,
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
                              '${item.flagEmoji} ${item.formattedAmount}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(item.dateLabel, style: textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.sender} → ${item.beneficiary}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  if (expanded) {
                                    _expandedIds.remove(item.generalNo);
                                  } else {
                                    _expandedIds.add(item.generalNo);
                                  }
                                });
                              },
                              child: Text(expanded ? 'Close' : 'Quick Pay'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => context.push(
                                '/remittance/payout-wizard/${item.generalNo}',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Pay Out →'),
                            ),
                          ),
                        ],
                      ),
                      if (expanded) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const Divider(),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _pinControllerFor(item.generalNo),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Enter 2FA PIN',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: 'Cashbox #01',
                          decoration: const InputDecoration(
                            labelText: 'Cashbox',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Cashbox #01',
                              child: Text('Cashbox #01'),
                            ),
                            DropdownMenuItem(
                              value: 'Vault #02',
                              child: Text('Vault #02'),
                            ),
                          ],
                          onChanged: (_) {},
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        FilledButton(
                          onPressed: () {
                            final err =
                                RemittanceValidators.validateTwoFactorPin(
                                  _pinControllerFor(item.generalNo).text,
                                );
                            if (err != null) {
                              showAlabasterToast(context, err);
                              return;
                            }
                            notifier.disburseItem(item.generalNo);
                            ref
                                .read(accountingEngineProvider.notifier)
                                .postOperation(
                                  voucherPrefix: 'PAY',
                                  title: 'Cash Payout • ${item.beneficiary}',
                                  routeSubtitle:
                                      '${item.generalNo} • ${item.sender}',
                                  debitAccount: '2110 • Pending Remittances',
                                  creditAccount:
                                      '1010 • Cashbox ${item.currencyCode}',
                                  currency: item.currencyCode,
                                  amount: item.remainingAmount > 0
                                      ? item.remainingAmount
                                      : 100.0,
                                  isIncoming: false,
                                  operationType: 'Payment',
                                );
                            setState(() => _expandedIds.remove(item.generalNo));
                            showAlabasterToast(
                              context,
                              'Disbursed ${item.generalNo}',
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.mintEmerald,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(44),
                          ),
                          child: const Text('Confirm Cash Disbursement'),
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
