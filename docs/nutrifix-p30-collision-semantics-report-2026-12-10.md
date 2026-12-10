# تقرير موجة P30: سيمانتيك التصادم في مخازن التخزين

## 1) قرار المالك

قرار المالك بتاريخ 2026-12-10 الساعة 02:10 EET هو المواصفة الملزمة للموجة دي، ومش بيُعاد فتحه:

- إضافة بمعرف مكرر (duplicate ID) تترفض بخطأ صريح.
- تحديث بمعرف غير موجود يفشل بخطأ not-found صريح.
- ممنوع الحلول الصامتة: مفيش overwrite صامت، ومفيش no-op صامت، ومفيش upsert، ومفيش توليد معرف جديد كبديل وقت التصادم.
- كل store يستخدم آلية الإبلاغ عن الخطأ الموجودة عنده أصلًا (exception في المخازن اللي بترمي أخطاء الكتابة، وتغيير عقد موثق في المخازن اللي بترجع bool).
- الـhappy path ثابت: نفس القيمة المرجعة، ونفس البيانات المخزنة، ونفس الآثار الجانبية عند نجاح الإضافة أو التحديث. مفاتيح التخزين وشكل البيانات المخزنة وحواجز generation/epoch بتاعة P1 وP29 من غير تغيير.
- الحالة عند بداية الموجة: الفرع `fix/nutrifix-p29-orphan-registration-wave` عند `07a224fc93b67ee74685ea6abf9eb96703a8e3f4`، والشجرة نظيفة إلا ملف التدقيق غير المتتبع `docs/nutrifix-master-audit-report-2026-12-07.md`، فاتطابقت حالة STEP 0 مع المتوقع بالظبط قبل أي استكشاف.

## 2) الجرد

الجرد ده اتعمل حيًا من المصدر في الفرع الحالي، وقسم P30 في `docs/nutrifix-full-check-report-2026-12-08.md` كان نقطة بداية بس، مش قائمة مغلقة. المخازن اللي عندها add/update على مجموعة بمعرفات هي اللي اتغيرت، وباقي المخازن متصنفة في القسم 5.

| الـstore | الملف | مفتاح التخزين | طرق الإضافة والتحديث | السلوك القديم عند التصادم | آلية الخطأ الحالية |
|---|---|---|---|---|---|
| `SnapshotEntryStore<T>` (المحرك المشترك) | `lib/core/storage/snapshot_entry_store.dart` | حسب كل facade، انظر السطرين التاليين | `add(T entry)` و`update(T entry)` | الـadd بيقبل المعرف المكرر وبيضيف نسخة تانية، والـupdate بمعرف غائب بيرجع في صمت من غير أي تغيير | `Future<void>` بيرمي وبيعاد رمي أخطاء الحفظ الفاشلة للـcaller، فالـ`StateError` هو نفس الأسلوب |
| facades الأربعة على نفس المحرك: `WorkoutScheduleRepository` و`MealScheduleRepository` و`SleepAlarmRepository` و`ProgressPhotoRepository` | `lib/view/workout_tracker/workout_schedule_repository.dart` و`lib/view/meal_planner/meal_schedule_repository.dart` و`lib/view/sleep_tracker/sleep_alarm_repository.dart` و`lib/view/photo_progress/progress_photo_repository.dart` | `workoutSchedule` و`mealSchedule` و`sleepAlarms` و`progressPhotos` | كلها تفويض مباشر لـ`SnapshotEntryStore.add/update`، ما عدا `ProgressPhotoRepository` مالهاش `update` أصلًا | نفس سلوك المحرك بالظبط لأن التفويض مباشر | نفس الـ`Future<void>` الرامي للمحرك |
| `MedicineController` | `lib/core/controller/medicine_controller.dart` | `medicines` | `updateMedicineList(Medicine)` للإضافة، و`updateMedicine(original, updated)` للتحديث بمطابقة اسم الدواء الأصلي | الإضافة بتلحق نسخة مكررة بالاسم نفسه من غير أي خطأ، والتحديث لغائب بيرجع `false` في صمت | عقد `Future<bool>`: `false` مخصص تاريخيًا لفشل كتابة التخزين، فالتغيير الصريح الوحيد الممكن هو exception جديد للتصادم مع الإبقاء على `false` لفشل الكتابة |

