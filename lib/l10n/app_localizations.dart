import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'NutriFix'**
  String get appTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'Personal Data'**
  String get personalData;

  /// No description provided for @achievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievement;

  /// No description provided for @activityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity History'**
  String get activityHistory;

  /// No description provided for @workoutProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout Progress'**
  String get workoutProgress;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notifications;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @popUpNotification.
  ///
  /// In en, this message translates to:
  /// **'Pop-up Notification'**
  String get popUpNotification;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @waterTracker.
  ///
  /// In en, this message translates to:
  /// **'Water Tracker'**
  String get waterTracker;

  /// No description provided for @waterGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal: {liters} Liters'**
  String waterGoal(String liters);

  /// No description provided for @waterLiters.
  ///
  /// In en, this message translates to:
  /// **'{liters} Liters'**
  String waterLiters(String liters);

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @sleepAlarms.
  ///
  /// In en, this message translates to:
  /// **'Sleep Alarms'**
  String get sleepAlarms;

  /// No description provided for @noSleepAlarms.
  ///
  /// In en, this message translates to:
  /// **'No sleep alarms yet'**
  String get noSleepAlarms;

  /// No description provided for @bedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bedtime;

  /// No description provided for @wakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get wakeUp;

  /// No description provided for @sleepBedtimeAt.
  ///
  /// In en, this message translates to:
  /// **'Bedtime at {time}'**
  String sleepBedtimeAt(String time);

  /// No description provided for @sleepWakeUpAt.
  ///
  /// In en, this message translates to:
  /// **'Wake up at {time}'**
  String sleepWakeUpAt(String time);

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @aiDataSharing.
  ///
  /// In en, this message translates to:
  /// **'AI Data Sharing'**
  String get aiDataSharing;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Your inputs and photos are sent to River AI to generate results. Avoid sharing sensitive data you do not want processed. No data is stored by this app beyond your local history.'**
  String get aiConsentBody;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyTitle;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'This policy explains what data NutriFix collects, how it is stored, and when it is sent to third-party AI services.'**
  String get privacyIntro;

  /// No description provided for @noAlarm.
  ///
  /// In en, this message translates to:
  /// **'No alarm'**
  String get noAlarm;

  /// No description provided for @sleepSchedule.
  ///
  /// In en, this message translates to:
  /// **'Sleep Schedule'**
  String get sleepSchedule;

  /// No description provided for @addAlarm.
  ///
  /// In en, this message translates to:
  /// **'Add Alarm'**
  String get addAlarm;

  /// No description provided for @copyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get copyEmail;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @welcomeIn.
  ///
  /// In en, this message translates to:
  /// **'Welcome In'**
  String get welcomeIn;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboardingTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Track Your Goal'**
  String get onboardingTitleOne;

  /// No description provided for @onboardingTitleTwo.
  ///
  /// In en, this message translates to:
  /// **'Get Burn'**
  String get onboardingTitleTwo;

  /// No description provided for @onboardingTitleThree.
  ///
  /// In en, this message translates to:
  /// **'Eat Well'**
  String get onboardingTitleThree;

  /// No description provided for @onboardingTitleFour.
  ///
  /// In en, this message translates to:
  /// **'Drink Water'**
  String get onboardingTitleFour;

  /// No description provided for @onboardingSubTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Don\'t worry if you have trouble determining your goals, We can help you determine your goals and track your goals'**
  String get onboardingSubTitleOne;

  /// No description provided for @onboardingSubTitleTwo.
  ///
  /// In en, this message translates to:
  /// **'Let’s keep burning, to achieve yours goals, it hurts only temporarily, if you give up now you will be in pain forever'**
  String get onboardingSubTitleTwo;

  /// No description provided for @onboardingSubTitleThree.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start a healthy lifestyle with us, we can determine your diet every day. healthy eating is fun'**
  String get onboardingSubTitleThree;

  /// No description provided for @onboardingSubTitleFour.
  ///
  /// In en, this message translates to:
  /// **'Water is essential for good health, Drinking water can help improve your mood and energy levels'**
  String get onboardingSubTitleFour;

  /// No description provided for @heyThere.
  ///
  /// In en, this message translates to:
  /// **'Hey there,'**
  String get heyThere;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Your Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account yet? '**
  String get dontHaveAccount;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Complete Your Profile'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileSubTitle.
  ///
  /// In en, this message translates to:
  /// **'It will help us to know more about you!'**
  String get completeProfileSubTitle;

  /// No description provided for @whatYourGoalTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Improve Shape'**
  String get whatYourGoalTitleOne;

  /// No description provided for @whatYourGoalTitleTwo.
  ///
  /// In en, this message translates to:
  /// **'Lean & Tone'**
  String get whatYourGoalTitleTwo;

  /// No description provided for @whatYourGoalTitleThree.
  ///
  /// In en, this message translates to:
  /// **'Lose Fat'**
  String get whatYourGoalTitleThree;

  /// No description provided for @whatYourGoalSubTitleOne.
  ///
  /// In en, this message translates to:
  /// **'I have a low amount of body fat \n and need or want to build more \n muscle'**
  String get whatYourGoalSubTitleOne;

  /// No description provided for @whatYourGoalSubTitleTwo.
  ///
  /// In en, this message translates to:
  /// **'I\'m Skinny fat. I look thin but have \n no shape. I want to add lean\n muscle in the right way'**
  String get whatYourGoalSubTitleTwo;

  /// No description provided for @whatYourGoalSubTitleThree.
  ///
  /// In en, this message translates to:
  /// **'I have over 20 lbs to lose. I want to \n drop all this fat and gain muscle\n mass'**
  String get whatYourGoalSubTitleThree;

  /// No description provided for @whatYourGoal.
  ///
  /// In en, this message translates to:
  /// **'What is Your Goal ?'**
  String get whatYourGoal;

  /// No description provided for @whatYourGoalSub.
  ///
  /// In en, this message translates to:
  /// **'It will help us to choose a best \n program for you '**
  String get whatYourGoalSub;

  /// No description provided for @titleWelcome.
  ///
  /// In en, this message translates to:
  /// **'We Are Creating A Perfect Plan For You'**
  String get titleWelcome;

  /// No description provided for @subWelcome.
  ///
  /// In en, this message translates to:
  /// **'this will take a few seconds,please, don’t close the app. '**
  String get subWelcome;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI (Body Mass Index)'**
  String get bmi;

  /// No description provided for @todayTarget.
  ///
  /// In en, this message translates to:
  /// **'Today Target'**
  String get todayTarget;

  /// No description provided for @waterIntake.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get waterIntake;

  /// No description provided for @activityStatus.
  ///
  /// In en, this message translates to:
  /// **'Activity Status'**
  String get activityStatus;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get heartRate;

  /// No description provided for @realTimeUpdates.
  ///
  /// In en, this message translates to:
  /// **'Real Time Updates'**
  String get realTimeUpdates;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @addWaterIntake.
  ///
  /// In en, this message translates to:
  /// **'Add Water Intake'**
  String get addWaterIntake;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @latestWorkout.
  ///
  /// In en, this message translates to:
  /// **'Latest Workout'**
  String get latestWorkout;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @activityTracker.
  ///
  /// In en, this message translates to:
  /// **'Activity Tracker'**
  String get activityTracker;

  /// No description provided for @footSteps.
  ///
  /// In en, this message translates to:
  /// **'Foot Steps'**
  String get footSteps;

  /// No description provided for @activityProgress.
  ///
  /// In en, this message translates to:
  /// **'Activity  Progress'**
  String get activityProgress;

  /// No description provided for @dailyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Daily Workout Schedule'**
  String get dailyWorkout;

  /// No description provided for @upcomingWorkout.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Workout'**
  String get upcomingWorkout;

  /// No description provided for @whatDoYouWant.
  ///
  /// In en, this message translates to:
  /// **'What Do You Want to Train'**
  String get whatDoYouWant;

  /// No description provided for @workoutSchedule.
  ///
  /// In en, this message translates to:
  /// **'Workout Schedule'**
  String get workoutSchedule;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @conclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get conclusion;

  /// No description provided for @learnMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding Your Ideal Sleep Hours'**
  String get learnMoreTitle;

  /// No description provided for @learnMoreSubTitle.
  ///
  /// In en, this message translates to:
  /// **'In our fast-paced world, quality sleep is crucial for overall health. While the recommended sleep duration is 7-9 hours for adults, finding your ideal sleep hours depends on factors like age, lifestyle, and genetics.'**
  String get learnMoreSubTitle;

  /// No description provided for @learnMoreKeyPointsOne.
  ///
  /// In en, this message translates to:
  /// **'1-Sleep Cycles:'**
  String get learnMoreKeyPointsOne;

  /// No description provided for @learnMoreKeyPointsOneSub.
  ///
  /// In en, this message translates to:
  /// **'Sleep occurs in cycles of non-REM and REM stages,\n repeating every 90 minutes throughout the night.'**
  String get learnMoreKeyPointsOneSub;

  /// No description provided for @learnMoreKeyPointsTwo.
  ///
  /// In en, this message translates to:
  /// **'2-Factors Affecting Sleep Hours:'**
  String get learnMoreKeyPointsTwo;

  /// No description provided for @learnMoreKeyPointsTwoSub.
  ///
  /// In en, this message translates to:
  /// **'Age, chronotype, lifestyle, health conditions, and genetics influence individual sleep needs.'**
  String get learnMoreKeyPointsTwoSub;

  /// No description provided for @learnMoreKeyPointsThree.
  ///
  /// In en, this message translates to:
  /// **'3-Tips for Finding Your Ideal Sleep Hours:'**
  String get learnMoreKeyPointsThree;

  /// No description provided for @learnMoreKeyPointsThreeSub.
  ///
  /// In en, this message translates to:
  /// **'Keep a sleep diary, experiment with bedtime adjustments, listen to your body, and create a sleep-friendly environment.'**
  String get learnMoreKeyPointsThreeSub;

  /// No description provided for @learnMoreConclusion.
  ///
  /// In en, this message translates to:
  /// **'Understanding your unique sleep patterns and needs is essential. By prioritizing quality sleep and adopting healthy sleep habits, you can optimize your rest and overall well-being.'**
  String get learnMoreConclusion;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @titleBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI Calculator'**
  String get titleBmi;

  /// No description provided for @worryLess.
  ///
  /// In en, this message translates to:
  /// **'Worry less. \nLive healthier.'**
  String get worryLess;

  /// No description provided for @welcomeToDailyDose.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Daily Dose.'**
  String get welcomeToDailyDose;

  /// No description provided for @noMedicine.
  ///
  /// In en, this message translates to:
  /// **'No Medicine'**
  String get noMedicine;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addNew;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @deleteThisReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete This Reminder?'**
  String get deleteThisReminder;

  /// No description provided for @bottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get bottle;

  /// No description provided for @pills.
  ///
  /// In en, this message translates to:
  /// **'Pill'**
  String get pills;

  /// No description provided for @syringe.
  ///
  /// In en, this message translates to:
  /// **'Syringe'**
  String get syringe;

  /// No description provided for @tablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get tablet;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'something went wrong'**
  String get errorMessage;

  /// No description provided for @weekPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'The password provided is too weak.'**
  String get weekPasswordMessage;

  /// No description provided for @emailAlreadyInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'The account already exists for that email.'**
  String get emailAlreadyInUseMessage;

  /// No description provided for @invalidEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'The email address is badly formatted.'**
  String get invalidEmailMessage;

  /// No description provided for @nutrifix.
  ///
  /// In en, this message translates to:
  /// **'NutriFix'**
  String get nutrifix;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @congratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, You Have Finished Your Workout'**
  String get congratulations;

  /// No description provided for @quotation.
  ///
  /// In en, this message translates to:
  /// **'Exercises is king and nutrition is queen. Combine the two and you will have a kingdom'**
  String get quotation;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go To Home'**
  String get goToHome;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get next;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'View More'**
  String get viewMore;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @workoutTracker.
  ///
  /// In en, this message translates to:
  /// **'Workout Tracker'**
  String get workoutTracker;

  /// No description provided for @progressTracker.
  ///
  /// In en, this message translates to:
  /// **'Progress Tracker'**
  String get progressTracker;

  /// No description provided for @mealPlanner.
  ///
  /// In en, this message translates to:
  /// **'Meal Planner'**
  String get mealPlanner;

  /// No description provided for @sleepTracker.
  ///
  /// In en, this message translates to:
  /// **'Sleep Tracker'**
  String get sleepTracker;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back To Home'**
  String get backToHome;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start Workout'**
  String get startWorkout;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @markAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark As Done'**
  String get markAsDone;

  /// No description provided for @idealSleep.
  ///
  /// In en, this message translates to:
  /// **'Ideal Sleep Hours'**
  String get idealSleep;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @caloriesEstimation.
  ///
  /// In en, this message translates to:
  /// **'Calories Estimation'**
  String get caloriesEstimation;

  /// No description provided for @mealFieldFoodName.
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get mealFieldFoodName;

  /// No description provided for @mealFieldCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get mealFieldCalories;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @fulNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fulNameHint;

  /// No description provided for @countryhint.
  ///
  /// In en, this message translates to:
  /// **'Enter Country'**
  String get countryhint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordHint;

  /// No description provided for @addMlHint.
  ///
  /// In en, this message translates to:
  /// **'Add ML..'**
  String get addMlHint;

  /// No description provided for @chooseGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose gender'**
  String get chooseGenderHint;

  /// No description provided for @dateOfBirthHint.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirthHint;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'Your Weight'**
  String get weightHint;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'KG'**
  String get kg;

  /// No description provided for @heightHint.
  ///
  /// In en, this message translates to:
  /// **'Your Height'**
  String get heightHint;

  /// No description provided for @cm.
  ///
  /// In en, this message translates to:
  /// **'CM'**
  String get cm;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get saturday;

  /// No description provided for @mondayComplete.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get mondayComplete;

  /// No description provided for @tuesdayComplete.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesdayComplete;

  /// No description provided for @wednesdayComplete.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesdayComplete;

  /// No description provided for @thursdayComplete.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursdayComplete;

  /// No description provided for @fridayComplete.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get fridayComplete;

  /// No description provided for @saturdayComplete.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturdayComplete;

  /// No description provided for @sundayComplete.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sundayComplete;

  /// No description provided for @mealPlannerMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get mealPlannerMoreOptions;

  /// No description provided for @mealPlannerNutritionTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Nutrition'**
  String get mealPlannerNutritionTitle;

  /// No description provided for @mealPlannerNoNutritionData.
  ///
  /// In en, this message translates to:
  /// **'No nutrition data yet'**
  String get mealPlannerNoNutritionData;

  /// No description provided for @mealPlannerMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins ago'**
  String mealPlannerMinsAgo(int minutes);

  /// No description provided for @mealPlannerDailySchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily Meal Schedule'**
  String get mealPlannerDailySchedule;

  /// No description provided for @mealPlannerTodayMeals.
  ///
  /// In en, this message translates to:
  /// **'Today Meals'**
  String get mealPlannerTodayMeals;

  /// No description provided for @mealPlannerFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mealPlannerFilterAll;

  /// No description provided for @mealSearchMeals.
  ///
  /// In en, this message translates to:
  /// **'Search meals'**
  String get mealSearchMeals;

  /// No description provided for @mealPlannerEmptyToday.
  ///
  /// In en, this message translates to:
  /// **'No meals planned for today'**
  String get mealPlannerEmptyToday;

  /// No description provided for @mealPlannerFindSomethingToEat.
  ///
  /// In en, this message translates to:
  /// **'Find Something to Eat'**
  String get mealPlannerFindSomethingToEat;

  /// No description provided for @mealPlannerPlanGenerator.
  ///
  /// In en, this message translates to:
  /// **'Plan Generator'**
  String get mealPlannerPlanGenerator;

  /// No description provided for @mealPlannerCustomizedPlans.
  ///
  /// In en, this message translates to:
  /// **'Get Customized Plans'**
  String get mealPlannerCustomizedPlans;

  /// No description provided for @mealPlannerMarkAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get mealPlannerMarkAsDone;

  /// No description provided for @mealPlannerMarkAsNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get mealPlannerMarkAsNotDone;

  /// No description provided for @mealPlannerDeleteMeal.
  ///
  /// In en, this message translates to:
  /// **'Delete meal'**
  String get mealPlannerDeleteMeal;

  /// No description provided for @mealPlannerFoodsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}+ Foods'**
  String mealPlannerFoodsCount(int count);

  /// No description provided for @mealTypeBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealTypeBreakfast;

  /// No description provided for @mealTypeLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealTypeLunch;

  /// No description provided for @mealTypeDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealTypeDinner;

  /// No description provided for @mealTypeSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealTypeSnack;

  /// No description provided for @mealFoodCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get mealFoodCategory;

  /// No description provided for @mealFoodRecommendationForDiet.
  ///
  /// In en, this message translates to:
  /// **'Recommendation\nfor Diet'**
  String get mealFoodRecommendationForDiet;

  /// No description provided for @mealFoodPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get mealFoodPopular;

  /// No description provided for @mealFoodNoMealsFound.
  ///
  /// In en, this message translates to:
  /// **'No meals found'**
  String get mealFoodNoMealsFound;

  /// No description provided for @mealFoodCategorySalad.
  ///
  /// In en, this message translates to:
  /// **'Salad'**
  String get mealFoodCategorySalad;

  /// No description provided for @mealFoodCategoryCake.
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get mealFoodCategoryCake;

  /// No description provided for @mealFoodCategoryPie.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get mealFoodCategoryPie;

  /// No description provided for @mealFoodCategorySmoothies.
  ///
  /// In en, this message translates to:
  /// **'Smoothies'**
  String get mealFoodCategorySmoothies;

  /// No description provided for @mealFoodNameBlueberryPancake.
  ///
  /// In en, this message translates to:
  /// **'Blueberry Pancake'**
  String get mealFoodNameBlueberryPancake;

  /// No description provided for @mealFoodNameSalmonNigiri.
  ///
  /// In en, this message translates to:
  /// **'Salmon Nigiri'**
  String get mealFoodNameSalmonNigiri;

  /// No description provided for @mealFoodNameHoneyPancake.
  ///
  /// In en, this message translates to:
  /// **'Honey Pancake'**
  String get mealFoodNameHoneyPancake;

  /// No description provided for @mealFoodNameCanaiBread.
  ///
  /// In en, this message translates to:
  /// **'Canai Bread'**
  String get mealFoodNameCanaiBread;

  /// No description provided for @mealFoodSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mealFoodSizeMedium;

  /// No description provided for @mealFoodSizeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get mealFoodSizeEasy;

  /// No description provided for @mealFoodTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins'**
  String mealFoodTimeMinutes(int minutes);

  /// No description provided for @mealFoodKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kCal'**
  String mealFoodKcal(int value);

  /// No description provided for @foodInfoAddToWhichMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to which meal?'**
  String get foodInfoAddToWhichMeal;

  /// No description provided for @foodInfoAddedToMeal.
  ///
  /// In en, this message translates to:
  /// **'Added to {meal}'**
  String foodInfoAddedToMeal(String meal);

  /// No description provided for @foodInfoByNutriFix.
  ///
  /// In en, this message translates to:
  /// **'By NutriFix'**
  String get foodInfoByNutriFix;

  /// No description provided for @foodInfoFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get foodInfoFavorite;

  /// No description provided for @foodInfoNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get foodInfoNutrition;

  /// No description provided for @foodInfoDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get foodInfoDescriptions;

  /// No description provided for @foodInfoDescription.
  ///
  /// In en, this message translates to:
  /// **'Pancakes are some people\'s favorite breakfast, who doesn\'t like pancakes? Especially with the real honey splash on top of the pancakes, of course everyone loves that! besides being Pancakes are some people\'s favorite breakfast, who doesn\'t like pancakes? Especially with the real honey splash on top of the pancakes, of course everyone loves that! besides being'**
  String get foodInfoDescription;

  /// No description provided for @foodInfoReadMore.
  ///
  /// In en, this message translates to:
  /// **' Read More ...'**
  String get foodInfoReadMore;

  /// No description provided for @foodInfoReadLess.
  ///
  /// In en, this message translates to:
  /// **' Read Less'**
  String get foodInfoReadLess;

  /// No description provided for @foodInfoIngredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients That You\nWill Need'**
  String get foodInfoIngredientsTitle;

  /// No description provided for @foodInfoIngredientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Items'**
  String foodInfoIngredientsCount(int count);

  /// No description provided for @foodInfoStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Step by Step'**
  String get foodInfoStepByStep;

  /// No description provided for @foodInfoStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Steps'**
  String foodInfoStepsCount(int count);

  /// No description provided for @foodInfoAddToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to {meal} Meal'**
  String foodInfoAddToMeal(String meal);

  /// No description provided for @foodInfoNutritionCalories.
  ///
  /// In en, this message translates to:
  /// **'180 kCal'**
  String get foodInfoNutritionCalories;

  /// No description provided for @foodInfoNutritionFats.
  ///
  /// In en, this message translates to:
  /// **'30g fats'**
  String get foodInfoNutritionFats;

  /// No description provided for @foodInfoNutritionProteins.
  ///
  /// In en, this message translates to:
  /// **'20g proteins'**
  String get foodInfoNutritionProteins;

  /// No description provided for @foodInfoNutritionCarbs.
  ///
  /// In en, this message translates to:
  /// **'50g carbo'**
  String get foodInfoNutritionCarbs;

  /// No description provided for @foodInfoIngredientFlour.
  ///
  /// In en, this message translates to:
  /// **'Wheat Flour'**
  String get foodInfoIngredientFlour;

  /// No description provided for @foodInfoIngredientSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get foodInfoIngredientSugar;

  /// No description provided for @foodInfoIngredientBakingSoda.
  ///
  /// In en, this message translates to:
  /// **'Baking Soda'**
  String get foodInfoIngredientBakingSoda;

  /// No description provided for @foodInfoIngredientEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get foodInfoIngredientEggs;

  /// No description provided for @foodInfoAmountGrams.
  ///
  /// In en, this message translates to:
  /// **'100grm'**
  String get foodInfoAmountGrams;

  /// No description provided for @foodInfoAmountTablespoon.
  ///
  /// In en, this message translates to:
  /// **'3 tbsp'**
  String get foodInfoAmountTablespoon;

  /// No description provided for @foodInfoAmountTeaspoon.
  ///
  /// In en, this message translates to:
  /// **'2tsp'**
  String get foodInfoAmountTeaspoon;

  /// No description provided for @foodInfoAmountItems.
  ///
  /// In en, this message translates to:
  /// **'2 items'**
  String get foodInfoAmountItems;

  /// No description provided for @foodInfoStepPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare all of the ingredients that needed'**
  String get foodInfoStepPrepare;

  /// No description provided for @foodInfoStepMixDry.
  ///
  /// In en, this message translates to:
  /// **'Mix flour, sugar, salt, and baking powder'**
  String get foodInfoStepMixDry;

  /// No description provided for @foodInfoStepMixEggsMilk.
  ///
  /// In en, this message translates to:
  /// **'In a seperate place, mix the eggs and liquid milk until blended'**
  String get foodInfoStepMixEggsMilk;

  /// No description provided for @foodInfoStepCombine.
  ///
  /// In en, this message translates to:
  /// **'Put the egg and milk mixture into the dry ingredients, Stir until smooth and smooth'**
  String get foodInfoStepCombine;

  /// No description provided for @mealScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Schedule'**
  String get mealScheduleTitle;

  /// No description provided for @mealScheduleItemsCalories.
  ///
  /// In en, this message translates to:
  /// **'{items} Items | {calories} calories'**
  String mealScheduleItemsCalories(int items, int calories);

  /// No description provided for @mealScheduleNoMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals added yet'**
  String get mealScheduleNoMeals;

  /// No description provided for @mealScheduleTodayNutrition.
  ///
  /// In en, this message translates to:
  /// **'Today Meal Nutrition'**
  String get mealScheduleTodayNutrition;

  /// No description provided for @mealScheduleEntryCalories.
  ///
  /// In en, this message translates to:
  /// **'{calories} calories'**
  String mealScheduleEntryCalories(int calories);

  /// No description provided for @mealScheduleBreakfastTitle.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealScheduleBreakfastTitle;

  /// No description provided for @mealScheduleSnacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get mealScheduleSnacksTitle;

  /// No description provided for @mealKcalUnit.
  ///
  /// In en, this message translates to:
  /// **'kCal'**
  String get mealKcalUnit;

  /// No description provided for @photoProgressAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add progress photo'**
  String get photoProgressAddPhoto;

  /// No description provided for @photoProgressCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get photoProgressCamera;

  /// No description provided for @photoProgressGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get photoProgressGallery;

  /// No description provided for @photoProgressAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add that photo. Please try again.'**
  String get photoProgressAddFailed;

  /// No description provided for @photoProgressDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete photo?'**
  String get photoProgressDeleteTitle;

  /// No description provided for @photoProgressDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This progress photo will be removed from your history.'**
  String get photoProgressDeleteBody;

  /// No description provided for @photoProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Photo'**
  String get photoProgressTitle;

  /// No description provided for @photoProgressMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get photoProgressMoreOptions;

  /// No description provided for @photoProgressEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No progress photos yet'**
  String get photoProgressEmptyTitle;

  /// No description provided for @photoProgressEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first photo to start tracking your progress.'**
  String get photoProgressEmptyBody;

  /// No description provided for @photoProgressCompareMyPhoto.
  ///
  /// In en, this message translates to:
  /// **'Compare my Photo'**
  String get photoProgressCompareMyPhoto;

  /// No description provided for @photoProgressReadyToCompare.
  ///
  /// In en, this message translates to:
  /// **'Ready to compare'**
  String get photoProgressReadyToCompare;

  /// No description provided for @photoProgressSelectTwo.
  ///
  /// In en, this message translates to:
  /// **'Select two photos below'**
  String get photoProgressSelectTwo;

  /// No description provided for @photoProgressPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photo'**
  String photoProgressPhotoCount(int count);

  /// No description provided for @photoProgressPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String photoProgressPhotosCount(int count);

  /// No description provided for @photoProgressDeletePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get photoProgressDeletePhotoLabel;

  /// No description provided for @photoProgressComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get photoProgressComparisonTitle;

  /// No description provided for @photoProgressYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get photoProgressYourProgress;

  /// No description provided for @photoProgressBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get photoProgressBefore;

  /// No description provided for @photoProgressAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get photoProgressAfter;

  /// No description provided for @photoProgressNotEnoughTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough photos to compare'**
  String get photoProgressNotEnoughTitle;

  /// No description provided for @photoProgressNotEnoughBody.
  ///
  /// In en, this message translates to:
  /// **'Add at least two progress photos to see a before and after comparison.'**
  String get photoProgressNotEnoughBody;

  /// No description provided for @photoProgressBackToPhotos.
  ///
  /// In en, this message translates to:
  /// **'Back to photos'**
  String get photoProgressBackToPhotos;

  /// No description provided for @sleepAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get sleepAlarm;

  /// No description provided for @sleepAlarmEnabled.
  ///
  /// In en, this message translates to:
  /// **'Alarm enabled'**
  String get sleepAlarmEnabled;

  /// No description provided for @sleepAddAlarmSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add sleep alarm'**
  String get sleepAddAlarmSemantics;

  /// No description provided for @sleepDeleteAlarm.
  ///
  /// In en, this message translates to:
  /// **'Delete alarm'**
  String get sleepDeleteAlarm;

  /// No description provided for @sleepMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get sleepMoreOptions;

  /// No description provided for @sleepCouldNotUpdateAlarm.
  ///
  /// In en, this message translates to:
  /// **'Could not update the alarm.'**
  String get sleepCouldNotUpdateAlarm;

  /// No description provided for @sleepCouldNotScheduleAlarm.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule the alarm. Please try again.'**
  String get sleepCouldNotScheduleAlarm;

  /// No description provided for @notificationTimeZoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications are unavailable because the device time zone could not be read. Check your device settings.'**
  String get notificationTimeZoneUnavailable;

  /// No description provided for @sleepLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last Night Sleep'**
  String get sleepLastNight;

  /// No description provided for @sleepNoData.
  ///
  /// In en, this message translates to:
  /// **'No sleep data yet'**
  String get sleepNoData;

  /// No description provided for @sleepDailySchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily Sleep Schedule'**
  String get sleepDailySchedule;

  /// No description provided for @sleepTodaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today Schedule'**
  String get sleepTodaySchedule;

  /// No description provided for @sleepIdealHours.
  ///
  /// In en, this message translates to:
  /// **'Ideal Hours for Sleep'**
  String get sleepIdealHours;

  /// No description provided for @sleepDuration.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours | {minutes} minutes'**
  String sleepDuration(int hours, int minutes);

  /// No description provided for @sleepTonightDuration.
  ///
  /// In en, this message translates to:
  /// **'You will get {hours} hours | {minutes} minutes\nfor tonight'**
  String sleepTonightDuration(int hours, int minutes);

  /// No description provided for @sleepYourSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your Schedule'**
  String get sleepYourSchedule;

  /// No description provided for @sleepLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get sleepLearnMore;

  /// No description provided for @sleepHoursOfSleep.
  ///
  /// In en, this message translates to:
  /// **'Hours of sleep'**
  String get sleepHoursOfSleep;

  /// No description provided for @sleepVibrateWhenAlarmSound.
  ///
  /// In en, this message translates to:
  /// **'Vibrate When Alarm Sound'**
  String get sleepVibrateWhenAlarmSound;

  /// No description provided for @sleepChartHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String sleepChartHours(int hours);

  /// No description provided for @sleepDayMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get sleepDayMon;

  /// No description provided for @sleepDayTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get sleepDayTue;

  /// No description provided for @sleepDayWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get sleepDayWed;

  /// No description provided for @sleepDayThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get sleepDayThu;

  /// No description provided for @sleepDayFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get sleepDayFri;

  /// No description provided for @sleepDaySat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get sleepDaySat;

  /// No description provided for @sleepDaySun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get sleepDaySun;

  /// No description provided for @workoutToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get workoutToday;

  /// No description provided for @workoutTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get workoutTomorrow;

  /// No description provided for @workoutDeleteSchedule.
  ///
  /// In en, this message translates to:
  /// **'Delete schedule'**
  String get workoutDeleteSchedule;

  /// No description provided for @workoutMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get workoutMoreOptions;

  /// No description provided for @workoutAddSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add Schedule'**
  String get workoutAddSchedule;

  /// No description provided for @workoutAddScheduleSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add schedule'**
  String get workoutAddScheduleSemantics;

  /// No description provided for @workoutScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scheduled workouts yet'**
  String get workoutScheduleEmpty;

  /// No description provided for @workoutScheduleWorkout.
  ///
  /// In en, this message translates to:
  /// **'Schedule Workout'**
  String get workoutScheduleWorkout;

  /// No description provided for @workoutDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get workoutDifficulty;

  /// No description provided for @workoutBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get workoutBeginner;

  /// No description provided for @workoutYouWillNeed.
  ///
  /// In en, this message translates to:
  /// **'You\'ll Need'**
  String get workoutYouWillNeed;

  /// No description provided for @workoutItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Items'**
  String workoutItemsCount(int count);

  /// No description provided for @workoutSetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Sets'**
  String workoutSetsCount(int count);

  /// No description provided for @workoutExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get workoutExercises;

  /// No description provided for @workoutExercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Exercises'**
  String workoutExercisesCount(int count);

  /// No description provided for @workoutMins.
  ///
  /// In en, this message translates to:
  /// **'{count} mins'**
  String workoutMins(int count);

  /// No description provided for @workoutChartMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins ago'**
  String workoutChartMinsAgo(int minutes);

  /// No description provided for @workoutPlanGenerator.
  ///
  /// In en, this message translates to:
  /// **'Plan Generator'**
  String get workoutPlanGenerator;

  /// No description provided for @workoutCustomizedPlans.
  ///
  /// In en, this message translates to:
  /// **'Get Customized Plans'**
  String get workoutCustomizedPlans;

  /// No description provided for @workoutTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Workout title is required'**
  String get workoutTitleRequired;

  /// No description provided for @workoutTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get workoutTime;

  /// No description provided for @workoutStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get workoutStartTime;

  /// No description provided for @workoutTitleField.
  ///
  /// In en, this message translates to:
  /// **'Workout title'**
  String get workoutTitleField;

  /// No description provided for @workoutOpenFromSchedule.
  ///
  /// In en, this message translates to:
  /// **'Open this from a scheduled workout'**
  String get workoutOpenFromSchedule;

  /// No description provided for @workoutDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get workoutDescriptions;

  /// No description provided for @workoutHowToDoIt.
  ///
  /// In en, this message translates to:
  /// **'How To Do It'**
  String get workoutHowToDoIt;

  /// No description provided for @workoutStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Steps'**
  String workoutStepsCount(int count);

  /// No description provided for @workoutReadMore.
  ///
  /// In en, this message translates to:
  /// **' Read More ...'**
  String get workoutReadMore;

  /// No description provided for @workoutReadLess.
  ///
  /// In en, this message translates to:
  /// **' Read Less'**
  String get workoutReadLess;

  /// No description provided for @workoutEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get workoutEasy;

  /// No description provided for @workoutCaloriesBurn.
  ///
  /// In en, this message translates to:
  /// **'{calories} Calories Burn'**
  String workoutCaloriesBurn(int calories);

  /// No description provided for @workoutSetNumber.
  ///
  /// In en, this message translates to:
  /// **'Set {number}'**
  String workoutSetNumber(int number);

  /// No description provided for @workoutFullbody.
  ///
  /// In en, this message translates to:
  /// **'Fullbody Workout'**
  String get workoutFullbody;

  /// No description provided for @workoutUpperbody.
  ///
  /// In en, this message translates to:
  /// **'Upperbody Workout'**
  String get workoutUpperbody;

  /// No description provided for @workoutLoweBody.
  ///
  /// In en, this message translates to:
  /// **'Lowe body Workout'**
  String get workoutLoweBody;

  /// No description provided for @workoutAbWorkout.
  ///
  /// In en, this message translates to:
  /// **'AB Workout'**
  String get workoutAbWorkout;

  /// No description provided for @workoutExerciseWarmUp.
  ///
  /// In en, this message translates to:
  /// **'Warm Up'**
  String get workoutExerciseWarmUp;

  /// No description provided for @workoutExerciseJumpingJack.
  ///
  /// In en, this message translates to:
  /// **'Jumping Jack'**
  String get workoutExerciseJumpingJack;

  /// No description provided for @workoutExerciseSkipping.
  ///
  /// In en, this message translates to:
  /// **'Skipping'**
  String get workoutExerciseSkipping;

  /// No description provided for @workoutExerciseSquats.
  ///
  /// In en, this message translates to:
  /// **'Squats'**
  String get workoutExerciseSquats;

  /// No description provided for @workoutExerciseArmRaises.
  ///
  /// In en, this message translates to:
  /// **'Arm Raises'**
  String get workoutExerciseArmRaises;

  /// No description provided for @workoutExerciseRestAndDrink.
  ///
  /// In en, this message translates to:
  /// **'Rest and Drink'**
  String get workoutExerciseRestAndDrink;

  /// No description provided for @workoutExerciseInclinePushUps.
  ///
  /// In en, this message translates to:
  /// **'Incline Push-Ups'**
  String get workoutExerciseInclinePushUps;

  /// No description provided for @workoutExercisePushUps.
  ///
  /// In en, this message translates to:
  /// **'Push-Ups'**
  String get workoutExercisePushUps;

  /// No description provided for @workoutExerciseCobraStretch.
  ///
  /// In en, this message translates to:
  /// **'Cobra Stretch'**
  String get workoutExerciseCobraStretch;

  /// No description provided for @workoutItemBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get workoutItemBarbell;

  /// No description provided for @workoutItemSkippingRope.
  ///
  /// In en, this message translates to:
  /// **'Skipping Rope'**
  String get workoutItemSkippingRope;

  /// No description provided for @workoutItemBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle 1 Liters'**
  String get workoutItemBottle;

  /// No description provided for @workoutDescriptionText.
  ///
  /// In en, this message translates to:
  /// **'A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide A jumping jack, also known as a star jump and called a side-straddle hop in the US military, is a physical jumping exercise performed by jumping to a position with the legs spread wide'**
  String get workoutDescriptionText;

  /// No description provided for @workoutStepSpreadArmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spread Your Arms'**
  String get workoutStepSpreadArmsTitle;

  /// No description provided for @workoutStepSpreadArmsDetail.
  ///
  /// In en, this message translates to:
  /// **'To make the gestures feel more relaxed, stretch your arms as you start this movement. No bending of hands.'**
  String get workoutStepSpreadArmsDetail;

  /// No description provided for @workoutStepRestAtToeTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest at The Toe'**
  String get workoutStepRestAtToeTitle;

  /// No description provided for @workoutStepRestAtToeDetail.
  ///
  /// In en, this message translates to:
  /// **'The basis of this movement is jumping. Now, what needs to be considered is that you have to use the tips of your feet'**
  String get workoutStepRestAtToeDetail;

  /// No description provided for @workoutStepAdjustFootTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust Foot Movement'**
  String get workoutStepAdjustFootTitle;

  /// No description provided for @workoutStepAdjustFootDetail.
  ///
  /// In en, this message translates to:
  /// **'Jumping Jack is not just an ordinary jump. But, you also have to pay close attention to leg movements.'**
  String get workoutStepAdjustFootDetail;

  /// No description provided for @workoutStepClappingTitle.
  ///
  /// In en, this message translates to:
  /// **'Clapping Both Hands'**
  String get workoutStepClappingTitle;

  /// No description provided for @workoutStepClappingDetail.
  ///
  /// In en, this message translates to:
  /// **'This cannot be taken lightly. You see, without realizing it, the clapping of your hands helps you to keep your rhythm while doing the Jumping Jack'**
  String get workoutStepClappingDetail;

  /// No description provided for @bmiWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome 😊'**
  String get bmiWelcome;

  /// No description provided for @bmiUserName.
  ///
  /// In en, this message translates to:
  /// **'Mustafa'**
  String get bmiUserName;

  /// No description provided for @bmiHeightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (CM)'**
  String get bmiHeightCm;

  /// No description provided for @bmiYourBmiIsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your BMI Is'**
  String get bmiYourBmiIsTitle;

  /// No description provided for @bmiYourBmiIs.
  ///
  /// In en, this message translates to:
  /// **'Your BMI is '**
  String get bmiYourBmiIs;

  /// No description provided for @bmiPerSquareMeter.
  ///
  /// In en, this message translates to:
  /// **'kg/m2'**
  String get bmiPerSquareMeter;

  /// No description provided for @bmiCategoryAdvice.
  ///
  /// In en, this message translates to:
  /// **'Indicating your weight is in the {status} category for adults of your height. For your height, a normal weight range would be from {low} to {high} kilograms. Maintaining a healthy weight may reduce the risk of chronic diseases associated with overweight and obesity.'**
  String bmiCategoryAdvice(String status, String low, String high);

  /// No description provided for @bmiBandUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiBandUnderweight;

  /// No description provided for @bmiBandNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bmiBandNormal;

  /// No description provided for @bmiBandOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiBandOverweight;

  /// No description provided for @bmiBandObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiBandObese;

  /// No description provided for @bmiBandExtremelyObese.
  ///
  /// In en, this message translates to:
  /// **'Extremely obese'**
  String get bmiBandExtremelyObese;

  /// No description provided for @bmiCalculateFirst.
  ///
  /// In en, this message translates to:
  /// **'Calculate your BMI first'**
  String get bmiCalculateFirst;

  /// No description provided for @planGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get planGenerate;

  /// No description provided for @workoutFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get workoutFavorite;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get commonSuccess;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @commonGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get commonGuest;

  /// No description provided for @aiMealHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Plan Generator'**
  String get aiMealHomeTitle;

  /// No description provided for @aiMealFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Plan Form'**
  String get aiMealFormTitle;

  /// No description provided for @aiMealGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Meal Plan'**
  String get aiMealGenerateButton;

  /// No description provided for @aiSavedRequestsButton.
  ///
  /// In en, this message translates to:
  /// **'Saved Requests'**
  String get aiSavedRequestsButton;

  /// No description provided for @aiNoSavedCalorieRequests.
  ///
  /// In en, this message translates to:
  /// **'No saved calorie requests yet'**
  String get aiNoSavedCalorieRequests;

  /// No description provided for @aiNoSavedMealPlans.
  ///
  /// In en, this message translates to:
  /// **'No saved meal plans yet'**
  String get aiNoSavedMealPlans;

  /// No description provided for @aiNoSavedWorkoutPlans.
  ///
  /// In en, this message translates to:
  /// **'No saved workout plans yet'**
  String get aiNoSavedWorkoutPlans;

  /// No description provided for @aiMealFieldGender.
  ///
  /// In en, this message translates to:
  /// **'gender'**
  String get aiMealFieldGender;

  /// No description provided for @aiMealFieldActivityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get aiMealFieldActivityLevel;

  /// No description provided for @aiMealFieldMedicalCondition.
  ///
  /// In en, this message translates to:
  /// **'Medical Condition'**
  String get aiMealFieldMedicalCondition;

  /// No description provided for @aiMealFieldAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get aiMealFieldAllergies;

  /// No description provided for @aiMealFieldMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get aiMealFieldMedication;

  /// No description provided for @aiMealFieldFitnessGoal.
  ///
  /// In en, this message translates to:
  /// **'Fitness Goal'**
  String get aiMealFieldFitnessGoal;

  /// No description provided for @aiMealFieldStressLevel.
  ///
  /// In en, this message translates to:
  /// **'Stress Level'**
  String get aiMealFieldStressLevel;

  /// No description provided for @aiMealFieldSleepPattern.
  ///
  /// In en, this message translates to:
  /// **'Sleep Pattern'**
  String get aiMealFieldSleepPattern;

  /// No description provided for @aiMealFieldSmokerStatus.
  ///
  /// In en, this message translates to:
  /// **'Smoker Status'**
  String get aiMealFieldSmokerStatus;

  /// No description provided for @aiMealFieldAlcoholStatus.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Status'**
  String get aiMealFieldAlcoholStatus;

  /// No description provided for @aiMealFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please Enter {field}'**
  String aiMealFieldRequired(String field);

  /// No description provided for @aiMealNoPlanGenerated.
  ///
  /// In en, this message translates to:
  /// **'No meal plan generated'**
  String get aiMealNoPlanGenerated;

  /// No description provided for @aiMealGeneratedTitle.
  ///
  /// In en, this message translates to:
  /// **'Generated Meal Plan'**
  String get aiMealGeneratedTitle;

  /// No description provided for @aiMealGeneratedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on your input'**
  String get aiMealGeneratedSubtitle;

  /// No description provided for @aiMealGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate meal plan'**
  String get aiMealGenerateFailed;

  /// No description provided for @aiMealSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Meal plan saved successfully!'**
  String get aiMealSavedSuccess;

  /// No description provided for @aiSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get aiSaveFailed;

  /// No description provided for @aiDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Please try again.'**
  String get aiDeleteFailed;

  /// No description provided for @aiMealDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Meal plan deleted successfully!'**
  String get aiMealDeletedSuccess;

  /// No description provided for @aiWorkoutHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Plan Generator'**
  String get aiWorkoutHomeTitle;

  /// No description provided for @aiWorkoutFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Plan Form'**
  String get aiWorkoutFormTitle;

  /// No description provided for @aiWorkoutGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Workout Plan'**
  String get aiWorkoutGenerateButton;

  /// No description provided for @aiWorkoutFieldGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get aiWorkoutFieldGoal;

  /// No description provided for @aiWorkoutFieldFitnessLevel.
  ///
  /// In en, this message translates to:
  /// **'Fitness Level'**
  String get aiWorkoutFieldFitnessLevel;

  /// No description provided for @aiWorkoutFieldDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get aiWorkoutFieldDays;

  /// No description provided for @aiWorkoutFieldHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get aiWorkoutFieldHours;

  /// No description provided for @aiWorkoutFieldHealthCondition.
  ///
  /// In en, this message translates to:
  /// **'Health Condition'**
  String get aiWorkoutFieldHealthCondition;

  /// No description provided for @aiWorkoutFieldRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get aiWorkoutFieldRoutine;

  /// No description provided for @aiWorkoutFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String aiWorkoutFieldRequired(String field);

  /// No description provided for @aiWorkoutNoPlanGenerated.
  ///
  /// In en, this message translates to:
  /// **'No workout plan generated'**
  String get aiWorkoutNoPlanGenerated;

  /// No description provided for @aiWorkoutGeneratedTitle.
  ///
  /// In en, this message translates to:
  /// **'Generated Workout Plan'**
  String get aiWorkoutGeneratedTitle;

  /// No description provided for @aiWorkoutGeneratedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on your input'**
  String get aiWorkoutGeneratedSubtitle;

  /// No description provided for @aiWorkoutGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate workout plan'**
  String get aiWorkoutGenerateFailed;

  /// No description provided for @aiWorkoutSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Workout plan saved successfully!'**
  String get aiWorkoutSavedSuccess;

  /// No description provided for @aiWorkoutDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Workout plan deleted successfully!'**
  String get aiWorkoutDeletedSuccess;

  /// No description provided for @aiCaloriesCaptureImage.
  ///
  /// In en, this message translates to:
  /// **'Capture Image'**
  String get aiCaloriesCaptureImage;

  /// No description provided for @aiCaloriesLoadGallery.
  ///
  /// In en, this message translates to:
  /// **'Load from Gallery'**
  String get aiCaloriesLoadGallery;

  /// No description provided for @aiCaloriesNoImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get aiCaloriesNoImageSelected;

  /// No description provided for @aiCaloriesAnalysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not analyze the image. Please try again.'**
  String get aiCaloriesAnalysisFailed;

  /// No description provided for @aiCaloriesRequestSaved.
  ///
  /// In en, this message translates to:
  /// **'Request saved successfully'**
  String get aiCaloriesRequestSaved;

  /// No description provided for @aiCaloriesRequestDeleted.
  ///
  /// In en, this message translates to:
  /// **'Request deleted successfully'**
  String get aiCaloriesRequestDeleted;

  /// No description provided for @aiCaloriesSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get aiCaloriesSugar;

  /// No description provided for @aiCaloriesProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get aiCaloriesProtein;

  /// No description provided for @aiCaloriesFibers.
  ///
  /// In en, this message translates to:
  /// **'Fibers'**
  String get aiCaloriesFibers;

  /// No description provided for @aiCaloriesFats.
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get aiCaloriesFats;

  /// No description provided for @aiCaloriesNoValues.
  ///
  /// In en, this message translates to:
  /// **'No nutrition values found'**
  String get aiCaloriesNoValues;

  /// No description provided for @aiNutritionInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Information'**
  String get aiNutritionInformationTitle;

  /// No description provided for @profileAchievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get profileAchievementsTitle;

  /// No description provided for @profileAchievementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No achievements yet — keep going!'**
  String get profileAchievementsEmpty;

  /// No description provided for @profileAchievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get profileAchievementUnlocked;

  /// No description provided for @profileAchievementLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get profileAchievementLocked;

  /// No description provided for @profileAchievementHydration.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get profileAchievementHydration;

  /// No description provided for @profileAchievementHydrationDesc.
  ///
  /// In en, this message translates to:
  /// **'Drink 2.0 L of water today'**
  String get profileAchievementHydrationDesc;

  /// No description provided for @profileAchievementHydrationProgress.
  ///
  /// In en, this message translates to:
  /// **'{liters} of {goal} L today'**
  String profileAchievementHydrationProgress(String liters, String goal);

  /// No description provided for @profileAchievementFirstWorkout.
  ///
  /// In en, this message translates to:
  /// **'First Workout'**
  String get profileAchievementFirstWorkout;

  /// No description provided for @profileAchievementFirstWorkoutDesc.
  ///
  /// In en, this message translates to:
  /// **'Schedule a workout today'**
  String get profileAchievementFirstWorkoutDesc;

  /// No description provided for @profileAchievementWorkoutFinisher.
  ///
  /// In en, this message translates to:
  /// **'Workout Finisher'**
  String get profileAchievementWorkoutFinisher;

  /// No description provided for @profileAchievementWorkoutFinisherDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete a scheduled workout'**
  String get profileAchievementWorkoutFinisherDesc;

  /// No description provided for @profileAchievementMealLogger.
  ///
  /// In en, this message translates to:
  /// **'Meal Logger'**
  String get profileAchievementMealLogger;

  /// No description provided for @profileAchievementMealLoggerDesc.
  ///
  /// In en, this message translates to:
  /// **'Log a meal today'**
  String get profileAchievementMealLoggerDesc;

  /// No description provided for @profileAchievementSleepPlanner.
  ///
  /// In en, this message translates to:
  /// **'Sleep Planner'**
  String get profileAchievementSleepPlanner;

  /// No description provided for @profileAchievementSleepPlannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a sleep alarm'**
  String get profileAchievementSleepPlannerDesc;

  /// No description provided for @profileMemberLabel.
  ///
  /// In en, this message translates to:
  /// **'NutriFix Member'**
  String get profileMemberLabel;

  /// No description provided for @profileEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEditButton;

  /// No description provided for @profileDefaultAge.
  ///
  /// In en, this message translates to:
  /// **'23 Years'**
  String get profileDefaultAge;

  /// No description provided for @profileAgeYears.
  ///
  /// In en, this message translates to:
  /// **'{years} Years'**
  String profileAgeYears(int years);

  /// No description provided for @profileNotificationOn.
  ///
  /// In en, this message translates to:
  /// **'Notification On'**
  String get profileNotificationOn;

  /// No description provided for @profileNotificationOff.
  ///
  /// In en, this message translates to:
  /// **'Notification Off'**
  String get profileNotificationOff;

  /// No description provided for @privacyDataWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Data We Collect'**
  String get privacyDataWeCollect;

  /// No description provided for @privacyDataWeCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Profile details, fitness and meal plan inputs, calorie scanner photos, and medicine reminder times you enter in the app.'**
  String get privacyDataWeCollectBody;

  /// No description provided for @privacyLocalStorage.
  ///
  /// In en, this message translates to:
  /// **'Local Storage'**
  String get privacyLocalStorage;

  /// No description provided for @privacyLocalStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Your history and settings are stored locally on this device. This data stays on the device unless a feature sends it to an external service.'**
  String get privacyLocalStorageBody;

  /// No description provided for @privacyAiProcessing.
  ///
  /// In en, this message translates to:
  /// **'AI Processing'**
  String get privacyAiProcessing;

  /// No description provided for @privacyAiProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'Text inputs and photos are sent to River AI to generate workout plans, meal plans, and nutrition results. Avoid sharing sensitive data you do not want processed by a third-party AI provider.'**
  String get privacyAiProcessingBody;

  /// No description provided for @privacyFirebase.
  ///
  /// In en, this message translates to:
  /// **'Firebase'**
  String get privacyFirebase;

  /// No description provided for @privacyFirebaseBody.
  ///
  /// In en, this message translates to:
  /// **'Account authentication and profile data are handled through Firebase. Access is limited to the signed-in user.'**
  String get privacyFirebaseBody;

  /// No description provided for @privacyRetention.
  ///
  /// In en, this message translates to:
  /// **'Retention and Deletion'**
  String get privacyRetention;

  /// No description provided for @privacyRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'Local data can be removed at any time by clearing the app data in your device settings or uninstalling the app. To request deletion of data associated with your account, contact us.'**
  String get privacyRetentionBody;

  /// No description provided for @privacyContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyContact;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about this policy or data deletion requests can be sent to support@nutrifix.app.'**
  String get privacyContactBody;

  /// No description provided for @reminderMedicineNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Name'**
  String get reminderMedicineNameTitle;

  /// No description provided for @reminderMedicineNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Medicine Name'**
  String get reminderMedicineNameHint;

  /// No description provided for @reminderDosageMgTitle.
  ///
  /// In en, this message translates to:
  /// **'Dosage in mg'**
  String get reminderDosageMgTitle;

  /// No description provided for @reminderDosageMgHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Dosage in mg'**
  String get reminderDosageMgHint;

  /// No description provided for @reminderMedicineTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Type'**
  String get reminderMedicineTypeTitle;

  /// No description provided for @reminderIntervalSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Interval Selection'**
  String get reminderIntervalSelectionTitle;

  /// No description provided for @reminderStartingTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting Time'**
  String get reminderStartingTimeTitle;

  /// No description provided for @reminderCouldNotSchedule.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule reminder'**
  String get reminderCouldNotSchedule;

  /// No description provided for @reminderCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save the medicine. Please try again.'**
  String get reminderCouldNotSave;

  /// No description provided for @reminderEnableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications in settings to receive reminders'**
  String get reminderEnableNotifications;

  /// No description provided for @exactAlarmDenial.
  ///
  /// In en, this message translates to:
  /// **'Enable exact alarms in settings to receive medicine reminders on time.'**
  String get exactAlarmDenial;

  /// No description provided for @exactAlarmSkippedReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders for {names} were not scheduled because exact alarms are off. Enable exact alarms in settings.'**
  String exactAlarmSkippedReminders(String names);

  /// No description provided for @reminderErrorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the medicine\'s name'**
  String get reminderErrorNameRequired;

  /// No description provided for @reminderErrorNameDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Medicine name already exists'**
  String get reminderErrorNameDuplicate;

  /// No description provided for @reminderErrorDosageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the dosage required'**
  String get reminderErrorDosageRequired;

  /// No description provided for @reminderErrorIntervalRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select the reminder\'s interval'**
  String get reminderErrorIntervalRequired;

  /// No description provided for @reminderErrorStartTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select the reminder\'s starting time'**
  String get reminderErrorStartTimeRequired;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {name}'**
  String reminderNotificationTitle(String name);

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It is time to take your medicine, according to schedule'**
  String get reminderNotificationBody;

  /// No description provided for @reminderNotificationBodyWithType.
  ///
  /// In en, this message translates to:
  /// **'It is time to take your {type}, according to schedule'**
  String reminderNotificationBodyWithType(String type);

  /// No description provided for @reminderMedicineTypeField.
  ///
  /// In en, this message translates to:
  /// **'Medicine Type '**
  String get reminderMedicineTypeField;

  /// No description provided for @reminderNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not Specified'**
  String get reminderNotSpecified;

  /// No description provided for @reminderDoseIntervalTitle.
  ///
  /// In en, this message translates to:
  /// **'Dose Interval'**
  String get reminderDoseIntervalTitle;

  /// No description provided for @reminderDoseIntervalInfo.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} hours   | {frequency}'**
  String reminderDoseIntervalInfo(String interval, String frequency);

  /// No description provided for @reminderOneTimeADay.
  ///
  /// In en, this message translates to:
  /// **'One time a day'**
  String get reminderOneTimeADay;

  /// No description provided for @reminderTimesADay.
  ///
  /// In en, this message translates to:
  /// **'{count} times a day'**
  String reminderTimesADay(int count);

  /// No description provided for @reminderStartTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get reminderStartTimeTitle;

  /// No description provided for @reminderDosageFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get reminderDosageFieldTitle;

  /// No description provided for @reminderIntervalPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remind me every'**
  String get reminderIntervalPrompt;

  /// No description provided for @reminderIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'Select an Interval'**
  String get reminderIntervalHint;

  /// No description provided for @reminderIntervalHour.
  ///
  /// In en, this message translates to:
  /// **' hour'**
  String get reminderIntervalHour;

  /// No description provided for @reminderIntervalHours.
  ///
  /// In en, this message translates to:
  /// **' hours'**
  String get reminderIntervalHours;

  /// No description provided for @homeNextAlarm.
  ///
  /// In en, this message translates to:
  /// **'Next alarm'**
  String get homeNextAlarm;

  /// No description provided for @mainTabWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get mainTabWorkout;

  /// No description provided for @waterAddGlass.
  ///
  /// In en, this message translates to:
  /// **'+250 ml'**
  String get waterAddGlass;

  /// No description provided for @waterRemoveGlass.
  ///
  /// In en, this message translates to:
  /// **'-250 ml'**
  String get waterRemoveGlass;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get loginInvalidEmail;

  /// No description provided for @loginCouldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again.'**
  String get loginCouldNotSignIn;

  /// No description provided for @loginSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Login Success 🌝'**
  String get loginSuccessToast;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get loginInvalidCredentials;

  /// No description provided for @registerSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Success '**
  String get registerSuccessToast;

  /// No description provided for @registerOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Operation not allowed.'**
  String get registerOperationNotAllowed;

  /// No description provided for @registerUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'The user account has been disabled.'**
  String get registerUserDisabled;

  /// No description provided for @registerCouldNotCreate.
  ///
  /// In en, this message translates to:
  /// **'Could not create account. Try again.'**
  String get registerCouldNotCreate;

  /// No description provided for @profileCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Please try again.'**
  String get profileCouldNotSave;

  /// No description provided for @profileCouldNotResetData.
  ///
  /// In en, this message translates to:
  /// **'Could not clear your data. Please try again.'**
  String get profileCouldNotResetData;

  /// No description provided for @profileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNotSet;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out and this account\'s data on this device will be cleared.'**
  String get profileLogoutConfirmMessage;

  /// No description provided for @profileCouldNotSignOut.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Please try again.'**
  String get profileCouldNotSignOut;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Please Enter Your Email Address To Send A Password Reset Link'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Email'**
  String get forgotPasswordEmailHint;

  /// No description provided for @forgotPasswordEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please Enter Your Email'**
  String get forgotPasswordEmailRequired;

  /// No description provided for @forgotPasswordSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get forgotPasswordSendButton;

  /// No description provided for @forgotPasswordCheckEmail.
  ///
  /// In en, this message translates to:
  /// **' Check your email'**
  String get forgotPasswordCheckEmail;

  /// No description provided for @forgotPasswordInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Valid Email'**
  String get forgotPasswordInvalidEmail;

  /// No description provided for @forgotPasswordCouldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset email. Check your connection and try again.'**
  String get forgotPasswordCouldNotSend;

  /// No description provided for @forgotPasswordOfflineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is unavailable in offline mode.'**
  String get forgotPasswordOfflineUnavailable;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Check your inbox or resend the verification email.'**
  String get verifyEmailMessage;

  /// No description provided for @resendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendVerification;

  /// No description provided for @verificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get verificationSent;

  /// No description provided for @verificationCouldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send the verification email. Please try again.'**
  String get verificationCouldNotSend;

  /// No description provided for @verifyEmailAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get verifyEmailAlreadyVerified;

  /// No description provided for @verificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email to continue'**
  String get verificationRequired;

  /// No description provided for @aiModelLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Model'**
  String get aiModelLabel;

  /// No description provided for @validationFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String validationFieldRequired(String field);

  /// No description provided for @validationInvalidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email Address'**
  String get validationInvalidEmailAddress;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordMinLength;

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get validationPasswordUppercase;

  /// No description provided for @validationPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get validationPasswordLowercase;

  /// No description provided for @validationPasswordNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get validationPasswordNumber;

  /// No description provided for @validationPasswordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get validationPasswordSpecial;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Password does not match'**
  String get validationPasswordMismatch;

  /// No description provided for @validationPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get validationPhoneRequired;

  /// No description provided for @validationPhoneMinLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 11 characters'**
  String get validationPhoneMinLength;

  /// No description provided for @validationPhoneMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at most 11 characters'**
  String get validationPhoneMaxLength;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @validationNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get validationNameMinLength;

  /// No description provided for @validationAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Age is required'**
  String get validationAgeRequired;

  /// No description provided for @validationAgeNumber.
  ///
  /// In en, this message translates to:
  /// **'Age must be a number'**
  String get validationAgeNumber;

  /// No description provided for @validationAgeMin.
  ///
  /// In en, this message translates to:
  /// **'Age must be at least 16 years'**
  String get validationAgeMin;

  /// No description provided for @validationHeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Height is required'**
  String get validationHeightRequired;

  /// No description provided for @validationHeightNumber.
  ///
  /// In en, this message translates to:
  /// **'Height must be a number'**
  String get validationHeightNumber;

  /// No description provided for @validationHeightMin.
  ///
  /// In en, this message translates to:
  /// **'Height must be at least 50 cm'**
  String get validationHeightMin;

  /// No description provided for @validationHeightMax.
  ///
  /// In en, this message translates to:
  /// **'Height must be at most 250 cm'**
  String get validationHeightMax;

  /// No description provided for @validationWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Weight is required'**
  String get validationWeightRequired;

  /// No description provided for @validationWeightNumber.
  ///
  /// In en, this message translates to:
  /// **'Weight must be a number'**
  String get validationWeightNumber;

  /// No description provided for @validationDoseRequired.
  ///
  /// In en, this message translates to:
  /// **'Dose is required'**
  String get validationDoseRequired;

  /// No description provided for @validationDoseNumber.
  ///
  /// In en, this message translates to:
  /// **'Dose must be a number'**
  String get validationDoseNumber;

  /// No description provided for @validationDoseMin.
  ///
  /// In en, this message translates to:
  /// **'Dose must be at least 1'**
  String get validationDoseMin;

  /// No description provided for @validationDoseMax.
  ///
  /// In en, this message translates to:
  /// **'Dose must be at most 10'**
  String get validationDoseMax;

  /// No description provided for @validationDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Date is required'**
  String get validationDateRequired;

  /// No description provided for @validationDateNumber.
  ///
  /// In en, this message translates to:
  /// **'Date must be a number'**
  String get validationDateNumber;

  /// No description provided for @validationCountryRequired.
  ///
  /// In en, this message translates to:
  /// **'Country is required'**
  String get validationCountryRequired;

  /// No description provided for @validationCountryMinLength.
  ///
  /// In en, this message translates to:
  /// **'Country must be at least 3 characters'**
  String get validationCountryMinLength;

  /// No description provided for @aiCaloriesScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie Estimates Scanner'**
  String get aiCaloriesScannerTitle;

  /// No description provided for @aiMealResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Plan Result'**
  String get aiMealResultTitle;

  /// No description provided for @aiWorkoutResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Plan Result'**
  String get aiWorkoutResultTitle;

  /// No description provided for @commonSelectPage.
  ///
  /// In en, this message translates to:
  /// **'Select Page'**
  String get commonSelectPage;

  /// No description provided for @reminderSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get reminderSelectTime;

  /// No description provided for @reminderEveryNHour.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} hour'**
  String reminderEveryNHour(String interval);

  /// No description provided for @foodStepNumber.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String foodStepNumber(String number);

  /// No description provided for @homeNormalWeightHint.
  ///
  /// In en, this message translates to:
  /// **'You have a normal weight'**
  String get homeNormalWeightHint;

  /// No description provided for @homeBmiAddMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Add your height and weight to see your BMI'**
  String get homeBmiAddMeasurements;

  /// No description provided for @homeBmiUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get homeBmiUnderweight;

  /// No description provided for @homeBmiOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get homeBmiOverweight;

  /// No description provided for @homeBmiObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get homeBmiObese;

  /// No description provided for @homeBmiExtremelyObese.
  ///
  /// In en, this message translates to:
  /// **'Extremely obese'**
  String get homeBmiExtremelyObese;

  /// No description provided for @activityOneMinuteAgo.
  ///
  /// In en, this message translates to:
  /// **'About 1 minutes ago'**
  String get activityOneMinuteAgo;

  /// No description provided for @notificationLunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey, it\'s time for lunch'**
  String get notificationLunchTitle;

  /// No description provided for @notificationLowerBodyWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t miss your lower body workout'**
  String get notificationLowerBodyWorkoutTitle;

  /// No description provided for @notificationAddMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey, let\'s add some meals for your b'**
  String get notificationAddMealsTitle;

  /// No description provided for @notificationWorkoutFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, You have finished A..'**
  String get notificationWorkoutFinishedTitle;

  /// No description provided for @notificationMissedWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Ups, You have missed your Lower bo...'**
  String get notificationMissedWorkoutTitle;

  /// No description provided for @notificationThreeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'About 3 hours ago'**
  String get notificationThreeHoursAgo;

  /// No description provided for @notificationDateTwentyNineMay.
  ///
  /// In en, this message translates to:
  /// **'29 May'**
  String get notificationDateTwentyNineMay;

  /// No description provided for @notificationDateEightApril.
  ///
  /// In en, this message translates to:
  /// **'8 April'**
  String get notificationDateEightApril;

  /// No description provided for @aiCaloriesNutritionValues.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Values'**
  String get aiCaloriesNutritionValues;

  /// No description provided for @homeMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins ago'**
  String homeMinsAgo(int minutes);

  /// No description provided for @workoutRowCaloriesBurn.
  ///
  /// In en, this message translates to:
  /// **'{calories} Calories Burn'**
  String workoutRowCaloriesBurn(String calories);

  /// No description provided for @workoutRowDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String workoutRowDurationMinutes(String minutes);

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @selectViewExploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get selectViewExploreTitle;

  /// No description provided for @selectViewExploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'NutriFix Modules / Features'**
  String get selectViewExploreSubtitle;

  /// No description provided for @cameraNavChooseFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a Feature'**
  String get cameraNavChooseFeatureTitle;

  /// No description provided for @selectViewHomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Your daily activity summary and metabolic overview'**
  String get selectViewHomeDesc;

  /// No description provided for @selectViewWorkoutDesc.
  ///
  /// In en, this message translates to:
  /// **'Personalized training plans and exercise logging'**
  String get selectViewWorkoutDesc;

  /// No description provided for @selectViewMealDesc.
  ///
  /// In en, this message translates to:
  /// **'Custom nutrition targets and dietary schedule'**
  String get selectViewMealDesc;

  /// No description provided for @selectViewSleepDesc.
  ///
  /// In en, this message translates to:
  /// **'Rest analysis and recovery metrics'**
  String get selectViewSleepDesc;

  /// No description provided for @selectViewProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Biometric benchmarks and milestone graphs'**
  String get selectViewProgressDesc;

  /// No description provided for @selectViewCaloriesDesc.
  ///
  /// In en, this message translates to:
  /// **'Precision energy intake and expenditure calculation'**
  String get selectViewCaloriesDesc;

  /// No description provided for @selectViewReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Scheduled alerts for meals, water and workouts'**
  String get selectViewReminderDesc;

  /// No description provided for @manualHealthEnterSteps.
  ///
  /// In en, this message translates to:
  /// **'Enter Steps'**
  String get manualHealthEnterSteps;

  /// No description provided for @manualHealthEnterHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Enter Heart Rate'**
  String get manualHealthEnterHeartRate;

  /// No description provided for @manualHealthValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get manualHealthValue;

  /// No description provided for @manualHealthDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get manualHealthDate;

  /// No description provided for @manualHealthInvalidSteps.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative whole number'**
  String get manualHealthInvalidSteps;

  /// No description provided for @manualHealthInvalidHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate must be between 30 and 250 bpm'**
  String get manualHealthInvalidHeartRate;

  /// No description provided for @manualHealthFutureDate.
  ///
  /// In en, this message translates to:
  /// **'Date cannot be in the future'**
  String get manualHealthFutureDate;

  /// No description provided for @hiberNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders can arrive late on this phone'**
  String get hiberNoteTitle;

  /// No description provided for @hiberNoteBody.
  ///
  /// In en, this message translates to:
  /// **'Allow NutriFix to run in the background from battery settings or Phone Master.'**
  String get hiberNoteBody;

  /// No description provided for @hiberNoteOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get hiberNoteOpenSettings;

  /// No description provided for @hiberNoteDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get hiberNoteDismiss;

  /// No description provided for @exerciseBrowserTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Library'**
  String get exerciseBrowserTitle;

  /// No description provided for @wgerCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise Data Credits'**
  String get wgerCreditsTitle;

  /// No description provided for @wgerCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'The exercises, descriptions and images in this library come from WGER (wger.de) and are shared under the Creative Commons Attribution-ShareAlike 4.0 license (CC-BY-SA 4.0). Full license text: creativecommons.org/licenses/by-sa/4.0'**
  String get wgerCreditsBody;

  /// No description provided for @wgerCreditsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get wgerCreditsContinue;

  /// No description provided for @wgerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get wgerSearchHint;

  /// No description provided for @wgerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No exercises found.'**
  String get wgerNoResults;

  /// No description provided for @wgerNoImage.
  ///
  /// In en, this message translates to:
  /// **'No image available'**
  String get wgerNoImage;

  /// No description provided for @offCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Food data in meal search comes from Open Food Facts (world.openfoodfacts.org) and is shared under the Open Data Commons Attribution License (ODbL 1.0). Full license text: opendatacommons.org/licenses/odbl'**
  String get offCreditsBody;

  /// No description provided for @foodBarcodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter or paste a barcode'**
  String get foodBarcodeHint;

  /// No description provided for @foodBarcodeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search barcode'**
  String get foodBarcodeSearch;

  /// No description provided for @foodSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get foodSearchResults;

  /// No description provided for @foodBasisPer100g.
  ///
  /// In en, this message translates to:
  /// **'per 100 g'**
  String get foodBasisPer100g;

  /// No description provided for @foodBasisPerServing.
  ///
  /// In en, this message translates to:
  /// **'per serving'**
  String get foodBasisPerServing;

  /// No description provided for @foodMacroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get foodMacroProtein;

  /// No description provided for @foodMacroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get foodMacroCarbs;

  /// No description provided for @foodMacroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get foodMacroFat;

  /// No description provided for @foodKcalLine.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal · {basis}'**
  String foodKcalLine(String value, String basis);

  /// No description provided for @foodGramsLine.
  ///
  /// In en, this message translates to:
  /// **'{label} · {value} g · {basis}'**
  String foodGramsLine(String label, String value, String basis);

  /// No description provided for @foodServingLine.
  ///
  /// In en, this message translates to:
  /// **'Serving size: {value}'**
  String foodServingLine(String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
