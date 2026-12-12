import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/medicine_details/extended_section.dart';
import 'package:nutrifix/view/reminder/medicine_details/main_section.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_page.dart';

class MedicineDetails extends ConsumerStatefulWidget {
  const MedicineDetails(this.medicine, {super.key});
  final Medicine medicine;

  @override
  ConsumerState<MedicineDetails> createState() => _MedicineDetailsState();
}

class _MedicineDetailsState extends ConsumerState<MedicineDetails> {
  @override
  Widget build(BuildContext context) {
    final MedicineController medicineController =
        ref.read(medicineProvider.notifier);
    final double actionButtonHeight =
        MediaQuery.of(context).size.height * 0.07 < 48
            ? 48
            : MediaQuery.of(context).size.height * 0.07;
    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(AppLocalizations.of(context).details,
            fontFamily: AppConstants.fontFamilyBody),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      // Scroll instead of a Spacer: at large text scales the two sections are
      // taller than the screen.
      body: SingleChildScrollView(
        padding: EdgeInsets.all((MediaQuery.of(context).size.height * 0.02)),
        child: Column(
          children: [
            MainSection(medicine: widget.medicine),
            ExtendedSection(medicine: widget.medicine),
            const SizedBox(height: 24),
            SizedBox(
              width: (MediaQuery.of(context).size.width * 1.0),
              height: actionButtonHeight,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: context.appColors.white,
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          NewEntryPage(medicine: widget.medicine),
                    ),
                  );
                },
                child: Text(
                  AppLocalizations.of(context).profileEditButton,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.appColors.primaryText,
                        fontSize: Responsive.of(context).resolveFontSize(15),
                        fontWeight: FontWeight.w700,
                        fontFamily: AppConstants.fontFamilyPoppins,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: (MediaQuery.of(context).size.width * 1.0),
              height: actionButtonHeight,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: context.appColors.red.withValues(alpha: 0.7),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  //open alert dialog box,+global bloc, later
                  //cool its working
                  openAlertBox(context, medicineController);
                },
                child: Text(
                  AppLocalizations.of(context).delete,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.appColors.onPrimary,
                        fontSize: Responsive.of(context).resolveFontSize(15),
                        fontWeight: FontWeight.w700,
                        fontFamily: AppConstants.fontFamilyPoppins,
                      ),
                ),
              ),
            ),
            SizedBox(height: (MediaQuery.of(context).size.height * 0.02)),
          ],
        ),
      ),
    );
  }
  //delete a medicine from memory

  openAlertBox(BuildContext context, MedicineController medicineController) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: context.appColors.backgroundColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              bottomRight: Radius.circular(20.0),
            ),
          ),
          contentPadding:
              EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
          title: Text(
            AppLocalizations.of(context).deleteThisReminder,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                AppLocalizations.of(context).cancel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontSize: Responsive.of(context).resolveFontSize(12),
                    ),
              ),
            ),
            TextButton(
              onPressed: () async {
                //global block to delete medicine
                final removed = await medicineController.removeMedicine(
                  widget.medicine,
                );
                if (!context.mounted) {
                  return;
                }
                if (!removed) {
                  showAppMessage(
                    AppLocalizations.of(context).reminderCouldNotSave,
                    success: false,
                  );
                  return;
                }
                AppRoutes.navigate(context, AppRoutes.homeReminder);
              },
              child: Text(
                AppLocalizations.of(context).ok,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.appColors.accent,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontSize: Responsive.of(context).resolveFontSize(12),
                    ),
              ),
            ),
          ],
        );
      },
    );
  }
}
