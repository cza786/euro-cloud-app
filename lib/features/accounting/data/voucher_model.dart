import 'package:material_ui/material_ui.dart';

@immutable
class JournalVoucherLine {
  const JournalVoucherLine({
    required this.id,
    required this.account,
    required this.currency,
    required this.rateToUsd,
    required this.debit,
    required this.credit,
    required this.note,
  });

  final String id;
  final String account;
  final String currency;
  final double rateToUsd;
  final double debit;
  final double credit;
  final String note;

  double get debitUsd => debit * rateToUsd;
  double get creditUsd => credit * rateToUsd;

  JournalVoucherLine copyWith({
    String? account,
    String? currency,
    double? rateToUsd,
    double? debit,
    double? credit,
    String? note,
  }) {
    return JournalVoucherLine(
      id: id,
      account: account ?? this.account,
      currency: currency ?? this.currency,
      rateToUsd: rateToUsd ?? this.rateToUsd,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      note: note ?? this.note,
    );
  }
}
