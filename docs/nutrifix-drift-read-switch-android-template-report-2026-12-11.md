# تقرير إغلاق فجوتَي حملة التحويل الديناميكي: تبديل قراءة Drift وترقية قالب أندرويد

التاريخ: 2026-12-11
الفرع: `fix/nutrifix-drift-read-switch-android-template`
النوع: التزامان محليان (واحد لكل جزء)، بدون push أو PR أو merge أو tag.

## الخطوة صفر: حالة البداية المقاسة

- الفرع عند البدء: `fix/nutrifix-dynamic-transformation`
- الـHEAD عند البدء: `2b14c2d6209aaa33368dbd1d65f6cdeb739a08e2`
- الـporcelain عند البدء: ملف واحد غير متتبع فقط، وهو `docs/nutrifix-master-audit-report-2026-12-07.md` (موجود من قبل، تُرك كما هو ولم يُلمس).
- فحص تخطي خط الأساس بخمسة شروط فشل ميكانيكيًا: الـporcelain غير فارغ، والتقرير المسمى لا يحتوي سطر `FULL_SUITE: PASS` ولا سطر `REVIEW: ACCEPT` بالصيغة المطلوبة. لذلك كان تشغيل خط الأساس الكامل إلزاميًا.
- خط الأساس المقاس حيًا عند `2b14c2d`: **973 ناجحة، 0 فاشلة**.
- فرع العمل أُنشئ من `2b14c2d`: `fix/nutrifix-drift-read-switch-android-template`.

## الجزء أ: اكتمال تبديل قراءة Drift للمخازن المهاجرة

### الجرد (مقاس من `git grep` عند `2b14c2d` على `lib/`)

المخازن المهاجرة في Phase 2 (`kMigratedStoreKeys` + بادئة `water_*`): `mealPlans`، `workoutPlans`، `medicines`، `manualHealthEntries`، `localProfile`، `dailyWorkoutTarget`، `localAuthUsers`، `localAuthSession`، وكل مفتاح يبدأ بـ `water_`.

مواقع القراءة والكتابة قبل التبديل، مجمعة بالمخزن (قراءة = R، كتابة = W، كلاهما = RW):

| المخزن | الموقع عند `2b14c2d` | النوع |
|---|---|---|
| mealPlans | `lib/river_meal/features/viewmodels/meal_plan_viewmodel.dart:62,76` عبر `storageProvider` | RW |
| workoutPlans | `lib/river_workout/features/viewmodels/workout_plan_viewmodel.dart:67,80` عبر `storageProvider` | RW |
| mealPlans وworkoutPlans | `lib/core/ai/saved_plan_store.dart:16` (الافتراضي `AppStorage()`) | RW |
| water_* | `lib/core/controller/water_controller.dart:79,85,156` عبر `storageProvider` | RW |
| medicines | `lib/core/controller/medicine_controller.dart:64` (الافتراضي `AppStorage()`) | RW |
| manualHealthEntries | `lib/core/settings/manual_health_store.dart:11` (الافتراضي `AppStorage()`) | RW |
| localProfile | `lib/core/settings/local_profile.dart:15,37,46` | RW |
| localProfile | `lib/view/home/dashboard_stats.dart:146` | R |
| dailyWorkoutTarget | `lib/view/home/daily_target_store.dart:35,36,72` | RW |
| localAuthUsers وlocalAuthSession | `lib/core/auth/local_auth.dart:31` (`_box`) | RW |
| كل المفاتيح (المسح) | `lib/core/settings/user_data_reset.dart:64,168` | RW |
| كل المفاتيح (الخيط) | `lib/app/composition/service_providers.dart:28-29` (`storageProvider`) | RW |
| التهيئة والهجرة | `lib/main.dart:74,84` | RW |

المخازن غير المهاجرة قبل التبديل (تبقى كما هي، انظر بند المتبقي):

