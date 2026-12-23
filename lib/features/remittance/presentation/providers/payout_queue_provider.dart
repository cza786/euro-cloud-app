import 'package:eurocloud/features/remittance/data/mock_remittance_repo.dart';
import 'package:eurocloud/features/remittance/data/remittance_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class PayoutAndMonitorState {
  const PayoutAndMonitorState({
    required this.payoutQueue,
    required this.monitorItems,
    this.queueSearch = '',
    this.queueCurrencyFilter = 'All',
    this.monitorMode = 'All',
    this.monitorPeriod = 'Today',
    this.monitorSearch = '',
  });

  final List<PayoutQueueItem> payoutQueue;
  final List<MonitorOperationItem> monitorItems;
  final String queueSearch;
  final String queueCurrencyFilter;
  final String monitorMode;
  final String monitorPeriod;
  final String monitorSearch;

  List<PayoutQueueItem> get filteredQueue {
    return payoutQueue.where((item) {
      final matchesCurr =
          queueCurrencyFilter == 'All' ||
          item.currencyCode == queueCurrencyFilter;
      if (!matchesCurr) return false;
      if (queueSearch.isEmpty) return true;
      final q = queueSearch.toLowerCase();
      return item.generalNo.toLowerCase().contains(q) ||
          item.sender.toLowerCase().contains(q) ||
          item.beneficiary.toLowerCase().contains(q) ||
          item.beneficiaryPhone.toLowerCase().contains(q);
    }).toList();
  }

  List<MonitorOperationItem> get filteredMonitor {
    return monitorItems.where((item) {
      final matchesMode =
          monitorMode == 'All' ||
          item.mode.toUpperCase() == monitorMode.toUpperCase();
      if (!matchesMode) return false;
      if (monitorSearch.isEmpty) return true;
      final q = monitorSearch.toLowerCase();
      return item.generalNo.toLowerCase().contains(q) ||
          item.corridor.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
    }).toList();
  }

  PayoutAndMonitorState copyWith({
    List<PayoutQueueItem>? payoutQueue,
    List<MonitorOperationItem>? monitorItems,
    String? queueSearch,
    String? queueCurrencyFilter,
    String? monitorMode,
    String? monitorPeriod,
    String? monitorSearch,
  }) {
    return PayoutAndMonitorState(
      payoutQueue: payoutQueue ?? this.payoutQueue,
      monitorItems: monitorItems ?? this.monitorItems,
      queueSearch: queueSearch ?? this.queueSearch,
      queueCurrencyFilter: queueCurrencyFilter ?? this.queueCurrencyFilter,
      monitorMode: monitorMode ?? this.monitorMode,
      monitorPeriod: monitorPeriod ?? this.monitorPeriod,
      monitorSearch: monitorSearch ?? this.monitorSearch,
    );
  }
}

class PayoutQueueNotifier extends Notifier<PayoutAndMonitorState> {
  @override
  PayoutAndMonitorState build() {
    return const PayoutAndMonitorState(
      payoutQueue: MockRemittanceRepo.initialPayoutQueue,
      monitorItems: MockRemittanceRepo.initialMonitorItems,
    );
  }

  void setQueueSearch(String value) =>
      state = state.copyWith(queueSearch: value);

  void setQueueCurrencyFilter(String currency) =>
      state = state.copyWith(queueCurrencyFilter: currency);

  void disburseItem(String generalNo) {
    final next = state.payoutQueue
        .map(
          (item) => item.generalNo == generalNo
              ? item.copyWith(
                  status: 'Paid',
                  remainingAmount: 0,
                  totalPaidAmount: item.totalPaidAmount + item.remainingAmount,
                )
              : item,
        )
        .toList();
    state = state.copyWith(payoutQueue: next);
  }

  void setMonitorMode(String mode) => state = state.copyWith(monitorMode: mode);
  void setMonitorPeriod(String period) =>
      state = state.copyWith(monitorPeriod: period);
  void setMonitorSearch(String query) =>
      state = state.copyWith(monitorSearch: query);

  void approveMonitorItem(String generalNo) {
    final next = state.monitorItems
        .map(
          (item) => item.generalNo == generalNo
              ? item.copyWith(status: 'Ready to PayOut', clearWarning: true)
              : item,
        )
        .toList();
    state = state.copyWith(monitorItems: next);
  }

  void rejectMonitorItem(String generalNo) {
    final next = state.monitorItems
        .map(
          (item) => item.generalNo == generalNo
              ? item.copyWith(status: 'Canceled', clearWarning: true)
              : item,
        )
        .toList();
    state = state.copyWith(monitorItems: next);
  }
}

final payoutQueueProvider =
    NotifierProvider<PayoutQueueNotifier, PayoutAndMonitorState>(
      PayoutQueueNotifier.new,
    );
