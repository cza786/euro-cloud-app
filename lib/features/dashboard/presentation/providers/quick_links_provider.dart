import 'package:eurocloud/features/dashboard/data/quick_link_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class QuickLinksState {
  const QuickLinksState({required this.pinned, required this.available});

  final List<QuickLinkShortcut> pinned;
  final List<QuickLinkShortcut> available;

  QuickLinksState copyWith({
    List<QuickLinkShortcut>? pinned,
    List<QuickLinkShortcut>? available,
  }) {
    return QuickLinksState(
      pinned: pinned ?? this.pinned,
      available: available ?? this.available,
    );
  }
}

class QuickLinksNotifier extends Notifier<QuickLinksState> {
  @override
  QuickLinksState build() {
    return const QuickLinksState(
      pinned: kInitialPinnedShortcuts,
      available: kInitialAvailableShortcuts,
    );
  }

  void reorderPinned(int oldIndex, int newIndex) {
    final list = List<QuickLinkShortcut>.from(state.pinned);
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = state.copyWith(pinned: list);
  }

  void unpinShortcut(QuickLinkShortcut item) {
    final nextPinned = state.pinned.where((e) => e.id != item.id).toList();
    final nextAvail = [...state.available, item];
    state = state.copyWith(pinned: nextPinned, available: nextAvail);
  }

  void pinShortcut(QuickLinkShortcut item) {
    final nextAvail = state.available.where((e) => e.id != item.id).toList();
    final nextPinned = [...state.pinned, item];
    state = state.copyWith(pinned: nextPinned, available: nextAvail);
  }
}

final quickLinksProvider =
    NotifierProvider<QuickLinksNotifier, QuickLinksState>(
      QuickLinksNotifier.new,
    );
