import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/constants.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_page.dart';
import 'package:nutrifix/widget/bottom_container.dart';
import 'package:nutrifix/widget/top_container.dart';

class HomePageReminder extends ConsumerStatefulWidget {
  const HomePageReminder({super.key});

  @override
  ConsumerState<HomePageReminder> createState() => _HomePageReminderState();
}

class _HomePageReminderState extends ConsumerState<HomePageReminder> {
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
      final controller = ref.read(medicineProvider.notifier);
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
    final List<String> skipped =
        ref.watch(medicineProvider).skippedRescheduleNames;
    return Scaffold(
      appBar: appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: appBarTitle(AppStrings.reminder,
            fontFamily: AppStrings.fontFamilyBody),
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
      body: Padding(
        padding: EdgeInsets.all((MediaQuery.of(context).size.height * 0.02)),
        child: Column(
          children: [
            if (skipped.isNotEmpty)
              Container(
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
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
              ),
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