| المخزن | الموقع عند `2b14c2d` | النوع |
|---|---|---|
| workoutSchedule، mealSchedule، sleepAlarms، progressPhotos | `lib/core/storage/snapshot_entry_store.dart:89,93,244,272` | RW |
| notificationHistory | `lib/notification/notification_history_store.dart:148,235,239,316` | RW |
| darkMode | `lib/core/settings/theme_controller.dart:42,51,66` عبر `storageProvider` | RW |
| appLocale | `lib/core/settings/locale_controller.dart:40,49,63` عبر `storageProvider` | RW |
| aiConsentAccepted | `lib/core/settings/ai_consent.dart:21,58` | RW |
| river_ai_model | `lib/core/settings/ai_model_store.dart:14,27,44` | RW |
| onBoarding | `lib/core/auth/auth_controller.dart:132`، `lib/view/on_boarding/on_boarding_view.dart:55`، `lib/view/on_boarding/started_view.dart:21`، `lib/view/on_boarding/splash_view.dart:41` | RW |
| nutritionRequests | `lib/river_calories/features/viewmodels/nutrition_controller.dart:54` وما حوله (قراءة `252`، كتابة `272`، كتابة ذاكرة `175,204`) | RW |
| profileNotificationEnabled | `lib/view/profile/profile_view.dart:49,57` | RW |
| hiberNoteDismissed | `lib/view/home/notification_view.dart:39,53` | RW |
| wgerCreditsAccepted | `lib/view/workout_tracker/exercise_browser/credits_screen.dart:10,11,25` | RW |
| مفتاح مسح الحساب المعلق | `lib/core/settings/user_data_reset.dart` (مفتاح `pendingAccountWipe`) | RW |

### ما تم تبديله، مخزنًا مخزنًا

التصميم المختار: كلاس جديد `DriftStorage implements Storage` في `lib/core/storage/drift_storage.dart` هو نقطة الربط الوحيدة. لأن الواجهات الحالية تقرأ بشكل متزامن (`SavedPlanStore.read()`، `LocalProfile.read()`، مدخل الصحة اليدوية، الجلسة المحلية)، يحتفظ `DriftStorage` بكاش ذاكرة للحاويات المهاجرة يُحمّل من Drift مرة واحدة في `ensureReady()`، والقراءات تخدم الكاش، والكتابات تحدث الكاش فورًا ثم تحفظ في Drift عبر عقد `LocalStore` نفسه (مسح ثم إضافة بمفاتيح مرتبة مصفرة الأرقام للحفاظ على ترتيب القوائم). بعد نجاح التحميل الكاش هو المرجع: أي قيمة AppStorage مخالفة لا تُستشار مرة أخرى لأي مفتاح مهاجر. المفاتيح غير المهاجرة تُفوّض مباشرة إلى `AppStorage` القديم دون أي تغيير سلوك. الترميز يطابق Phase 2 حرفيًا: مخازن القوائم (`mealPlans`، `workoutPlans`) مدخل JSON لكل عنصر، والحاويات المفردة (البروفايل، الصحة اليدوية، الهدف اليومي، مستخدمو الجلسة المحلية، الجلسة، ماء كل يوم) مدخل JSON واحد بالحاوية كلها، و`medicines` سلاسل JSON خام كما هي.

