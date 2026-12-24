import 'package:material_ui/material_ui.dart';

@immutable
class RatePair {
  const RatePair({
    required this.pair,
    required this.baseFlag,
    required this.quoteFlag,
    required this.changeBadge,
    required this.trend, // 1=up, 0=flat, -1=down
    required this.exchangeBuy,
    required this.exchangeSale,
    required this.remitBuy,
    required this.remitSale,
    this.isFavorite = false,
    this.isMetal = false,
  });

  final String pair;
  final String baseFlag;
  final String quoteFlag;
  final String changeBadge;
  final int trend;
  final double exchangeBuy;
  final double exchangeSale;
  final double remitBuy;
  final double remitSale;
  final bool isFavorite;
  final bool isMetal;

  String get baseCode => pair.split('/').first;
  String get quoteCode => pair.split('/').last;

  RatePair copyWith({
    double? exchangeBuy,
    double? exchangeSale,
    bool? isFavorite,
  }) {
    return RatePair(
      pair: pair,
      baseFlag: baseFlag,
      quoteFlag: quoteFlag,
      changeBadge: changeBadge,
      trend: trend,
      exchangeBuy: exchangeBuy ?? this.exchangeBuy,
      exchangeSale: exchangeSale ?? this.exchangeSale,
      remitBuy: remitBuy,
      remitSale: remitSale,
      isFavorite: isFavorite ?? this.isFavorite,
      isMetal: isMetal,
    );
  }
}

const List<RatePair> kMockRatePairs = [
  RatePair(
    pair: 'USD/TRY',
    baseFlag: '🇺🇸',
    quoteFlag: '🇹🇷',
    changeBadge: '+0.14%',
    trend: 1,
    exchangeBuy: 34.1850,
    exchangeSale: 34.2400,
    remitBuy: 34.1200,
    remitSale: 34.3100,
    isFavorite: true,
  ),
  RatePair(
    pair: 'USD/USDT',
    baseFlag: '🇺🇸',
    quoteFlag: '₮',
    changeBadge: '0.00%',
    trend: 0,
    exchangeBuy: 1.0005,
    exchangeSale: 1.0020,
    remitBuy: 0.9990,
    remitSale: 1.0035,
    isFavorite: true,
  ),
  RatePair(
    pair: 'USD/AED',
    baseFlag: '🇺🇸',
    quoteFlag: '🇦🇪',
    changeBadge: '0.00%',
    trend: 0,
    exchangeBuy: 3.6720,
    exchangeSale: 3.6735,
    remitBuy: 3.6700,
    remitSale: 3.6750,
    isFavorite: true,
  ),
  RatePair(
    pair: 'USD/EGP',
    baseFlag: '🇺🇸',
    quoteFlag: '🇪🇬',
    changeBadge: '-0.08%',
    trend: -1,
    exchangeBuy: 48.4500,
    exchangeSale: 48.6200,
    remitBuy: 48.3800,
    remitSale: 48.7500,
  ),
  RatePair(
    pair: 'EUR/USD',
    baseFlag: '🇪🇺',
    quoteFlag: '🇺🇸',
    changeBadge: '+0.22%',
    trend: 1,
    exchangeBuy: 1.0842,
    exchangeSale: 1.0868,
    remitBuy: 1.0825,
    remitSale: 1.0885,
  ),
  RatePair(
    pair: 'SAR/EGP',
    baseFlag: '🇸🇦',
    quoteFlag: '🇪🇬',
    changeBadge: '+0.05%',
    trend: 1,
    exchangeBuy: 12.9120,
    exchangeSale: 12.9680,
    remitBuy: 12.8900,
    remitSale: 12.9950,
  ),
  RatePair(
    pair: 'XAU/USD',
    baseFlag: '🥇',
    quoteFlag: '🇺🇸',
    changeBadge: '+0.48%',
    trend: 1,
    exchangeBuy: 2642.5000,
    exchangeSale: 2655.0000,
    remitBuy: 2640.0000,
    remitSale: 2658.0000,
    isFavorite: true,
    isMetal: true,
  ),
  RatePair(
    pair: 'XAU/TRY',
    baseFlag: '🥇',
    quoteFlag: '🇹🇷',
    changeBadge: '+0.62%',
    trend: 1,
    exchangeBuy: 2910.0000,
    exchangeSale: 2938.0000,
    remitBuy: 2905.0000,
    remitSale: 2945.0000,
    isMetal: true,
  ),
  RatePair(
    pair: 'XAG/USD',
    baseFlag: '🥈',
    quoteFlag: '🇺🇸',
    changeBadge: '-0.18%',
    trend: -1,
    exchangeBuy: 30.8500,
    exchangeSale: 31.4500,
    remitBuy: 30.7500,
    remitSale: 31.5500,
    isMetal: true,
  ),
];
