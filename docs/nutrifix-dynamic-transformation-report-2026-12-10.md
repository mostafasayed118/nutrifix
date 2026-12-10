# تقرير التحول الديناميكي في Nutrifix

## (0) قرارات المالك والبوابات الحاكمة وحالة البداية

قرارات المالك بتاريخ 2026-12-10 هي المواصفة الملزمة ومش بتُعاد إعادة تقريرها: قاعدة البيانات المحلية Drift (SQLite) كاشًا محليًا يبدأ skeletal، والبديل الأخف Hive CE بس لو Drift طلع غير قابل للعمل، وIsar ممنوع لأنه غير مُصان. الـbackend يفضل Firebase (Auth وFirestore) وممنوع أي custom backend (Next.js وLaravel وGo وRust وغيرهم) وممنوع أي تكلفة مدفوعة. مصدر التمارين الأساسي WGER، وExerciseDB مش مصدر أساسي لأنه محدود. الأكل من Open Food Facts للأغذية المعبأة وUSDA FoodData Central للأغذية العامة. الترتيب إلزامي: Phase 1 عقود تخزين على AppStorage، وبعدها Phase 2 هجرة Drift، وبعدها Phase 3 متصفح WGER، وبعدها Phase 4 بحث الأكل، وبعدها Phase 5 مزامنة الخطط، وبعدها Phase 6 جاهزية المتجر.

البوابات الحاكمة اللي وقفت أي مرحلة عندها بتتسجل blocked من غير أي التفاف:

- (i) بحث Open Food Facts بعشرة طلبات في الدقيقة بس، فتصميم تجربة البحث لازم يشتغل بالميزانية دي (debounce وكاش على الأقل) وممنوع نداء البحث مع كل ضغطة.
- (ii) التزام ODbL share-alike قرار ترخيص صريح للمالك، ولازم يتحل من المالك قبل أي ingestion لبيانات Open Food Facts، ولو المالك ما قبلهوش بيتم تنفيذ مرحلة الأكل بـUSDA بس وOFF بتتسجل blocked.
- (iii) مفتاح USDA ممنوع يشحن جوة الـbinary، وUSDA blocked لحد ما يوجد proxy على مستوى edge أو host، ومش Cloud Function على Spark لأنها غير متاحة (gate iv). لو مفيش proxy بيتم تنفيذ المرحلة بـOFF بس بشرط gate ii، وإلا USDA blocked.
- (v) إسناد CC-BY-SA لبيانات WGER لازم يكون في شاشة credits ظاهرة قبل عرض أي بيانات WGER للمستخدمين.
- (vi) وسائط الطرف الثالث بتتشار بالإشارة لروابط الـAPI بس وممنوع إعادة استضافتها، وFirebase Storage مش بيُستخدم لوسائط WGER أو ExerciseDB، ووسائط المالك نفسه (زي صور التقدم) بس هي اللي ممكن تستخدمه.

حالة البداية STEP 0 متقاسة حيًا: الفرع `fix/nutrifix-p30-collision-semantics-wave` عند `81052d560e71e6732e77e278dc28682ce83cd1ee`، و`git status --porcelain` فيه سطر واحد بس هو الملف غير المتتبع الموجود من قبل `docs/nutrifix-master-audit-report-2026-12-07.md`. تخطي الأساس الميكانيكي فشل لأن الشجرة مش فارغة في الـporcelain ولأن سطري `FULL_SUITE: PASS` و`REVIEW: ACCEPT` بصيغتهما المطلوبة مش موجودين في تقرير P29، فالتشغيل الأساسي الكامل كان إلزاميًا واتعمل على `81052d5` قبل أي كود: 930 ناجحًا وصفر فشل وتغطية `LH=11168 LF=13404 PCT=83.32`، مطابقة لرقم البرومبت. Flutter المستخدم 3.47.5 من الـPATH. فرع العمل `fix/nutrifix-dynamic-transformation` اتعمل من `81052d5`. جزء P30 من Phase 1 اتخطى لأنه مكتمل أصلًا عند هذا الـHEAD (التقرير `docs/nutrifix-p30-collision-semantics-report-2026-12-10.md`) وبدأت Phase 1 بـP31 وP34.

## (1) المراحل

