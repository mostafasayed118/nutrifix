import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// First-run state of the progress gallery.
class PhotoProgressEmptyState extends StatelessWidget {
  const PhotoProgressEmptyState({super.key, required this.onAddPhoto});

  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 64,
              color: AppColor.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.photoProgressEmptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.photoProgressEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 13,
                fontFamily: AppStrings.fontFamilyBody,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 45,
              child: NormalButton(
                textColor: AppColor.primaryText,
                text: l10n.addPhoto,
                onPressed: onAddPhoto,
                backgroundColor: AppColor.white,
                widthSize: 170,
                heightSize: 45,
                borderColor: AppColor.primaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
