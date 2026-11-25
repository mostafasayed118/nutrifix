import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/core/data/repositories/profile_sync_service.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/settings/theme_controller.dart';
import 'package:fitness_workout_app_1/core/settings/user_data_reset.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/home/activity_tracker_view.dart';
import 'package:fitness_workout_app_1/view/login_and_register/complete_profile_view.dart';
import 'package:fitness_workout_app_1/view/login_and_register/login_view.dart';
import 'package:fitness_workout_app_1/view/workout_tracker/workout_tracker_view.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/helper/show_snack_bar.dart';
import '../../core/utils/app_colors.dart';
import '../../widget/setting_row.dart';
import '../../widget/title_subtitle_cell.dart';
import '../main_tab/select_view.dart';
import 'achievements_view.dart';
import 'privacy_policy_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool positiveNotification = false;
  Map<String, dynamic> _profile = const <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _profile = LocalProfile.read();
    _syncRemoteProfile();
  }

  /// Background re-fetch on every Profile open.
  ///
  /// The local copy is shown immediately; the sync rule only adopts a remote
  /// profile when the local one is absent. Failures stay silent so the screen
  /// keeps working offline.
  Future<void> _syncRemoteProfile() async {
    try {
      final result = await Get.find<ProfileSyncService>().sync();
      if (!mounted || result.outcome != ProfileSyncOutcome.adoptedRemote) {
        return;
      }
      setState(() => _profile = LocalProfile.read());
    } catch (error) {
      AppLogger.error('ProfileView.syncRemoteProfile', error);
    }
  }

  /// Opens the profile form in edit mode and refreshes the cached values it
  /// may have written. Both the "Personal Data" row and the Edit button use it
  /// so editing never falls into the onboarding flow.
  Future<void> _openProfileEditor() async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (context) =>
            const CompleteProfileView(mode: CompleteProfileMode.edit),
      ),
    );
    if (!mounted) return;
    setState(() => _profile = LocalProfile.read());
  }

  late final List accountArr = [
    {
      "image": AppAssets.profileIcon,
      "label": (AppLocalizations l10n) => l10n.personalData,
      "tag": "1",
      "onTap": (BuildContext context) => _openProfileEditor(),
    },
    {
      "image": "assets/icons/Icon_Achievement.png",
      "label": (AppLocalizations l10n) => l10n.achievement,
      "tag": "2",
      "onTap": (BuildContext context) => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AchievementsView()),
          ),
    },
    {
      "image": "assets/images/Graph.png",
      "label": (AppLocalizations l10n) => l10n.activityHistory,
      "tag": "3",
      "onTap": (BuildContext context) => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ActivityTrackerView()),
          ),
    },
    {
      "image": "assets/images/Chart.png",
      "label": (AppLocalizations l10n) => l10n.workoutProgress,
      "tag": "4",
      "onTap": (BuildContext context) => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WorkoutTrackerView()),
          ),
    },
  ];

  List otherArr = [
    {
      "image": "assets/icons/Icon_Message.png",
      "label": (AppLocalizations l10n) => l10n.contactUs,
      "tag": "5",
      "onTap": (BuildContext context) => _showContactDialog(context),
    },
    {
      "image": "assets/images/Shield_Done.png",
      "label": (AppLocalizations l10n) => l10n.privacyPolicy,
      "tag": "6",
      "onTap": (BuildContext context) => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PrivacyPolicyView()),
          ),
    },
    {
      "image": "assets/icons/sign_in_icon.png",
      "label": (AppLocalizations l10n) => l10n.logOut,
      "tag": "8",
      "onTap": (BuildContext context) async {
        final l10n = AppLocalizations.of(context);
        // The session goes first: if sign-out fails the user is still signed
        // in, and wiping the device would delete this account's data from a
        // device that keeps the account live.
        try {
          await _authRepository().signOut();
        } catch (error) {
          AppLogger.error('ProfileView.signOut', error);
          if (context.mounted) {
            showSnackBar(context, l10n.profileCouldNotResetData, AppColor.red);
          }
          return;
        }
        try {
          await UserDataReset.clear();
        } catch (error) {
          // The session is already terminated, so the user must leave this
          // screen even when the wipe only reported partial failures.
          AppLogger.error('ProfileView.clearUserData', error);
          if (context.mounted) {
            showSnackBar(context, l10n.profileCouldNotResetData, AppColor.red);
          }
        }
        Get.offAll(() => const LoginView());
      },
    },
  ];

  String _measure(dynamic value, String unit, String fallback) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) {
      return fallback;
    }
    return RegExp(r'[a-zA-Z]').hasMatch(text) ? text : '$text $unit';
  }

  static Future<void> _showContactDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.contactUs),
          content: const SelectableText('support@nutrifix.app'),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(
                  const ClipboardData(text: 'support@nutrifix.app'),
                );
                Navigator.of(dialogContext).pop();
              },
              child: Text(l10n.copyEmail),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  static String _languageLabel(AppLocalizations l10n, String code) {
    return code == 'ar' ? l10n.arabic : l10n.english;
  }

  Future<void> _showLanguageSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final current = LocaleController.to.locale.value.languageCode;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.english),
                trailing: current == 'en' ? const Icon(Icons.check) : null,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await LocaleController.to.setLocale(const Locale('en'));
                },
              ),
              ListTile(
                title: Text(l10n.arabic),
                trailing: current == 'ar' ? const Icon(Icons.check) : null,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await LocaleController.to.setLocale(const Locale('ar'));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = _profile;
    final storedName = profile['fullName']?.toString().trim() ?? '';
    final email = _authRepository().currentEmail;
    final emailPrefix = email != null && email.contains('@')
        ? email.split('@').first.trim()
        : '';
    final displayName = storedName.isNotEmpty
        ? storedName
        : emailPrefix.isNotEmpty
            ? emailPrefix
            : l10n.commonGuest;
    final dob = DateTime.tryParse(profile['dateOfBirth']?.toString() ?? '');
    var ageText = '—';
    if (dob != null) {
      final now = DateTime.now();
      var years = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        years--;
      }
      if (years >= 0) {
        ageText = l10n.profileAgeYears(years);
      }
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.maybePop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(10),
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
        title: Text(
          l10n.profile,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'Khand',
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
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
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
      ),
      body: SingleChildScrollView(
        child: CenteredContent(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.asset(
                        "assets/images/latest_workout_2.png",
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              color: AppColor.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Khand',
                            ),
                          ),
                          Text(
                            l10n.profileMemberLabel,
                            style: TextStyle(
                              color: AppColor.gray,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Hind',
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 30,
                      child: NormalButton(
                        textColor: AppColor.primaryText,
                        text: l10n.profileEditButton,
                        onPressed: _openProfileEditor,
                        backgroundColor: AppColor.white,
                        widthSize: 80,
                        heightSize: 25,
                        borderColor: AppColor.primaryText,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: TitleSubtitleCell(
                        title: _measure(profile['height'], 'Cm', '180 Cm'),
                        subtitle: l10n.height,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TitleSubtitleCell(
                        title: _measure(profile['weight'], 'kg', '60 kg'),
                        subtitle: l10n.weight,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TitleSubtitleCell(
                        title: ageText,
                        subtitle: l10n.age,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: AppColor.shadow, blurRadius: 2),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.account,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Khand',
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: accountArr.length,
                        itemBuilder: (context, index) {
                          var iObj = accountArr[index] as Map? ?? {};
                          final String Function(AppLocalizations) label =
                              iObj["label"];
                          return SettingRow(
                            icon: iObj["image"].toString(),
                            title: label(l10n),
                            onPressed: () {
                              iObj["onTap"](context);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: AppColor.shadow, blurRadius: 2),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.notifications,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 30,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              "assets/images/Icon_Notif.png",
                              height: 15,
                              width: 15,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                l10n.popUpNotification,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 12,
                                  fontFamily: 'Hind',
                                ),
                              ),
                            ),
                            CustomAnimatedToggleSwitch<bool>(
                              current: positiveNotification,
                              values: const [false, true],
                              dif: 0.0,
                              indicatorSize: const Size.square(30.0),
                              animationDuration: const Duration(
                                milliseconds: 200,
                              ),
                              animationCurve: Curves.linear,
                              onChanged: (b) =>
                                  setState(() => positiveNotification = b),
                              iconBuilder: (context, local, global) {
                                return const SizedBox();
                              },
                              defaultCursor: SystemMouseCursors.click,
                              onTap: () {
                                setState(() {
                                  positiveNotification = !positiveNotification;
                                  LocalNotificationService
                                      .showBasicNotification(
                                    title: positiveNotification
                                        ? l10n.profileNotificationOn
                                        : l10n.profileNotificationOff,
                                  );
                                });
                              },
                              iconsTappable: false,
                              wrapperBuilder: (context, global, child) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      left: 2.0,
                                      right: 2.0,
                                      height: 30.0,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: positiveNotification
                                              ? AppColor.primaryColor1
                                              : AppColor.gray
                                                  .withValues(alpha: 0.3),
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(50.0),
                                          ),
                                        ),
                                      ),
                                    ),
                                    child,
                                  ],
                                );
                              },
                              foregroundIndicatorBuilder: (context, global) {
                                return SizedBox.fromSize(
                                  size: const Size(10, 10),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColor.white,
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(50.0),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColor.shadow,
                                          spreadRadius: 0.05,
                                          blurRadius: 1.1,
                                          offset: const Offset(0.0, 0.8),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: AppColor.shadow, blurRadius: 2),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.other,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyHind,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: otherArr.length,
                        itemBuilder: (context, index) {
                          var iObj = otherArr[index] as Map? ?? {};
                          final String Function(AppLocalizations) label =
                              iObj["label"];
                          return SettingRow(
                            icon: iObj["image"].toString(),
                            title: label(l10n),
                            onPressed: () {
                              final onTap = iObj["onTap"];
                              if (onTap is Function) {
                                onTap(context);
                              }
                            },
                          );
                        },
                      ),
                      SettingRow(
                        icon: 'assets/icons/country_icon.png',
                        title:
                            '${l10n.language}: ${_languageLabel(l10n, LocaleController.to.locale.value.languageCode)}',
                        onPressed: () => _showLanguageSheet(context),
                      ),
                      SizedBox(
                        height: 48,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/dark_mode.png',
                              height: 15,
                              width: 15,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                l10n.darkMode,
                                style: TextStyle(
                                  color: AppColor.black,
                                  fontSize: 12,
                                  fontFamily: AppStrings.fontFamilyHind,
                                ),
                              ),
                            ),
                            Obx(
                              () => Switch(
                                value: ThemeController.to.isDark.value,
                                activeThumbColor: AppColor.primaryColor1,
                                onChanged: (value) {
                                  ThemeController.to.setDark(value);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static AuthenticationRepository _authRepository() =>
      Get.find<AuthenticationRepository>();
}
