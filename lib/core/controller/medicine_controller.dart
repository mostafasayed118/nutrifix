import 'dart:convert';

import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MedicineController extends GetxController {
  static const String storageKey = 'medicines';

  final RxList<Medicine> medicines = <Medicine>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// Reads the persisted reminders back into [medicines].
  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(storageKey);
    if (jsonList == null) {
      return;
    }
    medicines
      ..clear()
      ..addAll(
        jsonList.map(
          (String jsonMedicine) => Medicine.fromJson(
              jsonDecode(jsonMedicine) as Map<String, dynamic>),
        ),
      );
  }

  /// Kept under its original name so existing callers keep working.
  Future<void> makeMedicineList() => load();

  /// Appends [newMedicine] to the list and to the persisted reminders.
  Future<void> updateMedicineList(Medicine newMedicine) async {
    medicines.add(newMedicine);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = prefs.getStringList(storageKey) ?? <String>[];
    jsonList.add(jsonEncode(newMedicine.toJson()));
    await prefs.setStringList(storageKey, jsonList);
  }

  /// Drops [tobeRemoved] from the list, cancels its notifications and
  /// rewrites the persisted reminders.
  Future<void> removeMedicine(Medicine tobeRemoved) async {
    medicines.removeWhere(
      (Medicine medicine) => medicine.medicineName == tobeRemoved.medicineName,
    );

    final FlutterLocalNotificationsPlugin plugin =
        FlutterLocalNotificationsPlugin();
    try {
      for (int i = 0; i < (24 / tobeRemoved.interval!).floor(); i++) {
        await plugin.cancel(int.parse(tobeRemoved.notificationIDs![i]));
      }
    } catch (error) {
      // A failing platform channel must not keep the reminder in the app.
      debugPrint('MedicineController: could not cancel notifications: $error');
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      storageKey,
      medicines.map((Medicine m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
