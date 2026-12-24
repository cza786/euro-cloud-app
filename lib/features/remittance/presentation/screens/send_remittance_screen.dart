import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/tabular_amount_text.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/remittance/data/remittance_model.dart';
import 'package:eurocloud/features/remittance/domain/remittance_validators.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:eurocloud/features/remittance/presentation/providers/send_wizard_provider.dart';
import 'package:eurocloud/features/remittance/presentation/widgets/receipt_share_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 3-Step Send Remittance Wizard combining `receipt_remittance_alabaster`,
/// `remittance_review_step_2_alabaster`, and `digital_receipt_step_3_alabaster`.
class SendRemittanceScreen extends ConsumerStatefulWidget {
  const SendRemittanceScreen({super.key});

  @override
  ConsumerState<SendRemittanceScreen> createState() =>
      _SendRemittanceScreenState();
}

class _SendRemittanceScreenState extends ConsumerState<SendRemittanceScreen> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _commCtrl;
  late final TextEditingController _destSearchCtrl;

  static const _destinations = [
    ('Turkey — Istanbul (Fatih)', 'Istanbul, TR'),
    ('Syria — Damascus (Al-Hariqa)', 'Damascus, SY'),
    ('UAE — Dubai (Deira Desk)', 'Dubai, AE'),
  ];

  @override
  void initState() {
    super.initState();
    final draft = ref.read(sendWizardProvider).draft;
    _amountCtrl = TextEditingController(text: draft.amount.toStringAsFixed(2));
    _commCtrl = TextEditingController(
      text: draft.commissionAmount.toStringAsFixed(2),
    );
    _destSearchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _commCtrl.dispose();
    _destSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateContactSheet(String role) async {
    final firstCtrl = TextEditingController();
    final fatherCtrl = TextEditingController();
    final lastCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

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
        return Padding(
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
                  Text(
                    'New $role',
                    style: Theme.of(sheetCtx).textTheme.headlineMedium,
                  ),
                  AlabasterCircleButton(
                    icon: LucideIcons.x,
                    onTap: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: firstCtrl,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: fatherCtrl,
                decoration: const InputDecoration(labelText: 'Father Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: lastCtrl,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () {
                  final full = [
                    firstCtrl.text,
                    fatherCtrl.text,
                    lastCtrl.text,
                  ].where((s) => s.trim().isNotEmpty).join(' ');
                  if (full.isNotEmpty) {
                    final draft = ref.read(sendWizardProvider).draft;
                    final phone = phoneCtrl.text.trim();
                    final notifier = ref.read(sendWizardProvider.notifier);
                    if (role == 'Sender') {
                      notifier.addAndSelectSender(
                        RemittanceContact(
                          name: full,
                          phone: phone.isEmpty ? draft.senderPhone : phone,
                        ),
                      );
                    } else {
                      notifier.addAndSelectBeneficiary(
                        RemittanceContact(
                          name: full,
                          phone: phone.isEmpty ? draft.beneficiaryPhone : phone,
                        ),
                      );
                    }
                  }
                  Navigator.of(sheetCtx).pop();
                  showAlabasterToast(context, '$role contact saved');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: context.appColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Save Contact'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final wiz = ref.watch(sendWizardProvider);
    final notifier = ref.read(sendWizardProvider.notifier);
    final draft = wiz.draft;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = switch (wiz.wizardStep) {
      0 => 'Receipt Remittance',
      1 => 'Review Transfer',
      _ => 'Digital Receipt',
    };
    final subtitle = switch (wiz.wizardStep) {
      0 => 'Outbound Transfer • Aleppo HQ',
      1 => 'Verify amounts & routing before lock',
      _ => null,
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
                    title: title,
                    subtitle: subtitle,
                    onBack: wiz.wizardStep == 2
                        ? null
                        : () {
                            if (wiz.wizardStep == 1 || wiz.detailsSubTab > 0) {
                              notifier.goBackStep();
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
                    currentStep: wiz.wizardStep,
                    progressOverride: wiz.progressFraction,
                  ),
                  if (wiz.wizardStep == 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SlidingPillTabs(
                      tabs: const ['Info', 'People', 'Pay-In', 'Routing'],
                      selectedIndex: wiz.detailsSubTab,
                      onChanged: notifier.setDetailsTab,
                    ),
                  ],
                ],
              ),
            ),

            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  if (wiz.wizardStep == 0)
                    _buildStep1SubTab(context, wiz, notifier)
                  else if (wiz.wizardStep == 1)
                    _buildStep2Review(context, draft, notifier)
                  else
                    ReceiptShareCard(
                      draft: draft,
                      receiptNo: wiz.generatedReceiptNo,
                      pinCode: wiz.generatedPin,
                      onNewTransfer: () {
                        notifier.resetWizard();
                        _amountCtrl.text = '2500.00';
                        _commCtrl.text = '15.00';
                      },
                    ),
                ],
              ),
            ),

            // Sticky Footer
            if (wiz.wizardStep < 2)
              Container(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                decoration: BoxDecoration(
                  color: colors.surfaceCard.withValues(alpha: 0.94),
                  border: Border(top: BorderSide(color: colors.outline)),
                ),
                child: wiz.wizardStep == 0
                    ? Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Net Total', style: textTheme.bodySmall),
                                TabularAmountText(
                                  '${draft.currencyPrefix}${RemittanceDraft.formatMoney(draft.netTotal)}',
                                  style: textTheme.headlineMedium,
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () {
                              final err =
                                  RemittanceValidators.validateSendAmount(
                                    draft.amount,
                                    draft.commissionAmount,
                                  );
                              if (err != null) {
                                showAlabasterToast(context, err);
                                return;
                              }
                              notifier.continueForward();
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
                      )
                    : FilledButton.icon(
                        onPressed: () {
                          ref
                              .read(payoutQueueProvider.notifier)
                              .enqueueOutgoingRemittance(
                                generalNo: wiz.generatedReceiptNo,
                                draft: draft,
                              );
                          ref
                              .read(accountingEngineProvider.notifier)
                              .postOperation(
                                voucherPrefix: 'RMT',
                                title: 'Send Remit • ${draft.beneficiaryName}',
                                routeSubtitle:
                                    '${wiz.generatedReceiptNo} → ${draft.destinationShort}',
                                debitAccount: draft.receiptAccount,
                                creditAccount: '2110 • Outgoing Remittances',
                                currency: draft.currencyCode,
                                amount: draft.netTotal,
                                isIncoming: true,
                                operationType: 'Remittance',
                                feeUsd: draft.commissionAmount,
                              );
                          showAlabasterToast(
                            context,
                            'Remittance confirmed & posted (${wiz.generatedReceiptNo})',
                          );
                          notifier.continueForward();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(50),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(
                          LucideIcons.chevronsRight,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: Text(
                          'Confirm & Save Transfer • ${draft.currencyPrefix}${RemittanceDraft.formatMoney(draft.netTotal)}',
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactDropdown({
    required String role,
    required IconData icon,
    required List<RemittanceContact> contacts,
    required RemittanceContact selected,
    required ValueChanged<RemittanceContact> onChanged,
  }) {
    final options = contacts.contains(selected)
        ? contacts
        : [...contacts, selected];

    return DropdownButtonFormField<RemittanceContact>(
      key: ValueKey('contact-$role-${selected.name}-${selected.phone}'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Select $role',
        prefixIcon: Icon(icon, size: 18),
      ),
      items: options
          .map(
            (contact) => DropdownMenuItem<RemittanceContact>(
              value: contact,
              child: Text(
                contact.displayLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (contact) {
        if (contact != null) onChanged(contact);
      },
    );
  }

  Widget _buildStep1SubTab(
    BuildContext context,
    SendWizardState wiz,
    SendWizardNotifier notifier,
  ) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final draft = wiz.draft;

    switch (wiz.detailsSubTab) {
      case 0: // Info
        final destQuery = _destSearchCtrl.text.trim().toLowerCase();
        final filteredDest = _destinations
            .where(
              (d) =>
                  destQuery.isEmpty ||
                  d.$1.toLowerCase().contains(destQuery) ||
                  d.$2.toLowerCase().contains(destQuery),
            )
            .toList();

        return Column(
          children: [
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send Amount', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTypography.monoLg(color: colors.onSurface),
                    decoration: InputDecoration(
                      prefixText: draft.currencyPrefix,
                      hintText: '0.00',
                    ),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0;
                      notifier.updateDraft(draft.copyWith(amount: parsed));
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children:
                        [
                          ('SYP', '🇸🇾 SYP'),
                          ('USD', '🇺🇸 USD'),
                          ('TRY', '🇹🇷 TRY'),
                          ('EUR', '🇪🇺 EUR'),
                        ].map((c) {
                          final active = draft.currencyCode == c.$1;
                          return ChoiceChip(
                            label: Text(c.$2),
                            selected: active,
                            onSelected: (_) => notifier.updateDraft(
                              draft.copyWith(
                                currencyCode: c.$1,
                                commissionCurrency: c.$1,
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceInput,
                      borderRadius: AppRadii.pillRadius,
                    ),
                    child: Text(
                      'Source: Aleppo HQ • Main Cashbox',
                      style: textTheme.bodySmall,
                    ),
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
                          'Destination Country / City',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(
                        label: draft.destinationShort,
                        tone: StatusBadgeTone.positive,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _destSearchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search country or city',
                      prefixIcon: Icon(LucideIcons.search, size: 18),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...filteredDest.map((d) {
                    final selected = draft.destinationCountryCity == d.$1;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.inputRadius,
                      ),
                      tileColor: selected ? colors.positiveTint : null,
                      title: Text(d.$1, style: textTheme.labelLarge),
                      trailing: selected
                          ? const Icon(
                              LucideIcons.check,
                              color: AppColors.mintEmerald,
                            )
                          : null,
                      onTap: () => notifier.updateDraft(
                        draft.copyWith(
                          destinationCountryCity: d.$1,
                          destinationShort: d.$2,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );

      case 1: // People
        final selectedSender = RemittanceContact(
          name: draft.senderName,
          phone: draft.senderPhone,
        );
        final selectedBeneficiary = RemittanceContact(
          name: draft.beneficiaryName,
          phone: draft.beneficiaryPhone,
        );

        return Column(
          children: [
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Sender', style: textTheme.titleMedium),
                      TextButton(
                        onPressed: () => _openCreateContactSheet('Sender'),
                        child: const Text('+ Create New'),
                      ),
                    ],
                  ),
                  _buildContactDropdown(
                    role: 'Sender',
                    icon: LucideIcons.userCheck,
                    contacts: wiz.senders,
                    selected: selectedSender,
                    onChanged: notifier.selectSender,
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
                      Text('Beneficiary', style: textTheme.titleMedium),
                      TextButton(
                        onPressed: () => _openCreateContactSheet('Beneficiary'),
                        child: const Text('+ Create New'),
                      ),
                    ],
                  ),
                  _buildContactDropdown(
                    role: 'Beneficiary',
                    icon: LucideIcons.user,
                    contacts: wiz.beneficiaries,
                    selected: selectedBeneficiary,
                    onChanged: notifier.selectBeneficiary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: draft.purpose,
                    decoration: const InputDecoration(
                      labelText: 'Purpose of Remittance',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Trade Settlement',
                        child: Text('Trade Settlement'),
                      ),
                      DropdownMenuItem(
                        value: 'Unknown',
                        child: Text('Unknown'),
                      ),
                      DropdownMenuItem(
                        value: 'Family Support',
                        child: Text('Family Support'),
                      ),
                      DropdownMenuItem(
                        value: 'Personal remittances',
                        child: Text('Personal remittances'),
                      ),
                      DropdownMenuItem(
                        value: "Workers' remittances",
                        child: Text("Workers' remittances"),
                      ),
                      DropdownMenuItem(
                        value: 'Retirement pensions',
                        child: Text('Retirement pensions'),
                      ),
                      DropdownMenuItem(
                        value: 'Help - Donation',
                        child: Text('Help - Donation'),
                      ),
                      DropdownMenuItem(
                        value: 'Tuition fees',
                        child: Text('Tuition fees'),
                      ),
                      DropdownMenuItem(
                        value: 'Treatment',
                        child: Text('Treatment'),
                      ),
                      DropdownMenuItem(
                        value: 'Rent Payment',
                        child: Text('Rent Payment'),
                      ),
                      DropdownMenuItem(
                        value: 'Subscription payment',
                        child: Text('Subscription payment'),
                      ),
                      DropdownMenuItem(
                        value: 'Invoice payment',
                        child: Text('Invoice payment'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        notifier.updateDraft(draft.copyWith(purpose: v));
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        );

      case 2: // Pay-In
        return Column(
          children: [
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pay-In Method', style: textTheme.titleMedium),
                      StatusBadge(
                        label: draft.currencyCode,
                        tone: StatusBadgeTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: ['In Cash', 'Check', 'ATM Deposit'].map((m) {
                      return ChoiceChip(
                        label: Text(m),
                        selected: draft.payInMethod == m,
                        onSelected: (_) => notifier.updateDraft(
                          draft.copyWith(payInMethod: m),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: draft.receiptAccount,
                    decoration: const InputDecoration(
                      labelText: 'Receipt Account',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Aleppo HQ — USD Cashbox #01',
                        child: Text('Aleppo HQ — USD Cashbox #01'),
                      ),
                      DropdownMenuItem(
                        value: 'Aleppo HQ — SYP Vault #02',
                        child: Text('Aleppo HQ — SYP Vault #02'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        notifier.updateDraft(draft.copyWith(receiptAccount: v));
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Exchange Rate: 1.0000', style: textTheme.bodySmall),
                      const StatusBadge(
                        label: '1 SY = 1 SY',
                        tone: StatusBadgeTone.neutral,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Receipt Commission', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: ['Unknown', 'Collected', 'We Pay'].map((kind) {
                      return ChoiceChip(
                        label: Text(kind),
                        selected: draft.commissionKind == kind,
                        onSelected: (_) => notifier.updateDraft(
                          draft.copyWith(commissionKind: kind),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _commCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTypography.monoMd(color: colors.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Commission (${draft.commissionCurrency})',
                    ),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0;
                      notifier.updateDraft(
                        draft.copyWith(commissionAmount: parsed),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );

      default: // Routing
        return Column(
          children: [
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Corridor Mechanism', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.xs,
                    crossAxisSpacing: AppSpacing.xs,
                    childAspectRatio: 2.6,
                    children:
                        [
                          'Internal',
                          'Internal - Agent',
                          'External Account',
                          'External Platform',
                          'Temporary Unknown Destination',
                        ].map((mech) {
                          final active = draft.corridorMechanism == mech;
                          return InkWell(
                            onTap: () => notifier.updateDraft(
                              draft.copyWith(corridorMechanism: mech),
                            ),
                            borderRadius: AppRadii.inputRadius,
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? colors.primary
                                    : colors.surfaceInput,
                                borderRadius: AppRadii.inputRadius,
                              ),
                              child: Text(
                                mech,
                                textAlign: TextAlign.center,
                                style: textTheme.labelSmall?.copyWith(
                                  color: active
                                      ? Colors.white
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Delivery Speed', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: ['Minutes', 'Hours', 'Days'].map((spd) {
                      return ChoiceChip(
                        label: Text(spd),
                        selected: draft.deliverySpeed == spd,
                        onSelected: (_) => notifier.updateDraft(
                          draft.copyWith(deliverySpeed: spd),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    initialValue: draft.paymentPointCenter,
                    decoration: const InputDecoration(
                      labelText: 'Payment Point Center',
                      prefixIcon: Icon(LucideIcons.search, size: 18),
                    ),
                    onChanged: (v) => notifier.updateDraft(
                      draft.copyWith(paymentPointCenter: v),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('2FA Security', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: ['Inactive', 'Question', 'OTP Code'].map((sec) {
                      return ChoiceChip(
                        label: Text(sec),
                        selected: draft.twoFactorMode == sec,
                        onSelected: (_) => notifier.updateDraft(
                          draft.copyWith(twoFactorMode: sec),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _buildStep2Review(
    BuildContext context,
    RemittanceDraft draft,
    SendWizardNotifier notifier,
  ) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final p = draft.currencyPrefix;

    return Column(
      children: [
        AlabasterCard(
          child: Column(
            children: [
              _ReviewAmountRow(
                title: 'Net Send',
                subtitle: 'Principal amount',
                amount: '$p${draft.amount.toStringAsFixed(2)}',
              ),
              const Divider(),
              _ReviewAmountRow(
                title: 'Net Receipt + Commission',
                subtitle:
                    'Includes $p${draft.commissionAmount.toStringAsFixed(2)} fee',
                amount: '$p${draft.netTotal.toStringAsFixed(2)}',
                highlight: true,
              ),
              const Divider(),
              _ReviewAmountRow(
                title: 'Net Correspondent + Commission',
                subtitle: 'Settlement at ${draft.destinationShort}',
                amount: '$p${draft.amount.toStringAsFixed(2)}',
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
                  Text('Transfer Flow', style: textTheme.titleMedium),
                  StatusBadge(
                    label: draft.purpose,
                    tone: StatusBadgeTone.positive,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colors.primary,
                    child: Text(
                      draft.senderName.substring(0, 2).toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(draft.senderName, style: textTheme.labelLarge),
                        Text('Aleppo HQ', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      notifier.goBackStep();
                      notifier.setDetailsTab(1);
                    },
                    icon: const Icon(LucideIcons.pencil, size: 16),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    const SizedBox(width: 20),
                    Container(
                      width: 2,
                      height: 22,
                      color: AppColors.mintEmerald,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text('1 SY = 1 SY', style: textTheme.bodySmall),
                  ],
                ),
              ),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colors.primaryTint,
                    child: Text(
                      draft.beneficiaryName.substring(0, 2).toUpperCase(),
                      style: TextStyle(color: colors.primary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.beneficiaryName,
                          style: textTheme.labelLarge,
                        ),
                        Text(
                          draft.destinationShort,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AlabasterCard(
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            children: [
              _GridMeta('Corridor', draft.corridorMechanism),
              _GridMeta('Delivery Speed', draft.deliverySpeed),
              _GridMeta('Payment Point', draft.paymentPointCenter),
              _GridMeta('2FA Security', draft.twoFactorMode),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewAmountRow extends StatelessWidget {
  const _ReviewAmountRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    this.highlight = false,
  });

  final String title;
  final String subtitle;
  final String amount;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.labelLarge),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            amount,
            style: AppTypography.monoMd(
              color: highlight ? colors.primary : colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridMeta extends StatelessWidget {
  const _GridMeta(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelLarge,
        ),
      ],
    );
  }
}
