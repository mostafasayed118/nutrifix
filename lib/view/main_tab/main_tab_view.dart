import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/tab_button.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  /// Test seam for the Home-tab-root exit path.
  @visibleForTesting
  static VoidCallback? onExitOverride;

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  int selectTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Expanded windows get a rail instead of the bottom bar; the tab stack is
    // built once and mounted in whichever shell is active.
    final bool useRail = MediaQuery.sizeOf(context).width >= 1024;
    final Widget tabs = CenteredContent(
      child: IndexedStack(
        index: selectTab,
        children: <Widget>[
          for (final int tabId in AppRoutes.tabOrder)
            Navigator(
              key: AppRoutes.nestedKey(tabId),
              onGenerateRoute: (settings) => AppRoutes.routeForTab(
                settings,
                tabId,
                onTabRootBack: () => _selectTab(0),
              ),
            ),
        ],
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: Scaffold(
        backgroundColor: context.appColors.backgroundColor,
        // Capping gives every tab page the same readable column on tablets
        // (720 medium / 960 expanded) instead of stretching the phone layout
        // across the whole panel.
        body: useRail
            ? Row(
                children: [
                  _buildRail(l10n),
                  const VerticalDivider(width: 1),
                  Expanded(child: tabs),
                ],
              )
            : tabs,
        bottomNavigationBar: useRail
            ? null
            : BottomAppBar(
                color: context.appColors.white,
                elevation: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.shadow,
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

  /// Side navigation for expanded windows, mirroring the four bottom-bar tabs.
  Widget _buildRail(AppLocalizations l10n) {
    return NavigationRail(
      selectedIndex: selectTab,
      onDestinationSelected: _selectTab,
      labelType: NavigationRailLabelType.all,
      backgroundColor: context.appColors.white,
      indicatorColor: context.appColors.primaryColor4.withValues(alpha: 0.18),
      destinations: [
        _railDestination(
          AppAssets.homeTabIcon,
          AppAssets.homeActiveIcon,
          l10n.home,
        ),
        _railDestination(
          AppAssets.activityTabIcon,
          AppAssets.activityActiveIcon,
          l10n.mainTabWorkout,
        ),
        _railDestination(
          AppAssets.cameraTabIcon,
          AppAssets.cameraActiveIcon,
          l10n.calories,
        ),
        _railDestination(
          AppAssets.profileTabIcon,
          AppAssets.profileIconActive,
          l10n.profile,
        ),
      ],
    );
  }

  NavigationRailDestination _railDestination(
    String icon,
    String selectedIcon,
    String label,
  ) {
    return NavigationRailDestination(
      icon: Image.asset(icon, width: 24, height: 24, fit: BoxFit.contain),
      selectedIcon: Image.asset(
        selectedIcon,
        width: 24,
        height: 24,
        fit: BoxFit.contain,
      ),
      label: Text(label),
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
    final NavigatorState? nested = AppRoutes.nestedKey(tabId)?.currentState;
    if (nested?.canPop() ?? false) {
      nested!.pop();
      return;
    }
    if (selectTab != 0) {
      _selectTab(0);
      return;
    }
    final VoidCallback? override = MainTabView.onExitOverride;
    if (override != null) {
      override();
    } else {
      SystemNavigator.pop();
    }
  }
}
