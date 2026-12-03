import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/models/medicine.dart';
import '../view/workout_tracker/models/workout_schedule_entry.dart';
import '../forget_password/password_forget_page_one.dart';
import '../river_calories/new/views/home_view.dart' as river_home;
import '../river_calories/new/views/nutrition_view.dart';
import '../river_calories/new/views/saved_requests_view.dart';
import '../river_meal/new/views/home_page_meal.dart';
import '../river_meal/new/views/meal_plan_form.dart';
import '../river_meal/new/views/meal_plan_result.dart';
import '../river_meal/new/views/saved_requests_page_meal.dart';
import '../river_workout/new/views/home_page_workout.dart';
import '../river_workout/new/views/saved_requests_page_workout.dart';
import '../river_workout/new/views/workout_plan_form.dart';
import '../river_workout/new/views/workout_plan_result.dart';
import '../view/bmi/home_page_bmi.dart';
import '../view/bmi/result_page.dart';
import '../view/calorie_estimation/cam_nav.dart';
import '../view/home/activity_tracker_view.dart';
import '../view/home/finished_workout_view.dart';
import '../view/home/home_view.dart' as dashboard_home;
import '../view/home/notification_view.dart';
import '../view/login_and_register/complete_profile_view.dart';
import '../view/login_and_register/login_view.dart';
import '../view/login_and_register/verify_email_view.dart';
import '../view/login_and_register/register_view.dart';
import '../view/login_and_register/welcome_view.dart';
import '../view/login_and_register/what_your_goal_view.dart';
import '../view/main_tab/main_tab_view.dart';
import '../view/main_tab/select_view.dart';
import '../view/meal_planner/food_info_details_view.dart';
import '../view/meal_planner/meal_food_details_view.dart';
import '../view/meal_planner/meal_planner_view.dart';
import '../view/meal_planner/meal_schedule_view.dart';
import '../view/on_boarding/create_acc.dart';
import '../view/on_boarding/on_boarding_view.dart';
import '../view/on_boarding/splash_view.dart';
import '../view/on_boarding/started_view.dart';
import '../view/photo_progress/comparison_view.dart';
import '../view/photo_progress/photo_progress_view.dart';
import '../view/profile/achievements_view.dart';
import '../view/profile/privacy_policy_view.dart';
import '../view/profile/profile_view.dart';
import '../view/reminder/home_page_reminder.dart';
import '../view/reminder/medicine_details/medicine_details.dart';
import '../view/reminder/new_entry/new_entry_page.dart';
import '../view/reminder/success_screen/success_screen.dart';
import '../view/sleep_tracker/learn_more.dart';
import '../view/sleep_tracker/sleep_add_alarm_view.dart';
import '../view/sleep_tracker/sleep_schedule_view.dart';
import '../view/sleep_tracker/sleep_tracker_view.dart';
import '../view/water_tracker/water_tracker_view.dart';
import '../view/workout_tracker/add_schedule_view.dart';
import '../view/workout_tracker/exercises_step_details.dart';
import '../view/workout_tracker/workout_detail_view.dart';
import '../view/workout_tracker/workout_schedule_view.dart';
import '../view/workout_tracker/workout_tracker_view.dart';

/// One central route table for the app.
///
/// The seven original names stay exactly as the old `routes:` map declared
/// them. New names use a leading slash. Tab destinations are pushed into the
/// owning tab's nested navigator with [navigate] / [navigatorIdOf]; the root
/// navigator owns the auth and app-level flows.
class AppRoutes {
  AppRoutes._();

  static const int homeTab = 1;
  static const int workoutTab = 2;
  static const int caloriesTab = 3;
  static const int profileTab = 4;
  static const List<int> tabOrder = <int>[
    homeTab,
    workoutTab,
    caloriesTab,
    profileTab,
  ];

  // Original names are preserved as exact aliases; GetX's GetPage requires a
  // leading slash, so the canonical names are the legacy name prefixed.
  static const Map<String, String> legacyAliases = <String, String>{
    'splash': '/splash',
    'onBoarding': '/onBoarding',
    'started': '/started',
    'home': '/home',
    'newEntry': '/newEntry',
    'success': '/success',
    'homeReminder': '/homeReminder',
  };

  static const String splash = '/splash';
  static const String onBoarding = '/onBoarding';
  static const String started = '/started';
  static const String home = '/home';
  static const String newEntry = '/newEntry';
  static const String success = '/success';
  static const String homeReminder = '/homeReminder';

  // App-level flows.
  static const String mainTab = '/mainTab';
  static const String login = '/login';
  static const String register = '/register';
  static const String completeProfile = '/completeProfile';
  static const String whatYourGoal = '/whatYourGoal';
  static const String welcome = '/welcome';
  static const String forgotPassword = '/forgotPassword';
  static const String createAccount = '/createAccount';
  static const String verifyEmail = '/verifyEmail';

