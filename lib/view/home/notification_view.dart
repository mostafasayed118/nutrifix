import 'dart:async';

import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/notification_row.dart';
import '../main_tab/select_view.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  StreamSubscription<NotificationResponse>? _subscription;

  List<Map<String, String>> notificationArr(AppLocalizations l10n) => [
        {
          "image": "assets/images/not_3.png",
          "title": l10n.notificationLunchTitle,
          "time": l10n.activityOneMinuteAgo,
        },
        {
          "image": "assets/images/Workout_2.png",
          "title": l10n.notificationLowerBodyWorkoutTitle,
          "time": l10n.notificationThreeHoursAgo,
        },
        {
          "image": "assets/images/not_2.png",
          "title": l10n.notificationAddMealsTitle,
          "time": l10n.notificationThreeHoursAgo,
        },
        {
          "image": "assets/images/Workout_3.png",
          "title": l10n.notificationWorkoutFinishedTitle,
          "time": l10n.notificationDateTwentyNineMay,
        },
        {
          "image": "assets/images/not_1.png",
          "title": l10n.notificationLunchTitle,
          "time": l10n.notificationDateEightApril,
        },
        {
          "image": "assets/images/Workout_2.png",
          "title": l10n.notificationMissedWorkoutTitle,
          "time": l10n.notificationDateEightApril,
        },
      ];

  void listenToNotificationStream() {
    _subscription = LocalNotificationService.streamController.stream.listen((
      event,
    ) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void initState() {
    super.initState();
    listenToNotificationStream();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final l10n = AppLocalizations.of(context);
    final notificationArr = this.notificationArr(l10n);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            height: screenWidth * 0.1,
            width: screenWidth * 0.1,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: screenWidth * 0.08,
              height: screenWidth * 0.08,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          AppStrings.notification,
          style: TextStyle(
            color: AppColor.black,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: screenWidth * 0.1,
              width: screenWidth * 0.1,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: screenWidth * 0.08,
                height: screenWidth * 0.08,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      // backgroundColor: AppColor.white,
      body: ListView.separated(
        padding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.02,
          horizontal: screenWidth * 0.05,
        ),
        itemBuilder: (context, index) {
          var nObj = notificationArr[index];
          return NotificationRow(nObj: nObj);
        },
        separatorBuilder: (context, index) {
          return Divider(color: AppColor.divider, height: 1);
        },
        itemCount: notificationArr.length,
      ),
    );
  }
}
