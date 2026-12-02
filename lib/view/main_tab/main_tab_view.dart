import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../widget/tab_button.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  MainTabViewState createState() => MainTabViewState();
}

class MainTabViewState extends State<MainTabView> {
  int selectTab = 0;

  /// Test seam for the Home-tab-root exit path.
  @visibleForTesting
  static VoidCallback? onExitOverride;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: Scaffold(
        backgroundColor: AppColor.backgroundColor,
        // One nested Navigator per tab, all kept mounted by the IndexedStack.
        // Capping here gives every tab page the same readable column on
        // tablets (720 medium / 960 expanded) instead of stretching the phone
        // layout across the whole panel.
        body: CenteredContent(
          child: IndexedStack(
            index: selectTab,
            children: <Widget>[
              for (final int tabId in AppRoutes.tabOrder)
                Navigator(
                  key: Get.nestedKey(tabId),
                  onGenerateRoute: (settings) => AppRoutes.routeForTab(
                    settings,
                    tabId,
                    onTabRootBack: () => _selectTab(0),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          color: AppColor.white,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              color: AppColor.white,
              boxShadow: [
                BoxShadow(
                  color: AppColor.shadow,
                  offset: const Offset(0, -2),
                  blurRadius: 2,
                ),
              ],
            ),
            height: kToolbarHeight,
            // Navigation chrome keeps its designed text size; even a 1.2 cap
            // left the 56px bar clipping the labels at 2.0.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TabButton(
                    label: l10n.home,
                    icon: AppAssets.homeTabIcon,
                    selectIcon: AppAssets.homeActiveIcon,
                    isSelected: selectTab == 0,
                    onTap: () => _selectTab(0),
                  ),
                  TabButton(
                    label: l10n.mainTabWorkout,
                    icon: AppAssets.activityTabIcon,
                    selectIcon: AppAssets.activityActiveIcon,
                    isSelected: selectTab == 1,
                    onTap: () => _selectTab(1),
                  ),
                  TabButton(
                    label: l10n.calories,
                    icon: AppAssets.cameraTabIcon,
                    selectIcon: AppAssets.cameraActiveIcon,
                    isSelected: selectTab == 2,
                    onTap: () => _selectTab(2),
                  ),
                  TabButton(
                    label: l10n.profile,
                    icon: AppAssets.profileTabIcon,
                    selectIcon: AppAssets.profileIconActive,
                    isSelected: selectTab == 3,
                    onTap: () => _selectTab(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    if (selectTab == index) {
      return;
    }
    setState(() => selectTab = index);
  }

  void _handleSystemBack() {
    final int tabId = AppRoutes.tabOrder[selectTab];
    final NavigatorState? nested = Get.nestedKey(tabId)?.currentState;
    if (nested?.canPop() ?? false) {
      nested!.pop();
      return;
    }
    if (selectTab != 0) {
      _selectTab(0);
      return;
    }
    final VoidCallback? override = onExitOverride;
    if (override != null) {
      override();
    } else {
      SystemNavigator.pop();
    }
  }
}
