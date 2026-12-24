import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/accounting/data/mock_accounting_repo.dart';
import 'package:eurocloud/features/accounting/data/voucher_model.dart';
import 'package:eurocloud/features/accounting/domain/accounting_validators.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Daily Voucher (General Journal) matching `daily_voucher_alabaster`.
class DailyVoucherScreen extends ConsumerStatefulWidget {
  const DailyVoucherScreen({super.key});

  @override
  ConsumerState<DailyVoucherScreen> createState() => _DailyVoucherScreenState();
}

class _DailyVoucherScreenState extends ConsumerState<DailyVoucherScreen> {
  String _branch = MockAccountingRepo.branches.first;
  String _costCenter = MockAccountingRepo.costCenters.first;
  bool _posted = false;
  late List<JournalVoucherLine> _lines = List.of(
    MockAccountingRepo.initialDailyLines,
  );
  int _nextId = 3;

  double get _totalDebit => _lines.fold(0, (s, l) => s + l.debitUsd);
  double get _totalCredit => _lines.fold(0, (s, l) => s + l.creditUsd);
  double get _diff => (_totalDebit - _totalCredit).abs();
  bool get _isBalanced => AccountingValidators.isJournalBalanced(
    totalDebitUsd: _totalDebit,
    totalCreditUsd: _totalCredit,
  );

  void _addLine() {
    setState(() {
      _lines.add(
        JournalVoucherLine(
          id: 'line-${_nextId++}',
          account: MockAccountingRepo.accounts.last,
          currency: 'USD',
          rateToUsd: 1.0,
          debit: 0,
          credit: 0,
          note: '',
        ),
      );
    });
  }

  void _removeLine(String id) {
    if (_lines.length <= 1) {
      showAlabasterToast(context, 'At least one journal line is required');
      return;
    }
    setState(() => _lines.removeWhere((l) => l.id == id));
  }

