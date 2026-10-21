import 'package:fitness_workout_app_1/core/models/errors.dart';
import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:get/get.dart';

class NewEntryController extends GetxController {
  final Rx<MedicineType> selectedMedicineType = MedicineType.None.obs;
  final RxInt selectedInterval = 0.obs;
  final RxString selectedTimeOfDay = 'none'.obs;
  final Rxn<EntryError> error = Rxn<EntryError>();

  void submitError(EntryError error) {
    this.error.value = error;
  }

  void updateInterval(int interval) {
    selectedInterval.value = interval;
  }

  void updateTime(String time) {
    selectedTimeOfDay.value = time;
  }

  void updateSelectedMedicine(MedicineType type) {
    selectedMedicineType.value =
        type == selectedMedicineType.value ? MedicineType.None : type;
  }
}
