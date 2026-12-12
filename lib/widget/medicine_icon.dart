// ignore_for_file: deprecated_member_use

import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/medicine.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';

/// The medicine type icon, wrapped in the [Hero] shared by the reminder card
/// and the details page.
///
/// Stored types are the enum names (Bottle/Pill/Syringe/Tablet) written by the
/// entry form, independent of locale. Compare against those names, never the
/// localized labels, or Arabic cards fall through to the error icon.
class MedicineIcon extends StatelessWidget {
  const MedicineIcon({super.key, required this.medicine});

  final Medicine medicine;

  /// Tag shared by every icon of one medicine, so the card-to-details Hero
  /// flight connects.
  static String heroTag(Medicine medicine) =>
      medicine.getName + medicine.getType;

  @override
  Widget build(BuildContext context) {
    final double size = MediaQuery.of(context).size.height * 0.07;
    final Widget icon = switch (medicine.medicineType) {
      'Bottle' => SvgPicture.asset(
          AppAssets.bottleIcon,
          color: context.appColors.primaryText,
          height: size,
        ),
      'Pill' => SvgPicture.asset(
          AppAssets.pillIcon,
          color: context.appColors.primaryColor4,
          height: size,
        ),
      'Syringe' => SvgPicture.asset(
          AppAssets.syringeIcon,
          color: context.appColors.primaryText,
          height: size,
        ),
      'Tablet' => SvgPicture.asset(
          AppAssets.tabletIcon,
          color: context.appColors.primaryColor4,
          height: size,
        ),
      // In case of no medicine type icon selection.
      _ => Icon(Icons.error, color: context.appColors.red, size: size),
    };
    return Hero(tag: heroTag(medicine), child: icon);
  }
}
