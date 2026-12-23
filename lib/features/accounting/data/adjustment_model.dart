import 'package:material_ui/material_ui.dart';

@immutable
class FxAdjustmentDraft {
  const FxAdjustmentDraft({
    this.mode = 'Buy',
    this.fromAccount = 'Aleppo HQ — USD Vault',
    this.contraAccount = 'Istanbul Desk — TRY Cashbox',
    this.sourceAmount = 5000.0,
    this.sourceCurrency = 'USD',
    this.contraCurrency = 'TRY',
    this.rate = 34.45,
    this.sourceCommissionKind = 'Collected',
    this.sourceCommission = 25.0,
    this.contraCommissionKind = 'We Pay',
    this.contraCommission = 0.0,
    this.notes = '',
    this.costCenter = 'Cost Center: Aleppo HQ Treasury',
  });

  final String mode;
  final String fromAccount;
  final String contraAccount;
  final double sourceAmount;
  final String sourceCurrency;
  final String contraCurrency;
  final double rate;
  final String sourceCommissionKind;
  final double sourceCommission;
  final String contraCommissionKind;
  final double contraCommission;
  final String notes;
  final String costCenter;

  double get outputAmount => sourceAmount * rate;
}
