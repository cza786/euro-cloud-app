import 'package:eurocloud/features/dashboard/data/cash_fund_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class DashboardState {
  const DashboardState({
    required this.vaults,
    required this.transactions,
    this.activeVaultIndex = 0,
  });

  final List<CashFundVault> vaults;
  final List<RecentTxItem> transactions;
  final int activeVaultIndex;

  DashboardState copyWith({
    List<CashFundVault>? vaults,
    List<RecentTxItem>? transactions,
    int? activeVaultIndex,
  }) {
    return DashboardState(
      vaults: vaults ?? this.vaults,
      transactions: transactions ?? this.transactions,
      activeVaultIndex: activeVaultIndex ?? this.activeVaultIndex,
    );
  }
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() {
    return const DashboardState(
      vaults: [
        CashFundVault(
          currencyCode: 'USD',
          flagEmoji: '🇺🇸',
          label: 'USD Primary Vault',
          formattedBalance: r'$482,910.45',
          deltaBadge: 'Credit • +2.4%',
          isPositive: true,
          sparklinePoints: [0.22, 0.30, 0.48, 0.42, 0.68, 0.64, 0.88],
        ),
        CashFundVault(
          currencyCode: 'SYP',
          flagEmoji: '🇸🇾',
          label: 'SYP Local Reserve',
          formattedBalance: '£S 184,320,000',
          deltaBadge: 'Credit • +1.1%',
          isPositive: true,
          sparklinePoints: [0.35, 0.40, 0.32, 0.50, 0.65, 0.58, 0.76],
        ),
        CashFundVault(
          currencyCode: 'TRY',
          flagEmoji: '🇹🇷',
          label: 'TRY Istanbul Desk',
          formattedBalance: '₺1,845,200.00',
          deltaBadge: 'Debit • -0.6%',
          isPositive: false,
          sparklinePoints: [0.68, 0.62, 0.72, 0.52, 0.34, 0.42, 0.28],
        ),
        CashFundVault(
          currencyCode: 'EUR',
          flagEmoji: '🇪🇺',
          label: 'EUR Settlement',
          formattedBalance: '€310,490.80',
          deltaBadge: 'Credit • +1.8%',
          isPositive: true,
          sparklinePoints: [0.28, 0.36, 0.52, 0.56, 0.62, 0.76, 0.86],
        ),
      ],
      transactions: [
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
    );
  }

  void setActiveVault(int index) {
    if (index >= 0 && index < state.vaults.length) {
      state = state.copyWith(activeVaultIndex: index);
    }
  }
}

final dashboardProvider = NotifierProvider<DashboardNotifier, DashboardState>(
  DashboardNotifier.new,
);
