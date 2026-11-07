import 'dart:math';

import 'package:fitness_workout_app_1/core/constants.dart';
import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/models/errors.dart';
import 'package:fitness_workout_app_1/core/models/medicine.dart';
import 'package:fitness_workout_app_1/core/models/medicine_type.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/main_tab/select_view.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_controller.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/select_time.dart';
import 'package:fitness_workout_app_1/view/reminder/success_screen/success_screen.dart';
import 'package:fitness_workout_app_1/widget/interval_selection.dart';
import 'package:fitness_workout_app_1/widget/medicine_type_column.dart';
import 'package:fitness_workout_app_1/widget/panel_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:timezone/timezone.dart' as tz;

class NewEntryPage extends StatefulWidget {
  const NewEntryPage({super.key});

  @override
  State<NewEntryPage> createState() => _NewEntryPageState();
}

class _NewEntryPageState extends State<NewEntryPage> {
  late TextEditingController nameController;
  late TextEditingController dosageController;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  late final NewEntryController _newEntryController;
  late GlobalKey<ScaffoldState> _scaffoldKey;
  Worker? _errorWorker;
  bool _isSaving = false;

  @override
  void dispose() {
    _errorWorker?.dispose();
    Get.delete<NewEntryController>();
    nameController.dispose();
    dosageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    dosageController = TextEditingController();
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    _newEntryController = Get.find<NewEntryController>();
    _scaffoldKey = GlobalKey<ScaffoldState>();
    initializeErrorListen();
  }

