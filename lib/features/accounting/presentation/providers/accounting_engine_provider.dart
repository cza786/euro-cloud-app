import 'package:eurocloud/features/dashboard/data/cash_fund_model.dart';
import 'package:eurocloud/features/reports/data/ledger_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class VaultLedgerBalance {
  const VaultLedgerBalance({
    required this.currencyCode,
    required this.flagEmoji,
    required this.label,
    required this.cashboxName,
    required this.openingBalance,
    required this.inflows,
    required this.outflows,
    required this.sparklinePoints,
    this.isMetal = false,
  });

  final String currencyCode;
  final String flagEmoji;
  final String label;
  final String cashboxName;
  final double openingBalance;
  final double inflows;
  final double outflows;
  final List<double> sparklinePoints;
  final bool isMetal;

  double get currentBalance => openingBalance + inflows - outflows;
  bool get isPositive => inflows >= outflows;

  String formatAmount(double value) {
    final abs = value.abs();
    final decimals = isMetal ? 3 : (currencyCode == 'SYP' ? 0 : 2);
    final fixed = abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    final formattedNum = parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
    final prefix = switch (currencyCode) {
      'USD' => r'$',
      'SYP' => '£S ',
      'TRY' => '₺',
      'EUR' => '€',
      'GBP' => '£',
      'AED' => 'AED ',
      'XAU' => 'XAU ',
      'XAG' => 'XAG ',
      'USDT' => '₮',
      _ => '$currencyCode ',
    };
    return value < 0 ? '-$prefix$formattedNum' : '$prefix$formattedNum';
  }

  String get formattedCurrent => formatAmount(currentBalance);
  String get formattedOpening => formatAmount(openingBalance);
  String get formattedInflows => '+${formatAmount(inflows)}';
  String get formattedOutflows => '-${formatAmount(outflows)}';

  String get deltaBadge {
    if (openingBalance == 0) return 'Credit • +0.0%';
    final pct = ((inflows - outflows) / openingBalance) * 100;
    final sign = pct >= 0 ? '+' : '';
    final kind = pct >= 0 ? 'Credit' : 'Debit';
    return '$kind • $sign${pct.toStringAsFixed(1)}%';
  }

  CashFundVault toCashFundVault() => CashFundVault(
    currencyCode: currencyCode,
    flagEmoji: flagEmoji,
    label: label,
    formattedBalance: formattedCurrent,
    deltaBadge: deltaBadge,
    isPositive: isPositive,
    sparklinePoints: sparklinePoints,
  );

  VaultLedgerBalance copyWith({
    double? inflows,
    double? outflows,
    List<double>? sparklinePoints,
  }) {
    return VaultLedgerBalance(
      currencyCode: currencyCode,
      flagEmoji: flagEmoji,
      label: label,
      cashboxName: cashboxName,
      openingBalance: openingBalance,
      inflows: inflows ?? this.inflows,
      outflows: outflows ?? this.outflows,
      sparklinePoints: sparklinePoints ?? this.sparklinePoints,
      isMetal: isMetal,
    );
  }
}

@immutable
class AdjustmentRecord {
  const AdjustmentRecord({
    required this.voucherNo,
    required this.mode,
    required this.route,
    required this.conversionSummary,
    required this.status,
    required this.timestamp,
    this.branch = 'Aleppo HQ',
    this.currency = 'USD',
  });

  final String voucherNo;
  final String mode;
  final String route;
  final String conversionSummary;
  final String status;
  final String timestamp;
  final String branch;
  final String currency;
}

@immutable
class ExtendedJournalRecord {
  const ExtendedJournalRecord({
    required this.entry,
    required this.branch,
    required this.currency,
    required this.operationType,
    required this.amountUsd,
    required this.dateIso,
  });

  final JournalReportEntry entry;
  final String branch;
  final String currency;
  final String operationType;
  final double amountUsd;
  final String dateIso;
}

@immutable
class AccountingEngineState {
  const AccountingEngineState({
    required this.vaults,
    required this.recentTransactions,
    required this.journalRecords,
    required this.adjustments,
    this.revenueDeltaUsd = 0,
    this.expenseDeltaUsd = 0,
    this.sequence = 500,
  });

  final List<VaultLedgerBalance> vaults;
  final List<RecentTxItem> recentTransactions;
  final List<ExtendedJournalRecord> journalRecords;
  final List<AdjustmentRecord> adjustments;
  final double revenueDeltaUsd;
  final double expenseDeltaUsd;
  final int sequence;

