import 'dart:math';

import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/errors.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/models/medicine_type.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:nutrifix/view/reminder/new_entry/select_time.dart';
import 'package:nutrifix/view/reminder/success_screen/success_screen.dart';
import 'package:nutrifix/widget/interval_selection.dart';
import 'package:nutrifix/widget/medicine_type_column.dart';
import 'package:nutrifix/widget/panel_title.dart';
import 'package:flutter/material.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/utils/responsive.dart';

class NewEntryPage extends ConsumerStatefulWidget {
  const NewEntryPage({super.key, this.medicine});

  /// When set, the form edits this medicine instead of creating a new one:
  /// fields are pre-filled and saving updates it in place.
  final Medicine? medicine;

  @override
  ConsumerState<NewEntryPage> createState() => _NewEntryPageState();
}

class _NewEntryPageState extends ConsumerState<NewEntryPage> {
  late TextEditingController nameController;
  late TextEditingController dosageController;
  late GlobalKey<ScaffoldState> _scaffoldKey;
  bool _isSaving = false;

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final editing = widget.medicine;
    // Dosage 0/null means "not specified" on the details screen, so the
    // field opens empty rather than showing a misleading 0.
    final initialDosage =
        (editing == null || editing.dosage == null || editing.dosage == 0)
            ? ''
            : editing.dosage.toString();
    nameController = TextEditingController(text: editing?.getName ?? '');
    dosageController = TextEditingController(text: initialDosage);
    _scaffoldKey = GlobalKey<ScaffoldState>();
    if (editing != null) {
      // Seeding mutates the provider, which Riverpod forbids during the
      // build phase initState runs in; defer to the first frame end.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(newEntryProvider.notifier).seed(editing);
        }
      });
    }
  }

  /// The stored `HHMM` start time as a [TimeOfDay] for the picker button,
  /// or null when the stored value is not a valid time.
  TimeOfDay? get _initialTime {
    final start = widget.medicine?.startTime;
    if (start == null || start.length != 4) {
      return null;
    }
    final hour = int.tryParse(start.substring(0, 2));
    final minute = int.tryParse(start.substring(2, 4));
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  Widget build(BuildContext context) {
    final MedicineController medicineController =
        ref.read(medicineProvider.notifier);
    final NewEntryState newEntry = ref.watch(newEntryProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen<NewEntryState>(newEntryProvider, (previous, next) {
      final error = next.error;
      if (error == null || error == previous?.error) return;
      showEntryError(error, l10n);
      ref.read(newEntryProvider.notifier).clearError();
    });
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      key: _scaffoldKey,
      resizeToAvoidBottomInset: false,
      appBar: appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: appBarTitle(
          widget.medicine != null ? l10n.profileEditButton : AppStrings.addNew,
          fontFamily: AppStrings.fontFamilyBody,
        ),
        actions: [
          appBarMoreButton(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
            },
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
                      fontFamily: AppStrings.fontFamilyBody,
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
                      fontFamily: AppStrings.fontFamilyBody,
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
                padding: EdgeInsets.only(
                    top: (MediaQuery.of(context).size.height * 0.01)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //not yet clickable?
                    MedicineTypeColumn(
                      medicineType: MedicineType.Bottle,
                      name: l10n.bottle,
                      iconPath: AppAssets.bottleIcon,
                      isSelected:
                          newEntry.selectedMedicineType == MedicineType.Bottle,
                    ),
                    MedicineTypeColumn(
                      medicineType: MedicineType.Pill,
                      name: l10n.pills,
                      iconPath: AppAssets.pillIcon,
                      isSelected:
                          newEntry.selectedMedicineType == MedicineType.Pill,
                    ),
                    MedicineTypeColumn(
                      medicineType: MedicineType.Syringe,
                      name: l10n.syringe,
                      iconPath: AppAssets.syringeIcon,
                      isSelected:
                          newEntry.selectedMedicineType == MedicineType.Syringe,
                    ),
                    MedicineTypeColumn(
                      medicineType: MedicineType.Tablet,
                      name: l10n.tablet,
                      iconPath: AppAssets.tabletIcon,
                      isSelected:
                          newEntry.selectedMedicineType == MedicineType.Tablet,
                    ),
                  ],
                ),
              ),
              PanelTitle(
                title: l10n.reminderIntervalSelectionTitle,
                isRequired: true,
              ),
              IntervalSelection(initialInterval: widget.medicine?.interval),
              Row(
                children: [
                  Expanded(
                    child: PanelTitle(
                      title: l10n.reminderStartingTimeTitle,
                      isRequired: true,
                    ),
                  ),
                  SizedBox(width: (MediaQuery.of(context).size.width * 0.02)),
                  SelectTime(initialTime: _initialTime),
                ],
              ),
              SizedBox(height: (MediaQuery.of(context).size.height * 0.09)),
              Padding(
                padding: EdgeInsets.only(
                    left: (MediaQuery.of(context).size.width * 0.08),
                    right: (MediaQuery.of(context).size.width * 0.08)),
                child: SizedBox(
                  width: (MediaQuery.of(context).size.width * 0.8),
                  height: 48,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(12),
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
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall!
                              .copyWith(
                                color: AppColor.primaryText,
                                fontFamily: AppStrings.fontFamilyBody,
                                fontWeight: FontWeight.w700,
                                fontSize:
                                    Responsive.of(context).resolveFontSize(18),
                              ),
                        ),
                      ),
                      onPressed: () async {
                        if (_isSaving) return;
                        _isSaving = true;
                        try {
                          final NewEntryController newEntryController =
                              ref.read(newEntryProvider.notifier);
                          final NewEntryState entry =
                              ref.read(newEntryProvider);
                          //add medicine
                          //some validations
                          //go to success screen

                          String? medicineName;
                          int? dosage;

                          //medicineName
                          final trimmedName = nameController.text.trim();
                          if (trimmedName.isEmpty) {
                            newEntryController.submitError(
                              EntryError.nameNull,
                            );
                            return;
                          }
                          medicineName = trimmedName;
                          //dosage (optional field: empty stays 0, but a
                          //value the user actually typed must be a
                          //non-negative number)
                          final dosageText = dosageController.text.trim();
                          if (dosageText.isEmpty) {
                            dosage = 0;
                          } else {
                            final parsedDosage = int.tryParse(dosageText);
                            if (parsedDosage == null || parsedDosage < 0) {
                              newEntryController.submitError(
                                EntryError.dosage,
                              );
                              return;
                            }
                            dosage = parsedDosage;
                          }
                          for (var medicine in medicineController.medicines) {
                            // The medicine being edited is not a duplicate of
                            // itself; renaming onto ANOTHER medicine still is.
                            if (widget.medicine != null &&
                                medicine.medicineName ==
                                    widget.medicine!.medicineName) {
                              continue;
                            }
                            if ((medicine.medicineName ?? '')
                                    .trim()
                                    .toLowerCase() ==
                                medicineName.toLowerCase()) {
                              newEntryController.submitError(
                                EntryError.nameDuplicate,
                              );
                              return;
                            }
                          }
                          if (entry.selectedInterval == 0) {
                            newEntryController.submitError(EntryError.interval);
                            return;
                          }
                          if (entry.selectedTimeOfDay.toLowerCase() == 'none') {
                            newEntryController.submitError(
                              EntryError.startTime,
                            );
                            return;
                          }

                          String medicineType = entry.selectedMedicineType
                              .toString()
                              .substring(13);

                          int interval = entry.selectedInterval;
                          String startTime = entry.selectedTimeOfDay;

                          // On edit, keep the existing ids as a prefix (an
                          // unchanged interval keeps the identical list, so
                          // the OS alarms are replaced in place) and only
                          // mint fresh ids for slots the old interval lacked.
                          // The page cancels the old medicine by its own
                          // interval count, which also wipes surplus ids when
                          // the interval grows.
                          final editing = widget.medicine;
                          final idCount = (24 / entry.selectedInterval).floor();
                          final oldIDs = editing == null
                              ? const <String>[]
                              : (editing.notificationIDs ?? const <dynamic>[])
                                  .map((id) => id.toString())
                                  .toList();
                          final prefix = oldIDs.take(idCount).toList();
                          final fresh = makeIDs(
                            (idCount - prefix.length).toDouble(),
                          ).map((i) => i.toString()).toList();
                          List<String> notificationIDs = [...prefix, ...fresh];

                          Medicine newEntryMedicine = Medicine(
                            notificationIDs: notificationIDs,
                            medicineName: medicineName,
                            dosage: dosage,
                            medicineType: medicineType,
                            interval: interval,
                            startTime: startTime,
                          );

                          final exactAllowed = await MedicineReminderScheduler
                              .ensureExactPermission();
                          if (!exactAllowed) {
                            if (!mounted) return;
                            displayError(l10n.exactAlarmDenial);
                            return;
                          }

                          final granted = await LocalNotificationService
                              .requestPermission();
                          if (!granted) {
                            if (!mounted) return;
                            displayError(l10n.reminderEnableNotifications);
                            return;
                          }

                          if (editing != null) {
                            // Edit: persist the replacement first (the old
                            // alarms stay valid until this succeeds), then
                            // cancel the old medicine's alarms and schedule
                            // the updated one. A scheduling failure restores
                            // the stored entry and its alarms best-effort.
                            final saved = await medicineController
                                .updateMedicine(editing, newEntryMedicine);
                            if (!saved) {
                              if (!mounted) return;
                              displayError(l10n.reminderCouldNotSave);
                              return;
                            }
                            await MedicineReminderScheduler.cancelMedicine(
                              editing,
                            );
                            try {
                              await MedicineReminderScheduler.scheduleMedicine(
                                newEntryMedicine,
                                l10n,
                              );
                            } on LocalTimeZoneUnavailableException {
                              await _rollbackEdit(
                                editing,
                                newEntryMedicine,
                                l10n,
                              );
                              if (!mounted) return;
                              displayError(
                                  l10n.notificationTimeZoneUnavailable);
                              return;
                            } catch (_) {
                              await _rollbackEdit(
                                editing,
                                newEntryMedicine,
                                l10n,
                              );
                              if (!mounted) return;
                              displayError(l10n.reminderCouldNotSchedule);
                              return;
                            }
                            if (!context.mounted) return;
                            // The details screen holds a stale snapshot of the
                            // old medicine, so leave the whole stack instead
                            // of popping back to it.
                            Navigator.popUntil(
                                context, (route) => route.isFirst);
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
                            await MedicineReminderScheduler.scheduleMedicine(
                              newEntryMedicine,
                              l10n,
                            );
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

  /// Best-effort restore after a failed edit schedule: put the original
  /// medicine back in storage and re-schedule its alarms (the scheduler
  /// already cancelled any partially scheduled new ids).
  Future<void> _rollbackEdit(
    Medicine original,
    Medicine updated,
    AppLocalizations l10n,
  ) async {
    final medicineController = ref.read(medicineProvider.notifier);
    try {
      await medicineController.updateMedicine(updated, original);
      await MedicineReminderScheduler.scheduleMedicine(original, l10n);
    } catch (_) {
      // Nothing more can be done here; the stored entry was restored above
      // when the update succeeded, and the next app start reschedules it.
    }
  }

  void showEntryError(EntryError error, AppLocalizations l10n) {
    if (!mounted) return;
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
  }

  void displayError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColor.red,
        content: Text(
          error,
          style: TextStyle(
            color: AppColor.onPrimary,
            fontFamily: AppStrings.fontFamilyBody,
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
}
