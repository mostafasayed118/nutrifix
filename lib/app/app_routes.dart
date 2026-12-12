import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/ui/saved_requests_page.dart';
import 'package:nutrifix/forget_password/password_forget_page_one.dart';
import 'package:nutrifix/river_calories/features/views/home_view.dart'
    as river_home;
import 'package:nutrifix/river_calories/features/views/nutrition_view.dart';
import 'package:nutrifix/river_calories/features/views/saved_requests_view.dart';
import 'package:nutrifix/river_meal/features/models/meal_plan_model.dart';
import 'package:nutrifix/river_meal/features/viewmodels/meal_plan_viewmodel.dart';
import 'package:nutrifix/river_meal/features/views/home_page_meal.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_form.dart';
import 'package:nutrifix/river_meal/features/views/meal_plan_result.dart';
import 'package:nutrifix/river_workout/features/models/workout_plan_model.dart';
import 'package:nutrifix/river_workout/features/viewmodels/workout_plan_viewmodel.dart';
import 'package:nutrifix/river_workout/features/views/home_page_workout.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_form.dart';
import 'package:nutrifix/river_workout/features/views/workout_plan_result.dart';
import 'package:nutrifix/view/bmi/home_page_bmi.dart';
import 'package:nutrifix/view/bmi/result_page.dart';
import 'package:nutrifix/view/calorie_estimation/camera_nav.dart';
import 'package:nutrifix/view/home/activity_tracker_view.dart';
import 'package:nutrifix/view/home/finished_workout_view.dart';
import 'package:nutrifix/view/home/home_view.dart' as dashboard_home;
import 'package:nutrifix/view/home/notification_view.dart';
import 'package:nutrifix/view/login_and_register/complete_profile_view.dart';
import 'package:nutrifix/view/login_and_register/login_view.dart';
import 'package:nutrifix/view/login_and_register/register_view.dart';
import 'package:nutrifix/view/login_and_register/verify_email_view.dart';
import 'package:nutrifix/view/login_and_register/welcome_view.dart';
import 'package:nutrifix/view/login_and_register/what_your_goal_view.dart';
import 'package:nutrifix/view/main_tab/main_tab_view.dart';
import 'package:nutrifix/view/main_tab/select_view.dart';
import 'package:nutrifix/view/meal_planner/meal_planner_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_view.dart';
import 'package:nutrifix/view/on_boarding/create_account.dart';
import 'package:nutrifix/view/on_boarding/on_boarding_view.dart';
import 'package:nutrifix/view/on_boarding/splash_view.dart';
import 'package:nutrifix/view/on_boarding/started_view.dart';
import 'package:nutrifix/view/photo_progress/comparison_view.dart';
import 'package:nutrifix/view/photo_progress/photo_progress_view.dart';
import 'package:nutrifix/view/profile/achievements_view.dart';
import 'package:nutrifix/view/profile/privacy_policy_view.dart';
import 'package:nutrifix/view/profile/profile_view.dart';
import 'package:nutrifix/view/reminder/home_page_reminder.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_page.dart';
import 'package:nutrifix/view/reminder/success_screen/success_screen.dart';
import 'package:nutrifix/view/sleep_tracker/learn_more.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_schedule_view.dart';
import 'package:nutrifix/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:nutrifix/view/water_tracker/water_tracker_view.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/workout_schedule_view.dart';
import 'package:nutrifix/view/workout_tracker/workout_tracker_view.dart';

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
  static const String workoutSchedule = '/workoutSchedule';
  static const String mealSchedule = '/mealSchedule';
  static const String sleepSchedule = '/sleepSchedule';
  static const String learnMoreSleep = '/learnMoreSleep';
  static const String comparison = '/comparison';
  static const String achievements = '/achievements';
  static const String privacyPolicy = '/privacyPolicy';
  static const String homePageBmi = '/homePageBmi';
  static const String bmiResult = '/bmiResult';
  static const String waterTracker = '/waterTracker';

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
    AppPage(name: whatYourGoal, builder: (_) => const WhatYourGoalView()),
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
    AppPage(name: workoutSchedule, builder: (_) => const WorkoutScheduleView()),
    AppPage(name: mealSchedule, builder: (_) => const MealScheduleView()),
    AppPage(name: sleepSchedule, builder: (_) => const SleepScheduleView()),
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
    AppPage(name: mealHomePage, builder: (_) => const MealHomePage()),
    AppPage(name: mealPlanForm, builder: (_) => const MealPlanForm()),
    AppPage(name: mealPlanResult, builder: (_) => const MealPlanResult()),
    AppPage(
      name: mealSavedRequests,
      builder: (_) => SavedRequestsPage<MealPlan>(
        controllerOf: (ref) => ref.read(mealPlanProvider.notifier),
        emptyMessage: (l10n) => l10n.aiNoSavedMealPlans,
        fieldsOf: (plan) => (
          title: plan.title,
          subtitle: plan.subtitle,
          description: plan.description,
        ),
      ),
    ),
    AppPage(name: workoutHomePage, builder: (_) => const HomePageWorkout()),
    AppPage(name: workoutPlanForm, builder: (_) => const WorkoutPlanForm()),
    AppPage(name: workoutPlanResult, builder: (_) => const WorkoutPlanResult()),
    AppPage(
      name: workoutSavedRequests,
      builder: (_) => SavedRequestsPage<WorkoutPlan>(
        controllerOf: (ref) => ref.read(workoutPlanProvider.notifier),
        emptyMessage: (l10n) => l10n.aiNoSavedWorkoutPlans,
        fieldsOf: (plan) => (
          title: plan.title,
          subtitle: plan.subtitle,
          description: plan.description,
        ),
      ),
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

  /// Builds a route for a tab navigator from the central table.
  ///
  /// The nested navigator's initial route ([Navigator.defaultRouteName])
  /// yields the tab root. Any other name resolves through [routeFor], so an
  /// unknown name returns null exactly like the root navigator instead of
  /// silently stacking a duplicate tab root.
  static Route<dynamic>? routeForTab(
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
    return routeFor(settings);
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
  ///
  /// The central table builds `MaterialPageRoute<dynamic>` routes, so the
  /// push itself goes through the untyped API and only the popped result is
  /// cast to [T]. Pushing with a concrete [T] makes the navigator reject
  /// the dynamic route instead of showing the screen.
  static Future<T?>? navigate<T>(
    BuildContext context,
    String name, {
    Object? arguments,
  }) async {
    final result =
        await Navigator.of(context).pushNamed(name, arguments: arguments);
    return result as T?;
  }

  /// Pushes the SelectView hub on the navigator that owns [context].
  ///
  /// SelectView is reached from a "more options" button on many screens; this
  /// keeps those pushes on the central table instead of rebuilding the route.
  static Future<T?>? navigateToSelectView<T>(BuildContext context) =>
      navigate<T>(context, selectView);

  /// Pushes [name] in [tabId]'s navigator regardless of [context].
  ///
  /// Used by controllers that navigate after an async call, when the widget
  /// that started the call may already be gone.
  static Future<T?>? navigateOnTab<T>(
    int? tabId,
    String name, {
    Object? arguments,
  }) async {
    final navigator =
        nestedKey(tabId)?.currentState ?? rootNavigatorKey.currentState;
    final result = await navigator?.pushNamed(name, arguments: arguments);
    return result as T?;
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
