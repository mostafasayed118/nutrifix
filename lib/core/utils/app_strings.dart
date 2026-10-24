import 'package:fitness_workout_app_1/l10n/app_localizations.dart';

/// Locale-aware facade over the ARB files.
///
/// Localized members resolve through the [AppLocalizations] attached with
/// [attach]. The English literals in [_fallbackEn] keep them working before
/// the localizations are attached and inside unit tests.
class AppStrings {
  AppStrings._();

  static AppLocalizations? _l10n;

  /// Attaches the localizations used by every localized member.
  static void attach(AppLocalizations l10n) => _l10n = l10n;

  /// Names of every localized member.
  static Set<String> get keys => _fallbackEn.keys.toSet();

  /// English literals, mirrored from `lib/l10n/app_en.arb`.
  static const Map<String, String> _fallbackEn = {
    'welcomeIn': 'Welcome In',
    'getStarted': 'Get Started',
    'onboardingTitleOne': 'Track Your Goal',
    'onboardingTitleTwo': 'Get Burn',
    'onboardingTitleThree': 'Eat Well',
    'onboardingTitleFour': 'Drink Water',
    'onboardingSubTitleOne':
        'Don\'t worry if you have trouble determining your goals, We can help you determine your goals and track your goals',
    'onboardingSubTitleTwo':
        'Let’s keep burning, to achieve yours goals, it hurts only temporarily, if you give up now you will be in pain forever',
    'onboardingSubTitleThree':
        'Let\'s start a healthy lifestyle with us, we can determine your diet every day. healthy eating is fun',
    'onboardingSubTitleFour':
        'Water is essential for good health, Drinking water can help improve your mood and energy levels',
    'heyThere': 'Hey there,',
    'forgotPassword': 'Forgot Your Password?',
    'dontHaveAccount': 'Don\'t have an account yet? ',
    'createAnAccount': 'Create an account',
    'alreadyHaveAccount': 'Already have an account? ',
    'completeProfileTitle': 'Let\'s Complete Your Profile',
    'completeProfileSubTitle': 'It will help us to know more about you!',
    'whatYourGoalTitleOne': 'Improve Shape',
    'whatYourGoalTitleTwo': 'Lean & Tone',
    'whatYourGoalTitleThree': 'Lose a Fat',
    'whatYourGoalSubTitleOne':
        'I have a low amount of body fat \n and need or want to build more \n muscle',
    'whatYourGoalSubTitleTwo':
        'I\'m Skinny fat. I look thin but have \n no shape. I want to add learn\n muscle in the right way',
    'whatYourGoalSubTitleThree':
        'I have over 20 lbs to lose. I want to \n drop all this fat and gain muscle\n mass',
    'whatYourGoal': 'What is Your Goal ?',
    'whatYourGoalSub': 'It will help us to choose a best \n program for you ',
    'titleWelcome': 'We Are Creating A Perfect Plan For You',
    'subWelcome': 'this will take a few seconds,please, don’t close the app. ',
    'bmi': 'BMI (Body Mass Index)',
    'todayTarget': 'Today Target',
    'waterIntake': 'Water Intake',
    'activityStatus': 'Activity Status',
    'heartRate': 'Heart Rate',
    'realTimeUpdates': 'Real Time Updates',
    'steps': 'Steps',
    'exercise': 'Exercise',
    'sleep': 'Sleep',
    'water': 'Water',
    'addWaterIntake': 'Add Water Intake',
    'calories': 'Calories',
    'workoutProgress': 'Workout Progress',
    'latestWorkout': 'Latest Workout',
    'notification': 'Notification',
    'activityTracker': 'Activity Tracker',
    'footSteps': 'Foot Steps',
    'activityProgress': 'Activity  Progress',
    'dailyWorkout': 'Daily Workout Schedule',
    'upcomingWorkout': 'Upcoming Workout',
    'whatDoYouWant': 'What Do You Want to Train',
    'workoutSchedule': 'Workout Schedule',
    'calorie': 'Calorie',
    'totalCalories': 'Total Calories',
    'details': 'Details',
    'scan': 'Scan',
    'conclusion': 'Conclusion',
    'learnMoreTitle': 'Understanding Your Ideal Sleep Hours',
    'learnMoreSubTitle':
        'In our fast-paced world, quality sleep is crucial for overall health. While the recommended sleep duration is 7-9 hours for adults, finding your ideal sleep hours depends on factors like age, lifestyle, and genetics.',
    'learnMoreKeyPointsOne': '1-Sleep Cycles:',
    'learnMoreKeyPointsOneSub':
        'Sleep occurs in cycles of non-REM and REM stages,\n repeating every 90 minutes throughout the night.',
    'learnMoreKeyPointsTwo': '2-Factors Affecting Sleep Hours:',
    'learnMoreKeyPointsTwoSub':
        'Age, chronotype, lifestyle, health conditions, and genetics influence individual sleep needs.',
    'learnMoreKeyPointsThree': '3-Tips for Finding Your Ideal Sleep Hours:',
    'learnMoreKeyPointsThreeSub':
        'Keep a sleep diary, experiment with bedtime adjustments, listen to your body, and create a sleep-friendly environment.',
    'learnMoreConclusion':
        'Understanding your unique sleep patterns and needs is essential. By prioritizing quality sleep and adopting healthy sleep habits, you can optimize your rest and overall well-being.',
    'calculate': 'Calculate',
    'height': 'Height',
    'weight': 'Weight',
    'age': 'Age',
    'titleBmi': 'BMI Calculator',
    'addReminder': 'Add Reminder',
    'addReminderHint': 'Enter Reminder',
    'addReminderLabel': 'Add Reminder',
    'worryLess': 'Worry less. \nLive healthier.',
    'welcomeToDailyDose': 'Welcome to Daily Dose.',
    'noMedicine': 'No Medicine',
    'addNew': 'Add New',
    'ok': 'OK',
    'cancel': 'Cancel',
    'deleteThisReminder': 'Delete This Reminder?',
    'bottle': 'Bottle',
    'pills': 'Pill',
    'syringe': 'Syringe',
    'tablet': 'Tablet',
    'searchHint': '',
    'searchLabel': 'Search',
    'oopsMessage': 'Oops! Something went wrong. Please try again.',
    'successMessage': 'Successfully Registered',
    'errorMessage': 'something went wrong',
    'weekPasswordMessage': 'The password provided is too weak.',
    'emailAlreadyInUseMessage': 'The account already exists for that email.',
    'invalidEmailMessage': 'The email address is badly formatted.',
    'vallationMessage': 'Please fill all fields',
    'successLogin': 'Successfully Logged In',
    'successLogout': 'Successfully Logged Out',
    'logOut': 'Log Out',
    'logoutMessage': 'Are you sure you want to logout?',
    'userNotFound': 'No user found for that email.',
    'wrongPassword': 'Wrong password provided for that user.',
    'nutrifix': 'NutriFix',
    'skip': 'Skip',
    'welcomeBack': 'Welcome Back',
    'welcome': 'Welcome',
    'congratulations': 'Congratulations, You Have Finished Your Workout',
    'quotation':
        'Exercises is king and nutrition is queen. Combine the two and you will have a kingdom',
    'createAccount': 'Create Account',
    'register': 'Register',
    'login': 'Login',
    'goToHome': 'Go To Home',
    'next': 'Next Step',
    'confirm': 'Confirm',
    'viewMore': 'View More',
    'viewLess': 'View Less',
    'check': 'Check',
    'done': 'Done',
    'home': 'Home',
    'workoutTracker': 'Workout Tracker',
    'progressTracker': 'Progress Tracker',
    'mealPlanner': 'Meal Planner',
    'sleepTracker': 'Sleep Tracker',
    'backToHome': 'Back To Home',
    'back': 'Back',
    'start': 'Start',
    'startWorkout': 'Start Workout',
    'startWorkoutHint': 'Start Workout',
    'view': 'View',
    'addFood': 'Add Food',
    'select': 'Select',
    'markAsDone': 'Mark As Done',
    'idealSleep': 'Ideal Sleep Hours',
    'reminder': 'Reminder',
    'delete': 'Delete',
    'caloriesEstimation': 'Calories Estimation',
    'firstNameHint': 'First Name',
    'lastNameHint': 'Last Name',
    'phoneHint': 'Phone Number',
    'emailHint': 'Email',
    'fulNameHint': 'Full Name',
    'countryhint': 'Enter Country',
    'passwordHint': 'Password',
    'confirmPasswordHint': 'Confirm Password',
    'addMlHint': 'Add ML..',
    'chooseGenderHint': 'Choose gender',
    'dateOfBirthHint': 'Date of Birth',
    'weightHint': 'Your Weight',
    'kg': 'KG',
    'heightHint': 'Your Height',
    'cm': 'CM',
    'male': 'Male',
    'female': 'Female',
    'other': 'Other',
    'monthly': 'Monthly',
    'weekly': 'Weekly',
    'daily': 'Daily',
    'sunday': 'Sun',
    'monday': 'Mon',
    'tuesday': 'Tue',
    'wednesday': 'Wed',
    'thursday': 'Thu',
    'friday': 'Fri',
    'saturday': 'Sat',
    'mondayComplete': 'Monday',
    'tuesdayComplete': 'Tuesday',
    'wednesdayComplete': 'Wednesday',
    'thursdayComplete': 'Thursday',
    'fridayComplete': 'Friday',
    'saturdayComplete': 'Saturday',
    'sundayComplete': 'Sunday',
    'bedtime': 'Bedtime',
    'sleepAlarm': 'Alarm',
    'workoutFullbody': 'Fullbody Workout',
    'workoutUpperbody': 'Upperbody Workout',
    // AI meal plan
    'aiMealGeneratedTitle': 'Generated Meal Plan',
    'aiMealGeneratedSubtitle': 'Based on your input',
    'aiMealGenerateFailed': 'Failed to generate meal plan',
    'aiMealSavedSuccess': 'Meal plan saved successfully!',
    'aiMealDeletedSuccess': 'Meal plan deleted successfully!',
    // AI workout plan
    'aiWorkoutGeneratedTitle': 'Generated Workout Plan',
    'aiWorkoutGeneratedSubtitle': 'Based on your input',
    'aiWorkoutGenerateFailed': 'Failed to generate workout plan',
    'aiWorkoutSavedSuccess': 'Workout plan saved successfully!',
    'aiWorkoutDeletedSuccess': 'Workout plan deleted successfully!',
    // AI calorie scanner
    'aiNutritionInformationTitle': 'Nutrition Information',
    'aiCaloriesNutritionValues': 'Nutrition Values',
    'aiCaloriesNoImageSelected': 'No image selected',
    'aiCaloriesAnalysisFailed':
        'Could not analyze the image. Please try again.',
    'aiCaloriesRequestSaved': 'Request saved successfully',
    'aiCaloriesRequestDeleted': 'Request deleted successfully',
    // Shared labels
    'commonError': 'Error',
    'commonSuccess': 'Success',
    'commonLoading': 'Loading',
    'commonGuest': 'Guest',
    'commonToday': 'Today',
    'commonTomorrow': 'Tomorrow',
    'commonYesterday': 'Yesterday',
    'noAlarm': 'No alarm',
    // Registration
    'registerProcessingInfo': 'We are processing your information...',
    'registerErrorTitle': 'Oh Snap!',
    'registerCouldNotCreate': 'Could not create account. Try again.',
    'profileCouldNotSave': 'Could not save your profile. Please try again.',
    // Validation
    'validationFieldRequired': '{field} is required',
    'validationInvalidEmailAddress': 'Invalid Email Address',
    'validationEmailRequired': 'Email is required',
    'validationPasswordRequired': 'Password is required',
    'validationPasswordMinLength': 'Password must be at least 6 characters',
    'validationPasswordUppercase':
        'Password must contain at least one uppercase letter',
    'validationPasswordLowercase':
        'Password must contain at least one lowercase letter',
    'validationPasswordNumber': 'Password must contain at least one number',
    'validationPasswordSpecial':
        'Password must contain at least one special character',
    'validationPasswordMismatch': 'Password does not match',
    'validationPhoneRequired': 'Phone number is required',
    'validationPhoneMinLength': 'Phone number must be at least 11 characters',
    'validationPhoneMaxLength': 'Phone number must be at most 11 characters',
    'validationNameRequired': 'Name is required',
    'validationNameMinLength': 'Name must be at least 3 characters',
    'validationAgeRequired': 'Age is required',
    'validationAgeNumber': 'Age must be a number',
    'validationAgeMin': 'Age must be at least 16 years',
    'validationHeightRequired': 'Height is required',
    'validationHeightNumber': 'Height must be a number',
    'validationHeightMin': 'Height must be at least 50 cm',
    'validationHeightMax': 'Height must be at most 250 cm',
    'validationWeightRequired': 'Weight is required',
    'validationWeightNumber': 'Weight must be a number',
    'validationDoseRequired': 'Dose is required',
    'validationDoseNumber': 'Dose must be a number',
    'validationDoseMin': 'Dose must be at least 1',
    'validationDoseMax': 'Dose must be at most 10',
    'validationDateRequired': 'Date is required',
    'validationDateNumber': 'Date must be a number',
    'validationCountryRequired': 'Country is required',
    'validationCountryMinLength': 'Country must be at least 3 characters',
    // Settings
    'darkMode': 'Dark Mode',
  };

