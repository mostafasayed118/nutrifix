import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:fitness_workout_app_1/core/controller/medicine_controller.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/core/data/repositories/user_profile_repository.dart';
import 'package:fitness_workout_app_1/core/settings/ai_model_store.dart';
import 'package:fitness_workout_app_1/core/settings/locale_controller.dart';
import 'package:fitness_workout_app_1/core/settings/theme_controller.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

Future<void> main() async {
  // Widgets Binding
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  // Keep the native splash until the app is ready to render.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  Get.put(CacheHelper());
  await Future.wait<dynamic>([
    AiModelStore.init(),
    Get.find<CacheHelper>().init(),
    LocalNotificationService.init(),
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
  ]);

  Get.put(MedicineController());
  Get.put(AuthenticationRepository());
  Get.put(UserProfileRepository());
  Get.put(LocaleController());
  Get.put(ThemeController());
  await Future.wait<dynamic>([
    LocaleController.to.init(),
    ThemeController.to.init(),
  ]);
  AppStrings.attach(
    await AppLocalizations.delegate.load(LocaleController.to.locale.value),
  );
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.

  @override
  void initState() {
    if (!Get.isRegistered<LocaleController>()) {
      Get.put(LocaleController());
    }
    if (!Get.isRegistered<ThemeController>()) {
      Get.put(ThemeController());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) => Obx(
        () => GetMaterialApp(
          title: AppStrings.nutrifix,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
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