  // Destinations reached from the tab roots / hub.
  static const String selectView = '/selectView';
  static const String workoutTracker = '/workoutTracker';
  static const String mealPlanner = '/mealPlanner';
  static const String sleepTracker = '/sleepTracker';
  static const String photoProgress = '/photoProgress';
  static const String caloriesEstimation = '/caloriesEstimation';

  // App flows.
  static const String activityTracker = '/activityTracker';
  static const String finishedWorkout = '/finishedWorkout';
  static const String notifications = '/notifications';

  // Tracker / meal / sleep / BMI / photo / reminder screens.
  static const String addSchedule = '/addSchedule';
  static const String workoutSchedule = '/workoutSchedule';
  static const String workoutDetail = '/workoutDetail';
  static const String exercisesStepDetails = '/exercisesStepDetails';
  static const String mealSchedule = '/mealSchedule';
  static const String mealFoodDetails = '/mealFoodDetails';
  static const String foodInfoDetails = '/foodInfoDetails';
  static const String sleepSchedule = '/sleepSchedule';
  static const String sleepAddAlarm = '/sleepAddAlarm';
  static const String learnMoreSleep = '/learnMoreSleep';
  static const String comparison = '/comparison';
  static const String achievements = '/achievements';
  static const String privacyPolicy = '/privacyPolicy';
  static const String homePageBmi = '/homePageBmi';
  static const String bmiResult = '/bmiResult';
  static const String waterTracker = '/waterTracker';
  static const String medicineDetails = '/medicineDetails';

  // River AI screens reached from the hub.
  static const String mealHomePage = '/mealHomePage';
  static const String mealPlanForm = '/mealPlanForm';
  static const String mealPlanResult = '/mealPlanResult';
  static const String mealSavedRequests = '/mealSavedRequests';
  static const String workoutHomePage = '/workoutHomePage';
  static const String workoutPlanForm = '/workoutPlanForm';
  static const String workoutPlanResult = '/workoutPlanResult';
  static const String workoutSavedRequests = '/workoutSavedRequests';
  static const String nutritionView = '/nutritionView';
  static const String nutritionSavedRequests = '/nutritionSavedRequests';

