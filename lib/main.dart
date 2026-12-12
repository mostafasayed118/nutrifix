import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/account_data_registration.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/controller/medicine_controller.dart';
import 'package:nutrifix/core/services/app_check_service.dart';
import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/storage/local_store.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/core/utils/sensitive_storage.dart';
import 'package:nutrifix/core/utils/system_ui_style.dart';
import 'package:nutrifix/firebase_options.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:nutrifix/view/reminder/medicine_reminder_scheduler.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_alarm_scheduler.dart';

/// Portrait lock is compact-only; medium/expanded and web keep landscape.
List<DeviceOrientation> orientationsFor({
  required bool isWeb,
  required SizeClass sizeClass,
}) {
  if (!isWeb && sizeClass == SizeClass.compact) {
    return [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown];
  }
  return [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
}

Future<void> main() async {
  await runZonedGuarded<Future<void>>(() async {
    // Widgets Binding
    final WidgetsBinding widgetsBinding =
        WidgetsFlutterBinding.ensureInitialized();
    // One container for the whole app: bootstrap reads providers from it and
    // the widget tree is mounted under the same instance.
    final ProviderContainer container = ProviderContainer();
    // Keep the native splash until the app is ready to render.
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      AppLogger.error('FlutterError', details.exception);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      AppLogger.error('PlatformDispatcher.onError', error);
      return true;
    };

    registerAccountDataScopes(container: container);
    await _safeInit('AiModelStore', AiModelStore.init);
    // The legacy store must be ready before the one-time migration
    // reads it. (The Drift-backed storage seam loads its cache from
    // Drift only after the migration below, so it is not used here.)
    await _safeInit('Storage', () => AppStorage().ensureReady());
    // One-time copy of the migrated AppStorage user data into Drift
    // (Phase 2). Runs once thanks to the migration flag; a failure is
    // logged by _safeInit and retried on the next launch, and AppStorage
    // stays readable throughout, so startup never depends on it.
    await _safeInit(
      'DriftLegacyMigration',
      () => container.read(localStoreProvider).migrateLegacy(
            AppStorageLegacySource(storage: AppStorage()),
          ),
    );
    // Part A read-switch: load the migrated containers from Drift into
    // the storage seam's cache, so every synchronous facade read serves
    // Drift from the first frame on.
    await _safeInit(
      'DriftStorage',
      () => container.read(storageProvider).ensureReady(),
    );
    // `get_storage` is gone, so nothing clears its file anymore. Delete it
    // before hardening and before any screen can read the new store, so an
    // upgraded install does not keep the previous account's cached data.
    await _safeInit('LegacyStorageCleanup', AppStorage.removeLegacyStoreFiles);
    // The SharedPreferences file exists by now: protect it, the progress
    // photos and the other local files from backup and locked-device reads.
    await _safeInit('SensitiveStorage', () async {
      if (!await SensitiveStorage.harden()) {
        throw StateError('Could not protect local health data on this device.');
      }
    });
    await _safeInit('LocalNotificationService', LocalNotificationService.init);
    await _safeInit(
      'Firebase',
      () => Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ),
    );
    // A wipe interrupted by the previous logout must finish before any screen
    // reads the account stores. It runs after Firebase so it can tell whether
    // an account is signed in; a pending wipe never deletes new data of a
    // signed-in account.
    // Start attestation now so it overlaps the pending-wipe resume below.
    // It must run after Firebase.initializeApp and before backend calls, and
    // it is still awaited before runApp: attestation gates backend calls, so
    // it must finish first. Only the wait moved later, not the guarantee.
    final appCheck = _safeInit('AppCheckService', AppCheckService.activate);

    await _safeInit(
      'UserDataReset.resumePendingWipe',
      UserDataReset.resumePendingWipe,
    );

    await appCheck;

    await _safeInit(
      'LocaleController',
      () => container.read(localeProvider.notifier).init(),
    );
    await _safeInit(
      'ThemeController',
      () => container.read(themeProvider.notifier).init(),
    );
    // Re-schedule the saved alarms once at start, so a timezone change (or a
    // cleared OS schedule) heals without the user opening the reminder or
    // sleep screens first. Runs last, once the notification service, the
    // locale and the pending-wipe resume above have settled.
    await _safeInit(
        'SleepAlarmReschedule', SleepAlarmScheduler.rescheduleEnabled);
    await _safeInit('MedicineReschedule', () async {
      final controller = container.read(medicineProvider.notifier);
      await controller.load();
      final l10n = await AppLocalizations.delegate.load(
        container.read(localeProvider),
      );
      final skipped = await MedicineReminderScheduler.rescheduleSaved(
        controller.medicines,
        l10n,
      );
      controller.setSkippedRescheduleNames(skipped);
    });
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(),
      ),
    );
  }, (error, stack) {
    AppLogger.error('main.uncaughtZoneError', error);
  });
}

