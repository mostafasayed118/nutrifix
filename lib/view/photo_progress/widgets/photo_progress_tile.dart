import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';

/// One selectable photo tile in the progress gallery grid.
class PhotoProgressTile extends StatelessWidget {
  const PhotoProgressTile({
    super.key,
    required this.photo,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });

  final ProgressPhoto photo;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onDelete,
      child: Container(
        decoration: BoxDecoration(
          color: context.appColors.lightGray,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                selected ? context.appColors.primaryColor1 : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: Image.file(
                      File(photo.path),
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: context.appColors.lightGray,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: context.appColors.gray,
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: context.appColors.primarySurface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 14,
                          color: context.appColors.onPrimary,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    right: 0,
                    width: 48,
                    height: 48,
                    child: Semantics(
                      button: true,
                      label: l10n.photoProgressDeletePhotoLabel,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: onDelete,
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: context.appColors.scrim,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: context.appColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (photo.label.isNotEmpty)
                    Text(
                      photo.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  Text(
                    DateFormat('d MMM yyyy').format(photo.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: 10,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
