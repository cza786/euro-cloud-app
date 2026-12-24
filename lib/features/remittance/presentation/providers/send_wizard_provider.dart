import 'package:eurocloud/features/remittance/data/mock_remittance_repo.dart';
import 'package:eurocloud/features/remittance/data/remittance_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class SendWizardState {
  const SendWizardState({
    this.draft = const RemittanceDraft(),
    this.wizardStep = 0, // 0=Details, 1=Preview, 2=Completed
    this.detailsSubTab = 0, // 0=Info, 1=People, 2=Pay-In, 3=Routing
    this.generatedReceiptNo = 'EC2026-8849201',
    this.generatedPin = '492817',
    this.senders = MockRemittanceRepo.initialSenders,
    this.beneficiaries = MockRemittanceRepo.initialBeneficiaries,
  });

  final RemittanceDraft draft;
  final int wizardStep;
  final int detailsSubTab;
  final String generatedReceiptNo;
  final String generatedPin;
  final List<RemittanceContact> senders;
  final List<RemittanceContact> beneficiaries;

  double get progressFraction {
    if (wizardStep == 0) {
      return (0.3333 + (detailsSubTab * 0.11)).clamp(0.3333, 0.6666);
    }
    if (wizardStep == 1) return 0.6666;
    return 1.0;
  }

  SendWizardState copyWith({
    RemittanceDraft? draft,
    int? wizardStep,
    int? detailsSubTab,
    String? generatedReceiptNo,
    String? generatedPin,
    List<RemittanceContact>? senders,
    List<RemittanceContact>? beneficiaries,
  }) {
    return SendWizardState(
      draft: draft ?? this.draft,
      wizardStep: wizardStep ?? this.wizardStep,
      detailsSubTab: detailsSubTab ?? this.detailsSubTab,
      generatedReceiptNo: generatedReceiptNo ?? this.generatedReceiptNo,
      generatedPin: generatedPin ?? this.generatedPin,
      senders: senders ?? this.senders,
      beneficiaries: beneficiaries ?? this.beneficiaries,
    );
  }
}

class SendWizardNotifier extends Notifier<SendWizardState> {
  int _counter = 0;

  @override
  SendWizardState build() => const SendWizardState();

  void updateDraft(RemittanceDraft draft) =>
      state = state.copyWith(draft: draft);

  void selectSender(RemittanceContact contact) {
    state = state.copyWith(
      draft: state.draft.copyWith(
        senderName: contact.name,
        senderPhone: contact.phone,
      ),
    );
  }

  void selectBeneficiary(RemittanceContact contact) {
    state = state.copyWith(
      draft: state.draft.copyWith(
        beneficiaryName: contact.name,
        beneficiaryPhone: contact.phone,
      ),
    );
  }

  void addAndSelectSender(RemittanceContact contact) {
    final next = state.senders.contains(contact)
        ? state.senders
        : [...state.senders, contact];
    state = state.copyWith(
      senders: next,
      draft: state.draft.copyWith(
        senderName: contact.name,
        senderPhone: contact.phone,
      ),
    );
  }

  void addAndSelectBeneficiary(RemittanceContact contact) {
    final next = state.beneficiaries.contains(contact)
        ? state.beneficiaries
        : [...state.beneficiaries, contact];
    state = state.copyWith(
      beneficiaries: next,
      draft: state.draft.copyWith(
        beneficiaryName: contact.name,
        beneficiaryPhone: contact.phone,
      ),
    );
  }

  void setDetailsTab(int index) =>
      state = state.copyWith(detailsSubTab: index.clamp(0, 3));

  void continueForward() {
    if (state.wizardStep == 0) {
      if (state.detailsSubTab < 3) {
        state = state.copyWith(detailsSubTab: state.detailsSubTab + 1);
      } else {
        state = state.copyWith(wizardStep: 1);
      }
    } else if (state.wizardStep == 1) {
      state = state.copyWith(wizardStep: 2);
    }
  }

  void goBackStep() {
    if (state.wizardStep == 1) {
      state = state.copyWith(wizardStep: 0, detailsSubTab: 3);
    } else if (state.wizardStep == 0 && state.detailsSubTab > 0) {
      state = state.copyWith(detailsSubTab: state.detailsSubTab - 1);
    }
  }

  void resetWizard() {
    _counter++;
    final nextNo = 'EC2026-${8849201 + _counter}';
    final nextPin = (492817 + _counter * 13).toString().padLeft(6, '0');
    state = SendWizardState(
      generatedReceiptNo: nextNo,
      generatedPin: nextPin,
      senders: state.senders,
      beneficiaries: state.beneficiaries,
    );
  }
}

final sendWizardProvider =
    NotifierProvider<SendWizardNotifier, SendWizardState>(
      SendWizardNotifier.new,
    );
