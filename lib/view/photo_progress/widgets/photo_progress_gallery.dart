import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/widgets/photo_progress_tile.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// Compare header and photo grid of the progress gallery.
class PhotoProgressGallery extends StatelessWidget {
  const PhotoProgressGallery({
    super.key,
    required this.photos,
    required this.selectedIds,
    required this.onCompare,
    required this.onToggleSelection,
    required this.onDelete,
  });

  final List<ProgressPhoto> photos;
  final Set<int> selectedIds;
  final VoidCallback onCompare;
  final void Function(ProgressPhoto photo) onToggleSelection;
  final void Function(ProgressPhoto photo) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
              decoration: BoxDecoration(
                color: context.appColors.primaryColor7.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.photoProgressCompareMyPhoto,
                          style: TextStyle(
                            color: context.appColors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: AppConstants.fontFamilyPoppins,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedIds.length == 2
                              ? l10n.photoProgressReadyToCompare
                              : l10n.photoProgressSelectTwo,
                          style: TextStyle(
                            color: context.appColors.gray,
                            fontSize: 11,
                            fontFamily: AppConstants.fontFamilyBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    height: 48,
                    child: Opacity(
                      opacity: selectedIds.length == 2 ? 1 : 0.5,
                      child: NormalButton(
                        textColor: context.appColors.primaryText,
                        text: l10n.compare,
                        onPressed: selectedIds.length == 2 ? onCompare : () {},
                        backgroundColor: context.appColors.white,
                        widthSize: 100,
                        heightSize: 45,
                        borderColor: context.appColors.primaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.photoProgressGallery,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Text(
                  photos.length == 1
                      ? l10n.photoProgressPhotoCount(photos.length)
                      : l10n.photoProgressPhotosCount(photos.length),
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid.builder(
            itemCount: photos.length,
            // Three tiles on a phone, four on a tablet and six on a wide panel;
            // a fixed count left 260dp-wide tiles on an 800dp screen.
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: switch (MediaQuery.sizeOf(context).width) {
                < 600 => 3,
                < 1024 => 4,
                _ => 6,
              },
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final photo = photos[index];
              return PhotoProgressTile(
                photo: photo,
                selected: selectedIds.contains(photo.id),
                onTap: () => onToggleSelection(photo),
                onDelete: () => onDelete(photo),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}
