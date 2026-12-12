import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/medicine_card.dart';

class BottomContainer extends ConsumerWidget {
  const BottomContainer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Medicine> medicines = ref.watch(medicineProvider).medicines;
    if (medicines.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).noMedicine,
          style: TextStyle(
            color: context.appColors.primaryColor4,
            fontSize: Responsive.of(context).resolveFontSize(25),
            fontWeight: FontWeight.w700,
            fontFamily: AppConstants.fontFamilyPoppins,
          ),
        ),
      );
    }
    return GridView.builder(
      padding:
          EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
      // Square cells fit the designed card; at large text scales the card
      // needs more height, so the ratio shrinks with the text scale.
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.0 -
            (MediaQuery.textScalerOf(context).scale(1.0) - 1).clamp(0.0, 1.0) *
                0.28,
      ),
      itemCount: medicines.length,
      itemBuilder: (context, index) {
        return MedicineCard(medicine: medicines[index]);
      },
    );
  }
}
