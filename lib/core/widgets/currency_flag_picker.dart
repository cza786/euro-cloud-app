import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CurrencyAssetType {
  cash('Cash'),
  crypto('Crypto currency'),
  metal('Metal');

  const CurrencyAssetType(this.label);
  final String label;
}

@immutable
class CurrencyItem {
  const CurrencyItem({
    required this.code,
    required this.name,
    required this.flagEmoji,
    required this.type,
    this.symbol = '',
  });

  final String code;
  final String name;
  final String flagEmoji;
  final CurrencyAssetType type;
  final String symbol;
}

const List<CurrencyItem> kCatalogCurrencies = [
  CurrencyItem(
    code: 'USD',
    name: 'US Dollar',
    flagEmoji: '🇺🇸',
    type: CurrencyAssetType.cash,
    symbol: r'$',
  ),
  CurrencyItem(
    code: 'SYP',
    name: 'Syrian Pound',
    flagEmoji: '🇸🇾',
    type: CurrencyAssetType.cash,
    symbol: '£S ',
  ),
  CurrencyItem(
    code: 'TRY',
    name: 'Turkish Lira',
    flagEmoji: '🇹🇷',
    type: CurrencyAssetType.cash,
    symbol: '₺',
  ),
  CurrencyItem(
    code: 'EUR',
    name: 'Euro',
    flagEmoji: '🇪🇺',
    type: CurrencyAssetType.cash,
    symbol: '€',
  ),
  CurrencyItem(
    code: 'USDT',
    name: 'Tether USDt',
    flagEmoji: '₮',
    type: CurrencyAssetType.crypto,
    symbol: '₮',
  ),
  CurrencyItem(
    code: 'BTC',
    name: 'Bitcoin',
    flagEmoji: '₿',
    type: CurrencyAssetType.crypto,
    symbol: '₿',
  ),
  CurrencyItem(
    code: 'XAU',
    name: 'Gold 24K Bullion',
    flagEmoji: '🥇',
    type: CurrencyAssetType.metal,
    symbol: 'XAU ',
  ),
  CurrencyItem(
    code: 'PKR',
    name: 'Pakistan Rupee',
    flagEmoji: '🇵🇰',
    type: CurrencyAssetType.cash,
    symbol: '₨',
  ),
  CurrencyItem(
    code: 'AED',
    name: 'UAE Dirham',
    flagEmoji: '🇦🇪',
    type: CurrencyAssetType.cash,
    symbol: 'AED ',
  ),
  CurrencyItem(
    code: 'SAR',
    name: 'Saudi Riyal',
    flagEmoji: '🇸🇦',
    type: CurrencyAssetType.cash,
    symbol: 'SAR ',
  ),
  CurrencyItem(
    code: 'GBP',
    name: 'British Pound',
    flagEmoji: '🇬🇧',
    type: CurrencyAssetType.cash,
    symbol: '£',
  ),
  CurrencyItem(
    code: 'LYD',
    name: 'Libyan Dinar',
    flagEmoji: '🇱🇾',
    type: CurrencyAssetType.cash,
    symbol: 'LYD ',
  ),
  CurrencyItem(
    code: 'TND',
    name: 'Tunisian Dinar',
    flagEmoji: '🇹🇳',
    type: CurrencyAssetType.cash,
    symbol: 'TND ',
  ),
  CurrencyItem(
    code: 'CAD',
    name: 'Canadian Dollar',
    flagEmoji: '🇨🇦',
    type: CurrencyAssetType.cash,
    symbol: 'C\$',
  ),
  CurrencyItem(
    code: 'EGP',
    name: 'Egyptian Pound',
    flagEmoji: '🇪🇬',
    type: CurrencyAssetType.cash,
    symbol: 'E£',
  ),
];

/// Searchable modal bottom sheet for choosing fiat, crypto, or metal currencies.
Future<CurrencyItem?> showCurrencyFlagPicker(
  BuildContext context, {
  String? selectedCode,
  List<CurrencyItem> currencies = kCatalogCurrencies,
}) {
  return showModalBottomSheet<CurrencyItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (sheetContext) => _CurrencyPickerModal(
      selectedCode: selectedCode,
      currencies: currencies,
    ),
  );
}

class _CurrencyPickerModal extends StatefulWidget {
  const _CurrencyPickerModal({required this.currencies, this.selectedCode});

  final List<CurrencyItem> currencies;
  final String? selectedCode;

  @override
  State<_CurrencyPickerModal> createState() => _CurrencyPickerModalState();
}

class _CurrencyPickerModalState extends State<_CurrencyPickerModal> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final filtered = widget.currencies.where((c) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return c.code.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q) ||
          c.type.label.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.45,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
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
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Select Currency', style: textTheme.headlineMedium),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search currency or asset type...',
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
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final selected = item.code == widget.selectedCode;
                    final tone = switch (item.type) {
                      CurrencyAssetType.cash => StatusBadgeTone.positive,
                      CurrencyAssetType.crypto => StatusBadgeTone.crypto,
                      CurrencyAssetType.metal => StatusBadgeTone.metal,
                    };

                    return InkWell(
                      onTap: () => Navigator.of(context).pop(item),
                      borderRadius: AppRadii.inputRadius,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.primaryTint
                              : colors.surface,
                          borderRadius: AppRadii.inputRadius,
                          border: Border.all(
                            color: selected
                                ? colors.primary.withValues(alpha: 0.45)
                                : colors.outline,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: colors.surfaceInput,
                              child: Text(
                                item.flagEmoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, style: textTheme.titleMedium),
                                  Text(item.code, style: textTheme.bodySmall),
                                ],
                              ),
                            ),
                            StatusBadge(label: item.type.label, tone: tone),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
