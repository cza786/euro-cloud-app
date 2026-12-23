import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class OrganizationSettingsState {
  const OrganizationSettingsState({
    this.kycVerified = true,
    this.moduleDefaultPeriods = const {
      'Outgoing': 'Today',
      'Incoming': 'Today',
      'Remittance Approval': 'Today',
      'Adjustment': 'Today',
      'Deposit': 'Today',
      'Income Statement & Reports': 'This Month',
    },
  });

  final bool kycVerified;
  final Map<String, String> moduleDefaultPeriods;

  String periodFor(String module) => moduleDefaultPeriods[module] ?? 'Today';

  OrganizationSettingsState copyWith({
    bool? kycVerified,
    Map<String, String>? moduleDefaultPeriods,
  }) {
    return OrganizationSettingsState(
      kycVerified: kycVerified ?? this.kycVerified,
      moduleDefaultPeriods: moduleDefaultPeriods ?? this.moduleDefaultPeriods,
    );
  }
}

class OrganizationSettingsNotifier extends Notifier<OrganizationSettingsState> {
  @override
  OrganizationSettingsState build() => const OrganizationSettingsState();

  void toggleKycDemo() =>
      state = state.copyWith(kycVerified: !state.kycVerified);

  void setModuleDefaultPeriod(String module, String period) {
    final next = Map<String, String>.from(state.moduleDefaultPeriods);
    next[module] = period;
    state = state.copyWith(moduleDefaultPeriods: next);
  }
}

final organizationSettingsProvider =
    NotifierProvider<OrganizationSettingsNotifier, OrganizationSettingsState>(
      OrganizationSettingsNotifier.new,
    );