callers الإنتاج اللي بتعتمد على السلوك الصامت قديمًا: الـcaller الوحيد لعقود الأدوية الصامتة هو `lib/view/reminder/new_entry/new_entry_page.dart` في مسار الإنشاء ومسار التعديل ومسار التراجع `_rollbackEdit`. أما callers المخازن الأربعة فكانت أصلًا جوة `try/catch` بيعرض رسالة خطأ، فهي ما كانتش معتمدة على الصمت ومتغيرتش (تفاصيلها في القسم 4).

## 3) تغيير كل store ونتيجة تيسته

### `SnapshotEntryStore.add` و`update`

- قبل: الـadd بيضيف المدخلة من غير فحص تكرار، والـupdate عند `index == -1` بيعمل `return` صامت.
- بعد: الـadd بيفحص وجود نفس المعرف قبل أي mutation وبيرمي `StateError` برسالة فيها اسم الـstore والمعرف، والـupdate بيرمي `StateError` عند غياب المعرف. الفحص قبل الـmutation يعني المدخلة الموجودة والمخزنة ثابتين تمامًا، ومفيش أي إنشاء عند تحديث غائب. تغير implementation واحد بيغطي الواجهات الأربع لأنها تفويض مباشر، واتعمل تيست تأكيد لكل facade من اللي ليها `update`، plus تيست إضافة لـ`ProgressPhotoRepository` اللي مالهاش update.
- التيستات في `test/core/storage/collision_semantics_test.dart`: على الكود القديم 2 ناجحة (مسارا الـhappy path: إضافة معرف جديد وتحديث معرف موجود) و9 فاشلة بنفس السبب المتوقع (`Expected: throws StateError` و`Actual: Future` بيكمل عادي). على الكود الجديد 11 من 11 خضراء، ومنها إثبات عدم تغير المدخلة الموجودة في الذاكرة وفي التخزين نفسه عند إضافة مكررة، وعدم إنشاء أي شيء عند تحديث غائب.

### `MedicineController.updateMedicineList` و`updateMedicine`

- قبل: الإضافة بتلحق أي دواء حتى لو الاسم موجود، والتحديث لغائب بيرجع `false`.
- بعد: مسار الإضافة بيفحص الأسماء المخزنة (`medicineName` بالمطابقة التامة زي باقي الـcontroller) وبيرمي `MedicineAlreadyExistsException` الجديد قبل أي كتابة، ومسار التحديث بيرمي `MedicineNotFoundException` الجديد عند غياب الأصل. العقدين لسه بيرجعوا `Future<bool>` وبيرجعوا `false` عند فشل كتابة التخزين زي قبل كده بالظبط، فتغيير العقد محصور في حالات التصادم بس وموثق في تعليقات الدوال نفسها.
- التيستات في `test/core/controller/medicine_controller_test.dart`: التيست اللي كان بيأكد `false` عند اسم مجهول اتحدث لتوقع الرمية الجديدة مع التأكد إن الحالة ثابتة، وأضيف تيست جديد لإضافة اسم مكرر بيتأكد إن الرمية بتحصل وإن المخزنة في الذاكرة وفي `SharedPreferences` ثابتة. على الكود القديم المرحلة الأولى فشلت بكومبايل (الأنواع الجديدة مش موجودة)، وبعد إضافة الأنواع بس ظهر فشل حقيقي: 16 ناجحة و2 فاشلة (`Expected: throws` و`Actual: Future<bool>`). على الكود الجديد 18 من 18 خضراء، ومنها تيستات فشل الكتابة اللي بتأكد إن `false` لفشل التخزين لسه شغال زي قبل كده.

## 4) الـcallers المعتمدة على الصمت اللي اتغيرت

`lib/view/reminder/new_entry/new_entry_page.dart` هو الـcaller الوحيد اللي كان بيعتمد على سلوك صامت، واتغير في تلات مواضع:

| الموضع | قبل | بعد | السبب |
|---|---|---|---|
| مسار التعديل، حفظ الدواء المعدل | `await updateMedicine` وبعدها `if (!saved)` بيعرض `reminderCouldNotSave` | نفس فحص `!saved` زي ما هو، بس الحفظ بقى جوة `try` بيلتقط `MedicineNotFoundException` صراحة وبيعرض نفس رسالة `reminderCouldNotSave` وبيرجع | عقد الغياب اتغير من `false` صامت لرمية صريحة، والرسالة والمقصد للمستخدم ثابتين |
| مسار الإنشاء، حفظ دواء جديد | `await updateMedicineList` وبعدها `if (!saved)` بيعرض `reminderCouldNotSave` | الحفظ بقى جوة `try` بيلتقط `MedicineAlreadyExistsException` صراحة وبيعرض `reminderErrorNameDuplicate` وبيرجع، وفحص `!saved` الأصلي ثابت بعدها | الرفض الصريح للتكرار بيحتاج رسالة التكرار نفسها اللي الفحص المسبق في الصفحة بيعرضها، وده الـbackstop لحالة إضافة متزامنة بين الفحص والحفظ |
| `_rollbackEdit`، التراجع بعد فشل جدولة التعديل | `catch (_) {}` عام بيبتلع أي فشل | فيه `on MedicineNotFoundException` صريح قبل العام: مفيش شيء يترجع لما المدخلة المحدثة تكون اختفت، وباقي السلوك العام ثابت | توثيق إن رمية الغياب الجديدة مفهومة ومقصودة في مسار التراجع، مش مبتلعة بالصدفة |

