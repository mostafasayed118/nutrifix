import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Asks where the new progress photo should come from.
Future<ImageSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    // Keep the sheet readable on tablets instead of stretching it full width.
    constraints: const BoxConstraints(maxWidth: 640),
    context: context,
    backgroundColor: context.appColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final sheetL10n = AppLocalizations.of(context);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.appColors.secondaryColor2,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                sheetL10n.photoProgressAddPhoto,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyPoppins,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.photo_camera_outlined,
                  color: context.appColors.primaryText,
                ),
                title: Text(
                  sheetL10n.photoProgressCamera,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: context.appColors.primaryText,
                ),
                title: Text(
                  sheetL10n.photoProgressGallery,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontFamily: AppConstants.fontFamilyBody,
                  ),
                ),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    },
  );
}