- `mealPlans` و`workoutPlans`: بُدّلا. الافتراضي في `SavedPlanStore` أصبح `DriftStorage.forApp()`، و`storageProvider` يرجع `DriftStorage.forApp()`، فمسار الـviewmodels عبر المزود صار Drift أيضًا.
- `water_*`: بُدّل عبر `WaterController` الذي يقرأ ويكتب عبر `storageProvider` (أصبح Drift).
- `medicines`: بُدّل. الافتراضي في `MedicineController` أصبح `DriftStorage.forApp()`، والمسار الخام (`getRaw` و`setRaw` و`containsRaw` و`removeRaw`) يعمل على Drift مع الحفاظ على السلاسل الخام، بما فيها السلاسل التالفة كما خزنتها Phase 2.
- `manualHealthEntries`: بُدّل. الافتراضي في `ManualHealthStore` أصبح `DriftStorage.forApp()`.
- `localProfile`: بُدّل. المواقع الثلاثة في `LocalProfile` وقراءة `dashboard_stats.dart` أصبحت على `DriftStorage.forApp()`.
- `dailyWorkoutTarget`: بُدّل. التهيئة والقراءة والكتابة في `daily_target_store.dart` على `DriftStorage.forApp()`.
- `localAuthUsers` و`localAuthSession`: بُدّلا. `_box` في `LocalAuth` أصبح `Storage` من نوع `DriftStorage.forApp()`.
- مسح بيانات الحساب: صُندوق `UserDataReset` أصبح `DriftStorage.forApp()`، فالمسح يمحو المفاتيح المهاجرة من Drift (ومن النسخة القديمة الخاملة) ويفوّض الباقي، بما فيه `pendingAccountWipe`، إلى AppStorage كما كان.
- ترتيب بدء التشغيل في `lib/main.dart`: تهيئة AppStorage القديم أولًا، ثم الهجرة لمرة واحدة `DriftLegacyMigration` بقراءة AppStorage مباشرة، ثم `ensureReady()` على خيط `storageProvider` لتحميل كاش Drift، وبعدها استئناف مسح الحساب المعلق كالسابق.
- عقد `LocalStore` أضيف له `storeKeys()` (التنفيذ الوحيد `DriftLocalStore` باستعلام `DISTINCT store_key`) لكي يحمّل `DriftStorage` كل الحاويات المهاجرة بما فيها مفاتيح الماء الديناميكية `water_*`.
- إصلاح خلل Phase 2 اكتُشف أثناء التنفيذ: `AppStorageLegacySource.readEntries` كان يتجاهل القيم السليمة غير الخريطية (أعداد الماء المُخزنة كأرقام، والجلسة كسلسلة) باعتبارها تالفة. أُضيف مسار للقيم السليمة (`num` و`bool` و`String`) كمدخل JSON واحد مثل الخرائط، بنفس مفاتيح ومحتوى التخزين.
- منفذ قاعدة البيانات الأمامي: `AppDatabase.forApp()` يستخدم الآن `NativeDatabase(file)` بدل `createInBackground(file)`. السبب مقاس: معزل الخلفية لا يرد داخل تيستات ودجت FakeAsync فتعلّق سلاسل الإرسال (نفس تعليق Phase 3 الموثق). مجموعات البيانات المحلية صغيرة، فالاستعلامات على معزل الواجهة رخيصة.
- كتابات مرحلية: الكتابة المهاجرة تُنسخ في خريطة انتظار بشكل متزامن قبل اكتمال تحميل Drift، فقراءة متزامنة مباشرة بعد كتابة غير منتظرة (مثل حفظ الطول والوزن في حاسبة BMI) ترى القيمة الجديدة كما كانت مع AppStorage تمامًا، ثم تُحفظ في Drift (أو في القديم عند فشل فتح قاعدة البيانات) عند استقرار التحميل.
- وضع متدهور موثق: إن فشل فتح قاعدة Drift أصلًا (مثال تيستات VM بدون قاعدة)، يُسجل الخطأ مرة واحدة وتُفوّض المفاتيح المهاجرة إلى AppStorage القديم بدل فقدان البيانات. على جهاز حقيقي تفتح القاعدة طبيعيًا.
- مزامنة الخطط إلى Firestore: لم تُلمس. صارت الآن Drift في الاتجاهين لأن `SavedPlanStore.replaceAll` يكتب عبر `DriftStorage` والمرآة تعيد كتابة المحتوى نفسه عبر `LocalStore`. هذا تكرار غير ضار وموثق هنا، وتنظيفه خارج النطاق.

محفوظ دون تغيير: دلالات P30 (رفض التكرار، فشل التحديث والحذف المفقودين، بدون overwrite أو upsert أو تجاهل صامت)، وحارس جيل P31 والتسجيل المفرد، وسياسة P34 الموحدة للحاويات التالفة على كل مخزن، وحارسا P1 وP29. المسار السعيد كما هو (شاشات ورسائل وتنقل وتحقق).

### ما تُرك على AppStorage عمدًا وبقي متبقيًا

