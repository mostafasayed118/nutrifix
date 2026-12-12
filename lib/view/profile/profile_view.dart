import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/auth_controller.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/profile_sync_service.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/profile/widgets/account_settings_card.dart';
import 'package:nutrifix/view/profile/widgets/notification_settings_card.dart';
import 'package:nutrifix/view/profile/widgets/other_settings_card.dart';
import 'package:nutrifix/view/profile/widgets/profile_dialogs.dart';
import 'package:nutrifix/view/profile/widgets/profile_header.dart';
import 'package:nutrifix/view/profile/widgets/profile_measurements_row.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key});

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  /// Device preference (like theme/locale), so it intentionally survives the
  /// account wipe.
  static const String _notificationKey = 'profileNotificationEnabled';

  bool positiveNotification = false;
  bool _loggingOut = false;
  Map<String, dynamic> _profile = const <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    positiveNotification =
        ref.read(storageProvider).read<bool>(_notificationKey) ?? false;
    _profile = LocalProfile.read();
    _syncRemoteProfile();
  }

  Future<void> _setNotificationEnabled(bool value) async {
    setState(() => positiveNotification = value);
    try {
      await ref.read(storageProvider).write(_notificationKey, value);
    } catch (error) {
      AppLogger.error('ProfileView.persistNotificationToggle', error);
    }
    if (!value || !mounted) {
      return;
    }
    try {
      await LocalNotificationService.showBasicNotification(
        title: AppLocalizations.of(context).profileNotificationOn,
      );
    } catch (error) {
      AppLogger.error('ProfileView.testNotification', error);
    }
  }

  /// Background re-fetch on every Profile open.
  ///
  /// The local copy is shown immediately; the sync rule only adopts a remote
  /// profile when the local one is absent. Failures stay silent so the screen
  /// keeps working offline.
  Future<void> _syncRemoteProfile() async {
    try {
      final result = await ref.read(profileSyncServiceProvider).sync();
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
      "onTap": (BuildContext context) =>
          AppRoutes.navigate(context, AppRoutes.achievements),
    },
    {
      "image": "assets/images/Graph.png",
      "label": (AppLocalizations l10n) => l10n.activityHistory,
      "tag": "3",
      "onTap": (BuildContext context) =>
          AppRoutes.navigate(context, AppRoutes.activityTracker),
    },
    {
      "image": "assets/images/Chart.png",
      "label": (AppLocalizations l10n) => l10n.workoutProgress,
      "tag": "4",
      "onTap": (BuildContext context) =>
          AppRoutes.navigate(context, AppRoutes.workoutTracker),
    },
  ];

  late final List otherArr = [
    {
      "image": "assets/icons/Icon_Message.png",
      "label": (AppLocalizations l10n) => l10n.contactUs,
      "tag": "5",
      "onTap": (BuildContext context) => showContactDialog(context),
    },
    {
      "image": "assets/images/Shield_Done.png",
      "label": (AppLocalizations l10n) => l10n.privacyPolicy,
      "tag": "6",
      "onTap": (BuildContext context) =>
          AppRoutes.navigate(context, AppRoutes.privacyPolicy),
    },
    {
      "image": "assets/icons/sign_in_icon.png",
      "label": (AppLocalizations l10n) => l10n.logOut,
      "tag": "8",
      "onTap": (BuildContext context) async {
        if (_loggingOut) {
          return;
        }
        final l10n = AppLocalizations.of(context);
        // Signing out also wipes the device, so it needs an explicit
        // confirmation instead of firing from a single row tap.
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.profileLogoutConfirmTitle),
            content: Text(l10n.profileLogoutConfirmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.ok),
              ),
            ],
          ),
        );
        if (confirmed != true || _loggingOut) {
          return;
        }
        _loggingOut = true;
        try {
          final LogoutResult result =
              await ref.read(authControllerProvider.notifier).signOutAndWipe();
          if (!context.mounted) {
            return;
          }
          if (result is LogoutSignOutFailed) {
            showAppMessage(
              l10n.profileCouldNotSignOut,
              success: false,
            );
            return;
          }
          if (result is LogoutWipeFailed) {
            // The session is already terminated, so the user must leave this
            // screen even when the wipe only reported partial failures.
            showAppMessage(
              l10n.profileCouldNotResetData,
              success: false,
            );
          }
          AppRoutes.restartRoot(AppRoutes.login);
        } finally {
          _loggingOut = false;
        }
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final theme = ref.watch(themeProvider);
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
    var ageText = l10n.profileNotSet;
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
    final initials = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.maybePop(context);
          },
        ),
        title: context.appBarTitle(l10n.profile,
            fontFamily: AppConstants.fontFamilyKhand),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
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
                ProfileHeader(
                  initials: initials,
                  displayName: displayName,
                  onEdit: _openProfileEditor,
                ),
                const SizedBox(height: 15),
                ProfileMeasurementsRow(
                  heightText: _measure(
                    profile['height'],
                    'Cm',
                    l10n.profileNotSet,
                  ),
                  weightText: _measure(
                    profile['weight'],
                    'kg',
                    l10n.profileNotSet,
                  ),
                  ageText: ageText,
                ),
                const SizedBox(height: 25),
                AccountSettingsCard(rows: accountArr),
                const SizedBox(height: 25),
                NotificationSettingsCard(
                  enabled: positiveNotification,
                  onChanged: (value) =>
                      unawaited(_setNotificationEnabled(value)),
                ),
                const SizedBox(height: 25),
                OtherSettingsCard(
                  rows: otherArr,
                  locale: locale,
                  isDark: theme.isDark,
                  onLanguageTap: () => showLanguageSheet(context, ref),
                  onDarkModeChanged: (value) =>
                      ref.read(themeProvider.notifier).setDark(value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AuthenticationRepository _authRepository() =>
      ref.read(authenticationRepositoryProvider);
}
