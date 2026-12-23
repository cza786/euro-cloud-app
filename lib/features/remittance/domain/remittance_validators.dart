/// Domain validation helpers for remittance sending and partial disbursements.
abstract final class RemittanceValidators {
  static String? validateSendAmount(double amount, double commission) {
    if (amount <= 0) {
      return 'Remittance amount must be greater than zero.';
    }
    if (commission < 0) {
      return 'Commission cannot be negative.';
    }
    if (commission > amount) {
      return 'Commission cannot exceed the remittance principal.';
    }
    return null;
  }

  static String? validatePartialPayout({
    required double payoutAmount,
    required double remainingAmount,
  }) {
    if (payoutAmount <= 0) {
      return 'Payout amount must be greater than zero.';
    }
    if (payoutAmount > remainingAmount) {
      return 'Payout amount exceeds remaining balance.';
    }
    return null;
  }

  static String? validateTwoFactorPin(String pin) {
    if (pin.trim().length < 4) {
      return 'Enter at least 4 digits for 2FA verification.';
    }
    return null;
  }
}
