import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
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
              color: context.appColors.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.photoProgressEmptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.photoProgressEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 13,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: NormalButton(
                textColor: context.appColors.primaryText,
                text: l10n.addPhoto,
                onPressed: onAddPhoto,
                backgroundColor: context.appColors.white,
                widthSize: 170,
                heightSize: 48,
                borderColor: context.appColors.primaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
