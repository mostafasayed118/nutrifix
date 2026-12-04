import 'package:flutter/material.dart';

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

/// One route in the central table.
///
/// [builder] receives the route settings, so a screen that needs arguments
/// reads them from `settings.arguments` instead of a navigation singleton.
class AppPage {
  const AppPage({required this.name, required this.builder});

  final String name;
  final Widget Function(RouteSettings settings) builder;
}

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

  /// The root navigator. Feedback helpers use it when they have no context of
  /// their own; tests host their app on it so dialogs and snackbars resolve.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');

  /// One navigator key per tab, mounted by `MainTabView`.
  static final Map<int, GlobalKey<NavigatorState>> _tabNavigatorKeys =
      <int, GlobalKey<NavigatorState>>{
    for (final int id in tabOrder)
      id: GlobalKey<NavigatorState>(debugLabel: 'tabNavigator$id'),
  };

  static GlobalKey<NavigatorState>? nestedKey(int? tabId) {
    if (tabId == null) {
      return null;
    }
    return _tabNavigatorKeys[tabId];
  }

  /// Original names are preserved as exact aliases, so a caller that still
  /// holds a bare name resolves to the same screen as the canonical name.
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

  static final List<AppPage> pages = <AppPage>[
    AppPage(name: splash, builder: (_) => const SplashScreen()),
    AppPage(name: onBoarding, builder: (_) => const OnBoardingView()),
    AppPage(name: started, builder: (_) => const StartedView()),
    AppPage(name: home, builder: (_) => const dashboard_home.HomeView()),
    AppPage(name: newEntry, builder: (_) => const NewEntryPage()),
    AppPage(name: success, builder: (_) => const SuccessScreen()),
    AppPage(name: homeReminder, builder: (_) => const HomePageReminder()),
    AppPage(name: mainTab, builder: (_) => const MainTabView()),
    AppPage(name: login, builder: (_) => const LoginView()),
    AppPage(name: register, builder: (_) => const RegisterView()),
    AppPage(name: completeProfile, builder: (_) => const CompleteProfileView()),
    AppPage(name: whatYourGoal, builder: (_) => WhatYourGoalView()),
    AppPage(name: welcome, builder: (_) => const WelcomeView()),
    AppPage(
      name: forgotPassword,
      builder: (_) => const PasswordForgetEmailPage(),
    ),
    AppPage(name: createAccount, builder: (_) => const CreateAccount()),
    AppPage(name: verifyEmail, builder: (_) => const VerifyEmailView()),
    AppPage(name: selectView, builder: (_) => const SelectView()),
    AppPage(name: workoutTracker, builder: (_) => const WorkoutTrackerView()),
    AppPage(name: mealPlanner, builder: (_) => const MealPlannerView()),
    AppPage(name: sleepTracker, builder: (_) => const SleepTrackerView()),
    AppPage(name: photoProgress, builder: (_) => const PhotoProgressView()),
    AppPage(
      name: caloriesEstimation,
      builder: (_) => const river_home.HomeViewNew(),
    ),
    AppPage(name: activityTracker, builder: (_) => const ActivityTrackerView()),
    AppPage(
      name: finishedWorkout,
      builder: (settings) {
        final args = settings.arguments;
        return FinishedWorkoutView(
          entry: args is WorkoutScheduleEntry ? args : null,
        );
      },
    ),
    AppPage(name: notifications, builder: (_) => const NotificationView()),
    AppPage(
      name: addSchedule,
      builder: (settings) =>
          AddScheduleView(date: settings.arguments! as DateTime),
    ),
    AppPage(name: workoutSchedule, builder: (_) => const WorkoutScheduleView()),
    AppPage(
      name: workoutDetail,
      builder: (settings) => WorkoutDetailView(
        dObj: Map<String, dynamic>.from(settings.arguments! as Map),
      ),
    ),
    AppPage(
      name: exercisesStepDetails,
      builder: (settings) => ExercisesStepDetails(
        eObj: Map<String, dynamic>.from(settings.arguments! as Map),
      ),
    ),
    AppPage(name: mealSchedule, builder: (_) => const MealScheduleView()),
    AppPage(
      name: mealFoodDetails,
      builder: (settings) => MealFoodDetailsView(
        eObj: Map<String, dynamic>.from(settings.arguments! as Map),
      ),
    ),
    AppPage(
      name: foodInfoDetails,
      builder: (settings) {
        final args = Map<String, dynamic>.from(settings.arguments! as Map);
        return FoodInfoDetailsView(
          mObj: Map<String, dynamic>.from(args['mObj'] as Map),
          dObj: Map<String, dynamic>.from(args['dObj'] as Map),
        );
      },
    ),
    AppPage(name: sleepSchedule, builder: (_) => const SleepScheduleView()),
    AppPage(
      name: sleepAddAlarm,
      builder: (settings) =>
          SleepAddAlarmView(date: settings.arguments! as DateTime),
    ),
    AppPage(name: learnMoreSleep, builder: (_) => const LearnMoreSleep()),
    AppPage(
      name: comparison,
      builder: (settings) {
        final args = settings.arguments;
        if (args is Map) {
          return ComparisonView(
            before: args['before'] as dynamic,
            after: args['after'] as dynamic,
          );
        }
        return const ComparisonView();
      },
    ),
    AppPage(name: achievements, builder: (_) => const AchievementsView()),
    AppPage(name: privacyPolicy, builder: (_) => const PrivacyPolicyView()),
    AppPage(name: homePageBmi, builder: (_) => const HomePageBmi()),
    AppPage(name: bmiResult, builder: (_) => const ResultPage()),
    AppPage(name: waterTracker, builder: (_) => const WaterTrackerView()),
    AppPage(
      name: medicineDetails,
      builder: (settings) => MedicineDetails(settings.arguments! as Medicine),
    ),
    AppPage(name: mealHomePage, builder: (_) => const MealHomePage()),
    AppPage(name: mealPlanForm, builder: (_) => const MealPlanForm()),
    AppPage(name: mealPlanResult, builder: (_) => const MealPlanResult()),
    AppPage(
      name: mealSavedRequests,
      builder: (_) => const SavedRequestsMealPage(),
    ),
    AppPage(name: workoutHomePage, builder: (_) => const HomePageWorkout()),
    AppPage(name: workoutPlanForm, builder: (_) => const WorkoutPlanForm()),
    AppPage(name: workoutPlanResult, builder: (_) => const WorkoutPlanResult()),
    AppPage(
      name: workoutSavedRequests,
      builder: (_) => const SavedRequestsWorkoutPage(),
    ),
    AppPage(name: nutritionView, builder: (_) => const NutritionViewNew()),
    AppPage(
      name: nutritionSavedRequests,
      builder: (_) => const SavedRequestsView(),
    ),
  ];

  /// Exact legacy-name route builders, kept for the bare-name aliases.
  static final Map<String, WidgetBuilder> legacyRoutes =
      <String, WidgetBuilder>{
    for (final entry in legacyAliases.entries)
      entry.key: (_) =>
          pageFor(entry.key)!.builder(RouteSettings(name: entry.key)),
  };

  static AppPage? pageFor(String? name) {
    final canonical = legacyAliases[name] ?? name;
    for (final page in pages) {
      if (page.name == canonical) {
        return page;
      }
    }
    return null;
  }

  /// Builds a route for the root navigator from the central table.
  static Route<dynamic>? routeFor(RouteSettings settings) {
    final page = pageFor(settings.name);
    if (page == null) {
      return null;
    }
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page.builder(settings),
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
      if (_tabNavigatorKeys[id]?.currentState == navigator) {
        return id;
      }
    }
    return null;
  }

  /// Pops the route that owns [context].
  ///
  /// The river screens live inside the tab navigators, so this pops the tab
  /// stack, not the root one.
  static void pop(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  /// Pushes [name] on the navigator that owns [context].
  static Future<T?>? navigate<T>(
    BuildContext context,
    String name, {
    Object? arguments,
  }) {
    return Navigator.of(context).pushNamed<T>(name, arguments: arguments);
  }

  /// Pushes [name] in [tabId]'s navigator regardless of [context].
  ///
  /// Used by controllers that navigate after an async call, when the widget
  /// that started the call may already be gone.
  static Future<T?>? navigateOnTab<T>(
    int? tabId,
    String name, {
    Object? arguments,
  }) {
    final navigator =
        nestedKey(tabId)?.currentState ?? rootNavigatorKey.currentState;
    return navigator?.pushNamed<T>(name, arguments: arguments);
  }

  /// Replaces the route that owns [context] with [name].
  static Future<T?>? replace<T>(
    BuildContext context,
    String name, {
    Object? arguments,
  }) {
    return Navigator.of(context).pushReplacementNamed<T, dynamic>(
      name,
      arguments: arguments,
    );
  }

  /// Clears the whole stack that owns [context] and pushes [name] as its root.
  static Future<T?>? restart<T>(
    BuildContext context,
    String name, {
    Object? arguments,
  }) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      name,
      (route) => false,
      arguments: arguments,
    );
  }

  /// Clears the root stack and pushes [name] as its new root.
  ///
  /// Logout uses this: the auth screens live on the root navigator, while the
  /// tab navigators are torn down with the `MainTabView` route.
  static Future<T?>? restartRoot<T>(String name, {Object? arguments}) {
    return rootNavigatorKey.currentState?.pushNamedAndRemoveUntil<T>(
      name,
      (route) => false,
      arguments: arguments,
    );
  }
}