المخازن اللقطة (`workoutSchedule`، `mealSchedule`، `sleepAlarms`، `progressPhotos` عبر `SnapshotEntryStore`)، و`notificationHistory`، والثيم (`darkMode`)، واللغة (`appLocale`)، وموافقة الذكاء الاصطناعي ونموذجه (`aiConsentAccepted`، `river_ai_model`)، وطلبات التغذية (`nutritionRequests`)، وعلم الإكمال (`onBoarding`)، وعلم اعتماد WGER، وتفضيل إشعارات البروفايل، وملاحظة السكون (`hiberNoteDismissed`)، ومفتاح مسح الحساب المعلق. السبب: هذه خارج مجموعة هجرة Phase 2 ولا جداول Drift لها؛ تحويلها يحتاج قرار نطاق بتوسيع مجموعة الهجرة وإنشاء جداول وتيستات هجرة جديدة، وهو خارج مهمة إغلاق فجوة القراءة للمخازن المهاجرة أصلًا. شرط الفك: قرار مالك صريح بتوسيع مجموعة الهجرة. لا يوجد أي مسار AppStorage حي لأي مخزن له جدول Drift.

### تيستات الجزء أ وإثبات الهجرة

- تيست إثبات جديد `test/core/storage/drift_storage_switch_test.dart` (6 تيستات) كُتب أولًا وفشل عند `2b14c2d` لعدم وجود `DriftStorage` (أحمر متوقع)، ثم صار أخضر بعد التنفيذ: كتابة البروفايل المحلي إلى Drift وقراءته منها؛ الهجرة تزرع Drift مرة واحدة وقيمة AppStorage المخالفة تُتجاهل (Drift يكسب)؛ حفظ خطة عبر `SavedPlanStore` يصل إلى Drift فقط؛ جولة `ManualHealthStore` ذهابًا وإيابًا عبر Drift؛ جولة السلاسل الخام للأدوية عبر Drift؛ ومفتاح غير مهاجر ما زال يُفوّض إلى المخزن القديم.
- المجموعة المركزة: `test/core` مع `test/river_meal` و`test/river_workout` و`test/integration` عدّت **408 ناجحة** بعد إصلاحين موثقين أدناه، و`test/view/home` عدّت **64 ناجحة**.
- إصلاح تيست BMI: تيست `bmi_controller_test` كشف أن قراءة متزامنة بعد كتابة غير منتظرة كانت ترى `null` قبل اكتمال تحميل Drift. عولج بمرحلة الكتابات المذكورة أعلاه، فصار الملف أخضر دون لمس أي تيست قائم.
- إصلاح بنية التيستات: تيستات الودجت كانت تعلّق لأن فتح Drift عبر قناة `path_provider` لا يكتمل داخل FakeAsync. المساعد المشترك `test/support/temp_storage.dart` صار يرد على قناة `path_provider` بمجلد مؤقت حقيقي، فيفشل فتح قاعدة VM بسرعة (لا مكتبة sqlite مربوطة) ويرجع `DriftStorage` إلى القديم كما كانت التيستات تتوقع قبل التبديل، بينما تيستات Drift نفسها تثبت قاعدة ذاكرة صراحة. لم تُعد كتابة أي تيست قائم.

التزام الجزء أ: `6ffa8c43cca838749a094b1750a2570ea09890b9` بعنوان `feat: complete Drift read-switch for migrated local stores` (16 ملفًا، 612 إضافة، 31 حذفًا).

## الجزء ب: ترقية قالب أندرويد وبناء الـrelease

### التشخيص الحي قبل أي تغيير

- البناء عند `6ffa8c4` بالإعدادات الحية فشل بالمخرج الدقيق: `Your project's Gradle version (9.1.0) is lower than Flutter's minimum supported version of 9.3.1. Please upgrade your Gradle version.`
- الإصدارات الحية عند التشخيص: Flutter 3.50.3 (Dart 3.14.3)، وGradle wrapper ‏9.1.0، وAGP ‏8.11.1، وKotlin ‏2.2.20، وملفات Groovy قديمة. قالب الـSDK الحالي (`gradle_utils.dart`): Gradle ‏9.5.0، وAGP ‏9.3.1، وKotlin ‏2.4.20. تأكد قدم القالب قبل اللمس.
- طريقة الترقية: وُلّد قالب SDK الحالي في مشروع مؤقت وقورنت ملفاته، ثم استُعيض عن ملفات المشروع بنظائر Kotlin DSL من القالب ذاته مع استعادة كل تخصيص محلي مسجل، بدل تشغيل `flutter create` داخل المشروع الحقيقي.

### تغييرات القالب

