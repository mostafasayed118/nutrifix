import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/account_data_registration.dart';
import 'package:nutrifix/app/composition/app_dependencies.dart';
import 'package:nutrifix/core/cache/cache_helper.dart';
import 'package:nutrifix/core/services/app_check_service.dart';
import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/core/settings/locale_controller.dart';
import 'package:nutrifix/core/settings/theme_controller.dart';
import 'package:nutrifix/core/settings/user_data_reset.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/sensitive_storage.dart';
import 'package:nutrifix/core/utils/system_ui_style.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/firebase_options.dart';
import 'package:nutrifix/river_calories/new/bindings/app_binding.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/local_notification_service.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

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

    // Must run after Firebase.initializeApp and before backend calls.
    // Awaited: attestation gates backend calls, so it must finish first.
    await _safeInit('AppCheckService', AppCheckService.activate);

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
    return Obx(
      () => GetMaterialApp(
        title: AppStrings.nutrifix,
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
        locale: LocaleController.to.locale.value,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        fallbackLocale: const Locale('en'),
        getPages: AppRoutes.pages,
        routes: AppRoutes.legacyRoutes,
        initialRoute: AppRoutes.splash,
        theme: _lightTheme(),
        darkTheme: _darkTheme(),
        themeMode:
            ThemeController.to.isDark.value ? ThemeMode.dark : ThemeMode.light,
        home: const SplashScreen(),
        initialBinding: AppBindingNew(),
      ),
    );
  }
}

ThemeData _lightTheme() {
  final base = ThemeData(
    // Without an explicit scheme the light theme fell back to the Material
    // indigo, which leaked into every default control (dialog actions).
    colorScheme: ColorScheme.light(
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
  final textTheme = _ds00TextTheme(base.textTheme);
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: _ds00TextTheme(base.primaryTextTheme),
    dialogTheme: _dialogTheme(textTheme),
  );
}

/// DS00 typography: Poppins for Latin, Cairo for Arabic glyphs.
TextTheme _ds00TextTheme(TextTheme base) => base.apply(
      fontFamily: AppStrings.fontFamilyPoppins,
      fontFamilyFallback: const <String>[AppStrings.fontFamilyCairo],
    );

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
  final textTheme = _ds00TextTheme(base.textTheme);
  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: _ds00TextTheme(base.primaryTextTheme),
    dialogTheme: _dialogTheme(textTheme),
  );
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
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            width: 1.0,
            color: AppColor.primaryColor1,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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
