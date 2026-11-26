import 'package:fitness_workout_app_1/core/constants.dart';
import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/main_tab/select_view.dart';
import 'package:fitness_workout_app_1/view/reminder/medicine_reminder_scheduler.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_page.dart';
import 'package:fitness_workout_app_1/widget/bottom_container.dart';
import 'package:fitness_workout_app_1/widget/top_container.dart';
import 'package:flutter/material.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:get/get.dart';

class HomePageReminder extends StatefulWidget {
  const HomePageReminder({super.key});

  @override
  State<HomePageReminder> createState() => _HomePageReminderState();
}

class _HomePageReminderState extends State<HomePageReminder> {
  @override
  void initState() {
    super.initState();
    // Localizations are inherited widgets; read them after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rescheduleSavedMedicines();
    });
  }

  /// Runs on every Reminder Home load: existing medicines are rescheduled in
  /// exact mode only when the exact-alarm permission is granted. A denied
  /// permission leaves them unscheduled and surfaces their names below.
  Future<void> _rescheduleSavedMedicines() async {
    try {
      final controller = Get.find<MedicineController>();
      // The controller loads at app start; only pay for a reload when it has
      // not produced a list yet.
      if (controller.medicines.isEmpty) {
        await controller.load();
      }
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final skipped = await MedicineReminderScheduler.rescheduleSaved(
        controller.medicines,
        l10n,
      );
      if (!mounted) return;
      controller.setSkippedRescheduleNames(skipped);
    } catch (error) {
      AppLogger.error('HomePageReminder.reschedule', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final medicineController = Get.find<MedicineController>();
    return Scaffold(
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
          AppStrings.reminder,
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
      body: Padding(
        padding: EdgeInsets.all((MediaQuery.of(context).size.height * 0.02)),
        child: Column(
          children: [
            Obx(() {
              final skipped = medicineController.skippedRescheduleNames;
              if (skipped.isEmpty) {
                return const SizedBox.shrink();
              }
              return Container(
                width: double.infinity,
                margin: EdgeInsets.only(
                  bottom: MediaQuery.of(context).size.height * 0.02,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColor.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.exactAlarmSkippedReminders(skipped.join(', ')),
                  style: TextStyle(
                    color: AppColor.red,
                    fontSize: Responsive.of(context).resolveFontSize(12),
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyHind,
                  ),
                ),
              );
            }),
            const TopContainer(),
            SizedBox(height: (MediaQuery.of(context).size.height * 0.02)),
            //the widget take space as per need
            const Flexible(child: BottomContainer()),
          ],
        ),
      ),
      floatingActionButton: InkResponse(
        onTap: () {
          // go to new entry page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewEntryPage()),
          );
        },
        child: SizedBox(
          width: (MediaQuery.of(context).size.width * 0.2),
          height: (MediaQuery.of(context).size.height * 0.09),
          child: Card(
            color: AppColor.primarySurface,
            shape: StadiumBorder(
              side: BorderSide(
                color: kPrimaryColor,
                width: 1.0,
                style: BorderStyle.solid,
              ),
            ),
            child: Icon(Icons.add_outlined,
                color: AppColor.onPrimary,
                size: Responsive.of(context).resolveFontSize(30)),
          ),
        ),
      ),
    );
  }
}
