import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';

class SelectView extends StatelessWidget {
  const SelectView({
    super.key,
    this.isTabRoot = false,
    this.onTabRootBack,
  });

  final bool isTabRoot;
  final VoidCallback? onTabRootBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final responsive = Responsive.of(context);
    final columns = responsive.isCompact ? 1 : (responsive.isMedium ? 2 : 3);

    final features = <_Feature>[
      _Feature(
        icon: Icons.space_dashboard,
        title: l10n.home,
        description: l10n.selectViewHomeDesc,
        route: AppRoutes.home,
      ),
      _Feature(
        icon: Icons.fitness_center,
        title: l10n.workoutTracker,
        description: l10n.selectViewWorkoutDesc,
        route: AppRoutes.workoutTracker,
      ),
      _Feature(
        icon: Icons.restaurant_menu,
        title: l10n.mealPlanner,
        description: l10n.selectViewMealDesc,
        route: AppRoutes.mealPlanner,
      ),
      _Feature(
        icon: Icons.bedtime,
        title: l10n.sleepTracker,
        description: l10n.selectViewSleepDesc,
        route: AppRoutes.sleepTracker,
      ),
      _Feature(
        icon: Icons.insights,
        title: l10n.progressTracker,
        description: l10n.selectViewProgressDesc,
        route: AppRoutes.photoProgress,
      ),
      _Feature(
        icon: Icons.local_fire_department,
        title: l10n.caloriesEstimation,
        description: l10n.selectViewCaloriesDesc,
        route: AppRoutes.caloriesEstimation,
      ),
      _Feature(
        icon: Icons.notifications_active,
        title: l10n.reminder,
        description: l10n.selectViewReminderDesc,
        route: AppRoutes.homeReminder,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          key: Key(
            isTabRoot ? 'selectViewBackRoot' : 'selectViewBackPushed',
          ),
          onTap: () {
            if (isTabRoot) {
              onTabRootBack?.call();
              return;
            }
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.selectViewExploreTitle,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            Text(
              l10n.selectViewExploreSubtitle,
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 12,
                fontFamily: AppStrings.fontFamilyBody,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: CenteredContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: features.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: responsive.isCompact ? 150 : 156,
              ),
              itemBuilder: (context, index) {
                final feature = features[index];
                return _FeatureCard(
                  feature: feature,
                  onTap: () {
                    AppRoutes.navigate(context, feature.route);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String description;
  final String route;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature, required this.onTap});

  final _Feature feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.divider),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColor.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    feature.icon,
                    color: AppColor.primaryText,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        feature.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // The card has a fixed height; let the description take
                      // what is left instead of overflowing at large text
                      // scales.
                      Flexible(
                        child: Text(
                          feature.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColor.gray,
                            fontSize: 12,
                            fontFamily: AppStrings.fontFamilyBody,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColor.primaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