الـcallers اللي ما اتغيرتش لأنها أصلًا بتعالج رميات الـstore صراحة (فالتصادم الجديد بيظهر بنفس رسالة الفشل الحالية من غير كسر):

- `lib/view/workout_tracker/add_schedule_view.dart`: الـadd والـupdate جوة `try/catch` بيعرض `errorMessage`.
- `lib/view/workout_tracker/workout_schedule_view.dart` و`lib/view/workout_tracker/exercises_step_details.dart`: تحديثات التمييز كمنجز جوة `try/catch` بيعرض `errorMessage` وبيسيب الحوار مفتوح.
- `lib/view/meal_planner/food_info_details_view.dart`: إضافة الوجبة جوة `try/catch` بيعرض `errorMessage`.
- `lib/view/meal_planner/meal_planner_view.dart` و`lib/view/meal_planner/meal_schedule_form_view.dart`: التحديثات جوة `try/catch` بيعرض `errorMessage`.
- `lib/view/sleep_tracker/sleep_add_alarm_view.dart`: الإضافة جوة `catch` بيلغي منبهات نظام التشغيل اللي اتجدولت قبل الحفظ وبعدين بيعرض الفشل، والتحديث جوة `catch` بيعرض `sleepCouldNotUpdateAlarm`، والتراجع عند `update(editing)` جوة `catch` بيسجل الخطأ.
- `lib/view/sleep_tracker/sleep_schedule_view.dart`: تبديل التفعيل جوة نفس النمط، والتراجع جوة `catch` بيسجل الخطأ.
- `lib/view/photo_progress/progress_photo_service.dart`: أي فشل حفظ بيتمسك، بيحذف ملف الصورة اليتيمة، وبيترمي كـ`ProgressPhotoException.saveFailed`، و`lib/view/photo_progress/photo_progress_view.dart` بيعرض `photoProgressAddFailed`.

## 5) الـstores والـcallers اللي ما اتغيرتش مع السبب

- `SavedPlanStore` في `lib/core/ai/saved_plan_store.dart` بمفتاحي `mealPlans` و`workoutPlans`: المدخلات من غير معرف أصلًا (عنوان ووصف بس)، والإضافة append مقصود على قائمة خطط. الـcaller المشترك `SavedPlanActions.savePlan` في `lib/core/ai/saved_plan_actions.dart` بيفحص `contains(title, description)` قبل الحفظ وبيعرض رسالة الحفظ الموجودة من غير ما يحفظ نسخة تانية، فالتكرار ممنوع على مستوى المقصد أصلًا و`deleteAt` بيتفحص حدوده على مستوى الـcaller. مفيش add/update بمعرف تنطبق عليه القاعدة.
- `ManualHealthStore` في `lib/core/settings/manual_health_store.dart` بمفتاح `manualHealthEntries`: الكتابة مفاتيح تاريخية لكل يوم، و`saveSteps` و`saveHeartRate` بيكتبوا حقلًا واحدًا في مدخلة اليوم، فكتابة قيمة جديدة لنفس اليوم والحقل هي تحديث مقصود للقياس مش تصادم معرفات، وإنشاء مدخلة يوم جديد هو سلوك `add` المقصود نفسه.
- `DailyTargetStore` في `lib/view/home/daily_target_store.dart` بمفتاح `dailyWorkoutTarget` و`WaterController` في `lib/core/controller/water_controller.dart` بمفاتيح `water_YYYY-MM-DD`: دي قيم مفردة لكل يوم، والـsetters بتاعتها عقدها الكتابة فوق القيمة الحالية لنفس اليوم، مش إضافة أو تحديث عناصر مجموعة بمعرف.
- `NotificationHistoryStore` في `lib/notification/notification_history_store.dart` بمفتاح `notificationHistory`: سجل أحداث نقر متكررة، والتكرار المقصود (نقرتان حقيقيتان لنفس الإشعار بعد نافذة العشر ثواني) لازم يتلحق، والنافذة القصيرة الحالية هي dedupe مقصود للوصول المزدوج لنفس النقرة. المدخلات مالهاش معرف، فمفيش duplicate-ID add ولا missing-ID update ينطبقوا.
- `LocalAuth` في `lib/core/auth/local_auth.dart`: `register` أصلًا بيرمي `LocalAuthException` عند وجود الإيميل المطبع مسبقًا، فهو أصلًا strict من قبل الموجة، وحفظ الجلسة singleton من غير update بمعرف. ما اتغيرش لأنه مطابق للقاعدة أصلًا.
- مخازن القيم المفردة: `AiModelStore` بمفتاح `river_ai_model`، و`LocalProfile` بمفتاح `localProfile`، و`setLocale` بمفتاح `appLocale`، و`setDark` بمفتاح `darkMode`، وموافقة الذكاء الاصطناعي بمفتاح `aiConsentAccepted`: دي setters على قيمة واحدة بعقد استبدال مقصود، مش مجموعات بمعرفات. الـ`AppStorage` نفسه primitive مفتاح وقيمة من غير سيمانتيك مجموعات.