  static String get welcomeIn => _l10n?.welcomeIn ?? _fallbackEn['welcomeIn']!;
  static String get getStarted =>
      _l10n?.getStarted ?? _fallbackEn['getStarted']!;
  static String get onboardingTitleOne =>
      _l10n?.onboardingTitleOne ?? _fallbackEn['onboardingTitleOne']!;
  static String get onboardingTitleTwo =>
      _l10n?.onboardingTitleTwo ?? _fallbackEn['onboardingTitleTwo']!;
  static String get onboardingTitleThree =>
      _l10n?.onboardingTitleThree ?? _fallbackEn['onboardingTitleThree']!;
  static String get onboardingTitleFour =>
      _l10n?.onboardingTitleFour ?? _fallbackEn['onboardingTitleFour']!;
  static String get onboardingSubTitleOne =>
      _l10n?.onboardingSubTitleOne ?? _fallbackEn['onboardingSubTitleOne']!;
  static String get onboardingSubTitleTwo =>
      _l10n?.onboardingSubTitleTwo ?? _fallbackEn['onboardingSubTitleTwo']!;
  static String get onboardingSubTitleThree =>
      _l10n?.onboardingSubTitleThree ?? _fallbackEn['onboardingSubTitleThree']!;
  static String get onboardingSubTitleFour =>
      _l10n?.onboardingSubTitleFour ?? _fallbackEn['onboardingSubTitleFour']!;
  static String get heyThere => _l10n?.heyThere ?? _fallbackEn['heyThere']!;
  static String get forgotPassword =>
      _l10n?.forgotPassword ?? _fallbackEn['forgotPassword']!;
  static String get dontHaveAccount =>
      _l10n?.dontHaveAccount ?? _fallbackEn['dontHaveAccount']!;
  static String get createAnAccount =>
      _l10n?.createAnAccount ?? _fallbackEn['createAnAccount']!;
  static String get alreadyHaveAccount =>
      _l10n?.alreadyHaveAccount ?? _fallbackEn['alreadyHaveAccount']!;
  static String get completeProfileTitle =>
      _l10n?.completeProfileTitle ?? _fallbackEn['completeProfileTitle']!;
  static String get completeProfileSubTitle =>
      _l10n?.completeProfileSubTitle ?? _fallbackEn['completeProfileSubTitle']!;
  static String get whatYourGoalTitleOne =>
      _l10n?.whatYourGoalTitleOne ?? _fallbackEn['whatYourGoalTitleOne']!;
  static String get whatYourGoalTitleTwo =>
      _l10n?.whatYourGoalTitleTwo ?? _fallbackEn['whatYourGoalTitleTwo']!;
  static String get whatYourGoalTitleThree =>
      _l10n?.whatYourGoalTitleThree ?? _fallbackEn['whatYourGoalTitleThree']!;
  static String get whatYourGoalSubTitleOne =>
      _l10n?.whatYourGoalSubTitleOne ?? _fallbackEn['whatYourGoalSubTitleOne']!;
  static String get whatYourGoalSubTitleTwo =>
      _l10n?.whatYourGoalSubTitleTwo ?? _fallbackEn['whatYourGoalSubTitleTwo']!;
  static String get whatYourGoalSubTitleThree =>
      _l10n?.whatYourGoalSubTitleThree ??
      _fallbackEn['whatYourGoalSubTitleThree']!;
  static String get whatYourGoal =>
      _l10n?.whatYourGoal ?? _fallbackEn['whatYourGoal']!;
  static String get whatYourGoalSub =>
      _l10n?.whatYourGoalSub ?? _fallbackEn['whatYourGoalSub']!;
  static String get titleWelcome =>
      _l10n?.titleWelcome ?? _fallbackEn['titleWelcome']!;
  static String get subWelcome =>
      _l10n?.subWelcome ?? _fallbackEn['subWelcome']!;
  static String get bmi => _l10n?.bmi ?? _fallbackEn['bmi']!;
  static String get todayTarget =>
      _l10n?.todayTarget ?? _fallbackEn['todayTarget']!;
  static String get waterIntake =>
      _l10n?.waterIntake ?? _fallbackEn['waterIntake']!;
  static String get activityStatus =>
      _l10n?.activityStatus ?? _fallbackEn['activityStatus']!;
  static String get heartRate => _l10n?.heartRate ?? _fallbackEn['heartRate']!;
  static String get realTimeUpdates =>
      _l10n?.realTimeUpdates ?? _fallbackEn['realTimeUpdates']!;
  static String get steps => _l10n?.steps ?? _fallbackEn['steps']!;
  static String get exercise => _l10n?.exercise ?? _fallbackEn['exercise']!;
  static String get sleep => _l10n?.sleep ?? _fallbackEn['sleep']!;
  static String get water => _l10n?.water ?? _fallbackEn['water']!;
  static String get addWaterIntake =>
      _l10n?.addWaterIntake ?? _fallbackEn['addWaterIntake']!;
  static String get calories => _l10n?.calories ?? _fallbackEn['calories']!;
  static String get workoutProgress =>
      _l10n?.workoutProgress ?? _fallbackEn['workoutProgress']!;
  static String get latestWorkout =>
      _l10n?.latestWorkout ?? _fallbackEn['latestWorkout']!;
  static String get notification =>
      _l10n?.notification ?? _fallbackEn['notification']!;
  static String get activityTracker =>
      _l10n?.activityTracker ?? _fallbackEn['activityTracker']!;
  static String get footSteps => _l10n?.footSteps ?? _fallbackEn['footSteps']!;
  static String get activityProgress =>
      _l10n?.activityProgress ?? _fallbackEn['activityProgress']!;
  static String get dailyWorkout =>
      _l10n?.dailyWorkout ?? _fallbackEn['dailyWorkout']!;
  static String get upcomingWorkout =>
      _l10n?.upcomingWorkout ?? _fallbackEn['upcomingWorkout']!;
  static String get whatDoYouWant =>
      _l10n?.whatDoYouWant ?? _fallbackEn['whatDoYouWant']!;
  static String get workoutSchedule =>
      _l10n?.workoutSchedule ?? _fallbackEn['workoutSchedule']!;
  static String get calorie => _l10n?.calorie ?? _fallbackEn['calorie']!;
  static String get totalCalories =>
      _l10n?.totalCalories ?? _fallbackEn['totalCalories']!;
  static String get details => _l10n?.details ?? _fallbackEn['details']!;
  static String get scan => _l10n?.scan ?? _fallbackEn['scan']!;
  static String get conclusion =>
      _l10n?.conclusion ?? _fallbackEn['conclusion']!;
  static String get learnMoreTitle =>
      _l10n?.learnMoreTitle ?? _fallbackEn['learnMoreTitle']!;
  static String get learnMoreSubTitle =>
      _l10n?.learnMoreSubTitle ?? _fallbackEn['learnMoreSubTitle']!;
  static String get learnMoreKeyPointsOne =>
      _l10n?.learnMoreKeyPointsOne ?? _fallbackEn['learnMoreKeyPointsOne']!;
  static String get learnMoreKeyPointsOneSub =>
      _l10n?.learnMoreKeyPointsOneSub ??
      _fallbackEn['learnMoreKeyPointsOneSub']!;
  static String get learnMoreKeyPointsTwo =>
      _l10n?.learnMoreKeyPointsTwo ?? _fallbackEn['learnMoreKeyPointsTwo']!;
  static String get learnMoreKeyPointsTwoSub =>
      _l10n?.learnMoreKeyPointsTwoSub ??
      _fallbackEn['learnMoreKeyPointsTwoSub']!;
  static String get learnMoreKeyPointsThree =>
      _l10n?.learnMoreKeyPointsThree ?? _fallbackEn['learnMoreKeyPointsThree']!;
  static String get learnMoreKeyPointsThreeSub =>
      _l10n?.learnMoreKeyPointsThreeSub ??
      _fallbackEn['learnMoreKeyPointsThreeSub']!;
  static String get learnMoreConclusion =>
      _l10n?.learnMoreConclusion ?? _fallbackEn['learnMoreConclusion']!;
  static String get calculate => _l10n?.calculate ?? _fallbackEn['calculate']!;
  static String get height => _l10n?.height ?? _fallbackEn['height']!;
  static String get weight => _l10n?.weight ?? _fallbackEn['weight']!;
  static String get age => _l10n?.age ?? _fallbackEn['age']!;
  static String get titleBmi => _l10n?.titleBmi ?? _fallbackEn['titleBmi']!;
  static String get addReminder =>
      _l10n?.addReminder ?? _fallbackEn['addReminder']!;
  static String get addReminderHint =>
      _l10n?.addReminderHint ?? _fallbackEn['addReminderHint']!;
  static String get addReminderLabel =>
      _l10n?.addReminderLabel ?? _fallbackEn['addReminderLabel']!;
  static String get worryLess => _l10n?.worryLess ?? _fallbackEn['worryLess']!;
  static String get welcomeToDailyDose =>
      _l10n?.welcomeToDailyDose ?? _fallbackEn['welcomeToDailyDose']!;
  static String get noMedicine =>
      _l10n?.noMedicine ?? _fallbackEn['noMedicine']!;
  static String get addNew => _l10n?.addNew ?? _fallbackEn['addNew']!;
  static String get ok => _l10n?.ok ?? _fallbackEn['ok']!;
  static String get cancel => _l10n?.cancel ?? _fallbackEn['cancel']!;
  static String get deleteThisReminder =>
      _l10n?.deleteThisReminder ?? _fallbackEn['deleteThisReminder']!;
  static String get bottle => _l10n?.bottle ?? _fallbackEn['bottle']!;
  static String get pills => _l10n?.pills ?? _fallbackEn['pills']!;
  static String get syringe => _l10n?.syringe ?? _fallbackEn['syringe']!;
  static String get tablet => _l10n?.tablet ?? _fallbackEn['tablet']!;
  static String get searchHint =>
      _l10n?.searchHint ?? _fallbackEn['searchHint']!;
  static String get searchLabel =>
      _l10n?.searchLabel ?? _fallbackEn['searchLabel']!;
  static String get oopsMessage =>
      _l10n?.oopsMessage ?? _fallbackEn['oopsMessage']!;
  static String get successMessage =>
      _l10n?.successMessage ?? _fallbackEn['successMessage']!;
  static String get errorMessage =>
      _l10n?.errorMessage ?? _fallbackEn['errorMessage']!;
  static String get weekPasswordMessage =>
      _l10n?.weekPasswordMessage ?? _fallbackEn['weekPasswordMessage']!;
  static String get emailAlreadyInUseMessage =>
      _l10n?.emailAlreadyInUseMessage ??
      _fallbackEn['emailAlreadyInUseMessage']!;
  static String get invalidEmailMessage =>
      _l10n?.invalidEmailMessage ?? _fallbackEn['invalidEmailMessage']!;
  static String get vallationMessage =>
      _l10n?.vallationMessage ?? _fallbackEn['vallationMessage']!;
  static String get successLogin =>
      _l10n?.successLogin ?? _fallbackEn['successLogin']!;
  static String get successLogout =>
      _l10n?.successLogout ?? _fallbackEn['successLogout']!;
  static String get logOut => _l10n?.logOut ?? _fallbackEn['logOut']!;
  static String get logoutMessage =>
      _l10n?.logoutMessage ?? _fallbackEn['logoutMessage']!;
  static String get userNotFound =>
      _l10n?.userNotFound ?? _fallbackEn['userNotFound']!;
  static String get wrongPassword =>
      _l10n?.wrongPassword ?? _fallbackEn['wrongPassword']!;
  static String get nutrifix => _l10n?.nutrifix ?? _fallbackEn['nutrifix']!;
  static String get skip => _l10n?.skip ?? _fallbackEn['skip']!;
  static String get welcomeBack =>
      _l10n?.welcomeBack ?? _fallbackEn['welcomeBack']!;
  static String get welcome => _l10n?.welcome ?? _fallbackEn['welcome']!;
  static String get congratulations =>
      _l10n?.congratulations ?? _fallbackEn['congratulations']!;
  static String get quotation => _l10n?.quotation ?? _fallbackEn['quotation']!;
  static String get createAccount =>
      _l10n?.createAccount ?? _fallbackEn['createAccount']!;
  static String get register => _l10n?.register ?? _fallbackEn['register']!;
  static String get login => _l10n?.login ?? _fallbackEn['login']!;
  static String get goToHome => _l10n?.goToHome ?? _fallbackEn['goToHome']!;
  static String get next => _l10n?.next ?? _fallbackEn['next']!;
  static String get confirm => _l10n?.confirm ?? _fallbackEn['confirm']!;
  static String get viewMore => _l10n?.viewMore ?? _fallbackEn['viewMore']!;
  static String get viewLess => _l10n?.viewLess ?? _fallbackEn['viewLess']!;
  static String get check => _l10n?.check ?? _fallbackEn['check']!;
  static String get done => _l10n?.done ?? _fallbackEn['done']!;
  static String get home => _l10n?.home ?? _fallbackEn['home']!;
  static String get workoutTracker =>
      _l10n?.workoutTracker ?? _fallbackEn['workoutTracker']!;
  static String get progressTracker =>
      _l10n?.progressTracker ?? _fallbackEn['progressTracker']!;
  static String get mealPlanner =>
      _l10n?.mealPlanner ?? _fallbackEn['mealPlanner']!;
  static String get sleepTracker =>
      _l10n?.sleepTracker ?? _fallbackEn['sleepTracker']!;
  static String get backToHome =>
      _l10n?.backToHome ?? _fallbackEn['backToHome']!;
  static String get back => _l10n?.back ?? _fallbackEn['back']!;
  static String get start => _l10n?.start ?? _fallbackEn['start']!;
  static String get startWorkout =>
      _l10n?.startWorkout ?? _fallbackEn['startWorkout']!;
  static String get startWorkoutHint =>
      _l10n?.startWorkoutHint ?? _fallbackEn['startWorkoutHint']!;
  static String get view => _l10n?.view ?? _fallbackEn['view']!;
  static String get addFood => _l10n?.addFood ?? _fallbackEn['addFood']!;
  static String get select => _l10n?.select ?? _fallbackEn['select']!;
  static String get markAsDone =>
      _l10n?.markAsDone ?? _fallbackEn['markAsDone']!;
  static String get idealSleep =>
      _l10n?.idealSleep ?? _fallbackEn['idealSleep']!;
  static String get reminder => _l10n?.reminder ?? _fallbackEn['reminder']!;
  static String get delete => _l10n?.delete ?? _fallbackEn['delete']!;
  static String get caloriesEstimation =>
      _l10n?.caloriesEstimation ?? _fallbackEn['caloriesEstimation']!;
  static String get firstNameHint =>
      _l10n?.firstNameHint ?? _fallbackEn['firstNameHint']!;
  static String get lastNameHint =>
      _l10n?.lastNameHint ?? _fallbackEn['lastNameHint']!;
  static String get phoneHint => _l10n?.phoneHint ?? _fallbackEn['phoneHint']!;
  static String get emailHint => _l10n?.emailHint ?? _fallbackEn['emailHint']!;
  static String get fulNameHint =>
      _l10n?.fulNameHint ?? _fallbackEn['fulNameHint']!;
  static String get countryhint =>
      _l10n?.countryhint ?? _fallbackEn['countryhint']!;
  static String get passwordHint =>
      _l10n?.passwordHint ?? _fallbackEn['passwordHint']!;
  static String get confirmPasswordHint =>
      _l10n?.confirmPasswordHint ?? _fallbackEn['confirmPasswordHint']!;
  static String get addMlHint => _l10n?.addMlHint ?? _fallbackEn['addMlHint']!;
  static String get chooseGenderHint =>
      _l10n?.chooseGenderHint ?? _fallbackEn['chooseGenderHint']!;
  static String get dateOfBirthHint =>
      _l10n?.dateOfBirthHint ?? _fallbackEn['dateOfBirthHint']!;
  static String get weightHint =>
      _l10n?.weightHint ?? _fallbackEn['weightHint']!;
  static String get kg => _l10n?.kg ?? _fallbackEn['kg']!;
  static String get heightHint =>
      _l10n?.heightHint ?? _fallbackEn['heightHint']!;
  static String get cm => _l10n?.cm ?? _fallbackEn['cm']!;
  static String get male => _l10n?.male ?? _fallbackEn['male']!;
  static String get female => _l10n?.female ?? _fallbackEn['female']!;
  static String get other => _l10n?.other ?? _fallbackEn['other']!;
  static String get monthly => _l10n?.monthly ?? _fallbackEn['monthly']!;
  static String get weekly => _l10n?.weekly ?? _fallbackEn['weekly']!;
  static String get daily => _l10n?.daily ?? _fallbackEn['daily']!;
  static String get sunday => _l10n?.sunday ?? _fallbackEn['sunday']!;
  static String get monday => _l10n?.monday ?? _fallbackEn['monday']!;
  static String get tuesday => _l10n?.tuesday ?? _fallbackEn['tuesday']!;
  static String get wednesday => _l10n?.wednesday ?? _fallbackEn['wednesday']!;
  static String get thursday => _l10n?.thursday ?? _fallbackEn['thursday']!;
  static String get friday => _l10n?.friday ?? _fallbackEn['friday']!;
  static String get saturday => _l10n?.saturday ?? _fallbackEn['saturday']!;
  static String get mondayComplete =>
      _l10n?.mondayComplete ?? _fallbackEn['mondayComplete']!;
  static String get tuesdayComplete =>
      _l10n?.tuesdayComplete ?? _fallbackEn['tuesdayComplete']!;
  static String get wednesdayComplete =>
      _l10n?.wednesdayComplete ?? _fallbackEn['wednesdayComplete']!;
  static String get thursdayComplete =>
      _l10n?.thursdayComplete ?? _fallbackEn['thursdayComplete']!;
  static String get fridayComplete =>
      _l10n?.fridayComplete ?? _fallbackEn['fridayComplete']!;
  static String get saturdayComplete =>
      _l10n?.saturdayComplete ?? _fallbackEn['saturdayComplete']!;
  static String get sundayComplete =>
      _l10n?.sundayComplete ?? _fallbackEn['sundayComplete']!;
  static String get bedtime => _l10n?.bedtime ?? _fallbackEn['bedtime']!;
  static String get sleepAlarm =>
      _l10n?.sleepAlarm ?? _fallbackEn['sleepAlarm']!;
  static String get workoutFullbody =>
      _l10n?.workoutFullbody ?? _fallbackEn['workoutFullbody']!;
  static String get workoutUpperbody =>
      _l10n?.workoutUpperbody ?? _fallbackEn['workoutUpperbody']!;

