import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class SelectableAccountOption {
  const SelectableAccountOption({
    required this.code,
    required this.name,
    this.secretDegree = 1,
    this.currency = 'USD',
  });

  final String code;
  final String name;

  /// 1 = Normal, 2 = Middle, 3 = High
  final int secretDegree;
  final String currency;

  String get displayLabel => '$code • $name';
}

const List<SelectableAccountOption> kDefaultAccountOptions = [
  SelectableAccountOption(code: '1010', name: 'Aleppo Cashbox USD'),
  SelectableAccountOption(
    code: '1020',
    name: 'Damascus Vault USD',
    secretDegree: 2,
  ),
  SelectableAccountOption(
    code: '1015',
    name: 'Main Treasury SYP',
    currency: 'SYP',
    secretDegree: 2,
  ),
  SelectableAccountOption(code: '2040', name: 'Agent Payable — Gaziantep'),
  SelectableAccountOption(
    code: '3200',
    name: 'Retained Treasury Reserves',
    secretDegree: 3,
  ),
  SelectableAccountOption(code: '4100', name: 'Remittance Fee Revenue'),
  SelectableAccountOption(code: '5120', name: 'Correspondent Bank Charges'),
];

/// Searchable Chart-of-Accounts selector respecting user Secret Degree clearance.
class AccountSelectorField extends StatelessWidget {
  const AccountSelectorField({
    required this.label,
    required this.selectedAccount,
    required this.userRole,
    required this.onSelected,
    super.key,
    this.options = kDefaultAccountOptions,
  });

  final String label;
  final SelectableAccountOption selectedAccount;
  final ErpRole userRole;
  final ValueChanged<SelectableAccountOption> onSelected;
  final List<SelectableAccountOption> options;

  Future<void> _openPicker(BuildContext context) async {
    final visible = options
        .where((o) => o.secretDegree <= userRole.secretDegreeClearance)
        .toList();

    final picked = await showModalBottomSheet<SelectableAccountOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (ctx) => _AccountSearchSheet(
        title: label,
        options: visible,
        selectedCode: selectedAccount.code,
      ),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => _openPicker(context),
      borderRadius: AppRadii.inputRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceInput,
          borderRadius: AppRadii.inputRadius,
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.labelSmall),
                  const SizedBox(height: 2),
                  Text(
                    selectedAccount.displayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge,
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronsUpDown,
              size: 18,
              color: colors.onSurfaceMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSearchSheet extends StatefulWidget {
  const _AccountSearchSheet({
    required this.title,
    required this.options,
    required this.selectedCode,
  });

  final String title;
  final List<SelectableAccountOption> options;
  final String selectedCode;

  @override
  State<_AccountSearchSheet> createState() => _AccountSearchSheetState();
}

class _AccountSearchSheetState extends State<_AccountSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final filtered = widget.options.where((o) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return o.code.toLowerCase().contains(q) ||
          o.name.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.88,
      builder: (context, controller) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(widget.title, style: textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search account code or title...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView.separated(
                controller: controller,
                itemCount: filtered.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final selected = item.code == widget.selectedCode;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.inputRadius,
                      side: BorderSide(
                        color: selected ? colors.primary : colors.outline,
                      ),
                    ),
                    tileColor: selected ? colors.positiveTint : colors.surface,
                    title: Text(item.name, style: textTheme.titleMedium),
                    subtitle: Text(
                      '${item.code} • ${item.currency}',
                      style: textTheme.bodySmall,
                    ),
                    trailing: item.secretDegree > 1
                        ? StatusBadge(
                            label: 'Secret L${item.secretDegree}',
                            tone: StatusBadgeTone.warning,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