  double get totalAssetsUsd {
    const rates = <String, double>{
      'USD': 1.0,
      'EUR': 1.085,
      'TRY': 0.0292,
      'SYP': 0.00007,
      'XAU': 2650.0,
      'USDT': 1.0,
      'AED': 0.2723,
      'GBP': 1.27,
    };
    return vaults.fold<double>(
      0,
      (sum, v) => sum + v.currentBalance * (rates[v.currencyCode] ?? 1.0),
    );
  }

  AccountingEngineState copyWith({
    List<VaultLedgerBalance>? vaults,
    List<RecentTxItem>? recentTransactions,
    List<ExtendedJournalRecord>? journalRecords,
    List<AdjustmentRecord>? adjustments,
    double? revenueDeltaUsd,
    double? expenseDeltaUsd,
    int? sequence,
  }) {
    return AccountingEngineState(
      vaults: vaults ?? this.vaults,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      journalRecords: journalRecords ?? this.journalRecords,
      adjustments: adjustments ?? this.adjustments,
      revenueDeltaUsd: revenueDeltaUsd ?? this.revenueDeltaUsd,
      expenseDeltaUsd: expenseDeltaUsd ?? this.expenseDeltaUsd,
      sequence: sequence ?? this.sequence,
    );
  }
}

class AccountingEngineNotifier extends Notifier<AccountingEngineState> {
  static const Map<String, double> _usdRates = {
    'USD': 1.0,
    'EUR': 1.085,
    'TRY': 0.0292,
    'SYP': 0.00007,
    'XAU': 2650.0,
    'XAG': 31.2,
    'USDT': 1.0,
    'AED': 0.2723,
    'GBP': 1.27,
  };

  @override
  AccountingEngineState build() {
    return AccountingEngineState(
      vaults: const [
        VaultLedgerBalance(
          currencyCode: 'USD',
          flagEmoji: '🇺🇸',
          label: 'USD Primary Vault',
          cashboxName: 'Aleppo Cashbox USD',
          openingBalance: 420100.00,
          inflows: 84500.00,
          outflows: 21689.55,
          sparklinePoints: [0.22, 0.30, 0.48, 0.42, 0.68, 0.64, 0.88],
        ),
        VaultLedgerBalance(
          currencyCode: 'SYP',
          flagEmoji: '🇸🇾',
          label: 'SYP Local Reserve',
          cashboxName: 'SYP Local Reserve',
          openingBalance: 162000000,
          inflows: 34200000,
          outflows: 11880000,
          sparklinePoints: [0.35, 0.40, 0.32, 0.50, 0.65, 0.58, 0.76],
        ),
        VaultLedgerBalance(
          currencyCode: 'TRY',
          flagEmoji: '🇹🇷',
          label: 'TRY Istanbul Desk',
          cashboxName: 'Istanbul Desk TRY',
          openingBalance: 1920000.00,
          inflows: 145200.00,
          outflows: 220000.00,
          sparklinePoints: [0.68, 0.62, 0.72, 0.52, 0.34, 0.42, 0.28],
        ),
        VaultLedgerBalance(
          currencyCode: 'EUR',
          flagEmoji: '🇪🇺',
          label: 'EUR Settlement',
          cashboxName: 'EUR Settlement Vault',
          openingBalance: 285000.00,
          inflows: 41490.80,
          outflows: 16000.00,
          sparklinePoints: [0.28, 0.36, 0.52, 0.56, 0.62, 0.76, 0.86],
        ),
        VaultLedgerBalance(
          currencyCode: 'XAU',
          flagEmoji: '🥇',
          label: 'Gold 24K Bullion',
          cashboxName: 'Precious Metals Vault (oz)',
          openingBalance: 24.500,
          inflows: 3.250,
          outflows: 1.000,
          sparklinePoints: [0.40, 0.44, 0.52, 0.58, 0.64, 0.70, 0.82],
          isMetal: true,
        ),
      ],
      recentTransactions: const [
        RecentTxItem(
          id: 'tx-1',
          title: 'SWIFT Settlement',
          routeSubtitle: 'Istanbul Desk → Aleppo HQ',
          formattedAmount: r'+$24,500.00',
          timeLabel: '10:42 AM',
          isIncoming: true,
        ),
        RecentTxItem(
          id: 'tx-2',
          title: 'Branch Payout',
          routeSubtitle: 'Aleppo HQ → MAS Center',
          formattedAmount: r'-$8,200.00',
          timeLabel: '09:15 AM',
          isIncoming: false,
        ),
        RecentTxItem(
          id: 'tx-3',
          title: 'FX Desk Conversion',
          routeSubtitle: 'TRY Vault → USD Vault',
          formattedAmount: r'+$12,480.50',
          timeLabel: 'Yesterday',
          isIncoming: true,
        ),
        RecentTxItem(
          id: 'tx-4',
          title: 'Agent Settlement',
          routeSubtitle: 'Aleppo HQ → Gaziantep Hub',
          formattedAmount: r'-$3,150.00',
          timeLabel: 'Dec 20',
          isIncoming: false,
        ),
      ],
      journalRecords: [
        ExtendedJournalRecord(
          entry: kMockJournalEntries[0],
          branch: 'Aleppo HQ',
          currency: 'USD',
          operationType: 'Daily Voucher',
          amountUsd: 18400,
          dateIso: '2026-12-22',
        ),
        ExtendedJournalRecord(
          entry: kMockJournalEntries[1],
          branch: 'Damascus Main',
          currency: 'USD',
          operationType: 'Receipt',
          amountUsd: 6250,
          dateIso: '2026-12-21',
        ),
        ExtendedJournalRecord(
          entry: kMockJournalEntries[2],
          branch: 'Aleppo HQ',
          currency: 'SYP',
          operationType: 'FX Adjust',
          amountUsd: 12800,
          dateIso: '2026-12-20',
        ),
        ExtendedJournalRecord(
          entry: kMockJournalEntries[3],
          branch: 'Aleppo HQ',
          currency: 'USD',
          operationType: 'Payment',
          amountUsd: 1420,
          dateIso: '2026-12-19',
        ),
        ExtendedJournalRecord(
          entry: kMockJournalEntries[4],
          branch: 'Damascus Main',
          currency: 'USD',
          operationType: 'Daily Voucher',
          amountUsd: 4500,
          dateIso: '2026-12-18',
        ),
      ],
      adjustments: const [
        AdjustmentRecord(
          voucherNo: 'FX-2026-0231',
          mode: 'Buy',
          route: 'Aleppo HQ — USD Vault → Istanbul Desk — TRY',
          conversionSummary: r'$5,000.00 → ₺172,250.00',
          status: 'Posted',
          timestamp: '22 Dec • 14:20',
        ),
        AdjustmentRecord(
          voucherNo: 'FX-2026-0225',
          mode: 'Sale',
          route: 'Damascus Vault — EUR → Aleppo Cashbox — USD',
          conversionSummary: r'€10,000.00 → $10,850.00',
          status: 'Posted',
          timestamp: '21 Dec • 11:05',
          branch: 'Damascus Main',
          currency: 'EUR',
        ),
        AdjustmentRecord(
          voucherNo: 'FX-2026-0219',
          mode: 'Deposit',
          route: 'Gaziantep Desk — TRY → Main Treasury',
          conversionSummary: '₺210,000.00',
          status: 'Pending',
          timestamp: '20 Dec • 16:40',
          branch: 'Gaziantep',
          currency: 'TRY',
        ),
      ],
    );
  }

