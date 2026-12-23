import 'package:material_ui/material_ui.dart';

@immutable
class JournalReportEntry {
  const JournalReportEntry({
    required this.voucherNo,
    required this.date,
    required this.status,
    required this.debitAccount,
    required this.creditAccount,
    required this.formattedAmount,
  });

  final String voucherNo;
  final String date;
  final String status;
  final String debitAccount;
  final String creditAccount;
  final String formattedAmount;
}

const List<JournalReportEntry> kMockJournalEntries = [
  JournalReportEntry(
    voucherNo: 'JV-2026-0418',
    date: '22 Dec 2026',
    status: 'Posted',
    debitAccount: '1010 • Aleppo Cashbox USD',
    creditAccount: '2040 • Agent Payable',
    formattedAmount: r'$18,400.00',
  ),
  JournalReportEntry(
    voucherNo: 'RV-2026-1192',
    date: '21 Dec 2026',
    status: 'Posted',
    debitAccount: '1020 • Damascus Vault USD',
    creditAccount: '41301 • Realized Commissions',
    formattedAmount: r'$6,250.00',
  ),
  JournalReportEntry(
    voucherNo: 'FX-2026-0231',
    date: '20 Dec 2026',
    status: 'Pending',
    debitAccount: '1015 • Main Treasury SYP',
    creditAccount: '1010 • Aleppo Cashbox USD',
    formattedAmount: r'$12,800.00',
  ),
  JournalReportEntry(
    voucherNo: 'PV-2026-0894',
    date: '19 Dec 2026',
    status: 'Posted',
    debitAccount: '42201 • Correspondent Fees',
    creditAccount: '1010 • Aleppo Cashbox USD',
    formattedAmount: r'$1,420.00',
  ),
  JournalReportEntry(
    voucherNo: 'JV-2026-0409',
    date: '18 Dec 2026',
    status: 'Reversed',
    debitAccount: '14101 • Al-Noor Exchange',
    creditAccount: '1020 • Damascus Vault USD',
    formattedAmount: r'$4,500.00',
  ),
];

@immutable
class TrialBalanceChild {
  const TrialBalanceChild({
    required this.code,
    required this.name,
    required this.opening,
    required this.movement,
    required this.ending,
  });

  final String code;
  final String name;
  final String opening;
  final String movement;
  final String ending;
}

@immutable
class TrialBalanceGroup {
  const TrialBalanceGroup({
    required this.code,
    required this.title,
    required this.opening,
    required this.movement,
    required this.ending,
    required this.tone,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String code;
  final String title;
  final String opening;
  final String movement;
  final String ending;
  final String tone; // 'emerald', 'rose', 'gold'
  final List<TrialBalanceChild> children;
  final bool initiallyExpanded;
}

const List<TrialBalanceGroup> kMockTrialBalanceGroups = [
  TrialBalanceGroup(
    code: '1000',
    title: 'Current Assets & Vaults',
    opening: r'$420,000',
    movement: r'+$64,200',
    ending: r'$484,200',
    tone: 'emerald',
    initiallyExpanded: true,
    children: [
      TrialBalanceChild(
        code: '1010',
        name: 'Aleppo Cashbox USD',
        opening: r'$185,000',
        movement: r'+$28,400',
        ending: r'$213,400',
      ),
      TrialBalanceChild(
        code: '1020',
        name: 'Damascus Vault USD',
        opening: r'$142,000',
        movement: r'+$19,800',
        ending: r'$161,800',
      ),
      TrialBalanceChild(
        code: '1410',
        name: 'Debtors & Agents',
        opening: r'$93,000',
        movement: r'+$16,000',
        ending: r'$109,000',
      ),
    ],
  ),
  TrialBalanceGroup(
    code: '2000',
    title: 'Liabilities & Payables',
    opening: r'$210,500',
    movement: r'+$18,400',
    ending: r'$228,900',
    tone: 'rose',
    children: [
      TrialBalanceChild(
        code: '2040',
        name: 'Agent Payables',
        opening: r'$145,500',
        movement: r'+$12,400',
        ending: r'$157,900',
      ),
      TrialBalanceChild(
        code: '2110',
        name: 'Pending Remittances',
        opening: r'$65,000',
        movement: r'+$6,000',
        ending: r'$71,000',
      ),
    ],
  ),
  TrialBalanceGroup(
    code: '3000',
    title: 'Equity & Reserves',
    opening: r'$209,500',
    movement: r'+$45,800',
    ending: r'$255,300',
    tone: 'gold',
    children: [
      TrialBalanceChild(
        code: '3100',
        name: 'Paid-In Capital',
        opening: r'$180,000',
        movement: r'$0',
        ending: r'$180,000',
      ),
      TrialBalanceChild(
        code: '3200',
        name: 'Retained Earnings',
        opening: r'$29,500',
        movement: r'+$45,800',
        ending: r'$75,300',
      ),
    ],
  ),
];
