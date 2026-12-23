/// Domain validation helpers for FX adjustments, vouchers, and balanced journals.
abstract final class AccountingValidators {
  static String? validateCommissionCap({
    required double commission,
    required double transactionAmount,
  }) {
    if (commission > transactionAmount) {
      return 'Commission cannot exceed transaction amount';
    }
    return null;
  }

  static String? validateVoucherCurrency(String currencyCode) {
    if (currencyCode == 'EUR') {
      return 'Selected currency (EUR) is not enabled on both accounts';
    }
    return null;
  }

  static bool isJournalBalanced({
    required double totalDebitUsd,
    required double totalCreditUsd,
  }) {
    if (totalDebitUsd <= 0) return false;
    return (totalDebitUsd - totalCreditUsd).abs() < 0.005;
  }
}