Future<void> _safeInit(String name, Future<dynamic> Function() init) async {
  try {
    await init().timeout(const Duration(seconds: 10));
  } catch (error) {
    AppLogger.error('main.$name', error);
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  static List<DeviceOrientation>? _lastOrientations;

  // This widget is the root of your application.

  @override
  void initState() {
    super.initState();
    registerAccountDataScopes(
      container: ProviderScope.containerOf(context, listen: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeState theme = ref.watch(themeProvider);
    final Locale locale = ref.watch(localeProvider);
    return MaterialApp(
      navigatorKey: AppRoutes.rootNavigatorKey,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // MediaQuery exists only under MaterialApp — apply orientations here,
        // not in _MyAppState.build (no MediaQuery ancestor, throws in debug).
        final current = orientationsFor(
          isWeb: kIsWeb,
          sizeClass: Responsive.of(context).sizeClass,
        );
        final last = _lastOrientations;
        final changed = last == null ||
            last.length != current.length ||
            !last.asMap().entries.every((e) => e.value == current[e.key]);
        if (changed) {
          _lastOrientations = current;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            SystemChrome.setPreferredOrientations(current);
          });
        }
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: appSystemUiOverlayStyle(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      onGenerateRoute: AppRoutes.routeFor,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}

ThemeData _lightTheme() {
  final colors = AppColorTheme.light;
  final base = ThemeData(
    // Without an explicit scheme the light theme fell back to the Material
    // indigo, which leaked into every default control (dialog actions).
    colorScheme: ColorScheme.light(
      primary: colors.primaryColor1,
      onPrimary: colors.onPrimary,
      secondary: colors.primaryColor4,
      onSecondary: colors.onSecondary,
      surface: colors.white,
      onSurface: colors.black,
    ),
    extensions: [colors],
    visualDensity: VisualDensity.adaptivePlatformDensity,
    primaryColor: colors.primaryColor1,
    fontFamily: AppConstants.fontFamilyPoppins,
    scaffoldBackgroundColor: colors.backgroundColor,
    timePickerTheme: _timePickerTheme(colors),
  );
  final textTheme = _ds00TextTheme(base.textTheme);
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: _ds00TextTheme(base.primaryTextTheme),
    dialogTheme: _dialogTheme(textTheme, colors),
  );
}

/// DS00 typography: Poppins for Latin, Cairo for Arabic glyphs.
TextTheme _ds00TextTheme(TextTheme base) => base.apply(
      fontFamily: AppConstants.fontFamilyPoppins,
      fontFamilyFallback: const <String>[AppConstants.fontFamilyCairo],
    );

ThemeData _darkTheme() {
  final colors = AppColorTheme.dark;
  final base = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: colors.primaryColor1,
      onPrimary: colors.onPrimary,
      secondary: colors.primaryColor4,
      onSecondary: colors.onSecondary,
      surface: colors.white,
      onSurface: colors.black,
    ),
    extensions: [colors],
    visualDensity: VisualDensity.adaptivePlatformDensity,
    primaryColor: colors.primaryColor1,
    fontFamily: AppConstants.fontFamilyPoppins,
    scaffoldBackgroundColor: colors.backgroundColor,
    timePickerTheme: _timePickerTheme(colors),
  );
  final textTheme = _ds00TextTheme(base.textTheme);
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: _ds00TextTheme(base.primaryTextTheme),
    dialogTheme: _dialogTheme(textTheme, colors),
  );
}

DialogThemeData _dialogTheme(TextTheme textTheme, AppColorTheme colors) =>
    DialogThemeData(
      backgroundColor: colors.white,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: colors.black),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.black),
    );

TimePickerThemeData _timePickerTheme(AppColorTheme colors) =>
    TimePickerThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            width: 1.0,
            color: colors.primaryColor1,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            width: 1.0,
            color: colors.primaryColor1,
          ),
        ),
      ),
      dayPeriodShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colors.red, width: 2),
      ),
      hourMinuteShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      cancelButtonStyle: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 20,
            fontFamily: AppConstants.fontFamilyPoppins,
            fontWeight: FontWeight.w500,
          ),
        ),
        foregroundColor: WidgetStateProperty.all(colors.black),
      ),
      confirmButtonStyle: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 20,
            fontFamily: AppConstants.fontFamilyPoppins,
            fontWeight: FontWeight.w500,
          ),
        ),
        foregroundColor: WidgetStateProperty.all(colors.black),
      ),
      backgroundColor: colors.backgroundColor,
      dialHandColor: colors.primaryColor4,
      dialBackgroundColor: colors.backgroundColor,
      dayPeriodColor: colors.primaryColor4,
      hourMinuteColor: colors.backgroundColor,
      dayPeriodBorderSide: BorderSide(
        color: colors.primaryColor4,
        width: 2,
      ),
      dayPeriodTextColor: colors.black,
      hourMinuteTextColor: colors.primaryText,
      dayPeriodTextStyle: TextStyle(
        color: colors.primaryColor4,
        fontSize: 20,
        fontFamily: AppConstants.fontFamilyPoppins,
        fontWeight: FontWeight.w700,
      ),
      hourMinuteTextStyle: TextStyle(
        color: colors.red,
        fontSize: 27,
        fontFamily: AppConstants.fontFamilyPoppins,
        fontWeight: FontWeight.w700,
      ),
    );