  void _updateLine(JournalVoucherLine updated) {
    setState(() {
      _lines = _lines.map((l) => l.id == updated.id ? updated : l).toList();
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
              child: AlabasterPageHeader(
                title: 'Daily Voucher',
                subtitle: 'General Journal • JV-2026-0418',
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
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_posted) ...[
                    AlabasterCard(
                      backgroundColor: colors.positiveTint,
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.circleCheck,
                            color: AppColors.mintEmerald,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Journal Entry Posted',
                                  style: textTheme.labelLarge,
                                ),
                                Text(
                                  'Voucher JV-2026-0418 saved to ledger',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const StatusBadge(
                            label: 'Posted',
                            tone: StatusBadgeTone.positive,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Voucher Details Card
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Voucher Details',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            const StatusBadge(
                              label: 'Base: USD',
                              tone: StatusBadgeTone.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String>(
                          initialValue: _branch,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Branch',
                          ),
                          items: MockAccountingRepo.branches
                              .map(
                                (b) =>
                                    DropdownMenuItem(value: b, child: Text(b)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _branch = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _costCenter,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Cost Center',
                          ),
                          items: MockAccountingRepo.costCenters
                              .map(
                                (c) =>
                                    DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _costCenter = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          initialValue: 'End-of-day vault settlement & correspondent charges',
                          decoration: const InputDecoration(
                            labelText: 'Reference Note',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(
                        label: '${_lines.length} Lines',
                        tone: StatusBadgeTone.neutral,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          'Swipe left to remove',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  ...List.generate(_lines.length, (idx) {
                    final line = _lines[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Dismissible(
                        key: ValueKey(line.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          _removeLine(line.id);
                          return false;
                        },
                        background: Container(
                          alignment: AlignmentDirectional.centerEnd,
                          padding: const EdgeInsets.only(right: AppSpacing.lg),
                          decoration: const BoxDecoration(
                            color: AppColors.terracottaRose,
                            borderRadius: AppRadii.cardRadius,
                          ),
                          child: const Icon(
                            LucideIcons.trash2,
                            color: Colors.white,
                          ),
                        ),
                        child: _JournalLineCard(
                          index: idx + 1,
                          line: line,
                          onChanged: _updateLine,
                          onDelete: () => _removeLine(line.id),
                        ),
                      ),
                    );
                  }),

                  OutlinedButton.icon(
                    onPressed: _addLine,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.cardRadius,
                      ),
                      side: BorderSide(color: colors.outline, width: 1.5),
                    ),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('+ Add Entry Line'),
                  ),
                ],
              ),
            ),

            // Sticky Frosted Balance Bar
            Container(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Debit', style: textTheme.bodySmall),
                            Text(
                              '\$${_totalDebit.toStringAsFixed(2)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoMd(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Credit', style: textTheme.bodySmall),
                            Text(
                              '\$${_totalCredit.toStringAsFixed(2)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoMd(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: StatusBadge(
                          label: _isBalanced
                              ? 'Balanced ✓'
                              : 'Diff: ${_diff.toStringAsFixed(2)}',
                          tone: _isBalanced
                              ? StatusBadgeTone.positive
                              : StatusBadgeTone.negative,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _isBalanced
                        ? () {
                            final firstDr = _lines.firstWhere(
                              (l) => l.debit > 0,
                              orElse: () => _lines.first,
                            );
                            final firstCr = _lines.firstWhere(
                              (l) => l.credit > 0,
                              orElse: () => _lines.last,
                            );
                            final voucherNo = ref
                                .read(accountingEngineProvider.notifier)
                                .postOperation(
                                  voucherPrefix: 'JV',
                                  title: 'Daily Voucher • $_branch',
                                  routeSubtitle:
                                      '${_lines.length} lines • $_costCenter',
                                  debitAccount: firstDr.account,
                                  creditAccount: firstCr.account,
                                  currency: firstDr.currency,
                                  amount: _totalDebit,
                                  isIncoming: true,
                                  operationType: 'Daily Voucher',
                                  branch: _branch,
                                  affectVault: false,
                                );
                            setState(() => _posted = true);
                            showAlabasterToast(
                              context,
                              'Daily voucher $voucherNo saved',
                            );
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: context.appColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    icon: Icon(
                      _isBalanced ? LucideIcons.check : LucideIcons.lock,
                      size: 18,
                    ),
                    label: Text(
                      _isBalanced
                          ? 'Save Daily Voucher'
                          : 'Balance Entries to Save',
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

class _JournalLineCard extends StatelessWidget {
  const _JournalLineCard({
    required this.index,
    required this.line,
    required this.onChanged,
    required this.onDelete,
  });

  final int index;
  final JournalVoucherLine line;
  final ValueChanged<JournalVoucherLine> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AlabasterCard(
      child: Column(
        children: [
          Row(
            children: [
              StatusBadge(
                label: '#${index.toString().padLeft(2, '0')}',
                tone: StatusBadgeTone.neutral,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: line.account,
                  isExpanded: true,
                  items: MockAccountingRepo.accounts
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onChanged(line.copyWith(account: v));
                  },
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(LucideIcons.x, size: 18),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: line.currency,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: MockAccountingRepo.currencyRates.keys
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      onChanged(
                        line.copyWith(
                          currency: v,
                          rateToUsd: MockAccountingRepo.currencyRates[v] ?? 1.0,
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextFormField(
                  key: ValueKey('rate-${line.id}-${line.currency}'),
                  initialValue: line.rateToUsd.toStringAsFixed(4),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: AppTypography.monoMd(color: colors.onSurface),
                  decoration: const InputDecoration(labelText: 'Rate'),
                  onChanged: (v) => onChanged(
                    line.copyWith(rateToUsd: double.tryParse(v) ?? 1.0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('dr-${line.id}-${line.credit > 0}'),
                  initialValue: line.debit.toStringAsFixed(2),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: AppTypography.monoMd(color: colors.onSurface),
                  decoration: const InputDecoration(labelText: 'Debit (DR)'),
                  onChanged: (v) {
                    final d = double.tryParse(v) ?? 0;
                    onChanged(
                      line.copyWith(debit: d, credit: d > 0 ? 0 : line.credit),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextFormField(
                  key: ValueKey('cr-${line.id}-${line.debit > 0}'),
                  initialValue: line.credit.toStringAsFixed(2),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: AppTypography.monoMd(color: colors.onSurface),
                  decoration: const InputDecoration(labelText: 'Credit (CR)'),
                  onChanged: (v) {
                    final c = double.tryParse(v) ?? 0;
                    onChanged(
                      line.copyWith(credit: c, debit: c > 0 ? 0 : line.debit),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            initialValue: line.note,
            style: textTheme.bodyMedium,
            decoration: const InputDecoration(labelText: 'Line Note'),
            onChanged: (v) => onChanged(line.copyWith(note: v)),
          ),
        ],
      ),
    );
  }
}