  String _formatPrefixAmount(String currency, double amount, bool isIncoming) {
    final prefix = switch (currency) {
      'USD' => r'$',
      'SYP' => '£S ',
      'TRY' => '₺',
      'EUR' => '€',
      'GBP' => '£',
      'AED' => 'AED ',
      'XAU' => 'XAU ',
      'XAG' => 'XAG ',
      'USDT' => '₮',
      _ => '$currency ',
    };
    final decimals = (currency == 'XAU' || currency == 'XAG')
        ? 3
        : (currency == 'SYP' ? 0 : 2);
    final fixed = amount.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    final numStr = parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
    final sign = isIncoming ? '+' : '-';
    return '$sign$prefix$numStr';
  }

  List<VaultLedgerBalance> _applyVaultDelta(
    List<VaultLedgerBalance> current,
    String currency,
    double amount, {
    required bool isInflow,
  }) {
    final idx = current.indexWhere((v) => v.currencyCode == currency);
    if (idx == -1) return current;
    final target = current[idx];
    final nextSpark = [...target.sparklinePoints.skip(1)];
    final deltaBump = (isInflow ? 0.08 : -0.06);
    nextSpark.add((target.sparklinePoints.last + deltaBump).clamp(0.15, 0.96));
    final updated = target.copyWith(
      inflows: isInflow ? target.inflows + amount : target.inflows,
      outflows: !isInflow ? target.outflows + amount : target.outflows,
      sparklinePoints: nextSpark,
    );
    final copy = [...current];
    copy[idx] = updated;
    return copy;
  }

