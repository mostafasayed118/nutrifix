import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// Back button and overflow action of the food details app bar.
class FoodInfoTopBar extends StatelessWidget {
  const FoodInfoTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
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
      actions: [
        InkWell(
          onTap: () {
            AppRoutes.navigateToSelectView(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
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
    );
  }
}

/// Collapsing hero image of the food details sheet.
class FoodInfoHero extends StatelessWidget {
  const FoodInfoHero({
    super.key,
    required this.width,
    required this.imagePath,
  });

  final double width;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      leadingWidth: 0,
      leading: Container(),
      expandedHeight: width * 0.55,
      flexibleSpace: ClipRect(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Transform.scale(
              scale: 1.25,
              child: Container(
                width: width * 0.55,
                height: width * 0.51,
                decoration: BoxDecoration(
                  color: context.appColors.onPrimary.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(width * 0.275),
                ),
              ),
            ),
            Transform.scale(
              scale: 1.25,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: imagePath == null
                    ? const SizedBox.shrink()
                    : _heroImage(imagePath!, width),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hero image for one food: bundled assets for catalog entries, upstream
/// URLs for live search results (referenced only, never re-hosted). A
/// failed network image degrades to the empty hero ground.
Widget _heroImage(String path, double width) {
  final imageWidth = width * 0.50;
  final imageHeight = width * 0.51;
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      width: imageWidth,
      height: imageHeight,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
  return Image.asset(
    path,
    width: imageWidth,
    height: imageHeight,
    fit: BoxFit.contain,
  );
}

/// Food name, byline, optional facts line and the favorite toggle.
class FoodInfoTitleRow extends StatelessWidget {
  const FoodInfoTitleRow({
    super.key,
    required this.l10n,
    required this.title,
    required this.facts,
    required this.isFavorite,
    required this.onFavoriteToggle,
    this.byline,
  });

  /// Brand byline for live foods; null keeps the default byline.
  final String? byline;

  final AppLocalizations l10n;
  final String title;
  final String facts;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
                Text(
                  byline ?? l10n.foodInfoByNutriFix,
                  style: TextStyle(
                    color: context.appColors.gray,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (facts.isNotEmpty)
                  Text(
                    facts,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.foodInfoFavorite,
            onPressed: onFavoriteToggle,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color:
                  isFavorite ? context.appColors.red : context.appColors.gray,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
