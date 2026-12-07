import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Asks where the new progress photo should come from.
Future<ImageSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    // Keep the sheet readable on tablets instead of stretching it full width.
    constraints: const BoxConstraints(maxWidth: 640),
    context: context,
    backgroundColor: AppColor.white,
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
                    color: AppColor.secondaryColor2,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                sheetL10n.photoProgressAddPhoto,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.photo_camera_outlined,
                  color: AppColor.primaryText,
                ),
                title: Text(
                  sheetL10n.photoProgressCamera,
                  style: TextStyle(
                    color: AppColor.black,
                    fontFamily: AppStrings.fontFamilyBody,
                  ),
                ),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: AppColor.primaryText,
                ),
                title: Text(
                  sheetL10n.photoProgressGallery,
                  style: TextStyle(
                    color: AppColor.black,
                    fontFamily: AppStrings.fontFamilyBody,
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
