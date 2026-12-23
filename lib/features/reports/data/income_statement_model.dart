import 'package:material_ui/material_ui.dart';

@immutable
class PnlAccountLine {
  const PnlAccountLine({
    required this.code,
    required this.title,
    required this.baseAmount,
  });

  final String code;
  final String title;
  final double baseAmount;
}

const Map<String, double> kPnlPeriodScales = {
  'Today': 0.08,
  '7 Days': 0.32,
  'This Month': 1.0,
  '60 Days': 1.85,
  '90 Days': 2.75,
  '180 Days': 5.40,
};

const List<PnlAccountLine> kMockRevenues = [
  PnlAccountLine(
    code: '41301',
    title: 'Realized Commissions',
    baseAmount: 86420.0,
  ),
  PnlAccountLine(
    code: '41302',
    title: 'FX Spread & Arbitrage',
    baseAmount: 34150.0,
  ),
  PnlAccountLine(code: '41401', title: 'Misc Revenues', baseAmount: 14810.0),
  PnlAccountLine(
    code: '41501',
    title: 'Correspondent Rebates',
    baseAmount: 6800.0,
  ),
];

const List<PnlAccountLine> kMockExpenses = [
  PnlAccountLine(code: '42101', title: 'Paid Commissions', baseAmount: 48200.0),
  PnlAccountLine(
    code: '42201',
    title: 'Correspondent Bank Fees',
    baseAmount: 19450.0,
  ),
  PnlAccountLine(
    code: '42301',
    title: 'Branch Operations & Payroll',
    baseAmount: 18710.0,
  ),
  PnlAccountLine(code: '42401', title: 'FX Valuation Loss', baseAmount: 7200.0),
];