  static final List<GetPage> pages = <GetPage>[
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onBoarding, page: () => const OnBoardingView()),
    GetPage(name: started, page: () => const StartedView()),
    GetPage(name: home, page: () => const dashboard_home.HomeView()),
    GetPage(name: newEntry, page: () => const NewEntryPage()),
    GetPage(name: success, page: () => const SuccessScreen()),
    GetPage(name: homeReminder, page: () => const HomePageReminder()),
    GetPage(name: mainTab, page: () => const MainTabView()),
    GetPage(name: login, page: () => const LoginView()),
    GetPage(name: register, page: () => const RegisterView()),
    GetPage(name: completeProfile, page: () => const CompleteProfileView()),
    GetPage(name: whatYourGoal, page: () => WhatYourGoalView()),
    GetPage(name: welcome, page: () => const WelcomeView()),
    GetPage(name: forgotPassword, page: () => const PasswordForgetEmailPage()),
    GetPage(name: createAccount, page: () => const CreateAccount()),
    GetPage(name: verifyEmail, page: () => const VerifyEmailView()),
    GetPage(name: selectView, page: () => const SelectView()),
    GetPage(name: workoutTracker, page: () => const WorkoutTrackerView()),
    GetPage(name: mealPlanner, page: () => const MealPlannerView()),
    GetPage(name: sleepTracker, page: () => const SleepTrackerView()),
    GetPage(name: photoProgress, page: () => const PhotoProgressView()),
    GetPage(
      name: caloriesEstimation,
      page: () => const river_home.HomeViewNew(),
    ),
    GetPage(name: activityTracker, page: () => const ActivityTrackerView()),
    GetPage(
      name: finishedWorkout,
      page: () => FinishedWorkoutView(
        entry: Get.arguments is WorkoutScheduleEntry
            ? Get.arguments as WorkoutScheduleEntry
            : null,
      ),
    ),
    GetPage(name: notifications, page: () => const NotificationView()),
    GetPage(
      name: addSchedule,
      page: () => AddScheduleView(date: Get.arguments as DateTime),
    ),
    GetPage(name: workoutSchedule, page: () => const WorkoutScheduleView()),
    GetPage(
      name: workoutDetail,
      page: () => WorkoutDetailView(
        dObj: Map<String, dynamic>.from(Get.arguments as Map),
      ),
    ),
    GetPage(
      name: exercisesStepDetails,
      page: () => ExercisesStepDetails(
        eObj: Map<String, dynamic>.from(Get.arguments as Map),
      ),
    ),
    GetPage(name: mealSchedule, page: () => const MealScheduleView()),
    GetPage(
      name: mealFoodDetails,
      page: () => MealFoodDetailsView(
        eObj: Map<String, dynamic>.from(Get.arguments as Map),
      ),
    ),
    GetPage(
      name: foodInfoDetails,
      page: () {
        final args = Map<String, dynamic>.from(Get.arguments as Map);
        return FoodInfoDetailsView(
          mObj: Map<String, dynamic>.from(args['mObj'] as Map),
          dObj: Map<String, dynamic>.from(args['dObj'] as Map),
        );
      },
    ),
    GetPage(name: sleepSchedule, page: () => const SleepScheduleView()),
    GetPage(
      name: sleepAddAlarm,
      page: () => SleepAddAlarmView(date: Get.arguments as DateTime),
    ),
    GetPage(name: learnMoreSleep, page: () => const LearnMoreSleep()),
    GetPage(
      name: comparison,
      page: () {
        final args = Get.arguments;
        if (args is Map) {
          return ComparisonView(
            before: args['before'] as dynamic,
            after: args['after'] as dynamic,
          );
        }
        return const ComparisonView();
      },
    ),
    GetPage(name: achievements, page: () => const AchievementsView()),
    GetPage(name: privacyPolicy, page: () => const PrivacyPolicyView()),
    GetPage(name: homePageBmi, page: () => const HomePageBmi()),
    GetPage(name: bmiResult, page: () => const ResultPage()),
    GetPage(name: waterTracker, page: () => const WaterTrackerView()),
    GetPage(
      name: medicineDetails,
      page: () => MedicineDetails(Get.arguments as Medicine),
    ),
    GetPage(name: mealHomePage, page: () => const MealHomePage()),
    GetPage(name: mealPlanForm, page: () => const MealPlanForm()),
    GetPage(name: mealPlanResult, page: () => const MealPlanResult()),
    GetPage(name: mealSavedRequests, page: () => const SavedRequestsMealPage()),
    GetPage(name: workoutHomePage, page: () => const HomePageWorkout()),
    GetPage(name: workoutPlanForm, page: () => const WorkoutPlanForm()),
    GetPage(name: workoutPlanResult, page: () => const WorkoutPlanResult()),
    GetPage(
      name: workoutSavedRequests,
      page: () => const SavedRequestsWorkoutPage(),
    ),
    GetPage(name: nutritionView, page: () => const NutritionViewNew()),
    GetPage(
      name: nutritionSavedRequests,
      page: () => const SavedRequestsView(),
    ),
  ];

  /// Exact legacy-name route builders, kept alongside the GetPage table.
  static final Map<String, WidgetBuilder> legacyRoutes =
      <String, WidgetBuilder>{
    for (final entry in legacyAliases.entries)
      entry.key: (_) => pageFor(entry.key)!.page(),
  };

  static GetPage? pageFor(String? name) {
    final canonical = legacyAliases[name] ?? name;
    for (final page in pages) {
      if (page.name == canonical) {
        return page;
      }
    }
    return null;
  }

  /// Builds a route for a nested navigator from the central table.
  static Route<dynamic>? routeFor(RouteSettings settings) {
    final page = pageFor(settings.name);
    if (page == null) {
      return null;
    }
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page.page(),
    );
  }

  static Widget tabRoot(int tabId, {VoidCallback? onTabRootBack}) {
    switch (tabId) {
      case homeTab:
        return const dashboard_home.HomeView();
      case workoutTab:
        return SelectView(isTabRoot: true, onTabRootBack: onTabRootBack);
      case caloriesTab:
        return CameraNavView(isTabRoot: true, onTabRootBack: onTabRootBack);
      case profileTab:
        return const ProfileView();
      default:
        return const dashboard_home.HomeView();
    }
  }

  static Route<dynamic> routeForTab(
    RouteSettings settings,
    int tabId, {
    VoidCallback? onTabRootBack,
  }) {
    if (settings.name == Navigator.defaultRouteName) {
      return MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => tabRoot(tabId, onTabRootBack: onTabRootBack),
      );
    }
    return routeFor(settings) ??
        MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => tabRoot(tabId, onTabRootBack: onTabRootBack),
        );
  }

  /// The id of the nested navigator that owns [context], or null for the root.
  static int? navigatorIdOf(BuildContext context) {
    final navigator = Navigator.of(context);
    for (final id in tabOrder) {
      if (Get.nestedKey(id)?.currentState == navigator) {
        return id;
      }
    }
    return null;
  }

  /// Pops the route that owns [context].
  ///
  /// The river screens live inside the tab navigators, so `Get.back()` popped
  /// the root navigator and left the tab stack untouched.
  static void pop(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  static Future<T?>? navigate<T>(
    BuildContext context,
    String name, {
    dynamic arguments,
  }) {
    return Get.toNamed<T>(
      name,
      id: navigatorIdOf(context),
      arguments: arguments,
    );
  }

  static Future<T?>? replace<T>(
    BuildContext context,
    String name, {
    dynamic arguments,
  }) {
    return Get.offNamed<T>(
      name,
      id: navigatorIdOf(context),
      arguments: arguments,
    );
  }
}