## 6) أرقام التحقق

كل الأرقام دي متقاسة حيًا على الفرع `fix/nutrifix-p30-collision-semantics-wave`:

- تخطي الأساس الميكانيكي: فشل، وبالتالي التشغيل الأساسي الكامل كان إلزاميًا واتعمل. أسباب الفشل: `git status --porcelain` مش فارغ لوجود ملف التدقيق غير المتتبع، وسطرا `FULL_SUITE: PASS` و`REVIEW: ACCEPT` بصيغتهما المطلوبة مش موجودين في تقرير P29 (بحث حي أعطى تطابقًا واحدًا فقط، وهو جملة تاريخية في السطر 97 من `docs/nutrifix-p29-orphan-registration-report-2026-12-09.md`).
- الأساس قبل تعديلات الموجة (على `07a224f`): `flutter test --coverage --no-pub` أعطى 918 ناجحًا وصفر فشل، وتغطية `LH=11153 LF=13379 PCT=83.36`، مطابقة لقياسات الموجات السابقة.
- RED لعقد المخازن المشتركة: ملف `collision_semantics_test.dart` على الكود القديم أعطى 2 ناجحة و9 فاشلة، على الكود الجديد 11 من 11.
- RED لعقد الأدوية: المرحلة الأولى فشل كومبايل لعدم وجود نوعي الاستثناء، وبعد إضافة النوعين فقط أعطى 16 ناجحة و2 فاشلة، على الكود الجديد 18 من 18.
- التشغيل المركز على الملفين الجديدين والمعدلين: 29 ناجحًا (11 + 18).
- التشغيل المركز على الشجر المتأثرة (`test/core` و`test/view/reminder` و`test/view/workout_tracker` و`test/view/meal_planner` و`test/view/sleep_tracker` و`test/view/photo_progress`): 481 ناجحًا وصفر فشل. `test/app` غير موجود في المشروع فما اتشغلش.
- `flutter analyze --no-pub`: أول تشغيل أعطى معلومة lint واحدة (`unnecessary_brace_in_string_interps` في `lib/core/controller/medicine_controller.dart` السطر 33)، واتصلحت، وتشغيل الإعادة أعطى `No issues found`. إصلاح الـlint ده كان قبل التشغيل الشامل الأخير.
- التشغيل الشامل الأخير الوحيد بعد آخر تعديل كود: `flutter test --coverage --no-pub` أعطى 930 ناجحًا وصفر فشل، وتغطية `LH=11168 LF=13404 PCT=83.32` فوق أرضية 70.0. الزيادة عن الأساس 12 تيستًا جديدًا بالصافي (11 تصادم وملف أدوية جديد 1 بعد تعديل تيست موجود)، وعدد أسطر التغطية زاد من 13379 إلى 13404.
- `full suite run after last code change: yes`، الـsha وقت القياس هو `07a224fc93b67ee74685ea6abf9eb96703a8e3f4`.
- ملف `coverage/lcov.info` بيُعاد توليده في كل تشغيل شامل وهو مستبعد من `.gitignore` بالقاعدة `/coverage/`، فمش داخل في الالتزام المحلي واتذكر هنا زي ما هو مطلوب.

الحكم: `P30_COLLISION_SEMBANTICS_WAVE_COMPLETE`.