### Phase 1: عقد التخزين على AppStorage (P31 وP34، وبP30 متخطى لأنه مكتمل)

اللي اتعمل:

- P31 نسخة واحدة وحارس جيل على مستوى المخزن: `SavedPlanStore` في `lib/core/ai/saved_plan_store.dart` بقى عنده عداد جيل و`invalidate()`، وعمليات `save` و`deleteAt` بتاخد نسخة من الجيل وبتستنى `ensureReady` وبعدها لو الجيل اتغير بترمي `StateError` من غير أي كتابة، واسترجاع الـrollback عند فشل الكتابة بقى مشروط بنفس الجيل عشان عملية قديمة ما ترجعش snapshot الحساب القديم بعد تبديل الحساب. الـviewmodels ما بقتش تبني store جديد عند كل getter، بل بتقرأ provider واحد لكل خط (`mealSavedPlanStoreProvider` في `lib/river_meal/features/viewmodels/meal_plan_viewmodel.dart` و`workoutSavedPlanStoreProvider` في `lib/river_workout/features/viewmodels/workout_plan_viewmodel.dart`) بنفس نمط providers الخدمات الموجود في المشروع، وكل نسخة regenerated عند `clearAccountState` بتعدي `invalidate()` للـstore المشترك. الـseam `writeOverride` بقى حقلًا قابلًا للتعديل على الـstore وبيتزامن من الـviewmodel عند كل وصول، فتيستات الـ`writeOverride` الموجودة بتوقيتها الحالي (بتتضبط بعد بناء الـVM) فضلت خضراء من غير تعديل. مسار النجاح العادي ثابت: نفس القيم المرجعة ونفس البيانات المخزنة ونفس ترتيب الخطط.
- P34 جرد وسياسة موحدة للحاوية التالفة. السياسة الموحدة الواحدة: رمي الحاوية التالفة، وتسجيلها في Log، والبدء فارغًا، وأول كتابة ناجحة بعدها بتكتب الشكل النظيف من جديد. فساد العناصر المفردة جوة حاوية سليمة الشكل بيُستبعد عنصرًا عنصرًا مع تسجيله والاحتفاظ بالعناصر السليمة زي ما كان (وده السلوك الموجود أصلًا في أغلب المخازن). الجرد والفجوات اللي اتقفلت:
  - `SnapshotEntryStore` في `lib/core/storage/snapshot_entry_store.dart` (مفاتيح `workoutSchedule` و`mealSchedule` و`sleepAlarms` و`progressPhotos`): الحاوية غير الـList كانت بتتتجاهل في صمت، بقى يتسجل وتبدأ فارغة.
  - `MedicineController` في `lib/core/controller/medicine_controller.dart` بمفتاح `medicines`: الـcast الأعمى على الحاوية كان بيخلي الـload يحتفظ بالحالة القديمة والـadd يرجع `false`، بقى الحاوية غير الـList بتترمي وتتسجل وتبدأ فارغة، والعناصر غير النصية في قائمة سليمة الشكل بتستبعد وتتسجل. فساد العنصر المفرد النصي كان أصلًا بيُستبعد وبيتسنتر (sanitize) وفضل زي ما هو.
  - `ManualHealthStore` في `lib/core/settings/manual_health_store.dart` بمفتاح `manualHealthEntries`: الحاوية غير الـMap كانت بترجع فارغة في صمت، بقى بتتسجل.
  - `SavedPlanStore` بمفتاحي `mealPlans` و`workoutPlans`: قراءة الحاوية التالفة أصلًا بترجع فارغة وبتتسجل من مسار الـcatch الموجود، فما احتاجتش تغيير منطق وتيستها الموجود أثبت السياسة.
  - `DailyTargetStore` في `lib/view/home/daily_target_store.dart` بمفتاح `dailyWorkoutTarget`: الحاوية غير الـMap كانت بتتتجاهل في صمت، بقى يتسجل.
  - `NotificationHistoryStore` في `lib/notification/notification_history_store.dart` بمفتاح `notificationHistory`: الحاوية غير الـList كانت بتتتجاهل في صمت، بقى يتسجل.
  - `LocalProfile` في `lib/core/settings/local_profile.dart` بمفتاح `localProfile`: الحاوية غير الـMap كانت بترجع فارغة في صمت، بقى يتسجل.
  - المخازن المفردة القيمة (`AiModelStore` و`LocaleController` و`ThemeController` وموافقة الذكاء الاصطناعي) مش حاويات مجموعات، فسياسة الحاوية ما بتنطبقش عليها ومساراتها الحالية للقراءة الفاسدة (رجوع للافتراضي مع تسجيل) فضلت زي ما هي من غير تغيير.

