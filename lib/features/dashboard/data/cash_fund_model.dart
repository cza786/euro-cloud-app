import 'package:material_ui/material_ui.dart';

@immutable
class CashFundVault {
  const CashFundVault({
    required this.currencyCode,
    required this.flagEmoji,
    required this.label,
    required this.formattedBalance,
    required this.deltaBadge,
    required this.isPositive,
    required this.sparklinePoints,
  });

  final String currencyCode;
  final String flagEmoji;
  final String label;
  final String formattedBalance;
  final String deltaBadge;
  final bool isPositive;
  final List<double> sparklinePoints;
}

@immutable
class RecentTxItem {
  const RecentTxItem({
    required this.id,
    required this.title,
    required this.routeSubtitle,
    required this.formattedAmount,
    required this.timeLabel,
    required this.isIncoming,
  });

  final String id;
  final String title;
  final String routeSubtitle;
  final String formattedAmount;
  final String timeLabel;
  final bool isIncoming;
}
