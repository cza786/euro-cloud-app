import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class PinEntryState {
  const PinEntryState({
    this.pin = '',
    this.hasError = false,
    this.statusMessage,
  });

  final String pin;
  final bool hasError;
  final String? statusMessage;

  PinEntryState copyWith({
    String? pin,
    bool? hasError,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return PinEntryState(
      pin: pin ?? this.pin,
      hasError: hasError ?? this.hasError,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }
}

class PinEntryNotifier extends Notifier<PinEntryState> {
  @override
  PinEntryState build() => const PinEntryState();

  Future<bool> appendDigit(String digit) async {
    final expectedLength = ref.read(activeAccountProvider).pinLength;
    if (state.pin.length >= expectedLength) return false;

    final nextPin = '${state.pin}$digit';
    state = state.copyWith(pin: nextPin, hasError: false, clearStatus: true);

    if (nextPin.length == expectedLength) {
      final verified = await ref.read(authRepoProvider).verifyPin(nextPin);
      if (verified) {
        state = state.copyWith(
          hasError: false,
          statusMessage: 'PIN Verified • Unlocking workspace',
        );
        ref.read(activeAccountProvider.notifier).unlockSession();
        state = const PinEntryState();
        return true;
      } else {
        state = state.copyWith(
          hasError: true,
          statusMessage: 'Incorrect PIN • Try again',
        );
        return false;
      }
    }
    return false;
  }

  void clearAfterError() {
    state = const PinEntryState();
  }

  void backspace() {
    if (state.pin.isEmpty) return;
    state = state.copyWith(
      pin: state.pin.substring(0, state.pin.length - 1),
      hasError: false,
      clearStatus: true,
    );
  }

  void unlockWithBiometrics() {
    state = state.copyWith(
      statusMessage: 'Face ID Verified • Unlocking workspace',
    );
    ref.read(activeAccountProvider.notifier).unlockSession();
    state = const PinEntryState();
  }

  void showInfoMessage(String message) {
    state = state.copyWith(hasError: false, statusMessage: message);
  }
}

final pinProvider = NotifierProvider<PinEntryNotifier, PinEntryState>(
  PinEntryNotifier.new,
);