التيستات ونتائجها:

- تيستات P31 جديدة في `test/core/ai/saved_plan_store_generation_test.dart`: على الكود القديم فشلت كومبايل أولًا (الـproviders والـ`invalidate` والـ`writeOverride` القابل للتعديل مش موجودين)، وبعد إضافة سطح الـAPI بس من غير منطق الحارس ظهر فشل سلوكي حقيقي (الـVM كان بيبني نسخًا مختلفة، وعمليتا save وdelete القديمتان كانتا بتكملان عادي)، وعلى الكود النهائي 6 من 6 خضراء: نسخة واحدة لكل provider ولكل VM، وحفظ وحذف بدآ قبل الإبطال لا يستطيعان الالتزام بعده ولا يلمسان التخزين، وعمليات جديدة بعد الإبطال تكمل عادي، والـ`writeOverride` المتغير بيتشاور عند كل كتابة.
- تيستات P34 جديدة في `test/core/storage/corrupted_container_policy_test.dart` (5 تيستات: الحاوية التالفة في المخزن المشترك والاحتفاظ بالعناصر السليمة و`ManualHealthStore` و`DailyTargetStore` و`NotificationHistoryStore`) وفي `test/core/controller/medicine_controller_test.dart` (تيستان جديدان للحاوية التالفة في الأدوية). على الكود القديم: تيستا الأدوية فشلا سلوكيًا (`load` احتفظ بالدواء القديم بدل البدء فارغًا، و`updateMedicineList` رجع `false` بدل التخلص من الحاوية التالفة والكتابة النظيفة)، وباقي تيستات السياسة نجحت على الكود القديم لأن سلوك رمي الحاوية كان موجودًا أصلًا من غير تسجيل، فهي تيستات توصيف وتثبيت للسياسة في كل store مش ادعاء RED لها. على الكود النهائي كلها خضراء.
- التشغيل المركز للمرحلة (الأمر: `flutter test test/core test/river_meal test/river_workout test/view/home test/notification test/view/reminder test/integration --no-pub`): 489 ناجحًا وصفر فشل. `test/app` غير موجود فما اتضمنش. فحص الكود المشترك اشتغل لأن التغييرات في `lib/core`، فالتشغيل الشامل إلزامي واتعمل.
- التحليل: `flutter analyze --no-pub` أعطى `No issues found`. الفورمات: `dart format --set-exit-if-changed` على الملفات المعدلة أعطى `Formatted 12 files (0 changed)`.
- التشغيل الشامل لنهاية المرحلة: 943 ناجحًا وصفر فشل (930 أساسًا و13 تيستًا جديدًا بالصافي)، وتغطية `LH=11225 LF=13463 PCT=83.38` فوق أرضية 70.0. حقل القياس: `full suite run after last code change: yes` عند الـsha `81052d560e71e6732e77e278dc28682ce83cd1ee` (رأس الفرع وقت القياس قبل التزام المرحلة). ملف `coverage/lcov.info` بيُعاد توليده في كل تشغيل شامل وهو مستبعد من `.gitignore` بالقاعدة `/coverage/` فمش داخل في أي التزام.

اللي ما اتعملش في المرحلة دي وليه: محاولة استرجاع كاش `get_storage` القديم ما اتعملتش لأنه معتبر مفقودًا بتصريح البرومبت نفسه. تعديلات الـlogging في المخازن اللي كانت بترمي الحاوية التالفة في صمت اتعملت من غير تيستات التقاط Log لأن الـ`AppLogger` بيطبع على `debugPrint` من غير seam اختبار، فالتثبيت السلوكي (رمي وبدء فارغ وكتابة نظيفة بعدها) هو اللي أثبتته التيستات واتسجلت من قراءة الكود.
