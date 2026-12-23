import 'package:eurocloud/core/widgets/currency_flag_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class OrganizationCurrency {
  const OrganizationCurrency({
    required this.code,
    required this.name,
    required this.flagEmoji,
    required this.assetType,
  });

  final String code;
  final String name;
  final String flagEmoji;
  final CurrencyAssetType assetType;
}

const List<OrganizationCurrency> kInitialOrgCurrencies = [
  OrganizationCurrency(
    code: 'USD',
    name: 'US Dollar',
    flagEmoji: '🇺🇸',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'SYP',
    name: 'Syrian Pound',
    flagEmoji: '🇸🇾',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'TRY',
    name: 'Turkish Lira',
    flagEmoji: '🇹🇷',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'EUR',
    name: 'Euro',
    flagEmoji: '🇪🇺',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'USDT',
    name: 'Tether',
    flagEmoji: '₮',
    assetType: CurrencyAssetType.crypto,
  ),
  OrganizationCurrency(
    code: 'BTC',
    name: 'Bitcoin',
    flagEmoji: '₿',
    assetType: CurrencyAssetType.crypto,
  ),
  OrganizationCurrency(
    code: 'XAU',
    name: 'Gold 24K Bullion',
    flagEmoji: '🥇',
    assetType: CurrencyAssetType.metal,
  ),
];

const List<OrganizationCurrency> kGlobalCurrencyCatalog = [
  OrganizationCurrency(
    code: 'PKR',
    name: 'Pakistan Rupee',
    flagEmoji: '🇵🇰',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'AED',
    name: 'UAE Dirham',
    flagEmoji: '🇦🇪',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'SAR',
    name: 'Saudi Riyal',
    flagEmoji: '🇸🇦',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'GBP',
    name: 'British Pound',
    flagEmoji: '🇬🇧',
    assetType: CurrencyAssetType.cash,
  ),
  OrganizationCurrency(
    code: 'USDT',
    name: 'Tether USDt',
    flagEmoji: '₮',
    assetType: CurrencyAssetType.crypto,
  ),
  OrganizationCurrency(
    code: 'XAU',
    name: 'Gold 24K Bullion',
    flagEmoji: '🥇',
    assetType: CurrencyAssetType.metal,
  ),
];

class CurrencyManagerNotifier extends Notifier<List<OrganizationCurrency>> {
  @override
  List<OrganizationCurrency> build() => kInitialOrgCurrencies;

  void addCurrency(OrganizationCurrency currency) {
    if (state.any((c) => c.code == currency.code)) return;
    state = [...state, currency];
  }
}

final currencyManagerProvider =
    NotifierProvider<CurrencyManagerNotifier, List<OrganizationCurrency>>(
      CurrencyManagerNotifier.new,
    );
