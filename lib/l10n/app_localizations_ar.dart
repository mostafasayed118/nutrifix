// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نوتري فيكس';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get personalData => 'البيانات الشخصية';

  @override
  String get achievement => 'الإنجازات';

  @override
  String get activityHistory => 'سجل النشاط';

  @override
  String get workoutProgress => 'تقدم التمارين';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات بعد';

  @override
  String get popUpNotification => 'الإشعار المنبثق';

  @override
  String get account => 'الحساب';

  @override
  String get other => 'أخرى';

  @override
  String get waterTracker => 'تتبع الماء';

  @override
  String waterGoal(String liters) {
    return 'الهدف: $liters لتر';
  }

  @override
  String waterLiters(String liters) {
    return '$liters لتر';
  }

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get sleepAlarms => 'منبهات النوم';

  @override
  String get noSleepAlarms => 'لا توجد منبهات نوم بعد';

  @override
  String get bedtime => 'وقت النوم';

  @override
  String get wakeUp => 'الاستيقاظ';

  @override
  String sleepBedtimeAt(String time) {
    return 'وقت النوم $time';
  }

  @override
  String sleepWakeUpAt(String time) {
    return 'الاستيقاظ $time';
  }

  @override
  String get repeat => 'التكرار';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get add => 'إضافة';

  @override
  String get compare => 'مقارنة';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get aiDataSharing => 'مشاركة البيانات مع الذكاء الاصطناعي';

  @override
  String get aiConsentBody =>
      'يتم إرسال مدخلاتك وصورك إلى River AI لإنشاء النتائج. تجنب مشاركة بيانات حساسة لا ترغب في معالجتها. لا يخزن هذا التطبيق أي بيانات خارج سجلك المحلي.';

  @override
  String get agree => 'موافق';

  @override
  String get privacyTitle => 'سياسة الخصوصية';

  @override
  String get privacyIntro =>
      'توضح هذه السياسة البيانات التي يجمعها NutriFix، وكيفية تخزينها، ومتى ترسل إلى خدمات ذكاء اصطناعي تابعة لجهات خارجية.';

  @override
  String get noAlarm => 'لا يوجد منبه';

  @override
  String get sleepSchedule => 'جدول النوم';

  @override
  String get addAlarm => 'إضافة منبه';

  @override
  String get copyEmail => 'نسخ البريد';

  @override
  String get close => 'إغلاق';

  @override
  String get welcomeIn => 'أهلًا بك';

  @override
  String get getStarted => 'لنبدأ';

  @override
  String get onboardingTitleOne => 'تابع هدفك';

  @override
  String get onboardingTitleTwo => 'أشعل حماسك';

  @override
  String get onboardingTitleThree => 'تغذية سليمة';

  @override
  String get onboardingTitleFour => 'اشرب الماء';

  @override
  String get onboardingSubTitleOne =>
      'لا تقلق إذا واجهت صعوبة في تحديد أهدافك، يمكننا مساعدتك في تحديد أهدافك ومتابعة تقدمك';

  @override
  String get onboardingSubTitleTwo =>
      'هيا نواصل الحرق لتحقيق أهدافك، الألم مؤقت فقط، أما لو استسلمت الآن فستتحمل الألم إلى الأبد';

  @override
  String get onboardingSubTitleThree =>
      'لنبدأ معًا نمط حياة صحي، يمكننا تحديد نظامك الغذائي كل يوم، والأكل الصحي متعة';

  @override
  String get onboardingSubTitleFour =>
      'الماء أساسي لصحة جيدة، وشرب الماء يساعد على تحسين مزاجك ومستويات طاقتك';

  @override
  String get heyThere => 'أهلًا،';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب بعد؟ ';

  @override
  String get createAnAccount => 'أنشئ حسابًا';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get completeProfileTitle => 'لنكمل ملفك الشخصي';

  @override
  String get completeProfileSubTitle => 'سيساعدنا ذلك على معرفة المزيد عنك!';

  @override
  String get whatYourGoalTitleOne => 'تحسين القوام';

  @override
  String get whatYourGoalTitleTwo => 'لياقة وتناغم';

  @override
  String get whatYourGoalTitleThree => 'حرق الدهون';

  @override
  String get whatYourGoalSubTitleOne =>
      'لدي نسبة دهون منخفضة \n وأحتاج أو أرغب في بناء \n عضلات أكثر';

  @override
  String get whatYourGoalSubTitleTwo =>
      'دهني لكنني يبدو نحيفًا بلا \n قوام. أريد بناء العضلات \n بالطريقة الصحيحة';

  @override
  String get whatYourGoalSubTitleThree =>
      'لدي أكثر من 20 رطل للتحكم في وزني. أريد \n التخلص من هذه الدهون وزيادة \n الكتلة العضلية';

  @override
  String get whatYourGoal => 'ما هو هدفك؟';

  @override
  String get whatYourGoalSub => 'سيساعدنا ذلك في اختيار \n أفضل برنامج لك ';

  @override
  String get titleWelcome => 'نجهز لك خطة مثالية';

  @override
  String get subWelcome => 'سيستغرق هذا بضع ثوانٍ، من فضلك لا تغلق التطبيق. ';

  @override
  String get bmi => 'مؤشر كتلة الجسم (BMI)';

  @override
  String get todayTarget => 'هدف اليوم';

  @override
  String get waterIntake => 'كمية الماء';

  @override
  String get activityStatus => 'حالة النشاط';

  @override
  String get heartRate => 'معدل ضربات القلب';

  @override
  String get realTimeUpdates => 'تحديثات فورية';

  @override
  String get steps => 'الخطوات';

  @override
  String get exercise => 'الرياضة';

  @override
  String get sleep => 'النوم';

  @override
  String get water => 'الماء';

  @override
  String get addWaterIntake => 'أضف كمية الماء';

  @override
  String get calories => 'السعرات';

  @override
  String get latestWorkout => 'أحدث تمرين';

  @override
  String get notification => 'إشعار';

  @override
  String get activityTracker => 'متتبع النشاط';

  @override
  String get footSteps => 'خطوات القدم';

  @override
  String get activityProgress => 'تقدّم النشاط';

  @override
  String get dailyWorkout => 'جدول التمارين اليومي';

  @override
  String get upcomingWorkout => 'التمرين القادم';

  @override
  String get whatDoYouWant => 'ما الذي تريد تدريبه';

  @override
  String get workoutSchedule => 'جدول التمارين';

  @override
  String get details => 'التفاصيل';

  @override
  String get conclusion => 'الخلاصة';

  @override
  String get learnMoreTitle => 'افهم ساعات نومك المثالية';

  @override
  String get learnMoreSubTitle =>
      'في عالمنا سريع الإيقاع، جودة النوم ضرورية للصحة العامة. ومع أن مدة النوم الموصى بها للبالغين هي 7-9 ساعات، فإن ساعات نومك المثالية تعتمد على عوامل مثل العمر ونمط الحياة والوراثة.';

  @override
  String get learnMoreKeyPointsOne => '1- دورات النوم:';

  @override
  String get learnMoreKeyPointsOneSub =>
      'يحدث النوم على شكل دورات من مراحل غير REM و REM،\n تتكرر كل 90 دقيقة طوال الليل.';

  @override
  String get learnMoreKeyPointsTwo => '2- العوامل المؤثرة في ساعات النوم:';

  @override
  String get learnMoreKeyPointsTwoSub =>
      'يؤثر العمر والنمط اليوماوي وأسلوب الحياة والحالات الصحية والوراثة في احتياج كل فرد من ساعات النوم.';

  @override
  String get learnMoreKeyPointsThree =>
      '3- نصائح للعثور على ساعات نومك المثالية:';

  @override
  String get learnMoreKeyPointsThreeSub =>
      'احتفظ بمفكرة للنوم، وجرّب مواعيد نوم مختلفة، واستمع إلى جسدك، وخلق بيئة مريحة للنوم.';

  @override
  String get learnMoreConclusion =>
      'فهم أنماط نومك الفريدة واحتياجاتك هو الأساس. ومن خلال إعطاء الأولوية لجودة النوم وتبني عادات نوم صحية، يمكنك تحسين راحتك ورفاهيتك بشكل عام.';

  @override
  String get calculate => 'احسب';

  @override
  String get height => 'الطول';

  @override
  String get weight => 'الوزن';

  @override
  String get age => 'العمر';

  @override
  String get titleBmi => 'حاسبة مؤشر كتلة الجسم';

  @override
  String get worryLess => 'قلق أقل. \nحياة أكثر صحة.';

  @override
  String get welcomeToDailyDose => 'أهلًا بك في الجرعة اليومية.';

  @override
  String get noMedicine => 'لا توجد أدوية';

  @override
  String get addNew => 'أضف جديدًا';

  @override
  String get ok => 'موافق';

  @override
  String get deleteThisReminder => 'هل تريد حذف هذا التذكير؟';

  @override
  String get bottle => 'زجاجة';

  @override
  String get pills => 'حبة';

  @override
  String get syringe => 'محقنة';

  @override
  String get tablet => 'قرص';

  @override
  String get errorMessage => 'حدث خطأ ما';

  @override
  String get weekPasswordMessage => 'كلمة المرور المُدخلة ضعيفة جدًا.';

  @override
  String get emailAlreadyInUseMessage =>
      'يوجد حساب بالفعل بهذا البريد الإلكتروني.';

  @override
  String get invalidEmailMessage => 'صيغة البريد الإلكتروني غير صحيحة.';

  @override
  String get nutrifix => 'نوتري فيكس';

  @override
  String get skip => 'تخطي';

  @override
  String get welcomeBack => 'أهلًا بعودتك';

  @override
  String get welcome => 'أهلًا بك';

  @override
  String get congratulations => 'تهانينا، لقد أكملت تمرينك';

  @override
  String get quotation => 'التمرين الملك والتغذية الملكة، اجمعهما وستملك مملكة';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get register => 'تسجيل';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get goToHome => 'العودة إلى الرئيسية';

  @override
  String get next => 'التالي';

  @override
  String get confirm => 'تأكيد';

  @override
  String get viewMore => 'عرض المزيد';

  @override
  String get check => 'تحقق';

  @override
  String get done => 'تم';

  @override
  String get home => 'الرئيسية';

  @override
  String get workoutTracker => 'متتبع التمارين';

  @override
  String get progressTracker => 'متتبع التقدم';

  @override
  String get mealPlanner => 'مخطط الوجبات';

  @override
  String get sleepTracker => 'متتبع النوم';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get back => 'رجوع';

  @override
  String get start => 'ابدأ';

  @override
  String get startWorkout => 'ابدأ التمرين';

  @override
  String get view => 'عرض';

  @override
  String get select => 'اختر';

  @override
  String get markAsDone => 'وضع علامة تم';

  @override
  String get idealSleep => 'ساعات النوم المثالية';

  @override
  String get reminder => 'تذكير';

  @override
  String get caloriesEstimation => 'تقدير السعرات';

  @override
  String get mealFieldFoodName => 'اسم الطعام';

  @override
  String get mealFieldCalories => 'السعرات';

  @override
  String get phoneHint => 'رقم الهاتف';

  @override
  String get emailHint => 'البريد الإلكتروني';

  @override
  String get fulNameHint => 'الاسم الكامل';

  @override
  String get countryhint => 'أدخل الدولة';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get confirmPasswordHint => 'تأكيد كلمة المرور';

  @override
  String get addMlHint => 'أضف مل..';

  @override
  String get chooseGenderHint => 'اختر الجنس';

  @override
  String get dateOfBirthHint => 'تاريخ الميلاد';

  @override
  String get weightHint => 'وزنك';

  @override
  String get kg => 'كجم';

  @override
  String get heightHint => 'طولك';

  @override
  String get cm => 'سم';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get monthly => 'شهريًا';

  @override
  String get weekly => 'أسبوعيًا';

  @override
  String get daily => 'يوميًا';

  @override
  String get sunday => 'أحد';

  @override
  String get monday => 'اثن';

  @override
  String get tuesday => 'ثلا';

  @override
  String get wednesday => 'أرب';

  @override
  String get thursday => 'خمي';

  @override
  String get friday => 'جمع';

  @override
  String get saturday => 'سبت';

  @override
  String get mondayComplete => 'الاثنين';

  @override
  String get tuesdayComplete => 'الثلاثاء';

  @override
  String get wednesdayComplete => 'الأربعاء';

  @override
  String get thursdayComplete => 'الخميس';

  @override
  String get fridayComplete => 'الجمعة';

  @override
  String get saturdayComplete => 'السبت';

  @override
  String get sundayComplete => 'الأحد';

  @override
  String get mealPlannerMoreOptions => 'المزيد من الخيارات';

  @override
  String get mealPlannerNutritionTitle => 'تغذية الوجبات';

  @override
  String get mealPlannerNoNutritionData => 'لا توجد بيانات تغذية بعد';

  @override
  String mealPlannerMinsAgo(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String get mealPlannerDailySchedule => 'جدول الوجبات اليومي';

  @override
  String get mealPlannerTodayMeals => 'وجبات اليوم';

  @override
  String get mealPlannerFilterAll => 'الكل';

  @override
  String get mealSearchMeals => 'ابحث عن وجبات';

  @override
  String get mealPlannerEmptyToday => 'لا توجد وجبات مجدولة اليوم';

  @override
  String get mealPlannerFindSomethingToEat => 'ابحث عن شيء لتأكله';

  @override
  String get mealPlannerPlanGenerator => 'مولّد الخطة';

  @override
  String get mealPlannerCustomizedPlans => 'احصل على خطط مخصصة';

  @override
  String get mealPlannerMarkAsDone => 'تم التنفيذ';

  @override
  String get mealPlannerMarkAsNotDone => 'لم يتم التنفيذ';

  @override
  String get mealPlannerDeleteMeal => 'حذف الوجبة';

  @override
  String mealPlannerFoodsCount(int count) {
    return '$count+ أطعمة';
  }

  @override
  String get mealTypeBreakfast => 'الإفطار';

  @override
  String get mealTypeLunch => 'الغداء';

  @override
  String get mealTypeDinner => 'العشاء';

  @override
  String get mealTypeSnack => 'وجبة خفيفة';

  @override
  String get mealFoodCategory => 'التصنيف';

  @override
  String get mealFoodRecommendationForDiet => 'توصيات\nلنظامك الغذائي';

  @override
  String get mealFoodPopular => 'الأكثر شيوعًا';

  @override
  String get mealFoodNoMealsFound => 'لا توجد وجبات';

  @override
  String get mealFoodCategorySalad => 'سلطة';

  @override
  String get mealFoodCategoryCake => 'كيك';

  @override
  String get mealFoodCategoryPie => 'فطيرة';

  @override
  String get mealFoodCategorySmoothies => 'عصائر';

  @override
  String get mealFoodNameBlueberryPancake => 'بان كيك بالتوت الأزرق';

  @override
  String get mealFoodNameSalmonNigiri => 'نيغيري سلمون';

  @override
  String get mealFoodNameHoneyPancake => 'بان كيك بالعسل';

  @override
  String get mealFoodNameCanaiBread => 'خبز الشاي';

  @override
  String get mealFoodSizeMedium => 'متوسط';

  @override
  String get mealFoodSizeEasy => 'سهل';

  @override
  String mealFoodTimeMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String mealFoodKcal(int value) {
    return '$value سعرة حرارية';
  }

  @override
  String get foodInfoAddToWhichMeal => 'أضف إلى أي وجبة؟';

  @override
  String foodInfoAddedToMeal(String meal) {
    return 'تمت الإضافة إلى $meal';
  }

  @override
  String get foodInfoByNutriFix => 'بواسطة NutriFix';

  @override
  String get foodInfoFavorite => 'المفضلة';

  @override
  String get foodInfoNutrition => 'القيمة الغذائية';

  @override
  String get foodInfoDescriptions => 'الوصف';

  @override
  String get foodInfoDescription =>
      'البان كيك هو فطور بعض الناس المفضل، ومن لا يحب البان كيك؟ وخاصة مع رشة العسل الحقيقية فوقه، بالطبع الجميع يحب ذلك! إلى جانب كونه البان كيك هو فطور بعض الناس المفضل، ومن لا يحب البان كيك؟ وخاصة مع رشة العسل الحقيقية فوقه، بالطبع الجميع يحب ذلك! إلى جانب كونه';

  @override
  String get foodInfoReadMore => ' اقرأ المزيد ...';

  @override
  String get foodInfoReadLess => ' اقرأ أقل';

  @override
  String get foodInfoIngredientsTitle => 'المكونات\nالتي تحتاجها';

  @override
  String foodInfoIngredientsCount(int count) {
    return '$count مكونات';
  }

  @override
  String get foodInfoStepByStep => 'خطوة بخطوة';

  @override
  String foodInfoStepsCount(int count) {
    return '$count خطوات';
  }

  @override
  String foodInfoAddToMeal(String meal) {
    return 'أضف إلى وجبة $meal';
  }

  @override
  String get foodInfoNutritionCalories => '180 سعرة حرارية';

  @override
  String get foodInfoNutritionFats => '30جم دهون';

  @override
  String get foodInfoNutritionProteins => '20جم بروتينات';

  @override
  String get foodInfoNutritionCarbs => '50جم كربوهيدرات';

  @override
  String get foodInfoIngredientFlour => 'طحين القمح';

  @override
  String get foodInfoIngredientSugar => 'سكر';

  @override
  String get foodInfoIngredientBakingSoda => 'بيكربونات الصودا';

  @override
  String get foodInfoIngredientEggs => 'بيض';

  @override
  String get foodInfoAmountGrams => '100جم';

  @override
  String get foodInfoAmountTablespoon => '3 ملاعق كبيرة';

  @override
  String get foodInfoAmountTeaspoon => '2 ملعقتان صغيرتان';

  @override
  String get foodInfoAmountItems => '2 قطع';

  @override
  String get foodInfoStepPrepare => 'حضّر كل المكونات المطلوبة';

  @override
  String get foodInfoStepMixDry => 'اخلط الطحين والسكر والملح ومسحوق الخبز';

  @override
  String get foodInfoStepMixEggsMilk =>
      'في مكان آخر، اخلط البيض والحليب السائل حتى يتجانسان';

  @override
  String get foodInfoStepCombine =>
      'ضع خليط البيض والحليب في المكونات الجافة وحرّك حتى يصبح ناعمًا وسلسًا';

  @override
  String get mealScheduleTitle => 'جدول الوجبات';

  @override
  String mealScheduleItemsCalories(int items, int calories) {
    return '$items عناصر | $calories سعرة';
  }

  @override
  String get mealScheduleNoMeals => 'لم تتم إضافة وجبات بعد';

  @override
  String get mealScheduleTodayNutrition => 'تغذية وجبات اليوم';

  @override
  String mealScheduleEntryCalories(int calories) {
    return '$calories سعرة';
  }

  @override
  String get mealScheduleBreakfastTitle => 'الإفطار';

  @override
  String get mealScheduleSnacksTitle => 'وجبات خفيفة';

  @override
  String get mealKcalUnit => 'سعرة حرارية';

  @override
  String get photoProgressAddPhoto => 'إضافة صورة تقدم';

  @override
  String get photoProgressCamera => 'الكاميرا';

  @override
  String get photoProgressGallery => 'المعرض';

  @override
  String get photoProgressAddFailed => 'تعذّرت إضافة الصورة. حاول مرة أخرى.';

  @override
  String get photoProgressDeleteTitle => 'حذف الصورة؟';

  @override
  String get photoProgressDeleteBody => 'سيتم حذف صورة التقدم هذه من سجلك.';

  @override
  String get photoProgressTitle => 'صور التقدم';

  @override
  String get photoProgressMoreOptions => 'المزيد من الخيارات';

  @override
  String get photoProgressEmptyTitle => 'لا توجد صور تقدم بعد';

  @override
  String get photoProgressEmptyBody => 'أضف أول صورة لتبدأ في تتبع تقدمك.';

  @override
  String get photoProgressCompareMyPhoto => 'قارن صورتي';

  @override
  String get photoProgressReadyToCompare => 'جاهز للمقارنة';

  @override
  String get photoProgressSelectTwo => 'اختر صورتين بالأسفل';

  @override
  String photoProgressPhotoCount(int count) {
    return '$count صورة';
  }

  @override
  String photoProgressPhotosCount(int count) {
    return '$count صور';
  }

  @override
  String get photoProgressDeletePhotoLabel => 'حذف الصورة';

  @override
  String get photoProgressComparisonTitle => 'المقارنة';

  @override
  String get photoProgressYourProgress => 'تقدمك';

  @override
  String get photoProgressBefore => 'قبل';

  @override
  String get photoProgressAfter => 'بعد';

  @override
  String get photoProgressNotEnoughTitle => 'لا توجد صور كافية للمقارنة';

  @override
  String get photoProgressNotEnoughBody =>
      'أضف صورتين على الأقل لمقارنة قبل وبعد.';

  @override
  String get photoProgressBackToPhotos => 'العودة إلى الصور';

  @override
  String get sleepAlarm => 'المنبه';

  @override
  String get sleepAlarmEnabled => 'المنبه مُفعّل';

  @override
  String get sleepAddAlarmSemantics => 'إضافة منبه نوم';

  @override
  String get sleepDeleteAlarm => 'حذف المنبه';

  @override
  String get sleepMoreOptions => 'خيارات أخرى';

  @override
  String get sleepCouldNotUpdateAlarm => 'تعذّر تحديث المنبه.';

  @override
  String get sleepCouldNotScheduleAlarm =>
      'تعذّر جدولة المنبه. يرجى المحاولة مرة أخرى.';

  @override
  String get notificationTimeZoneUnavailable =>
      'الإشعارات غير متاحة لتعذّر قراءة المنطقة الزمنية للجهاز. تحقّق من إعدادات الجهاز.';

  @override
  String get sleepLastNight => 'نوم ليلة الأمس';

  @override
  String get sleepNoData => 'لا توجد بيانات نوم بعد';

  @override
  String get sleepDailySchedule => 'جدول النوم اليومي';

  @override
  String get sleepTodaySchedule => 'جدول اليوم';

  @override
  String get sleepIdealHours => 'الساعات المثالية للنوم';

  @override
  String sleepDuration(int hours, int minutes) {
    return '$hours ساعة | $minutes دقيقة';
  }

  @override
  String sleepTonightDuration(int hours, int minutes) {
    return 'ستحصل على $hours ساعة | $minutes دقيقة\nلليلة';
  }

  @override
  String get sleepYourSchedule => 'جدولك';

  @override
  String get sleepLearnMore => 'اعرف المزيد';

  @override
  String get sleepHoursOfSleep => 'ساعات النوم';

  @override
  String get sleepVibrateWhenAlarmSound => 'اهتزاز عند رنّ المنبه';

  @override
  String sleepChartHours(int hours) {
    return '$hours ساعة';
  }

  @override
  String get sleepDayMon => 'إث';

  @override
  String get sleepDayTue => 'ثلا';

  @override
  String get sleepDayWed => 'أرا';

  @override
  String get sleepDayThu => 'خمي';

  @override
  String get sleepDayFri => 'جمع';

  @override
  String get sleepDaySat => 'سبت';

  @override
  String get sleepDaySun => 'أحد';

  @override
  String get workoutToday => 'اليوم';

  @override
  String get workoutTomorrow => 'غدًا';

  @override
  String get workoutDeleteSchedule => 'حذف الجدول';

  @override
  String get workoutMoreOptions => 'خيارات أخرى';

  @override
  String get workoutAddSchedule => 'إضافة جدول';

  @override
  String get workoutAddScheduleSemantics => 'إضافة جدول';

  @override
  String get workoutScheduleEmpty => 'لا توجد تمارين مجدولة بعد';

  @override
  String get workoutScheduleWorkout => 'جدولة التمرين';

  @override
  String get workoutDifficulty => 'مستوى الصعوبة';

  @override
  String get workoutBeginner => 'مبتدئ';

  @override
  String get workoutYouWillNeed => 'ستحتاج';

  @override
  String workoutItemsCount(int count) {
    return '$count عناصر';
  }

  @override
  String workoutSetsCount(int count) {
    return '$count مجموعات';
  }

  @override
  String get workoutExercises => 'التمارين';

  @override
  String workoutExercisesCount(int count) {
    return '$count تمارين';
  }

  @override
  String workoutMins(int count) {
    return '$count دقيقة';
  }

  @override
  String workoutChartMinsAgo(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String get workoutPlanGenerator => 'مولّد الخطة';

  @override
  String get workoutCustomizedPlans => 'احصل على خطط مخصصة';

  @override
  String get workoutTitleRequired => 'عنوان التمرين مطلوب';

  @override
  String get workoutTime => 'الوقت';

  @override
  String get workoutStartTime => 'وقت البدء';

  @override
  String get workoutTitleField => 'عنوان التمرين';

  @override
  String get workoutOpenFromSchedule => 'افتحه من تمرين مجدول';

  @override
  String get workoutDescriptions => 'الوصف';

  @override
  String get workoutHowToDoIt => 'كيف تنفّذه';

  @override
  String workoutStepsCount(int count) {
    return '$count خطوات';
  }

  @override
  String get workoutReadMore => ' اقرأ المزيد ...';

  @override
  String get workoutReadLess => ' اقرأ أقل';

  @override
  String get workoutEasy => 'سهل';

  @override
  String workoutCaloriesBurn(int calories) {
    return '$calories سعرة حرارية محروقة';
  }

  @override
  String workoutSetNumber(int number) {
    return 'المجموعة $number';
  }

  @override
  String get workoutFullbody => 'تمرين الجسم كامل';

  @override
  String get workoutUpperbody => 'تمرين الجزء العلوي';

  @override
  String get workoutLoweBody => 'تمرين الجزء السفلي';

  @override
  String get workoutAbWorkout => 'تمرين البطن';

  @override
  String get workoutExerciseWarmUp => 'إحماء';

  @override
  String get workoutExerciseJumpingJack => 'نطّ الجاك';

  @override
  String get workoutExerciseSkipping => 'نطّ الحبل';

  @override
  String get workoutExerciseSquats => 'قرص';

  @override
  String get workoutExerciseArmRaises => 'رفع الذراعين';

  @override
  String get workoutExerciseRestAndDrink => 'راحة وشرب';

  @override
  String get workoutExerciseInclinePushUps => 'ضغطات مائلة';

  @override
  String get workoutExercisePushUps => 'ضغطات';

  @override
  String get workoutExerciseCobraStretch => 'إطالة الكوبرا';

  @override
  String get workoutItemBarbell => 'باربل';

  @override
  String get workoutItemSkippingRope => 'حبل القفز';

  @override
  String get workoutItemBottle => 'زجاجة 1 لتر';

  @override
  String get workoutDescriptionText =>
      'القفز الجاك، المعروف أيضًا بالقفزة النجمية أو القفزة الجانبية في الجيش الأمريكي، هو تمرين قفز يتم الانتقال فيه إلى وضعية تباعد الساقين القفز الجاك، المعروف أيضًا بالقفزة النجمية أو القفزة الجانبية في الجيش الأمريكي، هو تمرين قفز يتم الانتقال فيه إلى وضعية تباعد الساقين';

  @override
  String get workoutStepSpreadArmsTitle => 'افتح ذراعيك';

  @override
  String get workoutStepSpreadArmsDetail =>
      'لجعل الإيماءات أكثر ارتياحًا، مدّ ذراعيك عند بدء هذه الحركة. من دون ثني اليدين.';

  @override
  String get workoutStepRestAtToeTitle => 'ارتكز على أطراف القدم';

  @override
  String get workoutStepRestAtToeDetail =>
      'أساس هذه الحركة هو القفز. والآن ما يجب أخذه في الاعتبار هو أن تستخدم أطراف قدميك';

  @override
  String get workoutStepAdjustFootTitle => 'عدّل حركة القدم';

  @override
  String get workoutStepAdjustFootDetail =>
      'القفز الجاك ليس مجرد قفز عادي. لكن عليك أيضًا الانتباه عن قرب إلى حركة الساقين.';

  @override
  String get workoutStepClappingTitle => 'صفّق بكلتا اليدين';

  @override
  String get workoutStepClappingDetail =>
      'لا يمكن أخذ هذا ببساطة. ترى، دون أن تدرك، فإن تصفيق يديك يساعدك على الحفاظ على إيقاعك أثناء تنفيذ القفز الجاك';

  @override
  String get bmiWelcome => 'أهلاً 😊';

  @override
  String get bmiUserName => 'مصطفى';

  @override
  String get bmiHeightCm => 'الطول (سم)';

  @override
  String get bmiYourBmiIsTitle => 'مؤشر كتلة الجسم هو';

  @override
  String get bmiYourBmiIs => 'مؤشر كتلة الجسم هو ';

  @override
  String get bmiPerSquareMeter => 'كجم/م2';

  @override
  String bmiCategoryAdvice(String status, String low, String high) {
    return 'وهذا يشير إلى أن وزنك يقع في فئة $status بالنسبة للبالغين من طولك. بالنسبة لطولك، يتراوح الوزن الطبيعي من $low إلى $high كيلوجرامًا. الحفاظ على وزن صحي قد يقلل من خطر الأمراض المزمنة المرتبطة بزيادة الوزن والسمنة.';
  }

  @override
  String get bmiBandUnderweight => 'نقص الوزن';

  @override
  String get bmiBandNormal => 'طبيعي';

  @override
  String get bmiBandOverweight => 'زيادة الوزن';

  @override
  String get bmiBandObese => 'سمنة';

  @override
  String get bmiBandExtremelyObese => 'سمنة مفرطة';

  @override
  String get bmiCalculateFirst => 'احسب مؤشر كتلة الجسم أولًا';

  @override
  String get planGenerate => 'إنشاء';

  @override
  String get workoutFavorite => 'مفضلة';

  @override
  String get commonError => 'خطأ';

  @override
  String get commonSuccess => 'نجاح';

  @override
  String get commonLoading => 'جارٍ التحميل';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get commonGuest => 'زائر';

  @override
  String get aiMealHomeTitle => 'مولّد خطة الوجبات';

  @override
  String get aiMealFormTitle => 'نموذج خطة الوجبات';

  @override
  String get aiMealGenerateButton => 'إنشاء خطة الوجبات';

  @override
  String get aiSavedRequestsButton => 'الطلبات المحفوظة';

  @override
  String get aiNoSavedCalorieRequests => 'لا توجد طلبات سعرات محفوظة بعد';

  @override
  String get aiNoSavedMealPlans => 'لا توجد خطط وجبات محفوظة بعد';

  @override
  String get aiNoSavedWorkoutPlans => 'لا توجد خطط تمارين محفوظة بعد';

  @override
  String get aiMealFieldGender => 'النوع';

  @override
  String get aiMealFieldActivityLevel => 'مستوى النشاط';

  @override
  String get aiMealFieldMedicalCondition => 'الحالة الطبية';

  @override
  String get aiMealFieldAllergies => 'الحساسية';

  @override
  String get aiMealFieldMedication => 'الأدوية';

  @override
  String get aiMealFieldFitnessGoal => 'هدف اللياقة';

  @override
  String get aiMealFieldStressLevel => 'مستوى التوتر';

  @override
  String get aiMealFieldSleepPattern => 'نمط النوم';

  @override
  String get aiMealFieldSmokerStatus => 'حالة التدخين';

  @override
  String get aiMealFieldAlcoholStatus => 'حالة الكحول';

  @override
  String aiMealFieldRequired(String field) {
    return 'الرجاء إدخال $field';
  }

  @override
  String get aiMealNoPlanGenerated => 'لم يتم إنشاء خطة الوجبات';

  @override
  String get aiMealGeneratedTitle => 'خطة الوجبات المُولّدة';

  @override
  String get aiMealGeneratedSubtitle => 'بناءً على مدخلاتك';

  @override
  String get aiMealGenerateFailed => 'فشل إنشاء خطة الوجبات';

  @override
  String get aiMealSavedSuccess => 'تم حفظ خطة الوجبات بنجاح!';

  @override
  String get aiSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get aiDeleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get aiMealDeletedSuccess => 'تم حذف خطة الوجبات بنجاح!';

  @override
  String get aiWorkoutHomeTitle => 'مولّد خطة التمارين';

  @override
  String get aiWorkoutFormTitle => 'نموذج خطة التمارين';

  @override
  String get aiWorkoutGenerateButton => 'إنشاء خطة التمارين';

  @override
  String get aiWorkoutFieldGoal => 'الهدف';

  @override
  String get aiWorkoutFieldFitnessLevel => 'مستوى اللياقة';

  @override
  String get aiWorkoutFieldDays => 'الأيام';

  @override
  String get aiWorkoutFieldHours => 'الساعات';

  @override
  String get aiWorkoutFieldHealthCondition => 'الحالة الصحية';

  @override
  String get aiWorkoutFieldRoutine => 'الروتين';

  @override
  String aiWorkoutFieldRequired(String field) {
    return 'الرجاء إدخال $field';
  }

  @override
  String get aiWorkoutNoPlanGenerated => 'لم يتم إنشاء خطة تمارين';

  @override
  String get aiWorkoutGeneratedTitle => 'خطة التمارين المُولّدة';

  @override
  String get aiWorkoutGeneratedSubtitle => 'بناءً على مدخلاتك';

  @override
  String get aiWorkoutGenerateFailed => 'فشل إنشاء خطة التمارين';

  @override
  String get aiWorkoutSavedSuccess => 'تم حفظ خطة التمارين بنجاح!';

  @override
  String get aiWorkoutDeletedSuccess => 'تم حذف خطة التمارين بنجاح!';

  @override
  String get aiCaloriesCaptureImage => 'التقاط صورة';

  @override
  String get aiCaloriesLoadGallery => 'تحميل من المعرض';

  @override
  String get aiCaloriesNoImageSelected => 'لم يتم اختيار أي صورة';

  @override
  String get aiCaloriesAnalysisFailed => 'تعذر تحليل الصورة. حاول مرة أخرى.';

  @override
  String get aiCaloriesRequestSaved => 'تم حفظ الطلب بنجاح';

  @override
  String get aiCaloriesRequestDeleted => 'تم حذف الطلب بنجاح';

  @override
  String get aiCaloriesSugar => 'السكر';

  @override
  String get aiCaloriesProtein => 'البروتين';

  @override
  String get aiCaloriesFibers => 'الألياف';

  @override
  String get aiCaloriesFats => 'الدهون';

  @override
  String get aiCaloriesNoValues => 'لم يتم العثور على قيم غذائية';

  @override
  String get aiNutritionInformationTitle => 'المعلومات الغذائية';

  @override
  String get profileAchievementsTitle => 'الإنجازات';

  @override
  String get profileAchievementsEmpty => 'لا توجد إنجازات بعد — واصل!';

  @override
  String get profileAchievementUnlocked => 'مُفتح';

  @override
  String get profileAchievementLocked => 'مقفل';

  @override
  String get profileAchievementHydration => 'الترطيب';

  @override
  String get profileAchievementHydrationDesc => 'اشرب 2.0 لتر من الماء اليوم';

  @override
  String profileAchievementHydrationProgress(String liters, String goal) {
    return '$liters من $goal لتر اليوم';
  }

  @override
  String get profileAchievementFirstWorkout => 'أول تمرين';

  @override
  String get profileAchievementFirstWorkoutDesc => 'جدولة تمرين اليوم';

  @override
  String get profileAchievementWorkoutFinisher => 'إنهاء التمارين';

  @override
  String get profileAchievementWorkoutFinisherDesc => 'إكمال تمرين مجدول';

  @override
  String get profileAchievementMealLogger => 'تسجيل الوجبات';

  @override
  String get profileAchievementMealLoggerDesc => 'سجّل وجبة اليوم';

  @override
  String get profileAchievementSleepPlanner => 'منظّم النوم';

  @override
  String get profileAchievementSleepPlannerDesc => 'إنشاء منبه نوم';

  @override
  String get profileMemberLabel => 'عضو نوتري فيكس';

  @override
  String get profileEditButton => 'تعديل';

  @override
  String get profileDefaultAge => '23 عامًا';

  @override
  String profileAgeYears(int years) {
    return '$years عامًا';
  }

  @override
  String get profileNotificationOn => 'الإشعارات مفعّلة';

  @override
  String get profileNotificationOff => 'الإشعارات متوقفة';

  @override
  String get privacyDataWeCollect => 'البيانات التي نجمعها';

  @override
  String get privacyDataWeCollectBody =>
      'بيانات الملف الشخصي، ومدخلات اللياقة وخطة الوجبات، وصور ماسح السعرات، وأوقات تذكير الأدوية التي تُدخلها في التطبيق.';

  @override
  String get privacyLocalStorage => 'التخزين المحلي';

  @override
  String get privacyLocalStorageBody =>
      'يُحفظ سجلّك وإعداداتك على هذا الجهاز باستخدام التخزين المحلي على الجهاز. تبقى هذه البيانات على الجهاز ما لم ترسلها某一 ميزة إلى خدمة خارجية.';

  @override
  String get privacyAiProcessing => 'معالجة الذكاء الاصطناعي';

  @override
  String get privacyAiProcessingBody =>
      'تُرسل النصوص والصور إلى River AI لإنشاء خطط التمارين وخطط الوجبات ونتائج التغذية. تجنّب مشاركة بيانات حساسة لا تريد معالجة مزوّد ذكاء اصطناعي خارجي.';

  @override
  String get privacyFirebase => 'Firebase';

  @override
  String get privacyFirebaseBody =>
      'يتم التعامل مع مصادقة الحساب وبيانات الملف الشخصي عبر Firebase. الوصول مقصور على المستخدم المسجّل الدخول.';

  @override
  String get privacyRetention => 'الاحتفاظ بالحذف';

  @override
  String get privacyRetentionBody =>
      'يمكنك حذف البيانات المحلية في أي وقت بمحو بيانات التطبيق من إعدادات جهازك أو بإلغاء تثبيت التطبيق. لطلب حذف البيانات المرتبطة بحسابك، تواصل معنا.';

  @override
  String get privacyContact => 'التواصل';

  @override
  String get privacyContactBody =>
      'يمكن إرسال الأسئلة حول هذه السياسة أو طلبات حذف البيانات إلى support@nutrifix.app.';

  @override
  String get reminderMedicineNameTitle => 'اسم الدواء';

  @override
  String get reminderMedicineNameHint => 'أدخل اسم الدواء';

  @override
  String get reminderDosageMgTitle => 'الجرعة بالملليجرام';

  @override
  String get reminderDosageMgHint => 'أدخل الجرعة بالملليجرام';

  @override
  String get reminderMedicineTypeTitle => 'نوع الدواء';

  @override
  String get reminderIntervalSelectionTitle => 'اختيار الفاصل الزمني';

  @override
  String get reminderStartingTimeTitle => 'وقت البدء';

  @override
  String get reminderCouldNotSchedule => 'تعذّر جدولة التذكير';

  @override
  String get reminderCouldNotSave => 'تعذّر حفظ الدواء. حاول مرة أخرى.';

  @override
  String get reminderEnableNotifications =>
      'فعّل الإشعارات من الإعدادات لاستلام التذكيرات';

  @override
  String get exactAlarmDenial =>
      'فعّل التنبيهات الدقيقة من الإعدادات عشان تذكيرات الأدوية توصلك في وقتها.';

  @override
  String exactAlarmSkippedReminders(String names) {
    return 'تذكيرات $names متجدولتش لأن التنبيهات الدقيقة مقفولة. فعّل التنبيهات الدقيقة من الإعدادات.';
  }

  @override
  String get reminderErrorNameRequired => 'الرجاء إدخال اسم الدواء';

  @override
  String get reminderErrorNameDuplicate => 'اسم الدواء موجود بالفعل';

  @override
  String get reminderErrorDosageRequired => 'الرجاء إدخال الجرعة المطلوبة';

  @override
  String get reminderErrorIntervalRequired =>
      'الرجاء اختيار الفاصل الزمني للتذكير';

  @override
  String get reminderErrorStartTimeRequired => 'الرجاء اختيار وقت بدء التذكير';

  @override
  String reminderNotificationTitle(String name) {
    return 'تذكير: $name';
  }

  @override
  String get reminderNotificationBody => 'حان وقت تناول دوائك حسب الجدول';

  @override
  String reminderNotificationBodyWithType(String type) {
    return 'حان وقت تناول $type حسب الجدول';
  }

  @override
  String get reminderMedicineTypeField => 'نوع الدواء ';

  @override
  String get reminderNotSpecified => 'غير محدد';

  @override
  String get reminderDoseIntervalTitle => 'فاصل الجرعات';

  @override
  String reminderDoseIntervalInfo(String interval, String frequency) {
    return 'كل $interval ساعات   | $frequency';
  }

  @override
  String get reminderOneTimeADay => 'مرة واحدة في اليوم';

  @override
  String reminderTimesADay(int count) {
    return '$count مرات في اليوم';
  }

  @override
  String get reminderStartTimeTitle => 'وقت البدء';

  @override
  String get reminderDosageFieldTitle => 'الجرعة';

  @override
  String get reminderIntervalPrompt => 'ذكّرني كل';

  @override
  String get reminderIntervalHint => 'اختر فاصلًا زمنيًا';

  @override
  String get reminderIntervalHour => ' ساعة';

  @override
  String get reminderIntervalHours => ' ساعات';

  @override
  String get homeNextAlarm => 'المنبه التالي';

  @override
  String get mainTabWorkout => 'التمارين';

  @override
  String get waterAddGlass => '+250 مل';

  @override
  String get waterRemoveGlass => '-250 مل';

  @override
  String get loginInvalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get loginCouldNotSignIn => 'تعذّر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get loginSuccessToast => 'تم تسجيل الدخول 🌝';

  @override
  String get loginInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get registerSuccessToast => 'تم بنجاح ';

  @override
  String get registerOperationNotAllowed => 'العملية غير مسموح بها.';

  @override
  String get registerUserDisabled => 'تم تعطيل حساب المستخدم.';

  @override
  String get registerCouldNotCreate => 'تعذّر إنشاء الحساب. حاول مرة أخرى.';

  @override
  String get profileCouldNotSave => 'تعذر حفظ ملفك الشخصي. حاول مرة أخرى.';

  @override
  String get profileCouldNotResetData => 'تعذر مسح بياناتك. حاول مرة أخرى.';

  @override
  String get profileNotSet => 'غير محدد';

  @override
  String get profileLogoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get profileLogoutConfirmMessage =>
      'سيتم تسجيل خروجك ومسح بيانات هذا الحساب من هذا الجهاز.';

  @override
  String get profileCouldNotSignOut => 'تعذّر تسجيل الخروج. حاول مرة أخرى.';

  @override
  String get forgotPasswordTitle =>
      'الرجاء إدخال بريدك الإلكتروني لإرسال رابط إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordEmailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get forgotPasswordEmailRequired => 'الرجاء إدخال بريدك الإلكتروني';

  @override
  String get forgotPasswordSendButton => 'إرسال';

  @override
  String get forgotPasswordCheckEmail => ' تحقق من بريدك الإلكتروني';

  @override
  String get forgotPasswordInvalidEmail => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get forgotPasswordCouldNotSend =>
      'تعذّر إرسال رابط إعادة التعيين. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get forgotPasswordOfflineUnavailable =>
      'إعادة تعيين كلمة المرور غير متاحة في وضع عدم الاتصال.';

  @override
  String get verifyEmailTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String get verifyEmailMessage =>
      'لم يتم التحقق من بريدك الإلكتروني بعد. تحقّق من صندوق الوارد أو أعد إرسال رسالة التحقق.';

  @override
  String get resendVerification => 'إعادة إرسال الرسالة';

  @override
  String get verificationSent => 'تم إرسال رسالة التحقق.';

  @override
  String get verificationCouldNotSend =>
      'تعذّر إرسال رسالة التحقق. حاول مرة أخرى.';

  @override
  String get verifyEmailAlreadyVerified => 'لقد تحقّقت من بريدي الإلكتروني';

  @override
  String get verificationRequired => 'يرجى تأكيد بريدك الإلكتروني للمتابعة';

  @override
  String get aiModelLabel => 'نموذج الذكاء الاصطناعي';

  @override
  String validationFieldRequired(String field) {
    return '$field مطلوب';
  }

  @override
  String get validationInvalidEmailAddress =>
      'صيغة البريد الإلكتروني غير صحيحة';

  @override
  String get validationEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get validationPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get validationPasswordMinLength =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get validationPasswordUppercase =>
      'يجب أن تحتوي كلمة المرور على حرف كبير واحد على الأقل';

  @override
  String get validationPasswordLowercase =>
      'يجب أن تحتوي كلمة المرور على حرف صغير واحد على الأقل';

  @override
  String get validationPasswordNumber =>
      'يجب أن تحتوي كلمة المرور على رقم واحد على الأقل';

  @override
  String get validationPasswordSpecial =>
      'يجب أن تحتوي كلمة المرور على رمز خاص واحد على الأقل';

  @override
  String get validationPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get validationPhoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get validationPhoneMinLength =>
      'يجب أن يكون رقم الهاتف 11 رقمًا على الأقل';

  @override
  String get validationPhoneMaxLength =>
      'يجب أن يكون رقم الهاتف 11 رقمًا كحد أقصى';

  @override
  String get validationNameRequired => 'الاسم مطلوب';

  @override
  String get validationNameMinLength => 'يجب أن يكون الاسم 3 أحرف على الأقل';

  @override
  String get validationAgeRequired => 'العمر مطلوب';

  @override
  String get validationAgeNumber => 'يجب أن يكون العمر رقمًا';

  @override
  String get validationAgeMin => 'يجب أن يكون العمر 16 عامًا على الأقل';

  @override
  String get validationHeightRequired => 'الطول مطلوب';

  @override
  String get validationHeightNumber => 'يجب أن يكون الطول رقمًا';

  @override
  String get validationHeightMin => 'يجب أن يكون الطول 50 سم على الأقل';

  @override
  String get validationHeightMax => 'يجب أن يكون الطول 250 سم كحد أقصى';

  @override
  String get validationWeightRequired => 'الوزن مطلوب';

  @override
  String get validationWeightNumber => 'يجب أن يكون الوزن رقمًا';

  @override
  String get validationDoseRequired => 'الجرعة مطلوبة';

  @override
  String get validationDoseNumber => 'يجب أن تكون الجرعة رقمًا';

  @override
  String get validationDoseMin => 'يجب أن تكون الجرعة 1 على الأقل';

  @override
  String get validationDoseMax => 'يجب أن تكون الجرعة 10 كحد أقصى';

  @override
  String get validationDateRequired => 'التاريخ مطلوب';

  @override
  String get validationDateNumber => 'يجب أن يكون التاريخ رقمًا';

  @override
  String get validationCountryRequired => 'الدولة مطلوبة';

  @override
  String get validationCountryMinLength =>
      'يجب أن تكون الدولة 3 أحرف على الأقل';

  @override
  String get aiCaloriesScannerTitle => 'ماسح تقدير السعرات';

  @override
  String get aiMealResultTitle => 'نتيجة خطة الوجبات';

  @override
  String get aiWorkoutResultTitle => 'نتيجة خطة التمارين';

  @override
  String get commonSelectPage => 'اختر الصفحة';

  @override
  String get reminderSelectTime => 'اختر الوقت';

  @override
  String reminderEveryNHour(String interval) {
    return 'كل $interval ساعة';
  }

  @override
  String foodStepNumber(String number) {
    return 'الخطوة $number';
  }

  @override
  String get homeNormalWeightHint => 'لديك وزن طبيعي';

  @override
  String get homeBmiAddMeasurements => 'أضف طولك ووزنك لعرض مؤشر كتلة الجسم';

  @override
  String get homeBmiUnderweight => 'نقص في الوزن';

  @override
  String get homeBmiOverweight => 'زيادة في الوزن';

  @override
  String get homeBmiObese => 'سمنة';

  @override
  String get homeBmiExtremelyObese => 'سمنة مفرطة';

  @override
  String get activityOneMinuteAgo => 'منذ دقيقة تقريبًا';

  @override
  String get notificationLunchTitle => 'حان وقت الغداء';

  @override
  String get notificationLowerBodyWorkoutTitle => 'لا تفوّت تمرين الجزء السفلي';

  @override
  String get notificationAddMealsTitle => 'هيّا نضيف وجبات اليوم';

  @override
  String get notificationWorkoutFinishedTitle => 'تهانينا، لقد أنهيت التمرين..';

  @override
  String get notificationMissedWorkoutTitle =>
      'عفوًا، لقد فاتك تمرين الجزء السفلي..';

  @override
  String get notificationThreeHoursAgo => 'منذ 3 ساعات تقريبًا';

  @override
  String get notificationDateTwentyNineMay => '29 مايو';

  @override
  String get notificationDateEightApril => '8 أبريل';

  @override
  String get aiCaloriesNutritionValues => 'قيم التغذية';

  @override
  String homeMinsAgo(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String workoutRowCaloriesBurn(String calories) {
    return '$calories سعرة حرارية محروقة';
  }

  @override
  String workoutRowDurationMinutes(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get darkMode => 'الوضع الليلي';

  @override
  String get selectViewExploreTitle => 'استكشف';

  @override
  String get selectViewExploreSubtitle => 'وحدات وميزات NutriFix';

  @override
  String get cameraNavChooseFeatureTitle => 'اختر ميزة';

  @override
  String get selectViewHomeDesc => 'ملخص نشاطك اليومي ونظرة عامة على أيضك';

  @override
  String get selectViewWorkoutDesc => 'خطط تدريب مخصصة وتسجيل التمارين';

  @override
  String get selectViewMealDesc => 'أهداف تغذية مخصصة وجدول غذائي';

  @override
  String get selectViewSleepDesc => 'تحليل الراحة ومؤشرات التعافي';

  @override
  String get selectViewProgressDesc =>
      'معايير حيوية ورسوم بيانية لمحطات التقدم';

  @override
  String get selectViewCaloriesDesc => 'حساب دقيق للطاقة المكتسبة والمستهلكة';

  @override
  String get selectViewReminderDesc =>
      'تنبيهات مجدولة للوجبات والماء والتمارين';

  @override
  String get manualHealthEnterSteps => 'أدخل الخطوات';

  @override
  String get manualHealthEnterHeartRate => 'أدخل معدل ضربات القلب';

  @override
  String get manualHealthValue => 'القيمة';

  @override
  String get manualHealthDate => 'التاريخ';

  @override
  String get manualHealthInvalidSteps => 'أدخل رقماً صحيحاً غير سالب';

  @override
  String get manualHealthInvalidHeartRate =>
      'يجب أن يكون معدل ضربات القلب بين 30 و250 نبضة في الدقيقة';

  @override
  String get manualHealthFutureDate => 'لا يمكن أن يكون التاريخ في المستقبل';

  @override
  String get hiberNoteTitle => 'التذكيرات ممكن تتأخر على هذا الهاتف';

  @override
  String get hiberNoteBody =>
      'اسمح لـNutriFix بالعمل في الخلفية من إعدادات البطارية أو Phone Master.';

  @override
  String get hiberNoteOpenSettings => 'افتح الإعدادات';

  @override
  String get hiberNoteDismiss => 'إخفاء';

  @override
  String get exerciseBrowserTitle => 'مكتبة التمارين';

  @override
  String get wgerCreditsTitle => 'حقوق بيانات التمارين';

  @override
  String get wgerCreditsBody =>
      'التمارين والأوصاف والصور الموجودة في هذه المكتبة مصدرها WGER ‏(wger.de) ومنشورة بموجب رخصة المشاع الإبداعي: النسب للمصدر مع المشاركة بالمثل 4.0 (CC-BY-SA 4.0). النص الكامل للرخصة: creativecommons.org/licenses/by-sa/4.0';

  @override
  String get wgerCreditsContinue => 'متابعة';

  @override
  String get wgerSearchHint => 'ابحث عن تمرين';

  @override
  String get wgerNoResults => 'لا توجد تمارين مطابقة.';

  @override
  String get wgerNoImage => 'لا توجد صورة متاحة';

  @override
  String get offCreditsBody =>
      'بيانات الطعام في بحث الوجبات مصدرها Open Food Facts ‏(world.openfoodfacts.org) ومنشورة بموجب رخصة Open Data Commons Attribution License (ODbL 1.0). النص الكامل للرخصة: opendatacommons.org/licenses/odbl';

  @override
  String get foodBarcodeHint => 'أدخل باركود أو الصقه';

  @override
  String get foodBarcodeSearch => 'بحث بالباركود';

  @override
  String get foodSearchResults => 'النتائج';

  @override
  String get foodBasisPer100g => 'لكل 100 جرام';

  @override
  String get foodBasisPerServing => 'للحصة الواحدة';

  @override
  String get foodMacroProtein => 'بروتين';

  @override
  String get foodMacroCarbs => 'كربوهيدرات';

  @override
  String get foodMacroFat => 'دهون';

  @override
  String foodKcalLine(String value, String basis) {
    return '$value سعرة حرارية · $basis';
  }

  @override
  String foodGramsLine(String label, String value, String basis) {
    return '$label · $value جرام · $basis';
  }

  @override
  String foodServingLine(String value) {
    return 'حجم الحصة: $value';
  }
}