- `android/gradle/wrapper/gradle-wrapper.properties`: ‏Gradle من 9.1.0 إلى 9.5.0. ملفا `gradlew` و`gradlew.bat` و`gradle-wrapper.jar` جُددت من قالب SDK ولم تكن متتبعة قبل الترقية أيضًا (مستثناة في `android/.gitignore` كما كانت).
- `android/settings.gradle` حُذف وحل محله `android/settings.gradle.kts` (AGP ‏9.3.1 وKotlin ‏2.4.20، نفس بنية pluginManagement).
- `android/build.gradle` حُذف وحل محله `android/build.gradle.kts`، مع الحفاظ على تخصيص `afterEvaluate` القديم (إسكات `-Xlint:-options` وإزالة `-Werror`) وإضافة مواءمتين موثقتين:
  - مواءمة هدف JVM: كل المشاريع الفرعية على Java وKotlin ‏17. السبب المقاس: إضافات قديمة افتراضيها Kotlin ‏1.8 بينما AGP 9 يجمع Java على 11 فأعلى، وGradle يرفض عدم الاتساق.
  - مواءمة `compileSdk`: إكستنشن كل مكتبة يُضبط على `compileSdk` التطبيق (36). السبب المقاس: إضافة `flutter_native_splash` مضبوطة على 31 بينما تبعياتها تتطلب 34 فأكثر، فرفضها AGP 9 في `checkReleaseAarMetadata` (20 مشكلة).
- `android/app/build.gradle` حُذف وحل محله `android/app/build.gradle.kts` من قالب SDK مع الاستعادة الكاملة للتخصيصات أدناه.
- `android/gradle.properties`: أعلام القالب الحالية (`android.newDsl` و`android.builtInKotlin`)، وحُذف `android.enableJetifier=true` لأن قالب AGP 9 لا يتضمنه والبناء ينجح بدونه. أُضيف `kotlin.incremental=false` بسبب جذري مقاس من stacktrace: كاشات التجميع التدريجي تحسب ملفات إضافات Kotlin في `C:\Users\ASUS\AppData\Local\Pub\Cache` نسبيًا إلى جذر المشروع على حرف درايف مختلف فتنهار عند الإغلاق برسالة `this and base files have different roots`. نجاح المهمة المنفردة مع الخاصية على سطر الأوامر أثبت الفرضية قبل تثبيتها في الملف.
- `AndroidManifest.xml`: إضافتان من قالب SDK فقط: `android:taskAffinity=""` على النشاط الرئيسي، وكتلة `<queries>` لنص العملية. لا حذف لأي سطر قائم.

### التخصيصات المحفوظة حرفيًا

- `applicationId` ‏`com.nutrifix.app` في `android/app/build.gradle.kts`، و`namespace` نفسه، وبطاقة الـAPK تؤكد `package: name='com.nutrifix.app'`.
- توقيع الـrelease من `android/key.properties` في `android/app/build.gradle.kts` (الملف موجود ولم يُقرأ محتواه ولم يُلزم في git). أضيف حارس صريح يرمي خطأ عند بناء release بلا توقيع بدل قبول توقيع debug صامتًا؛ نجاح البناء يثبت أن التوقيع مطبق.
- إذن `SCHEDULE_EXACT_ALARM` في `AndroidManifest.xml` (السطر 5).
- تسمية التطبيق `NutriFix` في المانيفست.
- أيقونة اللانشر `@mipmap/launcher_icon` وملفات `ic_launcher.png` بكل الكثافات الخمس سليمة في `res/mipmap-*`.
- أذونات `INTERNET` و`RECEIVE_BOOT_COMPLETED` و`POST_NOTIFICATIONS` كما هي، ومستقبل بث الإشعارات كما هو.
- `android:allowBackup="false"` و`android:dataExtractionRules` وملف `res/xml/data_extraction_rules.xml` كما هي.
- ملف `res/raw/sound.wav` كما هو.
- `proguard-rules.pro` كما هو مع بقاء `minify` و`shrinkResources` مفعلين في الـrelease.
- تمكين مكتبة التخفيف الأساسية `coreLibraryDesugaring` واعتماد `desugar_jdk_libs:2.1.4`.
- اعتمادا `androidx.window:window:1.0.0` و`window-java:1.0.0` كما كانا.
- `multiDexEnabled = true` كما كان.
- إصدار التطبيق لم يتغير: `pubspec.yaml` على `1.0.0+1` وبطاقة الـAPK تؤكد `versionCode='1'` و`versionName='1.0.0'`.
- `MainActivity.kt` لم يُلمس (باقة `com.nutrifix.app`)، بما فيه حظر لقطات المهام للبيانات الصحية في نسخ الـrelease.