  String _nowTimeLabel() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return 'Today • $h:$m';
  }

  String postOperation({
    required String voucherPrefix,
    required String title,
    required String routeSubtitle,
    required String debitAccount,
    required String creditAccount,
    required String currency,
    required double amount,
    required bool isIncoming,
    required String operationType,
    String branch = 'Aleppo HQ',
    double feeUsd = 0,
    bool affectVault = true,
  }) {
    final nextSeq = state.sequence + 1;
    final voucherNo = '$voucherPrefix-2026-0$nextSeq';
    final usdAmount = amount * (_usdRates[currency] ?? 1.0);
    final formattedAbs = _formatPrefixAmount(
      currency,
      amount,
      isIncoming,
    ).substring(1);
    final formattedSigned = _formatPrefixAmount(currency, amount, isIncoming);

    final nextVaults = affectVault
        ? _applyVaultDelta(state.vaults, currency, amount, isInflow: isIncoming)
        : state.vaults;

    final tx = RecentTxItem(
      id: 'tx-$nextSeq',
      title: title,
      routeSubtitle: routeSubtitle,
      formattedAmount: formattedSigned,
      timeLabel: _nowTimeLabel(),
      isIncoming: isIncoming,
    );

    final jEntry = ExtendedJournalRecord(
      entry: JournalReportEntry(
        voucherNo: voucherNo,
        date: '24 Dec 2026',
        status: 'Posted',
        debitAccount: debitAccount,
        creditAccount: creditAccount,
        formattedAmount: formattedAbs,
      ),
      branch: branch,
      currency: currency,
      operationType: operationType,
      amountUsd: usdAmount,
      dateIso: '2026-12-24',
    );

    state = state.copyWith(
      vaults: nextVaults,
      recentTransactions: [tx, ...state.recentTransactions],
      journalRecords: [jEntry, ...state.journalRecords],
      revenueDeltaUsd: state.revenueDeltaUsd + feeUsd,
      sequence: nextSeq,
    );
    return voucherNo;
  }

  String postSwapOrTrade({
    required String voucherPrefix,
    required String mode,
    required String title,
    required String fromAccount,
    required String toAccount,
    required String payCurrency,
    required double payAmount,
    required String receiveCurrency,
    required double receiveAmount,
    String branch = 'Aleppo HQ',
    double feeUsd = 0,
  }) {
    final nextSeq = state.sequence + 1;
    final voucherNo = '$voucherPrefix-2026-0$nextSeq';
    var nextVaults = _applyVaultDelta(
      state.vaults,
      payCurrency,
      payAmount,
      isInflow: false,
    );
    nextVaults = _applyVaultDelta(
      nextVaults,
      receiveCurrency,
      receiveAmount,
      isInflow: true,
    );

    final payStr = _formatPrefixAmount(
      payCurrency,
      payAmount,
      false,
    ).substring(1);
    final recStr = _formatPrefixAmount(
      receiveCurrency,
      receiveAmount,
      true,
    ).substring(1);

    final tx = RecentTxItem(
      id: 'tx-$nextSeq',
      title: title,
      routeSubtitle: '$payStr → $recStr ($mode)',
      formattedAmount: '+$recStr',
      timeLabel: _nowTimeLabel(),
      isIncoming: true,
    );

    final jEntry = ExtendedJournalRecord(
      entry: JournalReportEntry(
        voucherNo: voucherNo,
        date: '24 Dec 2026',
        status: 'Posted',
        debitAccount: toAccount,
        creditAccount: fromAccount,
        formattedAmount: recStr,
      ),
      branch: branch,
      currency: receiveCurrency,
      operationType: 'FX Adjust',
      amountUsd: receiveAmount * (_usdRates[receiveCurrency] ?? 1.0),
      dateIso: '2026-12-24',
    );

    final adj = AdjustmentRecord(
      voucherNo: voucherNo,
      mode: mode,
      route: '$fromAccount → $toAccount',
      conversionSummary: '$payStr → $recStr',
      status: 'Posted',
      timestamp: _nowTimeLabel(),
      branch: branch,
      currency: payCurrency,
    );

    state = state.copyWith(
      vaults: nextVaults,
      recentTransactions: [tx, ...state.recentTransactions],
      journalRecords: [jEntry, ...state.journalRecords],
      adjustments: [adj, ...state.adjustments],
      revenueDeltaUsd: state.revenueDeltaUsd + feeUsd,
      sequence: nextSeq,
    );
    return voucherNo;
  }
}

final accountingEngineProvider =
    NotifierProvider<AccountingEngineNotifier, AccountingEngineState>(
      AccountingEngineNotifier.new,
    );