  // AI meal plan
  static String get aiMealGeneratedTitle =>
      _l10n?.aiMealGeneratedTitle ?? _fallbackEn['aiMealGeneratedTitle']!;
  static String get aiMealGeneratedSubtitle =>
      _l10n?.aiMealGeneratedSubtitle ?? _fallbackEn['aiMealGeneratedSubtitle']!;
  static String get aiMealGenerateFailed =>
      _l10n?.aiMealGenerateFailed ?? _fallbackEn['aiMealGenerateFailed']!;
  static String get aiMealSavedSuccess =>
      _l10n?.aiMealSavedSuccess ?? _fallbackEn['aiMealSavedSuccess']!;
  static String get aiMealDeletedSuccess =>
      _l10n?.aiMealDeletedSuccess ?? _fallbackEn['aiMealDeletedSuccess']!;

  // AI workout plan
  static String get aiWorkoutGeneratedTitle =>
      _l10n?.aiWorkoutGeneratedTitle ?? _fallbackEn['aiWorkoutGeneratedTitle']!;
  static String get aiWorkoutGeneratedSubtitle =>
      _l10n?.aiWorkoutGeneratedSubtitle ??
      _fallbackEn['aiWorkoutGeneratedSubtitle']!;
  static String get aiWorkoutGenerateFailed =>
      _l10n?.aiWorkoutGenerateFailed ?? _fallbackEn['aiWorkoutGenerateFailed']!;
  static String get aiWorkoutSavedSuccess =>
      _l10n?.aiWorkoutSavedSuccess ?? _fallbackEn['aiWorkoutSavedSuccess']!;
  static String get aiWorkoutDeletedSuccess =>
      _l10n?.aiWorkoutDeletedSuccess ?? _fallbackEn['aiWorkoutDeletedSuccess']!;

