import 'package:nutrifix/core/services/device_profile.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:nutrifix/core/storage/app_storage.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/notification_row.dart';
import '../main_tab/select_view.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  /// Set once the warning is dismissed; it never comes back after that.
  static const hiberNoteKey = 'hiberNoteDismissed';

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  bool _showHiberNote = false;

  @override
  void initState() {
    super.initState();
    _loadHiberNote();
  }

  /// Transsion builds (Infinix/Tecno/itel) freeze background apps, so a
  /// scheduled reminder can land only when the app is opened again. Tell the
  /// user how to lift that restriction instead of letting the reminder fail
  /// silently.
  Future<void> _loadHiberNote() async {
    final dismissed =
        AppStorage().read<bool>(NotificationView.hiberNoteKey) ?? false;
    if (dismissed) {
      return;
    }

    final manufacturer = await DeviceProfile.manufacturer();
    if (!mounted || !DeviceProfile.isTranssion(manufacturer)) {
      return;
    }
    setState(() => _showHiberNote = true);
  }

  Future<void> _dismissHiberNote() async {
    setState(() => _showHiberNote = false);
    await AppStorage().write(NotificationView.hiberNoteKey, true);
  }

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
      body: Column(
        children: [
          if (_showHiberNote)
            _HiberNote(
              onOpenSettings: DeviceProfile.openAppSettings,
              onDismiss: _dismissHiberNote,
            ),
          Expanded(
            child: ValueListenableBuilder<List<DateTime>>(
              valueListenable: LocalNotificationService.history,
              builder: (context, receivedAt, _) {
                if (receivedAt.isEmpty) {
                  return Center(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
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
                              fontFamily: AppStrings.fontFamilyBody,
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
          ),
        ],
      ),
    );
  }
}

class _HiberNote extends StatelessWidget {
  const _HiberNote({required this.onOpenSettings, required this.onDismiss});

  final Future<void> Function() onOpenSettings;
  final Future<void> Function() onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: AppColor.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.battery_alert,
                  size: 20,
                  color: AppColor.primaryColor4,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.hiberNoteTitle,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.hiberNoteBody,
            style: TextStyle(
              color: AppColor.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: AppStrings.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                // Pin the label to the themed foreground: the default
                // `colorScheme.primary` is too close to this tinted surface.
                style: TextButton.styleFrom(foregroundColor: AppColor.black),
                onPressed: () => onOpenSettings(),
                child: Text(l10n.hiberNoteOpenSettings),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColor.black),
                onPressed: () => onDismiss(),
                child: Text(l10n.hiberNoteDismiss),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
