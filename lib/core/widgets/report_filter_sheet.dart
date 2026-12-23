import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Unified filter state matching `advanced_report_filter_sheet_alabaster`.
@immutable
class ReportFilterState {
  const ReportFilterState({
    this.dateFrom = '2026-12-01',
    this.dateTo = '2026-12-22',
    this.valuationCurrency = 'USD',
    this.currencies = const {'USD', 'SYP', 'TRY', 'EUR'},
    this.branches = const {'Aleppo HQ', 'Damascus Main'},
    this.costCenters = const {'Treasury'},
    this.operations = const {'Daily Voucher', 'Receipt', 'Payment'},
  });

  final String dateFrom;
  final String dateTo;
  final String valuationCurrency;
  final Set<String> currencies;
  final Set<String> branches;
  final Set<String> costCenters;
  final Set<String> operations;

  int get totalActiveCount =>
      currencies.length +
      branches.length +
      costCenters.length +
      operations.length;

  String get summaryScope =>
      '$dateFrom → $dateTo • Valuation: $valuationCurrency • ${currencies.length} Currencies';

  ReportFilterState copyWith({
    String? dateFrom,
    String? dateTo,
    String? valuationCurrency,
    Set<String>? currencies,
    Set<String>? branches,
    Set<String>? costCenters,
    Set<String>? operations,
  }) {
    return ReportFilterState(
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      valuationCurrency: valuationCurrency ?? this.valuationCurrency,
      currencies: currencies ?? this.currencies,
      branches: branches ?? this.branches,
      costCenters: costCenters ?? this.costCenters,
      operations: operations ?? this.operations,
    );
  }
}

/// Opens the Alabaster Advanced Report Filter Bottom Sheet.
Future<ReportFilterState?> showReportFilterSheet(
  BuildContext context, {
  required ReportFilterState initial,
}) {
  return showModalBottomSheet<ReportFilterState>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (ctx) => _ReportFilterSheet(initial: initial),
  );
}

class _ReportFilterSheet extends StatefulWidget {
  const _ReportFilterSheet({required this.initial});

  final ReportFilterState initial;

  @override
  State<_ReportFilterSheet> createState() => _ReportFilterSheetState();
}

class _ReportFilterSheetState extends State<_ReportFilterSheet> {
  late ReportFilterState _state;

  static const _allCurrencies = [
    ('USD', '🇺🇸 USD'),
    ('SYP', '🇸🇾 SYP'),
    ('TRY', '🇹🇷 TRY'),
    ('EUR', '🇪🇺 EUR'),
    ('GBP', '🇬🇧 GBP'),
    ('AED', '🇦🇪 AED'),
  ];

  static const _allBranches = [
    'Aleppo HQ',
    'Damascus Main',
    'Gaziantep',
    'Istanbul',
  ];

  static const _allCostCenters = [
    ('Treasury', 'General Treasury'),
    ('Remittance', 'Remittance Ops'),
    ('FX', 'FX Desk'),
  ];

  static const _allOperations = [
    ('Daily Voucher', 'Daily Voucher'),
    ('Receipt', 'Receipt Voucher'),
    ('Payment', 'Payment Voucher'),
    ('FX Adjust', 'FX Adjustment'),
    ('Remittance', 'Remittance'),
  ];

  @override
  void initState() {
    super.initState();
    _state = widget.initial;
  }

