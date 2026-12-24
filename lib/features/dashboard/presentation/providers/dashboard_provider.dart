import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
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
    final engine = ref.watch(accountingEngineProvider);
    return DashboardState(
      vaults: engine.vaults.map((v) => v.toCashFundVault()).toList(),
      transactions: engine.recentTransactions.take(6).toList(),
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
