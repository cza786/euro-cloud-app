import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/report_filter_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/reports/data/debtor_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 3-Level Debtors Analysis Drill-Down matching `debtors_analysis_3_level_drill_down_alabaster`.
class DebtorsAnalysisScreen extends ConsumerStatefulWidget {
  const DebtorsAnalysisScreen({super.key, this.initialLevel = 1});

  final int initialLevel;

  @override
  ConsumerState<DebtorsAnalysisScreen> createState() =>
      _DebtorsAnalysisScreenState();
}

class _DebtorsAnalysisScreenState extends ConsumerState<DebtorsAnalysisScreen> {
  late int _level;
  DebtorCounterparty? _selectedParty;
  DebtorCurrencyAccount? _selectedCurrency;
  String _search = '';
  ReportFilterState _filter = const ReportFilterState();

  @override
  void initState() {
    super.initState();
    _level = widget.initialLevel;
    _selectedParty = widget.initialLevel > 1 ? kMockDebtors.first : null;
    _selectedCurrency = widget.initialLevel == 3
        ? kMockDebtors.first.currencies.first
        : null;
  }

  void _goBack() {
    if (_level == 3) {
      setState(() {
        _level = 2;
        _selectedCurrency = null;
      });
    } else if (_level == 2) {
      setState(() {
        _level = 1;
        _selectedParty = null;
      });
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = switch (_level) {
      2 => _selectedParty?.name ?? 'Currencies',
      3 => '${_selectedCurrency?.code ?? 'USD'} Statement',
      _ => 'Debtors Analysis',
    };
    final subtitle = switch (_level) {
      2 => _selectedParty?.accountNo ?? '',
      3 => '${_selectedParty?.name} • ${_selectedParty?.accountNo}',
      _ => 'Analytical Reports • USD Base',
    };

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
                title: title,
                subtitle: subtitle,
                onBack: _goBack,
                trailing: [
                  AlabasterCircleButton(
                    icon: LucideIcons.slidersHorizontal,
                    tooltip: 'Filter Report',
                    onTap: () async {
                      final next = await showReportFilterSheet(
                        context,
                        initial: _filter,
                      );
                      if (next != null) setState(() => _filter = next);
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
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
                  if (_level == 1) _buildLevel1(context),
                  if (_level == 2) _buildLevel2(context),
                  if (_level == 3) _buildLevel3(context),
                ],
              ),
            ),
            if (_level == 3 && _selectedCurrency != null)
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
                          Text('Ending Balance', style: textTheme.bodySmall),
                          Text(
                            _selectedCurrency!.endingBalance,
                            style: AppTypography.monoLg(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => showExportPreviewSheet(
                        context,
                        title: 'Account Statement PDF',
                        subtitle:
                            '${_selectedParty?.name ?? ''} • ${_selectedCurrency!.code}',
                        qrPayload:
                            'eurocloud://statement?acct=${_selectedParty?.accountNo}&curr=${_selectedCurrency!.code}&bal=${_selectedCurrency!.endingBalance}',
                        summaryRows: [
                          ('Account', _selectedParty?.accountNo ?? ''),
                          ('Currency', _selectedCurrency!.code),
                          ('Opening', _selectedCurrency!.openingBalance),
                          ('Ending Balance', _selectedCurrency!.endingBalance),
                        ],
                        exportText:
                            'Statement ${_selectedParty?.name} (${_selectedParty?.accountNo}) | ${_selectedCurrency!.code} | Ending: ${_selectedCurrency!.endingBalance}',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(140, 48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.download, size: 16),
                      label: const Text('Export PDF'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevel1(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final q = _search.toLowerCase();
    final filtered = kMockDebtors
        .where(
          (p) =>
              q.isEmpty ||
              p.name.toLowerCase().contains(q) ||
              p.accountNo.toLowerCase().contains(q),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.royalViolet,
                AppColors.electricViolet,
                AppColors.softLilac,
              ],
            ),
            borderRadius: AppRadii.cardRadius,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adjusting Balance',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        r'$64,820.00',
                        style: textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const StatusBadge(
                label: 'Net Debit',
                tone: StatusBadgeTone.metal,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AlabasterCard(
                backgroundColor: colors.negativeTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Debtor', style: textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      r'$118,450.00',
                      style: AppTypography.monoLg(color: colors.negative),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AlabasterCard(
                backgroundColor: colors.positiveTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Creditor', style: textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      r'$53,630.00',
                      style: AppTypography.monoLg(
                        color: colors.positive,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'Search name or account (e.g. 14101002)...',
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Counterparties',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            StatusBadge(
              label: '${filtered.length} Accounts',
              tone: StatusBadgeTone.neutral,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...filtered.map((party) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AlabasterCard(
              onTap: () => setState(() {
                _selectedParty = party;
                _level = 2;
              }),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(party.name, style: textTheme.titleMedium),
                        Text(
                          party.accountNo,
                          style: AppTypography.monoMd(
                            color: colors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        party.balance,
                        style: AppTypography.monoMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: 4),
                      StatusBadge.fromStatus(party.side),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLevel2(BuildContext context) {
    final party = _selectedParty!;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.royalViolet,
                AppColors.electricViolet,
                AppColors.softLilac,
              ],
            ),
            borderRadius: AppRadii.cardRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    party.accountNo,
                    style: AppTypography.monoMd(color: Colors.white70),
                  ),
                  StatusBadge.fromStatus(party.side),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                party.name,
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Total Adjusting Balance',
                style: textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
              Text(
                party.balance,
                style: textTheme.displayMedium?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...party.currencies.map((curr) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AlabasterCard(
              onTap: () => setState(() {
                _selectedCurrency = curr;
                _level = 3;
              }),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        curr.flagEmoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(curr.code, style: textTheme.titleMedium),
                            Text(curr.name, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons.chevronRight, size: 18),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Divider(),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Native Balance', style: textTheme.bodySmall),
                            Text(
                              curr.nativeBalance,
                              style: AppTypography.monoMd(
                                color: context.appColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Adjusting Balance',
                              style: textTheme.bodySmall,
                            ),
                            Text(
                              curr.adjustingBalance,
                              style: AppTypography.monoMd(
                                color: context.appColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLevel3(BuildContext context) {
    final curr = _selectedCurrency!;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlabasterCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Opening Balance (01 Dec)',
                      style: textTheme.bodySmall,
                    ),
                    Text(
                      curr.openingBalance,
                      style: AppTypography.monoLg(color: colors.onSurface),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Print Statement',
                onPressed: () => showExportPreviewSheet(
                  context,
                  title: 'Printable Ledger Statement',
                  subtitle: '${_selectedParty?.name ?? ''} • ${curr.code}',
                  summaryRows: [
                    ('Opening Balance', curr.openingBalance),
                    ('Ending Balance', curr.endingBalance),
                    ('Entries', '${curr.entries.length}'),
                  ],
                  exportText:
                      'Ledger ${curr.code} | Opening: ${curr.openingBalance} | Ending: ${curr.endingBalance}',
                ),
                icon: const Icon(LucideIcons.printer, size: 18),
              ),
              IconButton(
                tooltip: 'Share QR',
                onPressed: () => showExportPreviewSheet(
                  context,
                  title: 'Statement QR Code',
                  subtitle: '${_selectedParty?.accountNo ?? ''} • ${curr.code}',
                  qrPayload:
                      'eurocloud://statement?acct=${_selectedParty?.accountNo}&curr=${curr.code}&bal=${curr.endingBalance}',
                  summaryRows: [
                    ('Counterparty', _selectedParty?.name ?? ''),
                    ('Currency', curr.code),
                    ('Ending Balance', curr.endingBalance),
                  ],
                  exportText:
                      'QR Statement ${_selectedParty?.accountNo} | ${curr.code} ${curr.endingBalance}',
                ),
                icon: const Icon(LucideIcons.qrCode, size: 18),
              ),
              StatusBadge(
                label: '${curr.flagEmoji} ${curr.code}',
                tone: StatusBadgeTone.neutral,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Statement Entries',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text('Dec 2026', style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...curr.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AlabasterCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                e.date,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: StatusBadge(
                                label: e.typeRef,
                                tone: StatusBadgeTone.neutral,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(e.description, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        e.signedAmount,
                        style: AppTypography.monoMd(
                          color: e.isPositive
                              ? colors.primary
                              : colors.negative,
                        ),
                      ),
                      Text(e.runningBalance, style: textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