  void _toggleItem(
    Set<String> current,
    String value,
    void Function(Set<String>) apply,
  ) {
    final next = Set<String>.from(current);
    if (next.contains(value)) {
      next.remove(value);
    } else {
      next.add(value);
    }
    setState(() => apply(next));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final allSelected = _state.currencies.length == _allCurrencies.length;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.94,
      minChildSize: 0.55,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.outline,
                      borderRadius: AppRadii.pillRadius,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter Report', style: textTheme.headlineMedium),
                      TextButton(
                        onPressed: () =>
                            setState(() => _state = const ReportFilterState()),
                        child: Text(
                          'Reset All',
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.negative,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  // Date Range
                  Row(
                    children: [
                      Expanded(
                        child: _DateField(
                          label: 'Date From',
                          value: _state.dateFrom,
                          onChanged: (v) => setState(
                            () => _state = _state.copyWith(dateFrom: v),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _DateField(
                          label: 'Date To',
                          value: _state.dateTo,
                          onChanged: (v) => setState(
                            () => _state = _state.copyWith(dateTo: v),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Currency Valuation
                  Text('Currency Valuation', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    initialValue: _state.valuationCurrency,
                    items: const [
                      DropdownMenuItem(
                        value: 'USD',
                        child: Text('🇺🇸 USD • US Dollar (Base)'),
                      ),
                      DropdownMenuItem(
                        value: 'SYP',
                        child: Text('🇸🇾 SYP • Syrian Pound'),
                      ),
                      DropdownMenuItem(
                        value: 'EUR',
                        child: Text('🇪🇺 EUR • Euro'),
                      ),
                      DropdownMenuItem(
                        value: 'TRY',
                        child: Text('🇹🇷 TRY • Turkish Lira'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(
                          () => _state = _state.copyWith(valuationCurrency: v),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Currencies
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Currencies', style: textTheme.labelLarge),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _state = _state.copyWith(
                              currencies: allSelected
                                  ? <String>{}
                                  : _allCurrencies.map((e) => e.$1).toSet(),
                            );
                          });
                        },
                        child: Text(allSelected ? 'Clear All' : 'Select All'),
                      ),
                    ],
                  ),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.xs,
                    crossAxisSpacing: AppSpacing.xs,
                    childAspectRatio: 2.3,
                    children: _allCurrencies.map((c) {
                      final active = _state.currencies.contains(c.$1);
                      return _FilterChipButton(
                        label: c.$2,
                        active: active,
                        onTap: () => _toggleItem(
                          _state.currencies,
                          c.$1,
                          (next) => _state = _state.copyWith(currencies: next),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Branches
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Branches', style: textTheme.labelLarge),
                      Text(
                        '${_state.branches.length} selected',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: _allBranches.map((b) {
                      return _FilterChipButton(
                        label: b,
                        active: _state.branches.contains(b),
                        onTap: () => _toggleItem(
                          _state.branches,
                          b,
                          (next) => _state = _state.copyWith(branches: next),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Cost Center
                  Text('Cost Center', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: _allCostCenters.map((cc) {
                      return _FilterChipButton(
                        label: cc.$2,
                        active: _state.costCenters.contains(cc.$1),
                        onTap: () => _toggleItem(
                          _state.costCenters,
                          cc.$1,
                          (next) => _state = _state.copyWith(costCenters: next),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Accounting Operations
                  Text('Accounting Operations', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: _allOperations.map((op) {
                      return _FilterChipButton(
                        label: op.$2,
                        active: _state.operations.contains(op.$1),
                        onTap: () => _toggleItem(
                          _state.operations,
                          op.$1,
                          (next) => _state = _state.copyWith(operations: next),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Sticky Apply CTA
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: SafeArea(
                top: false,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_state),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.check, size: 18),
                      const SizedBox(width: AppSpacing.xs),
                      const Text('Apply Filters'),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: AppRadii.pillRadius,
                        ),
                        child: Text(
                          '${_state.totalActiveCount}',
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () async {
        final parsed = DateTime.tryParse(value) ?? DateTime(2026, 12, 22);
        final picked = await showDatePicker(
          context: context,
          initialDate: parsed,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          final formatted =
              '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
          onChanged(formatted);
        }
      },
      borderRadius: AppRadii.inputRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surfaceInput,
          borderRadius: AppRadii.inputRadius,
          border: Border.all(color: colors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.labelSmall),
            const SizedBox(height: 2),
            Text(value, style: textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: active ? colors.primary : colors.surfaceInput,
          borderRadius: AppRadii.pillRadius,
          border: Border.all(
            color: active ? colors.primary : colors.outline,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(
            color: active ? Colors.white : colors.onSurface,
          ),
        ),
      ),
    );
  }
}