  @override
  Widget build(BuildContext context) {
    final MedicineController medicineController =
        Get.find<MedicineController>();
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      key: _scaffoldKey,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          AppStrings.addNew,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'Hind',
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all((MediaQuery.of(context).size.height * 0.02)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanelTitle(
                title: l10n.reminderMedicineNameTitle,
                isRequired: true,
              ),
              TextFormField(
                cursorColor: AppColor.primaryBorder,
                maxLength: 70,
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColor.primaryColor4),
                  ),
                  hintText: l10n.reminderMedicineNameHint,
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColor.primaryBorder),
                  ),
                  border: const UnderlineInputBorder(),
                ),
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: AppColor.primaryText,
                      fontFamily: AppStrings.fontFamilyHind,
                      fontWeight: FontWeight.w600,
                      fontSize: Responsive.of(context).resolveFontSize(10),
                    ),
              ),
              PanelTitle(
                title: l10n.reminderDosageMgTitle,
                isRequired: false,
              ),
              TextFormField(
                cursorColor: AppColor.primaryBorder,
                maxLength: 12,
                controller: dosageController,
                textCapitalization: TextCapitalization.words,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColor.primaryColor4),
                  ),
                  hintText: l10n.reminderDosageMgHint,
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColor.primaryBorder),
                  ),
                  border: const UnderlineInputBorder(),
                ),
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: AppColor.primaryText,
                      fontFamily: AppStrings.fontFamilyHind,
                      fontWeight: FontWeight.w600,
                      fontSize: Responsive.of(context).resolveFontSize(10),
                    ),
              ),
              SizedBox(height: (MediaQuery.of(context).size.height * 0.01)),
              PanelTitle(
                title: l10n.reminderMedicineTypeTitle,
                isRequired: false,
              ),
              Padding(
                padding: EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
                child: Obx(
                  () {
                    final selected =
                        _newEntryController.selectedMedicineType.value;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        //not yet clickable?
                        MedicineTypeColumn(
                          medicineType: MedicineType.Bottle,
                          name: l10n.bottle,
                          iconPath: AppAssets.bottleIcon,
                          isSelected:
                              selected == MedicineType.Bottle ? true : false,
                        ),
                        MedicineTypeColumn(
                          medicineType: MedicineType.Pill,
                          name: l10n.pills,
                          iconPath: AppAssets.pillIcon,
                          isSelected:
                              selected == MedicineType.Pill ? true : false,
                        ),
                        MedicineTypeColumn(
                          medicineType: MedicineType.Syringe,
                          name: l10n.syringe,
                          iconPath: AppAssets.syringeIcon,
                          isSelected:
                              selected == MedicineType.Syringe ? true : false,
                        ),
                        MedicineTypeColumn(
                          medicineType: MedicineType.Tablet,
                          name: l10n.tablet,
                          iconPath: AppAssets.tabletIcon,
                          isSelected:
                              selected == MedicineType.Tablet ? true : false,
                        ),
                      ],
                    );
                  },
                ),
              ),
              PanelTitle(
                title: l10n.reminderIntervalSelectionTitle,
                isRequired: true,
              ),
              const IntervalSelection(),
              Row(
                children: [
                  Expanded(
                    child: PanelTitle(
                      title: l10n.reminderStartingTimeTitle,
                      isRequired: true,
                    ),
                  ),
                  SizedBox(width: (MediaQuery.of(context).size.width * 0.02)),
                  const SelectTime(),
                ],
              ),
              SizedBox(height: (MediaQuery.of(context).size.height * 0.09)),
              Padding(
                padding: EdgeInsets.only(left: (MediaQuery.of(context).size.width * 0.08), right: (MediaQuery.of(context).size.width * 0.08)),
                child: SizedBox(
                  width: (MediaQuery.of(context).size.width * 0.8),
                  height: 48,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(35),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryColor1,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: AppColor.white,
                      ),
                      child: Center(
                        child: Text(
                          l10n.confirm,
                          style:
                              Theme.of(context).textTheme.titleSmall!.copyWith(
                                    color: AppColor.primaryText,
                                    fontFamily: AppStrings.fontFamilyHind,
                                    fontWeight: FontWeight.w700,
                                    fontSize: Responsive.of(context).resolveFontSize(18),
                                  ),
                        ),
                      ),
                      onPressed: () async {
                        if (_isSaving) return;
                        _isSaving = true;
                        try {
                          //add medicine
                          //some validations
                          //go to success screen

                          String? medicineName;
                          int? dosage;

                          //medicineName
                          if (nameController.text == "") {
                            _newEntryController.submitError(
                              EntryError.nameNull,
                            );
                            return;
                          }
                          if (nameController.text != "") {
                            medicineName = nameController.text;
                          }
                          //dosage
                          if (dosageController.text == "") {
                            dosage = 0;
                          }
                          if (dosageController.text != "") {
                            dosage = int.tryParse(dosageController.text) ?? 0;
                          }
                          for (var medicine in medicineController.medicines) {
                            if (medicineName == medicine.medicineName) {
                              _newEntryController.submitError(
                                EntryError.nameDuplicate,
                              );
                              return;
                            }
                          }
                          if (_newEntryController.selectedInterval.value == 0) {
                            _newEntryController
                                .submitError(EntryError.interval);
                            return;
                          }
                          if (_newEntryController.selectedTimeOfDay.value
                                  .toLowerCase() ==
                              'none') {
                            _newEntryController.submitError(
                              EntryError.startTime,
                            );
                            return;
                          }

                          String medicineType = _newEntryController
                              .selectedMedicineType.value
                              .toString()
                              .substring(13);

                          int interval =
                              _newEntryController.selectedInterval.value;
                          String startTime =
                              _newEntryController.selectedTimeOfDay.value;

                          List<int> intIDs = makeIDs(
                            24 / _newEntryController.selectedInterval.value,
                          );
                          List<String> notificationIDs =
                              intIDs.map((i) => i.toString()).toList();

                          Medicine newEntryMedicine = Medicine(
                            notificationIDs: notificationIDs,
                            medicineName: medicineName,
                            dosage: dosage,
                            medicineType: medicineType,
                            interval: interval,
                            startTime: startTime,
                          );

                          final granted = await LocalNotificationService
                              .requestPermission();
                          if (!granted) {
                            if (!mounted) return;
                            displayError(l10n.reminderEnableNotifications);
                            return;
                          }

                          // Persist first so an alarm can never outlive the
                          // medicine it belongs to.
                          final saved = await medicineController
                              .updateMedicineList(newEntryMedicine);
                          if (!saved) {
                            if (!mounted) return;
                            displayError(l10n.reminderCouldNotSave);
                            return;
                          }

                          try {
                            await scheduleNotification(newEntryMedicine);
                          } on LocalTimeZoneUnavailableException {
                            await medicineController.removeMedicine(
                              newEntryMedicine,
                            );
                            if (!mounted) return;
                            displayError(l10n.notificationTimeZoneUnavailable);
                            return;
                          } catch (_) {
                            await medicineController.removeMedicine(
                              newEntryMedicine,
                            );
                            if (!mounted) return;
                            displayError(l10n.reminderCouldNotSchedule);
                            return;
                          }

                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SuccessScreen(),
                            ),
                          );
                        } finally {
                          _isSaving = false;
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void initializeErrorListen() {
    _errorWorker = ever<EntryError?>(_newEntryController.error, (error) {
      if (error == null || !mounted) return;
      final l10n = AppLocalizations.of(context);
      switch (error) {
        case EntryError.nameNull:
          displayError(l10n.reminderErrorNameRequired);
          break;

        case EntryError.nameDuplicate:
          displayError(l10n.reminderErrorNameDuplicate);
          break;
        case EntryError.dosage:
          displayError(l10n.reminderErrorDosageRequired);
          break;
        case EntryError.interval:
          displayError(l10n.reminderErrorIntervalRequired);
          break;
        case EntryError.startTime:
          displayError(l10n.reminderErrorStartTimeRequired);
          break;
        default:
      }
      // reset so the same error can be reported again on the next submit
      _newEntryController.error.value = null;
    });
  }

  void displayError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColor.red,
        content: Text(
          error,
          style: TextStyle(
            color: AppColor.onPrimary,
            fontFamily: AppStrings.fontFamilyHind,
            fontWeight: FontWeight.w700,
          ),
        ),
        duration: const Duration(milliseconds: 2000),
      ),
    );
  }

  List<int> makeIDs(double n) {
    var rng = Random();
    List<int> ids = [];
    for (int i = 0; i < n; i++) {
      ids.add(rng.nextInt(1000000000));
    }
    return ids;
  }

  Future<void> scheduleNotification(Medicine medicine) async {
    LocalNotificationService.requireLocalTimeZone();
    final l10n = AppLocalizations.of(context);
    final startTime = medicine.startTime;
    if (startTime == null ||
        startTime.length != 4 ||
        int.tryParse(startTime) == null) {
      throw StateError('Invalid start time');
    }

    final ogValue = int.parse(startTime.substring(0, 2));
    final minute = int.parse(startTime.substring(2, 4));

    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'repeatDailyAtTime channel id',
      'repeatDailyAtTime channel name',
      importance: Importance.max,
      ledColor: kOtherColor,
      ledOffMs: 1000,
      ledOnMs: 1000,
      enableLights: true,
    );

    var iOSPlatformChannelSpecifics = const DarwinNotificationDetails();

    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    final scheduledIds = <int>[];
    try {
      for (int i = 0; i < (24 / medicine.interval!).floor(); i++) {
        final hour = (ogValue + medicine.interval! * i) % 24;
        final id = int.parse(medicine.notificationIDs![i].toString());
        await flutterLocalNotificationsPlugin.zonedSchedule(
          id,
          l10n.reminderNotificationTitle('${medicine.medicineName}'),
          medicine.medicineType != null && medicine.medicineType != 'None'
              ? l10n.reminderNotificationBodyWithType(
                  medicine.medicineType!.toLowerCase(),
                )
              : l10n.reminderNotificationBody,
          LocalNotificationService.nextOccurrence(
            hour: hour,
            minute: minute,
            now: tz.TZDateTime.now(tz.local),
          ),
          platformChannelSpecifics,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'scheduled payload',
        );
        scheduledIds.add(id);
      }
    } catch (_) {
      for (final id in scheduledIds) {
        await flutterLocalNotificationsPlugin.cancel(id);
      }
      rethrow;
    }
  }
}
