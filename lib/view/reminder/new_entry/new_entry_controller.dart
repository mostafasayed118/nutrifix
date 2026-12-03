import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/errors.dart';
import '../../../core/models/medicine_type.dart';

class NewEntryState {
  const NewEntryState({
    this.selectedMedicineType = MedicineType.None,
    this.selectedInterval = 0,
    this.selectedTimeOfDay = 'none',
    this.error,
  });

  final MedicineType selectedMedicineType;
  final int selectedInterval;
  final String selectedTimeOfDay;
  final EntryError? error;

  NewEntryState copyWith({
    MedicineType? selectedMedicineType,
    int? selectedInterval,
    String? selectedTimeOfDay,
    EntryError? error,
    bool clearError = false,
  }) {
    return NewEntryState(
      selectedMedicineType: selectedMedicineType ?? this.selectedMedicineType,
      selectedInterval: selectedInterval ?? this.selectedInterval,
      selectedTimeOfDay: selectedTimeOfDay ?? this.selectedTimeOfDay,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final NotifierProvider<NewEntryController, NewEntryState> newEntryProvider =
    NotifierProvider.autoDispose<NewEntryController, NewEntryState>(
  NewEntryController.new,
);

class NewEntryController extends Notifier<NewEntryState> {
  @override
  NewEntryState build() => const NewEntryState();

  void submitError(EntryError error) {
    state = state.copyWith(error: error);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void updateInterval(int interval) {
    state = state.copyWith(selectedInterval: interval);
  }

  void updateTime(String time) {
    state = state.copyWith(selectedTimeOfDay: time);
  }

  void updateSelectedMedicine(MedicineType type) {
    state = state.copyWith(
      selectedMedicineType:
          type == state.selectedMedicineType ? MedicineType.None : type,
    );
  }
}
