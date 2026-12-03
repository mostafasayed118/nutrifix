import 'package:nutrifix/core/constants.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/helper/show_snack_bar.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/reminder/medicine_details/extended_section.dart';
import 'package:nutrifix/view/reminder/medicine_details/main_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrifix/core/utils/responsive.dart';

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
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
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
          AppStrings.details,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyBody,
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
              height: (MediaQuery.of(context).size.height * 0.07),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColor.red.withValues(alpha: 0.7),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  //open alert dialog box,+global bloc, later
                  //cool its working
                  openAlertBox(context, medicineController);
                },
                child: Text(
                  AppStrings.delete,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: AppColor.onPrimary,
                        fontSize: Responsive.of(context).resolveFontSize(15),
                        fontWeight: FontWeight.w700,
                        fontFamily: AppStrings.fontFamilyPoppins,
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
          backgroundColor: AppColor.backgroundColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              bottomRight: Radius.circular(20.0),
            ),
          ),
          contentPadding:
              EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
          title: Text(
            AppStrings.deleteThisReminder,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                AppStrings.cancel,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w500,
                      fontFamily: AppStrings.fontFamilyBody,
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
                  showSnackBar(
                    context,
                    AppLocalizations.of(context).reminderCouldNotSave,
                    AppColor.red,
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return const HomePageReminder();
                    },
                  ),
                );
              },
              child: Text(
                AppStrings.ok,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: kSecondaryColor,
                      fontWeight: FontWeight.w500,
                      fontFamily: AppStrings.fontFamilyBody,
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