  // AI calorie scanner
  static String get aiNutritionInformationTitle =>
      _l10n?.aiNutritionInformationTitle ??
      _fallbackEn['aiNutritionInformationTitle']!;
  static String get aiCaloriesNutritionValues =>
      _l10n?.aiCaloriesNutritionValues ??
      _fallbackEn['aiCaloriesNutritionValues']!;
  static String get aiCaloriesNoImageSelected =>
      _l10n?.aiCaloriesNoImageSelected ??
      _fallbackEn['aiCaloriesNoImageSelected']!;
  static String get aiCaloriesAnalysisFailed =>
      _l10n?.aiCaloriesAnalysisFailed ??
      _fallbackEn['aiCaloriesAnalysisFailed']!;
  static String get aiCaloriesRequestSaved =>
      _l10n?.aiCaloriesRequestSaved ?? _fallbackEn['aiCaloriesRequestSaved']!;
  static String get aiCaloriesRequestDeleted =>
      _l10n?.aiCaloriesRequestDeleted ??
      _fallbackEn['aiCaloriesRequestDeleted']!;

  // Shared labels
  static String get commonError =>
      _l10n?.commonError ?? _fallbackEn['commonError']!;
  static String get commonSuccess =>
      _l10n?.commonSuccess ?? _fallbackEn['commonSuccess']!;
  static String get commonLoading =>
      _l10n?.commonLoading ?? _fallbackEn['commonLoading']!;
  static String get commonGuest =>
      _l10n?.commonGuest ?? _fallbackEn['commonGuest']!;
  static String get commonToday =>
      _l10n?.commonToday ?? _fallbackEn['commonToday']!;
  static String get commonTomorrow =>
      _l10n?.commonTomorrow ?? _fallbackEn['commonTomorrow']!;
  static String get commonYesterday =>
      _l10n?.commonYesterday ?? _fallbackEn['commonYesterday']!;
  static String get noAlarm => _l10n?.noAlarm ?? _fallbackEn['noAlarm']!;

