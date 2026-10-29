import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/notification_row.dart';
import '../main_tab/select_view.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  String _receivedLabel(BuildContext context, DateTime time) {
    final material = MaterialLocalizations.of(context);
    final clock = material.formatTimeOfDay(TimeOfDay.fromDateTime(time));
    return '${material.formatShortDate(time)} $clock';
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final l10n = AppLocalizations.of(context);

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
      body: ValueListenableBuilder<List<DateTime>>(
        valueListenable: LocalNotificationService.history,
        builder: (context, receivedAt, _) {
          if (receivedAt.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_none,
                      size: screenWidth * 0.15,
                      color: AppColor.gray,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.notificationsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.gray,
                        fontSize: 14,
                        fontFamily: AppStrings.fontFamilyHind,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.02,
              horizontal: screenWidth * 0.05,
            ),
            itemBuilder: (context, index) {
              return NotificationRow(
                nObj: {
                  "image": AppAssets.notificationActiveIcon,
                  "title": l10n.notifications,
                  "time": _receivedLabel(context, receivedAt[index]),
                },
              );
            },
            separatorBuilder: (context, index) {
              return Divider(color: AppColor.divider, height: 1);
            },
            itemCount: receivedAt.length,
          );
        },
      ),
    );
  }
}