### نتيجة البناء وحجم الـAPK

- الأمر: `flutter build apk --release`، الخروج: نجاح (exit 0)، والمخرج: `Built build\app\outputs\flutter-apk\app-release.apk (68.9MB)`.
- المسار الكامل: `E:\old_flutter\fitness_workout_app_1-fitness_app\build\app\outputs\flutter-apk\app-release.apk`
- الحجم المقاس من الملف: **72197048 بايت**.
- بطاقة الـAPK: `compileSdkVersion='36'`، و`sdkVersion:'24'`، و`targetSdkVersion:'36'`.
- لم يُرفع التطبيق لأي متجر ولم تُعمل لقطات متجر، التزامًا بالنطاق.

## التحقق النهائي (أرقام مقاسة)

- التشكيلة الكاملة النهائية بأمر `flutter test --coverage --no-pub`: **979 ناجحة، 0 فاشلة** (973 خط الأساس + 6 تيستات التبديل الجديدة).
- التغطية من `coverage/lcov.info`: `LH=11979`، `LF=14941`، النسبة **80.18%** (الحد الأدنى 70.0% متحقق). الملف مستثنى من الالتزامات كما هو معتاد.
- `flutter analyze`: ‏**251 info، 0 warning، 0 error**. العدد مطابق لخط أساس Phase 5 تمامًا (كلها تحذيرات إهمال من الـSDK نفسه حول `material.dart`)، فلا تغير في العدد ولا سببه.
- `dart format --set-exit-if-changed` على ملفات Dart الملموسة في الجزء أ (16 ملفًا): نظيف، 0 ملفات متغيرة.
- التشكيلة الكاملة شُغلت بعد آخر تغيير كود: **نعم**، عند الـHEAD ‏`6ffa8c43cca838749a094b1750a2570ea09890b9` (آخر تغيير Dart في التزام الجزء أ؛ تعديلات قالب أندرويد لا تدخل في تجميع تيستات Dart وتم التحقق منها ببناء الـrelease المنفصل بعدها). التزام الجزء ب (القالب وهذا التقرير) هو التزام هذا الملف نفسه.

## الانحرافات والمتبقي وشروط الفك

- المخازن غير المهاجرة المذكورة في قسم الجزء أ بقيت على AppStorage عمدًا. شرط الفك: قرار مالك بتوسيع مجموعة الهجرة مع جداول Drift وتيستات هجرة لها.
- تكرار مرآة مزامنة الخطط (كتابة `replaceAll` ثم مرآة المحتوى نفسه عبر `LocalStore`) بقي كما هو لتجنب أي تغيير سلوك. شرط التنظيف (اختياري): تبسيط مسار المزامنة لاحقًا بلا تغيير سلوكي.
- وضع `DriftStorage` المتدهور (تفويض للقديم عند فشل فتح Drift) موثق في الكود؛ على الجهاز يفتح Drift طبيعيًا. شرط الإزالة: إثبات أن كل بيئات التشغيل تفتح القاعدة، وهو قرار مستقبلي لا حاجة له الآن.
- قواعد Firestore لمسار `users/{uid}/plans/current` ما زالت غير موثقة حيًا (إجراء مالك في الكونسول، خارج النطاق)، ورابط سياسة الخصوصية المستضاف ما زال غائبًا (شاشة داخل التطبيق فقط). كلاهما إجراءا مالك مسجلان من قبل، لم يتغيرا في هذه الجلسة.
- كتلة Phase 4 (الطعام) لم تُمَس: ما زالت تنتظر قبولًا صريحًا من المالك لـODbL ووكيل USDA خارج الثنائي.
- الملف غير المتتبع السابق `docs/nutrifix-master-audit-report-2026-12-07.md` تُرك كما هو ولم يدخل أي التزام.