  // Registration
  static String get registerProcessingInfo =>
      _l10n?.registerProcessingInfo ?? _fallbackEn['registerProcessingInfo']!;
  static String get registerErrorTitle =>
      _l10n?.registerErrorTitle ?? _fallbackEn['registerErrorTitle']!;
  static String get registerCouldNotCreate =>
      _l10n?.registerCouldNotCreate ?? _fallbackEn['registerCouldNotCreate']!;
  static String get profileCouldNotSave =>
      _l10n?.profileCouldNotSave ?? _fallbackEn['profileCouldNotSave']!;

  // Validation
  static String validationFieldRequired(String field) =>
      _l10n?.validationFieldRequired(field) ??
      _fallbackEn['validationFieldRequired']!.replaceFirst('{field}', field);
  static String get validationInvalidEmailAddress =>
      _l10n?.validationInvalidEmailAddress ??
      _fallbackEn['validationInvalidEmailAddress']!;
  static String get validationEmailRequired =>
      _l10n?.validationEmailRequired ?? _fallbackEn['validationEmailRequired']!;
  static String get validationPasswordRequired =>
      _l10n?.validationPasswordRequired ??
      _fallbackEn['validationPasswordRequired']!;
  static String get validationPasswordMinLength =>
      _l10n?.validationPasswordMinLength ??
      _fallbackEn['validationPasswordMinLength']!;
  static String get validationPasswordUppercase =>
      _l10n?.validationPasswordUppercase ??
      _fallbackEn['validationPasswordUppercase']!;
  static String get validationPasswordLowercase =>
      _l10n?.validationPasswordLowercase ??
      _fallbackEn['validationPasswordLowercase']!;
  static String get validationPasswordNumber =>
      _l10n?.validationPasswordNumber ??
      _fallbackEn['validationPasswordNumber']!;
  static String get validationPasswordSpecial =>
      _l10n?.validationPasswordSpecial ??
      _fallbackEn['validationPasswordSpecial']!;
  static String get validationPasswordMismatch =>
      _l10n?.validationPasswordMismatch ??
      _fallbackEn['validationPasswordMismatch']!;
  static String get validationPhoneRequired =>
      _l10n?.validationPhoneRequired ?? _fallbackEn['validationPhoneRequired']!;
  static String get validationPhoneMinLength =>
      _l10n?.validationPhoneMinLength ??
      _fallbackEn['validationPhoneMinLength']!;
  static String get validationPhoneMaxLength =>
      _l10n?.validationPhoneMaxLength ??
      _fallbackEn['validationPhoneMaxLength']!;
  static String get validationNameRequired =>
      _l10n?.validationNameRequired ?? _fallbackEn['validationNameRequired']!;
  static String get validationNameMinLength =>
      _l10n?.validationNameMinLength ?? _fallbackEn['validationNameMinLength']!;
  static String get validationAgeRequired =>
      _l10n?.validationAgeRequired ?? _fallbackEn['validationAgeRequired']!;
  static String get validationAgeNumber =>
      _l10n?.validationAgeNumber ?? _fallbackEn['validationAgeNumber']!;
  static String get validationAgeMin =>
      _l10n?.validationAgeMin ?? _fallbackEn['validationAgeMin']!;
  static String get validationHeightRequired =>
      _l10n?.validationHeightRequired ??
      _fallbackEn['validationHeightRequired']!;
  static String get validationHeightNumber =>
      _l10n?.validationHeightNumber ?? _fallbackEn['validationHeightNumber']!;
  static String get validationHeightMin =>
      _l10n?.validationHeightMin ?? _fallbackEn['validationHeightMin']!;
  static String get validationHeightMax =>
      _l10n?.validationHeightMax ?? _fallbackEn['validationHeightMax']!;
  static String get validationWeightRequired =>
      _l10n?.validationWeightRequired ??
      _fallbackEn['validationWeightRequired']!;
  static String get validationWeightNumber =>
      _l10n?.validationWeightNumber ?? _fallbackEn['validationWeightNumber']!;
  static String get validationDoseRequired =>
      _l10n?.validationDoseRequired ?? _fallbackEn['validationDoseRequired']!;
  static String get validationDoseNumber =>
      _l10n?.validationDoseNumber ?? _fallbackEn['validationDoseNumber']!;
  static String get validationDoseMin =>
      _l10n?.validationDoseMin ?? _fallbackEn['validationDoseMin']!;
  static String get validationDoseMax =>
      _l10n?.validationDoseMax ?? _fallbackEn['validationDoseMax']!;
  static String get validationDateRequired =>
      _l10n?.validationDateRequired ?? _fallbackEn['validationDateRequired']!;
  static String get validationDateNumber =>
      _l10n?.validationDateNumber ?? _fallbackEn['validationDateNumber']!;
  static String get validationCountryRequired =>
      _l10n?.validationCountryRequired ??
      _fallbackEn['validationCountryRequired']!;
  static String get validationCountryMinLength =>
      _l10n?.validationCountryMinLength ??
      _fallbackEn['validationCountryMinLength']!;

  static String get darkMode => _l10n?.darkMode ?? _fallbackEn['darkMode']!;

  // Technical identifiers: not display text, so they stay `const`.
  static const String fontFamilyPoppins = 'Poppins';
  static const String fontFamilyHind = 'Hind';
  static const String onBoardingkey = 'onBoarding';
  static const String https = 'https:';
}
