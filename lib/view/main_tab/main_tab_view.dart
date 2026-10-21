import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/calorie_estimation/cam_nav.dart';
import 'package:fitness_workout_app_1/view/home/home_view.dart';
import 'package:fitness_workout_app_1/view/profile/profile_view.dart';
import 'package:flutter/material.dart';

import '../../widget/tab_button.dart';
import 'select_view.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  MainTabViewState createState() => MainTabViewState();
}

class MainTabViewState extends State<MainTabView> {
  int selectTab = 0;
  final PageStorageBucket pageBucket = PageStorageBucket();
  Widget curentTab = const HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: PageStorage(bucket: pageBucket, child: curentTab),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TabButton(
                label: l10n.home,
                icon: AppAssets.homeTabIcon,
                selectIcon: AppAssets.homeActiveIcon,
                isSelected: selectTab == 0,
                onTap: () {
                  setState(() {
                    selectTab = 0;
                    curentTab = const HomeView();
                  });
                },
              ),
              TabButton(
                label: l10n.mainTabWorkout,
                icon: AppAssets.activityTabIcon,
                selectIcon: AppAssets.activityActiveIcon,
                isSelected: selectTab == 1,
                onTap: () {
                  setState(() {
                    selectTab = 1;
                    curentTab = const SelectView();
                  });
                },
              ),
              TabButton(
                label: l10n.calories,
                icon: AppAssets.cameraTabIcon,
                selectIcon: AppAssets.cameraActiveIcon,
                isSelected: selectTab == 2,
                onTap: () {
                  setState(() {
                    selectTab = 2;
                    curentTab = const CameraNavView();
                  });
                },
              ),
              TabButton(
                label: l10n.profile,
                icon: AppAssets.profileTabIcon,
                selectIcon: AppAssets.profileIconActive,
                isSelected: selectTab == 3,
                onTap: () {
                  setState(() {
                    selectTab = 3;
                    curentTab = const ProfileView();
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
