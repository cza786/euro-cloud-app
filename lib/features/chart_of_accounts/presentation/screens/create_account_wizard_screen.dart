import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/chart_of_accounts/data/coa_node_model.dart';
import 'package:eurocloud/features/chart_of_accounts/data/coa_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 3-Step Add Account Wizard matching `add_account_3_step_wizard_alabaster`.
class CreateAccountWizardScreen extends ConsumerStatefulWidget {
  const CreateAccountWizardScreen({super.key});

  @override
  ConsumerState<CreateAccountWizardScreen> createState() =>
      _CreateAccountWizardScreenState();
}

class _CreateAccountWizardScreenState
    extends ConsumerState<CreateAccountWizardScreen> {
  int _step = 0; // 0=Info, 1=Security, 2=Limits
  String _parentKey = '10101';
  bool _activeAccount = true;
  String _branch = 'Aleppo HQ';
  bool _mainBranch = true;
  String _secretDegree = 'Normal';
  String _specializedTo = 'Treasury Manager';
  String _closingAccount = 'Balance Sheet (Assets)';
  String _valuationCurrency = 'USD';
  final Set<String> _allowedCurrencies = {'USD', 'SYP'};
  String _executeOn = 'Debit';
  bool _allowLimitException = false;
  bool _limitOnEquivalent = false;
  bool _currencyLimitActive = true;
  bool _branchActive = true;
  bool _saved = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _limitCtrl;

  static const _parentMeta = {
    '10101': ('10101 • Cash & Vaults', 'L4', '10101003'),
    '10102': ('10102 • Debtors & Agents', 'L4', '10102002'),
    '201': ('201 • Payables & Settlements', 'L3', '20102'),
  };

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: 'Gaziantep Treasury Box');
    _descCtrl = TextEditingController();
    _limitCtrl = TextEditingController(text: '250000');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final meta = _parentMeta[_parentKey]!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final subtitle = switch (_step) {
      0 => 'Step 1 of 3 • Account Info',
      1 => 'Step 2 of 3 • Branches & Security',
      _ => 'Step 3 of 3 • Currencies & Limits',
    };

    final ctaLabel = switch (_step) {
      0 => 'Continue to Security',
      1 => 'Continue to Currencies',
      _ => 'Save Account',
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
              child: Column(
                children: [
                  AlabasterPageHeader(
                    title: 'Add Account',
                    subtitle: subtitle,
                    onBack: () {
                      if (_step > 0) {
                        setState(() => _step--);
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
                  ThreeStepWizardProgress(
                    currentStep: _step,
                    labels: const ['1. Info', '2. Security', '3. Limits'],
                    onStepTap: (i) => setState(() => _step = i),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (_saved) ...[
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
                            child: Text(
                              'Account ${meta.$3} added to Chart of Accounts',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.positive,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (_step == 0)
                    AlabasterCard(
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _parentKey,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Parent Account',
                            ),
                            items: _parentMeta.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(e.value.$1),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _parentKey = v);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(child: _AutoField('Level', meta.$2)),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                flex: 2,
                                child: _AutoField('Account No.', meta.$3),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Account Name',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _descCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              hintText: 'Optional ledger description...',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Active Account',
                              style: textTheme.titleMedium,
                            ),
                            value: _activeAccount,
                            onChanged: (v) =>
                                setState(() => _activeAccount = v),
                          ),
                        ],
                      ),
                    )
                  else if (_step == 1)
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _branch,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Branch',
                            ),
                            items:
                                const [
                                      'Aleppo HQ',
                                      'Damascus Main',
                                      'Gaziantep Desk',
                                    ]
                                    .map(
                                      (b) => DropdownMenuItem(
                                        value: b,
                                        child: Text(b),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _branch = v);
                            },
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Main Branch',
                              style: textTheme.titleMedium,
                            ),
                            value: _mainBranch,
                            onChanged: (v) => setState(() => _mainBranch = v),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text('Secret Degree', style: textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children:
                                [
                                  'Normal',
                                  'Middle',
                                  'High',
                                  'System administrator',
                                ].map((deg) {
                                  final active = _secretDegree == deg;
                                  return ChoiceChip(
                                    label: Text(deg),
                                    selected: active,
                                    onSelected: (_) =>
                                        setState(() => _secretDegree = deg),
                                  );
                                }).toList(),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Branch Active',
                              style: textTheme.titleMedium,
                            ),
                            value: _branchActive,
                            onChanged: (v) => setState(() => _branchActive = v),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            initialValue: _specializedTo,
                            decoration: const InputDecoration(
                              labelText: 'Specialized To',
                            ),
                            items:
                                const [
                                      'Treasury Manager',
                                      'Branch Accountant',
                                      'All Authorized Tellers',
                                    ]
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _specializedTo = v);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          DropdownButtonFormField<String>(
                            initialValue: _closingAccount,
                            decoration: const InputDecoration(
                              labelText: 'Closing Account',
                            ),
                            items:
                                const [
                                      'Balance Sheet (Assets)',
                                      'Income Statement (P&L)',
                                      '3200 • Retained Earnings',
                                    ]
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _closingAccount = v);
                              }
                            },
                          ),
                        ],
                      ),
                    )
                  else
                    AlabasterCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _valuationCurrency,
                            decoration: const InputDecoration(
                              labelText: 'Valuation Currency',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'USD',
                                child: Text('🇺🇸 USD • US Dollar'),
                              ),
                              DropdownMenuItem(
                                value: 'SYP',
                                child: Text('🇸🇾 SYP • Syrian Pound'),
                              ),
                              DropdownMenuItem(
                                value: 'TRY',
                                child: Text('🇹🇷 TRY • Turkish Lira'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _valuationCurrency = v);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Allowed Currencies',
                                style: textTheme.labelLarge,
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    if (_allowedCurrencies.length == 4) {
                                      _allowedCurrencies.clear();
                                    } else {
                                      _allowedCurrencies.addAll([
                                        'USD',
                                        'SYP',
                                        'TRY',
                                        'EUR',
                                      ]);
                                    }
                                  });
                                },
                                child: Text(
                                  _allowedCurrencies.length == 4
                                      ? 'Clear All'
                                      : 'Select All',
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children:
                                [
                                  ('USD', '🇺🇸 USD'),
                                  ('SYP', '🇸🇾 SYP'),
                                  ('TRY', '🇹🇷 TRY'),
                                  ('EUR', '🇪🇺 EUR'),
                                ].map((c) {
                                  final checked = _allowedCurrencies.contains(
                                    c.$1,
                                  );
                                  return FilterChip(
                                    label: Text(c.$2),
                                    selected: checked,
                                    onSelected: (sel) {
                                      setState(() {
                                        if (sel) {
                                          _allowedCurrencies.add(c.$1);
                                        } else {
                                          _allowedCurrencies.remove(c.$1);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _limitCtrl,
                            keyboardType: TextInputType.number,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Balance Limit (USD)',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Execute On', style: textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: ['Debit', 'Credit'].map((side) {
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(side),
                                    selected: _executeOn == side,
                                    onSelected: (_) =>
                                        setState(() => _executeOn = side),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Activate Limit on Equivalent Currency',
                              style: textTheme.titleMedium,
                            ),
                            value: _limitOnEquivalent,
                            onChanged: (v) =>
                                setState(() => _limitOnEquivalent = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Allow Limit Exception',
                              style: textTheme.titleMedium,
                            ),
                            value: _allowLimitException,
                            onChanged: (v) =>
                                setState(() => _allowLimitException = v),
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Active', style: textTheme.titleMedium),
                            value: _currencyLimitActive,
                            onChanged: (v) =>
                                setState(() => _currencyLimitActive = v),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: FilledButton(
                onPressed: () {
                  if (_step < 2) {
                    setState(() => _step++);
                  } else {
                    final levelNum = int.tryParse(meta.$2.replaceAll('L', '')) ?? 4;
                    ref.read(coaTreeProvider.notifier).addAccount(
                          parentCode: _parentKey,
                          newNode: CoaNode(
                            code: meta.$3,
                            name: _nameCtrl.text.trim().isEmpty
                                ? 'New Treasury Account'
                                : _nameCtrl.text.trim(),
                            level: levelNum,
                          ),
                        );
                    setState(() => _saved = true);
                    showAlabasterToast(context, 'Account ${meta.$3} saved');
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: Text(ctaLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoField extends StatelessWidget {
  const _AutoField(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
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
          Text(value, style: AppTypography.monoMd(color: colors.onSurface)),
        ],
      ),
    );
  }
}
