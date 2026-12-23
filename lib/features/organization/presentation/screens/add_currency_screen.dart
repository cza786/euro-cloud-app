import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/currency_flag_picker.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/organization/data/currency_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Add Currency screen matching `add_currency_alabaster`.
class AddCurrencyScreen extends ConsumerStatefulWidget {
  const AddCurrencyScreen({super.key});

  @override
  ConsumerState<AddCurrencyScreen> createState() => _AddCurrencyScreenState();
}

class _AddCurrencyScreenState extends ConsumerState<AddCurrencyScreen> {
  String _search = '';
  OrganizationCurrency _selected = kGlobalCurrencyCatalog.first;
  late final TextEditingController _displayNameCtrl;
  CurrencyAssetType _assetType = CurrencyAssetType.cash;
  String? _savedMessage;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl = TextEditingController(text: _selected.name);
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    super.dispose();
  }

  void _selectCatalogItem(OrganizationCurrency item) {
    setState(() {
      _selected = item;
      _displayNameCtrl.text = item.name;
      _assetType = item.assetType;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final q = _search.toLowerCase();
    final filtered = kGlobalCurrencyCatalog.where((c) {
      if (q.isEmpty) return true;
      return c.code.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q);
    }).toList();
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
                title: 'Add Currency',
                subtitle: 'Global Catalog & Asset Type',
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
                  if (_savedMessage != null) ...[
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
                              _savedMessage!,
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

                  // Global Currency Card
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Global Currency', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          onChanged: (v) => setState(() => _search = v),
                          decoration: const InputDecoration(
                            hintText: 'Search country or currency...',
                            prefixIcon: Icon(LucideIcons.search, size: 18),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 6),
                            itemBuilder: (context, idx) {
                              final item = filtered[idx];
                              final selected = item.code == _selected.code;
                              return InkWell(
                                onTap: () => _selectCatalogItem(item),
                                borderRadius: AppRadii.inputRadius,
                                child: Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colors.positiveTint
                                        : colors.surface,
                                    borderRadius: AppRadii.inputRadius,
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.mintEmerald.withValues(
                                              alpha: 0.4,
                                            )
                                          : colors.outline,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        item.flagEmoji,
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: textTheme.labelLarge,
                                        ),
                                      ),
                                      Text(
                                        item.code,
                                        style: AppTypography.monoMd(
                                          color: colors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Currency Configuration
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Currency Configuration',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _displayNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Display Name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text('Asset Type', style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children:
                              [
                                (CurrencyAssetType.cash, 'Cash'),
                                (CurrencyAssetType.crypto, 'Crypto'),
                                (CurrencyAssetType.metal, 'Metal'),
                              ].map((entry) {
                                final active = _assetType == entry.$1;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: ChoiceChip(
                                      label: Text(entry.$2),
                                      selected: active,
                                      onSelected: (_) =>
                                          setState(() => _assetType = entry.$1),
                                    ),
                                  ),
                                );
                              }).toList(),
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
              child: FilledButton.icon(
                onPressed: () {
                  final name = _displayNameCtrl.text.trim().isEmpty
                      ? _selected.name
                      : _displayNameCtrl.text.trim();
                  ref
                      .read(currencyManagerProvider.notifier)
                      .addCurrency(
                        OrganizationCurrency(
                          code: _selected.code,
                          name: name,
                          flagEmoji: _selected.flagEmoji,
                          assetType: _assetType,
                        ),
                      );
                  setState(
                    () => _savedMessage = '$name (${_selected.code}) saved',
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(
                  LucideIcons.check,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text('Save Currency'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
