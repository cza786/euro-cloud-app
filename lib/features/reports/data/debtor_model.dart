import 'package:material_ui/material_ui.dart';

@immutable
class LedgerStatementEntry {
  const LedgerStatementEntry({
    required this.date,
    required this.typeRef,
    required this.description,
    required this.signedAmount,
    required this.runningBalance,
    required this.isPositive,
  });

  final String date;
  final String typeRef;
  final String description;
  final String signedAmount;
  final String runningBalance;
  final bool isPositive;
}

@immutable
class DebtorCurrencyAccount {
  const DebtorCurrencyAccount({
    required this.code,
    required this.name,
    required this.flagEmoji,
    required this.nativeBalance,
    required this.adjustingBalance,
    required this.openingBalance,
    required this.endingBalance,
    required this.entries,
  });

  final String code;
  final String name;
  final String flagEmoji;
  final String nativeBalance;
  final String adjustingBalance;
  final String openingBalance;
  final String endingBalance;
  final List<LedgerStatementEntry> entries;
}

@immutable
class DebtorCounterparty {
  const DebtorCounterparty({
    required this.id,
    required this.name,
    required this.accountNo,
    required this.balance,
    required this.side, // 'Debit' or 'Credit'
    required this.currencies,
  });

  final String id;
  final String name;
  final String accountNo;
  final String balance;
  final String side;
  final List<DebtorCurrencyAccount> currencies;
}

const List<DebtorCounterparty> kMockDebtors = [
  DebtorCounterparty(
    id: 'alnoor',
    name: 'Al-Noor Exchange Co.',
    accountNo: '14101002-0055',
    balance: r'$53,665.00',
    side: 'Debit',
    currencies: [
      DebtorCurrencyAccount(
        code: 'USD',
        name: 'US Dollar',
        flagEmoji: '🇺🇸',
        nativeBalance: r'$42,500.00',
        adjustingBalance: r'$42,500.00',
        openingBalance: r'$31,200.00',
        endingBalance: r'$42,500.00',
        entries: [
          LedgerStatementEntry(
            date: '04 Dec',
            typeRef: 'DR • JV-0412',
            description: 'Correspondent settlement #11',
            signedAmount: r'+$18,400.00',
            runningBalance: r'Bal $49,600.00',
            isPositive: true,
          ),
          LedgerStatementEntry(
            date: '11 Dec',
            typeRef: 'CR • RV-1184',
            description: 'Cash remittance collection',
            signedAmount: r'-$12,100.00',
            runningBalance: r'Bal $37,500.00',
            isPositive: false,
          ),
          LedgerStatementEntry(
            date: '19 Dec',
            typeRef: 'DR • PV-0892',
            description: 'USD liquidity top-up',
            signedAmount: r'+$5,000.00',
            runningBalance: r'Bal $42,500.00',
            isPositive: true,
          ),
        ],
      ),
      DebtorCurrencyAccount(
        code: 'TRY',
        name: 'Turkish Lira',
        flagEmoji: '🇹🇷',
        nativeBalance: '₺385,000.00',
        adjustingBalance: r'$11,165.00',
        openingBalance: '₺240,000.00',
        endingBalance: '₺385,000.00',
        entries: [
          LedgerStatementEntry(
            date: '06 Dec',
            typeRef: 'DR • FX-0219',
            description: 'TRY corridor funding',
            signedAmount: '+₺210,000.00',
            runningBalance: 'Bal ₺450,000.00',
            isPositive: true,
          ),
          LedgerStatementEntry(
            date: '16 Dec',
            typeRef: 'CR • RV-1204',
            description: 'Gaziantep payout batch',
            signedAmount: '-₺65,000.00',
            runningBalance: 'Bal ₺385,000.00',
            isPositive: false,
          ),
        ],
      ),
    ],
  ),
  DebtorCounterparty(
    id: 'gaziantep',
    name: 'Gaziantep Trade Desk',
    accountNo: '14101002-0108',
    balance: r'$38,940.00',
    side: 'Debit',
    currencies: [
      DebtorCurrencyAccount(
        code: 'USD',
        name: 'US Dollar',
        flagEmoji: '🇺🇸',
        nativeBalance: r'$28,400.00',
        adjustingBalance: r'$28,400.00',
        openingBalance: r'$20,000.00',
        endingBalance: r'$28,400.00',
        entries: [
          LedgerStatementEntry(
            date: '08 Dec',
            typeRef: 'DR • JV-0415',
            description: 'Trade desk advance',
            signedAmount: r'+$8,400.00',
            runningBalance: r'Bal $28,400.00',
            isPositive: true,
          ),
        ],
      ),
      DebtorCurrencyAccount(
        code: 'TRY',
        name: 'Turkish Lira',
        flagEmoji: '🇹🇷',
        nativeBalance: '₺363,450.00',
        adjustingBalance: r'$10,540.00',
        openingBalance: '₺300,000.00',
        endingBalance: '₺363,450.00',
        entries: [
          LedgerStatementEntry(
            date: '14 Dec',
            typeRef: 'DR • FX-0225',
            description: 'FX desk balancing',
            signedAmount: '+₺63,450.00',
            runningBalance: 'Bal ₺363,450.00',
            isPositive: true,
          ),
        ],
      ),
    ],
  ),
  DebtorCounterparty(
    id: 'alfurat',
    name: 'Al-Furat Logistics',
    accountNo: '14101002-0214',
    balance: r'$25,845.00',
    side: 'Debit',
    currencies: [
      DebtorCurrencyAccount(
        code: 'USD',
        name: 'US Dollar',
        flagEmoji: '🇺🇸',
        nativeBalance: r'$25,845.00',
        adjustingBalance: r'$25,845.00',
        openingBalance: r'$15,000.00',
        endingBalance: r'$25,845.00',
        entries: [
          LedgerStatementEntry(
            date: '10 Dec',
            typeRef: 'DR • PV-0871',
            description: 'Clearing facility draw',
            signedAmount: r'+$10,845.00',
            runningBalance: r'Bal $25,845.00',
            isPositive: true,
          ),
        ],
      ),
    ],
  ),
  DebtorCounterparty(
    id: 'sham',
    name: 'Sham Treasury Agent',
    accountNo: '14101002-0309',
    balance: r'$53,630.00',
    side: 'Credit',
    currencies: [
      DebtorCurrencyAccount(
        code: 'USD',
        name: 'US Dollar',
        flagEmoji: '🇺🇸',
        nativeBalance: r'$53,630.00',
        adjustingBalance: r'$53,630.00',
        openingBalance: r'$60,000.00',
        endingBalance: r'$53,630.00',
        entries: [
          LedgerStatementEntry(
            date: '18 Dec',
            typeRef: 'CR • RV-1211',
            description: 'Agent deposit settlement',
            signedAmount: r'-$6,370.00',
            runningBalance: r'Bal $53,630.00',
            isPositive: false,
          ),
        ],
      ),
    ],
  ),
];
