import 'package:eurocloud/features/accounting/data/voucher_model.dart';

class MockAccountingRepo {
  static const List<String> branches = [
    'Aleppo HQ',
    'Damascus Main',
    'Gaziantep Desk',
    'Istanbul Hub',
  ];

  static const List<String> costCenters = [
    'CC-01 • General Treasury',
    'CC-02 • Remittance Operations',
    'CC-03 • FX & Arbitrage Desk',
    'CC-04 • Branch Administration',
  ];

  static const List<String> accounts = [
    '1010 • Aleppo Cashbox USD',
    '1020 • Damascus Vault USD',
    '1015 • Main Treasury SYP',
    '2040 • Agent Payable — Gaziantep',
    '4100 • Remittance Fee Revenue',
    '5120 • Correspondent Bank Charges',
  ];

  static const List<String> fxAccounts = [
    'Aleppo HQ — USD Vault',
    'Istanbul Desk — TRY Cashbox',
    'Damascus Hub — SYP Reserve',
    'Gaziantep Desk — EUR Vault',
    'Aleppo HQ — USD Cashbox #01',
    'Main Treasury — SYP',
  ];

  static const Map<String, double> currencyRates = {
    'USD': 1.0000,
    'EUR': 1.0850,
    'TRY': 0.0290,
    'SYP': 0.00007,
  };

  static const List<JournalVoucherLine> initialDailyLines = [
    JournalVoucherLine(
      id: 'line-1',
      account: '1010 • Aleppo Cashbox USD',
      currency: 'USD',
      rateToUsd: 1.0,
      debit: 1500.0,
      credit: 0,
      note: 'Daily cashbox inflow settlement',
    ),
    JournalVoucherLine(
      id: 'line-2',
      account: '2040 • Agent Payable — Gaziantep',
      currency: 'USD',
      rateToUsd: 1.0,
      debit: 0,
      credit: 1250.0,
      note: 'Correspondent payout batch #14',
    ),
  ];
}
