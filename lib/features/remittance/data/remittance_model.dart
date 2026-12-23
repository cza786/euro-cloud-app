import 'package:material_ui/material_ui.dart';

@immutable
class RemittanceDraft {
  const RemittanceDraft({
    this.amount = 2500.0,
    this.currencyCode = 'USD',
    this.destinationCountryCity = 'Turkey — Istanbul (Fatih)',
    this.destinationShort = 'Istanbul, TR',
    this.senderName = 'Khaled Omar Al-Halabi',
    this.senderPhone = '+963 944 210 882',
    this.beneficiaryName = 'Nourhan Sami Darwish',
    this.beneficiaryPhone = '+90 532 881 4092',
    this.purpose = 'Trade Settlement',
    this.payInMethod = 'In Cash',
    this.receiptAccount = 'Aleppo HQ — USD Cashbox #01',
    this.exchangeRate = 1.0,
    this.commissionKind = 'Collected',
    this.commissionAmount = 15.0,
    this.commissionCurrency = 'USD',
    this.corridorMechanism = 'Internal',
    this.deliverySpeed = 'Minutes',
    this.paymentPointCenter = 'BOSPHORUS DESK — Istanbul Fatih',
    this.twoFactorMode = 'OTP Code',
  });

  final double amount;
  final String currencyCode;
  final String destinationCountryCity;
  final String destinationShort;
  final String senderName;
  final String senderPhone;
  final String beneficiaryName;
  final String beneficiaryPhone;
  final String purpose;
  final String payInMethod;
  final String receiptAccount;
  final double exchangeRate;
  final String commissionKind;
  final double commissionAmount;
  final String commissionCurrency;
  final String corridorMechanism;
  final String deliverySpeed;
  final String paymentPointCenter;
  final String twoFactorMode;

  double get netTotal =>
      commissionKind == 'Collected' ? amount + commissionAmount : amount;

  String get currencyPrefix => switch (currencyCode) {
    'TRY' => '₺',
    'SYP' => '£S ',
    'EUR' => '€',
    _ => r'$',
  };

  static String formatMoney(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }

  RemittanceDraft copyWith({
    double? amount,
    String? currencyCode,
    String? destinationCountryCity,
    String? destinationShort,
    String? senderName,
    String? senderPhone,
    String? beneficiaryName,
    String? beneficiaryPhone,
    String? purpose,
    String? payInMethod,
    String? receiptAccount,
    double? exchangeRate,
    String? commissionKind,
    double? commissionAmount,
    String? commissionCurrency,
    String? corridorMechanism,
    String? deliverySpeed,
    String? paymentPointCenter,
    String? twoFactorMode,
  }) {
    return RemittanceDraft(
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      destinationCountryCity:
          destinationCountryCity ?? this.destinationCountryCity,
      destinationShort: destinationShort ?? this.destinationShort,
      senderName: senderName ?? this.senderName,
      senderPhone: senderPhone ?? this.senderPhone,
      beneficiaryName: beneficiaryName ?? this.beneficiaryName,
      beneficiaryPhone: beneficiaryPhone ?? this.beneficiaryPhone,
      purpose: purpose ?? this.purpose,
      payInMethod: payInMethod ?? this.payInMethod,
      receiptAccount: receiptAccount ?? this.receiptAccount,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      commissionKind: commissionKind ?? this.commissionKind,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      commissionCurrency: commissionCurrency ?? this.commissionCurrency,
      corridorMechanism: corridorMechanism ?? this.corridorMechanism,
      deliverySpeed: deliverySpeed ?? this.deliverySpeed,
      paymentPointCenter: paymentPointCenter ?? this.paymentPointCenter,
      twoFactorMode: twoFactorMode ?? this.twoFactorMode,
    );
  }
}

@immutable
class PayoutQueueItem {
  const PayoutQueueItem({
    required this.generalNo,
    required this.currencyCode,
    required this.flagEmoji,
    required this.formattedAmount,
    required this.remainingAmount,
    required this.totalPaidAmount,
    required this.sender,
    required this.beneficiary,
    required this.beneficiaryPhone,
    required this.dateLabel,
    required this.status,
  });

  final String generalNo;
  final String currencyCode;
  final String flagEmoji;
  final String formattedAmount;
  final double remainingAmount;
  final double totalPaidAmount;
  final String sender;
  final String beneficiary;
  final String beneficiaryPhone;
  final String dateLabel;
  final String status;

  PayoutQueueItem copyWith({
    String? status,
    double? remainingAmount,
    double? totalPaidAmount,
  }) {
    return PayoutQueueItem(
      generalNo: generalNo,
      currencyCode: currencyCode,
      flagEmoji: flagEmoji,
      formattedAmount: formattedAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      totalPaidAmount: totalPaidAmount ?? this.totalPaidAmount,
      sender: sender,
      beneficiary: beneficiary,
      beneficiaryPhone: beneficiaryPhone,
      dateLabel: dateLabel,
      status: status ?? this.status,
    );
  }
}

@immutable
class MonitorOperationItem {
  const MonitorOperationItem({
    required this.generalNo,
    required this.status,
    required this.formattedAmount,
    required this.corridor,
    required this.timestamp,
    required this.mode,
    this.flagWarning,
  });

  final String generalNo;
  final String status;
  final String formattedAmount;
  final String corridor;
  final String timestamp;
  final String mode; // INCOMING, OUTGOING, DEPOSIT, APPROVAL
  final String? flagWarning;

  MonitorOperationItem copyWith({
    String? status,
    String? flagWarning,
    bool clearWarning = false,
  }) {
    return MonitorOperationItem(
      generalNo: generalNo,
      status: status ?? this.status,
      formattedAmount: formattedAmount,
      corridor: corridor,
      timestamp: timestamp,
      mode: mode,
      flagWarning: clearWarning ? null : (flagWarning ?? this.flagWarning),
    );
  }
}

@immutable
class RemittanceContact {
  const RemittanceContact({required this.name, required this.phone});

  final String name;
  final String phone;

  String get displayLabel => phone.isEmpty ? name : '$name • $phone';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RemittanceContact && other.name == name && other.phone == phone;

  @override
  int get hashCode => Object.hash(name, phone);
}
