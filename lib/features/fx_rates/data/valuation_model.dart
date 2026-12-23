import 'package:material_ui/material_ui.dart';

@immutable
class CurrencyValuationRow {
  const CurrencyValuationRow({
    required this.flagEmoji,
    required this.code,
    required this.name,
    required this.nativeBalance,
    required this.valuationRate,
    required this.adjustedBalance,
    required this.pnlDelta,
    required this.isProfit,
  });

  final String flagEmoji;
  final String code;
  final String name;
  final String nativeBalance;
  final String valuationRate;
  final String adjustedBalance;
  final String pnlDelta;
  final bool isProfit;
}

@immutable
class BranchValuationScenario {
  const BranchValuationScenario({
    required this.id,
    required this.label,
    required this.totalRevaluedSyp,
    required this.mainPercent,
    required this.fxPercent,
    required this.unrealizedPnl,
    required this.isProfit,
    required this.currencies,
  });

  final String id;
  final String label;
  final String totalRevaluedSyp;
  final double mainPercent;
  final double fxPercent;
  final String unrealizedPnl;
  final bool isProfit;
  final List<CurrencyValuationRow> currencies;
}

const Map<String, BranchValuationScenario> kValuationScenarios = {
  'all': BranchValuationScenario(
    id: 'all',
    label: 'All Branches',
    totalRevaluedSyp: '4,820,450,000',
    mainPercent: 62.4,
    fxPercent: 37.6,
    unrealizedPnl: '+14,820,500 SYP',
    isProfit: true,
    currencies: [
      CurrencyValuationRow(
        flagEmoji: '🇺🇸',
        code: 'USD',
        name: 'US Dollar',
        nativeBalance: r'$128,450.00',
        valuationRate: '14,650.00',
        adjustedBalance: '1,881,792,500',
        pnlDelta: '+9,450,000',
        isProfit: true,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇹🇷',
        code: 'TRY',
        name: 'Turkish Lira',
        nativeBalance: '₺1,840,200.00',
        valuationRate: '425.50',
        adjustedBalance: '783,005,100',
        pnlDelta: '-1,120,000',
        isProfit: false,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇪🇺',
        code: 'EUR',
        name: 'Euro',
        nativeBalance: '€42,600.00',
        valuationRate: '15,890.00',
        adjustedBalance: '676,914,000',
        pnlDelta: '+6,490,500',
        isProfit: true,
      ),
    ],
  ),
  'aleppo': BranchValuationScenario(
    id: 'aleppo',
    label: 'Aleppo HQ',
    totalRevaluedSyp: '2,640,120,000',
    mainPercent: 58.2,
    fxPercent: 41.8,
    unrealizedPnl: '+8,940,000 SYP',
    isProfit: true,
    currencies: [
      CurrencyValuationRow(
        flagEmoji: '🇺🇸',
        code: 'USD',
        name: 'US Dollar',
        nativeBalance: r'$74,200.00',
        valuationRate: '14,650.00',
        adjustedBalance: '1,087,030,000',
        pnlDelta: '+5,620,000',
        isProfit: true,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇹🇷',
        code: 'TRY',
        name: 'Turkish Lira',
        nativeBalance: '₺620,000.00',
        valuationRate: '425.50',
        adjustedBalance: '263,810,000',
        pnlDelta: '+410,000',
        isProfit: true,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇪🇺',
        code: 'EUR',
        name: 'Euro',
        nativeBalance: '€18,500.00',
        valuationRate: '15,890.00',
        adjustedBalance: '293,965,000',
        pnlDelta: '+2,910,000',
        isProfit: true,
      ),
    ],
  ),
  'damascus': BranchValuationScenario(
    id: 'damascus',
    label: 'Damascus Main',
    totalRevaluedSyp: '1,510,800,000',
    mainPercent: 71.0,
    fxPercent: 29.0,
    unrealizedPnl: '+5,180,500 SYP',
    isProfit: true,
    currencies: [
      CurrencyValuationRow(
        flagEmoji: '🇺🇸',
        code: 'USD',
        name: 'US Dollar',
        nativeBalance: r'$36,100.00',
        valuationRate: '14,650.00',
        adjustedBalance: '528,865,000',
        pnlDelta: '+3,120,500',
        isProfit: true,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇹🇷',
        code: 'TRY',
        name: 'Turkish Lira',
        nativeBalance: '₺180,000.00',
        valuationRate: '425.50',
        adjustedBalance: '76,590,000',
        pnlDelta: '-180,000',
        isProfit: false,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇪🇺',
        code: 'EUR',
        name: 'Euro',
        nativeBalance: '€14,100.00',
        valuationRate: '15,890.00',
        adjustedBalance: '224,049,000',
        pnlDelta: '+2,240,000',
        isProfit: true,
      ),
    ],
  ),
  'gaziantep': BranchValuationScenario(
    id: 'gaziantep',
    label: 'Gaziantep Desk',
    totalRevaluedSyp: '669,530,000',
    mainPercent: 34.5,
    fxPercent: 65.5,
    unrealizedPnl: '-3,410,200 SYP',
    isProfit: false,
    currencies: [
      CurrencyValuationRow(
        flagEmoji: '🇺🇸',
        code: 'USD',
        name: 'US Dollar',
        nativeBalance: r'$18,150.00',
        valuationRate: '14,650.00',
        adjustedBalance: '265,897,500',
        pnlDelta: '-1,240,000',
        isProfit: false,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇹🇷',
        code: 'TRY',
        name: 'Turkish Lira',
        nativeBalance: '₺1,040,200.00',
        valuationRate: '425.50',
        adjustedBalance: '442,605,100',
        pnlDelta: '-2,580,200',
        isProfit: false,
      ),
      CurrencyValuationRow(
        flagEmoji: '🇪🇺',
        code: 'EUR',
        name: 'Euro',
        nativeBalance: '€10,000.00',
        valuationRate: '15,890.00',
        adjustedBalance: '158,900,000',
        pnlDelta: '+410,000',
        isProfit: true,
      ),
    ],
  ),
};
