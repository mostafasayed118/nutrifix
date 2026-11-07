import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:fitness_workout_app_1/app/composition/account_data_registration.dart';
import 'package:fitness_workout_app_1/app/composition/app_dependencies.dart';
import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:fitness_workout_app_1/core/services/app_check_service.dart';
import 'package:fitness_workout_app_1/core/settings/ai_model_store.dart';
import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/settings/theme_controller.dart';
import 'package:fitness_workout_app_1/core/settings/user_data_reset.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/sensitive_storage.dart';
import 'package:fitness_workout_app_1/core/utils/system_ui_style.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:fitness_workout_app_1/firebase_options.dart';
import 'package:fitness_workout_app_1/river_calories/new/bindings/app_binding.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/notification/local_notification_service.dart';
import 'package:fitness_workout_app_1/view/home/home_view.dart';
import 'package:fitness_workout_app_1/view/on_boarding/on_boarding_view.dart';
import 'package:fitness_workout_app_1/view/on_boarding/splash_view.dart';
import 'package:fitness_workout_app_1/view/on_boarding/started_view.dart';
import 'package:fitness_workout_app_1/view/reminder/home_page_reminder.dart';
import 'package:fitness_workout_app_1/view/reminder/new_entry/new_entry_page.dart';
import 'package:fitness_workout_app_1/view/reminder/success_screen/success_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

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

    Get.put(CacheHelper());
    registerAccountDataScopes();
    await _safeInit('AiModelStore', AiModelStore.init);
    await _safeInit('CacheHelper', () => Get.find<CacheHelper>().init());
    // The GetStorage file exists by now: protect it, the SharedPreferences
    // plist and the progress photos from backup and from locked-device reads.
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
    await _safeInit(
      'UserDataReset.resumePendingWipe',
      UserDataReset.resumePendingWipe,
    );

    // Must run after Firebase.initializeApp and before backend calls. It is
    // started here but deliberately not awaited: attestation can take up to
    // five seconds for activation plus five for a token, and the dashboard is
    // local, so the native splash must not wait for it. The attempt is
    // memoised, so a backend call that needs attestation can await
    // `AppCheckService.activate()` instead of starting a second attempt.
    unawaited(_safeInit('AppCheckService', AppCheckService.activate));

    registerAppDependencies();
    await _safeInit('LocaleController', LocaleController.to.init);
    await _safeInit('ThemeController', ThemeController.to.init);
    try {
      AppStrings.attach(
        await AppLocalizations.delegate.load(LocaleController.to.locale.value),
      );
    } catch (error) {
      AppLogger.error('main.localizations', error);
    }
    runApp(const MyApp());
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

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static List<DeviceOrientation>? _lastOrientations;

  // This widget is the root of your application.

  @override
  void initState() {
    registerAccountDataScopes();
    registerAppDependencies();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
    return Sizer(
      builder: (context, orientation, deviceType) => Obx(
        () => GetMaterialApp(
          title: AppStrings.nutrifix,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: appSystemUiOverlayStyle(Theme.of(context).brightness),
            child: child ?? const SizedBox.shrink(),
          ),
          locale: LocaleController.to.locale.value,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          fallbackLocale: const Locale('en'),
          routes: {
            'splash': (context) => const SplashScreen(),
            'onBoarding': (context) => const OnBoardingView(),
            'started': (context) => const StartedView(),
            'home': (context) => const HomeView(),
            'newEntry': (context) => const NewEntryPage(),
            'success': (context) => const SuccessScreen(),
            'homeReminder': (context) => const HomePageReminder(),
          },
          initialRoute: 'splash',
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          themeMode: ThemeController.to.isDark.value
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const SplashScreen(),
          initialBinding: AppBindingNew(),
        ),
      ),
    );
  }
}

ThemeData _lightTheme() {
  final base = ThemeData(
    visualDensity: VisualDensity.adaptivePlatformDensity,
    primaryColor: AppColor.primaryColor1,
    fontFamily: AppStrings.fontFamilyPoppins,
    scaffoldBackgroundColor: AppColor.backgroundColor,
    timePickerTheme: _timePickerTheme(),
  );
  return base.copyWith(dialogTheme: _dialogTheme(base.textTheme));
}

ThemeData _darkTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: AppColor.primaryColor1,
      onPrimary: AppColor.onPrimary,
      secondary: AppColor.primaryColor4,
      onSecondary: AppColor.onSecondary,
      surface: AppColor.white,
      onSurface: AppColor.black,
    ),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    primaryColor: AppColor.primaryColor1,
    fontFamily: AppStrings.fontFamilyPoppins,
    scaffoldBackgroundColor: AppColor.backgroundColor,
    timePickerTheme: _timePickerTheme(),
  );
  return base.copyWith(dialogTheme: _dialogTheme(base.textTheme));
}

DialogThemeData _dialogTheme(TextTheme textTheme) => DialogThemeData(
      backgroundColor: AppColor.white,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: AppColor.black),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColor.black),
    );

TimePickerThemeData _timePickerTheme() => TimePickerThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            width: 1.0,
            color: AppColor.primaryColor1,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            width: 1.0,
            color: AppColor.primaryColor1,
          ),
        ),
      ),
      dayPeriodShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColor.red, width: 2),
      ),
      hourMinuteShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      cancelButtonStyle: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 20,
            fontFamily: AppStrings.fontFamilyPoppins,
            fontWeight: FontWeight.w500,
          ),
        ),
        foregroundColor: WidgetStateProperty.all(AppColor.black),
      ),
      confirmButtonStyle: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 20,
            fontFamily: AppStrings.fontFamilyPoppins,
            fontWeight: FontWeight.w500,
          ),
        ),
        foregroundColor: WidgetStateProperty.all(AppColor.black),
      ),
      backgroundColor: AppColor.backgroundColor,
      dialHandColor: AppColor.primaryColor4,
      dialBackgroundColor: AppColor.backgroundColor,
      dayPeriodColor: AppColor.primaryColor4,
      hourMinuteColor: AppColor.backgroundColor,
      dayPeriodBorderSide: BorderSide(
        color: AppColor.primaryColor4,
        width: 2,
      ),
      dayPeriodTextColor: AppColor.black,
      hourMinuteTextColor: AppColor.primaryText,
      dayPeriodTextStyle: TextStyle(
        color: AppColor.primaryColor4,
        fontSize: 20,
        fontFamily: AppStrings.fontFamilyPoppins,
        fontWeight: FontWeight.w700,
      ),
      hourMinuteTextStyle: TextStyle(
        color: AppColor.red,
        fontSize: 27,
        fontFamily: AppStrings.fontFamilyPoppins,
        fontWeight: FontWeight.w700,
      ),
    );
