# تقرير موجة P26: تحويل الويدجت المعتمدة على Map إلى نماذج typed صغيرة

## ملخص التنفيذ

- الفرع: `fix/nutrifix-p26-typing-wave`
- القاعدة التي بدأ منها الشغل: `e67a4083136168258566a2ac3798323f29e06f3a` على الفرع `fix/nutrifix-full-check`
- إصدار Flutter المقاس: 3.47.5
- كل القياسات في التقرير ده اتقاست حية على الريبو ده. أي رقم مش مقاس متعلم عليه صراحة إن كده.
- النتيجة: الـ15 ويدجت اللي لقيناهم بالقراءة المباشرة للكود اتحولوا كلهم. مفيش ولا ويدجت منهم فضلنا سايبينها واقفة، ومفيش ويدجت اخترعناها من عندنا.

## الخطوة صفر وحالة البداية

- الفرع قبل الشغل كان `fix/nutrifix-full-check` عند الهيد `e67a4083136168258566a2ac3798323f29e06f3a`.
- حالة `git status --porcelain` عند البداية كانت سطر واحد بس: `?? docs/nutrifix-master-audit-report-2026-12-07.md` (ملف تقرير audit غير متتبع، مش من شغل الموجة دي ومتساب زي ما هو من غير ما يخش الكوميت).
- أنشأنا الفرع `fix/nutrifix-p26-typing-wave` من نفس الهيد بالظبط، من غير pull ولا switch إضافي ولا تنظيف.
- قريت أقسام P26 والتصميم في تقرير الفحص الكامل `docs/nutrifix-full-check-report-2026-12-08.md` قبل ما أكتب أي موديل أو تيست، وبعدها قرأت ملف كل ويدجت والمستدعين بتوعه بالكامل.

### هل ينفع نتخطى تشغيل الـbaseline الكامل؟ لأ، والسبب بالأدلة

فحصت شروط التخطي الآلي الأربعة واحد واحد على الحالة الحية:

1. الـporcelain مش فاضي: فيه الملف غير المتتبع `docs/nutrifix-master-audit-report-2026-12-07.md`.
2. تقرير الفحص الكامل مفيهوش سطر `FULL_SUITE: PASS` أصلاً.
3. مفيهوش سطر `REVIEW: ACCEPT`.
4. سطر نتيجة الـsuite اللي موجود في التقرير بيشير لقاعدة مختلفة هي `7d6b9e01f166be678fc8ab20fb5dcbe4528d7d91` مش الهيد الحالي `e67a4083136168258566a2ac3798323f29e06f3a`.

لأن شرط واحد على الأقل فشل، شغلت تشغيل baseline كامل قبل أي تغيير كود على الهيد `e67a408` بالأمر `flutter test --coverage --no-pub`، والنتيجة المقاسة:

- 852 اختبار ناجح وصفر فشل.
- التغطية: `LH=11167 LF=13908 PCT=80.29`.

الرقم ده مطابق لرقم تقرير الفحص الكامل، واتسجل على أنه قياس الـbaseline الخاص بالموجة دي عند الهيد المذكور.

## القسم 1: قائمة الويدجت كاملة مع الأدلة

التقرير الأصلي قال إن العدد 13. العد الحي بالبحث عن `final Map` في `lib` وقراءة كل ملف لقى **15 ويدجت**، مش 13. الفرق ويدجتين هما على الأرجح `MealFoodDetailsView` و`FoodInfoDetailsView` اللي ليهم معامل Map ومعاهم قاعدة بيانات داخلية، أو العكس حسب طريقة عد التقرير الأصلي. المهم بالأدلة: اللي تحت ده هو العدد الحقيقي المقاس، وكل الـ15 اتحولوا. ما اخترعناش ولا ويدجت، وما سبناش واحدة بتاخد Map.

القاعدة المستخدمة في العد: أي ويدجت أنشائي (Stateless أو Stateful) عنده حقل معلن بنوع `Map` غير مقيد أو `Map` في الباراميترات. الحاويات الوسيطة اللي بتعدي قوائم Map بين الويدجت والأب اتحولت معاهم تبعاً لأنها مستدعي مباشر، ومتحسبتش ضمن الـ15 نفسهم.

### الويدجت الخمسة عشر

1. `lib/widget/exercises_row.dart`
   - التوقيع قبل التغيير: `ExercisesRow({super.key, required this.eObj, required this.onPressed})` والنوع `final Map eObj`.
   - مفاتيح Map المقروءة: `image` و`title` و`value`.
   - المستدعين: مفيش مستدعي إنتاجي في `lib` حالياً. الويدجت موجودة في الكود لكن محدش بيناديها. حولناها برضه وغطيناها بتيست خاص بيها، ومتحذفتش في الموجة دي لأن الحذف قرار أوسع من نطاق P26.

2. `lib/widget/find_eat_cell.dart`
   - التوقيع قبل التغيير: `FindEatCell({super.key, required this.index, required this.fObj, required this.onSelect})` والنوع `final Map fObj`.
   - مفاتيح Map المقروءة: `image` و`name` و`number`. لاحظ إن `name` و`number` كانوا بيتمرروا لـ`Text` من غير `toString()`، فأي قيمة عددية كانت هتوقع المشهد بخطأ نوع.
   - المستدعين: `lib/view/meal_planner/widgets/meal_planner_find_eat_section.dart`، ومن تحته `MealPlannerView` عبر `findEatArr`.

3. `lib/widget/what_train_row.dart`
   - التوقيع قبل التغيير: `WhatTrainRow({super.key, required this.wObj})` والنوع `final Map wObj`.
   - مفاتيح Map المقروءة: `title` و`exercises` و`time` و`image`، وكمان الخريطة كلها بتتمرير كما هي لـ`WorkoutDetailView`.
   - المستدعين: `lib/view/workout_tracker/widgets/workout_tracker_sections.dart` داخل `WorkoutUpcomingSection`.

4. `lib/widget/upcoming_workout_row.dart`
   - التوقيع قبل التغيير: `UpcomingWorkoutRow({super.key, required this.wObj})` والنوع `final Map wObj`.
   - مفاتيح Map المقروءة: `image` و`title` و`time`.
   - المستدعين: نفس الحاوية `WorkoutUpcomingSection` في `workout_tracker_sections.dart`.

5. `lib/widget/notification_row.dart`
   - التوقيع قبل التغيير: `NotificationRow({super.key, required this.nObj})` والنوع `final Map nObj`.
   - مفاتيح Map المقروءة: `image` و`title` و`body` و`time`.
   - المستدعين: `lib/view/home/notification_view.dart`.

6. `lib/widget/today_sleep_schedule_row.dart`
   - التوقيع قبل التغيير: `TodaySleepScheduleRow({super.key, required this.sObj})` والنوع `final Map sObj`.
   - مفاتيح Map المقروءة: `image` و`name` و`time` و`duration`. قيمة `time` كانت بتتمرر لـ`getStringDateToOtherFormate` اللي بيعمل parse، فقيمة ناقصة كانت هتوقع المشهد بخطأ تحويل تاريخ.
   - المستدعين: `lib/view/sleep_tracker/sleep_tracker_view.dart` عبر `todaySleepArr`.

7. `lib/widget/popular_meal_row.dart`
   - التوقيع قبل التغيير: `PopularMealRow({super.key, required this.mObj})` والنوع `final Map mObj`.
   - مفاتيح Map المقروءة: `image` و`name` و`size` و`time` و`kcal`.
   - المستدعين: `lib/view/meal_planner/meal_food_details_view.dart`.

8. `lib/widget/nutritions_row.dart`
   - التوقيع قبل التغيير: `NutritionRow({super.key, required this.nObj})` والنوع `final Map nObj`.
   - مفاتيح Map المقروءة: `title` و`image` و`value` و`unit_name` و`max_value`.
   - المستدعين: `lib/view/meal_planner/meal_schedule_view.dart` عبر `_nutritionObj`.

9. `lib/widget/meal_recommend_cell.dart`
   - التوقيع قبل التغيير: `MealRecommendCell({super.key, required this.index, required this.fObj, required this.onPressed})` والنوع `final Map fObj`.
   - مفاتيح Map المقروءة: `image` و`name` و`size` و`time` و`kcal`. قيمة `name` كانت من غير `toString()`.
   - المستدعين: `lib/view/meal_planner/meal_food_details_view.dart`.

10. `lib/widget/meal_category_cell.dart`
    - التوقيع قبل التغيير: `MealCategoryCell({super.key, required this.index, required this.cObj})` والنوع `final Map cObj`.
    - مفاتيح Map المقروءة: `image` و`name`. قيمة `name` كانت من غير `toString()`.
    - المستدعين: `lib/view/meal_planner/meal_food_details_view.dart`.

11. `lib/widget/latest_activity_row.dart`
    - التوقيع قبل التغيير: `LatestActivityRow({super.key, required this.wObj})` والنوع `final Map wObj`.
    - مفاتيح Map المقروءة: `image` و`title` و`time` و`kcal` و`duration`.
    - المستدعين: `lib/view/home/widgets/latest_activity_section.dart`، ومن تحته `ActivityTrackerView`.

12. `lib/view/workout_tracker/workout_detail_view.dart`
    - التوقيع قبل التغيير: `WorkoutDetailView({super.key, required this.dObj})` والنوع `final Map dObj`.
    - مفاتيح Map المقروءة: `id` و`image` و`title` و`exercises` و`time` و`schedule` و`duration` و`calories` و`exerciseList` و`equipment` و`difficulty`.
    - المستدعين: `lib/view/workout_tracker/workout_tracker_view.dart` دالة `_openDetail`، و`lib/view/home/widgets/latest_workout_section.dart`، والتنقل الداخلي من `WhatTrainRow`.

13. `lib/view/workout_tracker/exercises_step_details.dart`
    - التوقيع قبل التغيير: `ExercisesStepDetails({super.key, required this.eObj, ...})` والنوع `final Map eObj`.
    - مفاتيح Map المقروءة: `title` و`value` و`description` و`image` و`steps`، وقائمة الخطوات نفسها عناصرها خرايط فيها `title` و`detail`.
    - المستدعين: `WorkoutDetailView` سواء من قائمة التمارين أو بطاقة الإحماء.

14. `lib/view/meal_planner/meal_food_details_view.dart`
    - التوقيع قبل التغيير: `MealFoodDetailsView({super.key, required this.eObj})` والنوع `final Map eObj`.
    - مفاتيح Map المقروءة على الباراميتر: `name` بس في العنوان. جوة الملف كمان فيه تلات قوائم كتالوج من نوع `List<Map<String, String>>` هي `_categoryArr` و`_popularArr` و`_recommendArr`، وعناصر البانكيك فيها مفاتيح `ingredientName1` لحد `ingredientName4` و`ingredientAmount1` لحد `ingredientAmount4` و`step1` لحد `step4`، وكمان مفاتيح `b_image`.
    - المستدعين: `lib/view/meal_planner/meal_planner_view.dart` دالة `_openMealFoodDetails`.

15. `lib/view/meal_planner/food_info_details_view.dart`
    - التوقيع قبل التغيير: `FoodInfoDetailsView({super.key, required this.dObj, required this.mObj})` والنوعان `final Map`.
    - مفاتيح Map المقروءة: بتتفوض كلها لـ`FoodDetails.fromCatalog` في `lib/view/meal_planner/models/food_details.dart` اللي كان بيقرأ مفاتيح الكتالوج والوصفة.
    - المستدعين: مكانين جوة `MealFoodDetailsView`، واحد من التوصيات وواحد من المشهور.

### الحاويات الوسيطة اللي اتحولت تبعاً

دي مش محسوبة ضمن الـ15 لأنها حاويات مش ويدجت عرض نهائية، لكنها مستدعي مباشر ولازم تتغير معاهم وإلا التيبينج يفضل متكسر في النص:

- `lib/view/workout_tracker/widgets/workout_tracker_sections.dart`: كانت `List<Map<String, String>> upcomingRows` و`List<Map<String, dynamic>> detailRows` ونوع الكولباك `onOpenDetail(Map)`. بقت قوائم وكولباك typed.
- `lib/view/meal_planner/widgets/meal_planner_find_eat_section.dart`: كانت `final List items` ونوع الكولباك `ValueChanged<Map>` وفيها كاست `items[index] as Map? ?? {}`. بقت `List<MealCatalogItem>` و`ValueChanged<MealCatalogItem>` من غير أي كاست.
- `lib/view/home/widgets/latest_activity_section.dart`: كانت `List<Map<String, String>> items`. بقت `List<LatestActivityData>`.

## القسم 2: كل ويدجت اتحولت إزاي

قواعد مشتركة اتطبقت على الكل:

- الموديل كلاس Dart عادي بحقول مسماة typed. مفيش records لأن الكودبيس بيستخدم كلاسات عادية في الحتت دي، فمشينا على نفس النمط.
- الحقول المطلوبة لازمة في الاستخدام الحقيقي، والاختياري nullable أو ليه قيمة ابتدائية آمنة فاضية. الديفولت الفاضي معناه إن الناقص بيترسم فاضي، مش نص `null` الحرفي.
- أسماء الباراميترات في كونستركتورات الويدجت فضلت زي ما هي (`wObj` و`eObj` و`fObj` إلخ) واتغير نوعها بس، عشان حجم الديف يفضل صغير والمستدعين ميتلخبطوش. ده تغيير نوع مش تغيير تصميم.
- جسم كل ويدجت محولة مفيهوش ولا فهرسة `map['key']` ولا كاستات ديناميكية. الفحص بالبحث النصي عن `["` في `lib/widget` وفي ويدجت الكتالوج طلع صفر نتيجة.
- الصور اللي مسارها فاضي بقت `SizedBox` بنفس أبعاد الصورة بالظبط بدل `Image.asset('')` اللي كان بيوقع. في البيانات الكاملة مفيش أي فرق بصري.
- إعادة استخدام موديلات قائمة بدل اختراع جديد: `WorkoutExerciseEntry` اتعاد استخدامها جوة `WorkoutDetailData`، و`ExerciseStep` القائمة اتعاد استخدامها جوة `WorkoutStepDetailsData`، و`FoodIngredient` و`NutritionFact` فضلوا زي ما هما جوه `FoodDetails`. الموديل الجديد المشترك الوحيد على مستوى الفيتشر هو `MealCatalogItem` لأنه بيخدم أربع خلايا وشاشتين كتالوج بنفس شكل البيانات، فإنشاؤه بدل أربع نسخ مكررة هو القرار الأصغر.

### 1 و2 و3 و4: دفعة التمارين

- `WorkoutDetailView` في `lib/view/workout_tracker/workout_detail_view.dart`
  - الموديل: `WorkoutDetailData` في ملف جديد `lib/view/workout_tracker/models/workout_detail_data.dart`.
  - الحقول: `id` اختياري `int?`، و`image` و`title` و`exercisesLabel` و`time` و`schedule` و`difficulty` نصوص بديفولت فاضي، و`durationMinutes` و`calories` اختياري `int?`، و`exercises` قائمة `WorkoutExerciseEntry`، و`equipment` قائمة نصوص. وفيه فاكتوري `fromMap` لقراءة شكل الخريطة القديم بأمان عند حدود التحويل بس.
  - تغيير الكونستركتور: `dObj` من `Map` لـ`WorkoutDetailData`. الجسم بقى بيقرأ الحقول مباشرة بقيمات آمنة بدل `widget.dObj["title"].toString()` اللي كان بيطبع `null` الحرفي لو العنوان ناقص.
  - المستدعين اتحدثوا: `WorkoutTrackerView._detailRow` بقت تبني `WorkoutDetailData` بدل خريطة، وقسم الـhome في `latest_workout_section.dart` بقى يبني نفس الموديل بدل الخريطة المضمنة، و`WhatTrainRow` بيمرر الموديل بتاعه مباشرة.
  - التيست: `test/view/workout_tracker/workout_typing_test.dart` مجموعة `WorkoutDetailView typing` فيها 3 حالات: موديل كامل بيرسم العنوان والصعوبة والمعدات والتمرين، وموديل فاضي من غير نص `null` وزر البدء ظاهر، وحالة أرقام `durationMinutes: 32` و`calories: 210` بترسم سطر المقاييس من غير خطأ نوع.
  - قبل التحويل: التشغيل فشل في التحميل بخطأ `Method not found: 'WorkoutDetailData'` والملف ما كملش. بعد التحويل: التلات حالات عدوا ضمن تشغيل 9 حالات للدفعة كلها ناجح.

- `ExercisesStepDetails` في `lib/view/workout_tracker/exercises_step_details.dart`
  - الموديل: `WorkoutStepDetailsData` في ملف جديد `lib/view/workout_tracker/models/exercise_step_details_data.dart`.
  - الحقول: `title` و`value` و`description` و`image` نصوص فاضية الديفولت، و`steps` قائمة `ExerciseStep`. وفيه `fromMap` بيحول قائمة الخطوات القديمة بنفس منطق الترقيم والأمان السابق.
  - تغيير الكونستركتور: `eObj` من `Map` لـ`WorkoutStepDetailsData`، ودالة الخطوات بقت ترجع `widget.eObj.steps` مباشرة.
  - المستدعين اتحدثوا: `WorkoutDetailView` بقى يبني الموديل من عنصر التمرين `WorkoutExerciseEntry`، وبطاقة الإحماء بقت `WorkoutStepDetailsData(title: ...)` بدل خريطة من عنصر واحد.
  - التيست: حالتان في نفس ملف دفعة التمارين: موديل كامل بخطوة واحدة مرسومة بعنوانها وتفاصيلها وقيمتها، وموديل فاضي من غير نص `null` ومن غير خطأ.
  - قبل التحويل: نفس فشل التحميل العام للدفعة. بعده: الحالتان عدوا.

- `WhatTrainRow` في `lib/widget/what_train_row.dart`
  - الموديل: إعادة استخدام `WorkoutDetailData` نفسه لأنه كان بيمرر الخريطة كلها لشاشة التفاصيل أصلاً، فالموديل الواحد بيخدم الصف والشاشة من غير نسخ.
  - تغيير الكونستركتور: `wObj` من `Map` لـ`WorkoutDetailData`، والقراءة بقت `wObj.title` و`wObj.exercisesLabel` و`wObj.time` و`wObj.image`. لاحظ إن مفتاح الخريطة القديم `exercises` بقى اسمه في الموديل `exercisesLabel` عشان ميتلخبطش مع قائمة التمارين الفعلية.
  - المستدعي اتحدث: حاوية `WorkoutUpcomingSection` بقت تاخد `List<WorkoutDetailData>` في `detailRows`.
  - التيست: حالتان: موديل كامل بيطبع العنوان وسطر `11 Exercises | 32 mins ` بنفس شكل القديم، وموديل فاضي من غير نص `null`.
  - قبل التحويل: فشل تحميل عام. بعده: الحالتان عدوا.

- `UpcomingWorkoutRow` في `lib/widget/upcoming_workout_row.dart`
  - الموديل: `UpcomingWorkoutData` في نفس ملف `workout_detail_data.dart` بحقول `image` و`title` و`time` كلها بديفولت فاضي، مع `fromMap` للتحويل الآمن.
  - تغيير الكونستركتور: `wObj` من `Map` لـ`UpcomingWorkoutData`.
  - المستدعي اتحدث: `WorkoutTrackerView._upcomingRow` بقت ترجع الموديل، والحاوية بقت `List<UpcomingWorkoutData>`.
  - التيست: حالتان موديل كامل وفاضي في نفس ملف دفعة التمارين.
  - قبل التحويل: فشل تحميل عام. بعده: الحالتان عدوا.

نتيجة دفعة التمارين مجمعة بعد التحويل: `+9: All tests passed!` في ملف `workout_typing_test.dart` لوحده.

### 5: `NotificationRow`

- الموديل: `NotificationRowData` معرفة في نفس ملف الويدجت `lib/widget/notification_row.dart` على نمط `ExerciseStep` القائم في `step_detail_row.dart`. الحقول: `image` و`title` و`body` و`time` بديفولت فاضي، وفيه `fromMap` تحويلي.
- تغيير الكونستركتور: `nObj` من `Map` لـ`NotificationRowData`. شرط رسم الجسم بقى `nObj.body.trim().isNotEmpty` بدل فحص وجود المفتاح في الخريطة.
- المستدعي اتحدث: `NotificationView` بقى يبني `NotificationRowData` بالقيم الحقيقية من سجل الإشعارات، والجسم الفاضي بيبقى نص فاضي فمش بيترسم زي قبل كده بالظبط.
- التيست: حالتان في `test/widget/meal_and_misc_typing_test.dart`: موديل كامل بعنوان وجسم ووقت مرسومين، وموديل فاضي من غير نص `null`.
- قبل التحويل: ملف التيست فشل في التحميل لأن الموديل مكنش موجود والواجهة لسه `Map`. بعده: الحالتان عدوا.

### 6: `TodaySleepScheduleRow`

- الموديل: `TodaySleepScheduleData` في نفس الملف بحقول `image` و`name` و`time` و`duration` بديفولت فاضي و`fromMap` تحويلي.
- تغيير الكونستركتور: `sObj` من `Map` لـ`TodaySleepScheduleData`.
- ملحوظة سلوك مقصودة وموثقة: الوقت الفاضي أو غير القابل للتحليل كان بيوقع المشهد بخطأ `parse` في الكود القديم لأنه كان بيحول نص `null` الحرفي. دلوقتي دالة داخلية `formattedTime` بترجع النص الخام أو الفاضي من غير ما ترمي استثناء. في البيانات السليمة الناتج مطابق حرفياً للقديم.
- المستدعي اتحدث: `SleepTrackerView` بقت `todaySleepArr` من نوع `List<TodaySleepScheduleData>` وبتبني الموديل من كلارم النوم مباشرة.
- التيست: حالتان: موديل كامل بوقت بصيغة التخزين الحقيقية `dd/MM/yyyy hh:mm aa` بيترسم الاسم المنسق والمدة، وموديل فاضي من غير نص `null` ومن غير كراش تحويل تاريخ.
- قبل التحويل: فشل تحميل عام لملف التيست. بعده: الحالتان عدوا.

### 7 و9 و10 و2 و14 و15: عيلة كتالوج الوجبات بموديل مشترك واحد

- الموديل: `MealCatalogItem` في ملف جديد `lib/view/meal_planner/models/meal_catalog_item.dart`.
  - الحقول: `name` و`image` و`bigImage` وهو مفتاح `b_image` القديم و`size` و`time` و`kcal` و`number` و`description` و`fats` و`proteins` و`carbs` نصوص بديفولت فاضي، و`ingredients` قائمة `FoodIngredient`، و`steps` قائمة نصوص.
  - وفيه فاكتوري `fromMap` بيجمع أزواج الوصفة المرقمة من الشكل القديم لو احتاجها أي مستدعٍ خارجي، لكن المستدعين الإنتاجيين بقوا يبنوا الموديل مباشرة.

- `PopularMealRow` في `lib/widget/popular_meal_row.dart`: الباراميتر `mObj` بقى `MealCatalogItem`، والقراءة بقت حقول مباشرة، والصورة الفاضية بقت `SizedBox` بنفس المقاس.
- `MealRecommendCell` في `lib/widget/meal_recommend_cell.dart`: الباراميتر `fObj` بقى `MealCatalogItem`. أهم إصلاح هنا إن `name` كان بيروح لـ`Text` من غير تحويل نوع، ودلوقتي هو نص typed فمفيش خطأ نوع محتمل.
- `MealCategoryCell` في `lib/widget/meal_category_cell.dart`: الباراميتر `cObj` بقى `MealCatalogItem`، ونفس إصلاح نوع الاسم.
- `FindEatCell` في `lib/widget/find_eat_cell.dart`: الباراميتر `fObj` بقى `MealCatalogItem`، وقيمتا `name` و`number` كانوا من غير تحويل نوع وبقوا نصوص typed.
- `MealFoodDetailsView` في `lib/view/meal_planner/meal_food_details_view.dart`:
  - الباراميتر `eObj` بقى `MealCatalogItem` والعنوان بيقرأ `widget.eObj.name`.
  - القوائم الداخلية التلاتة بقت `List<MealCatalogItem>`.
  - دوال الوصفة القديمة `_pancakeRecipeFields` اللي كانت بترجع خريطة اختفت، واتبدلت بدالتين صغيرتين `_pancakeIngredients` و`_pancakeSteps` بترجعوا قوائم typed بنفس نصوص الـARB وحصرياً على عنصري البانكيك زي قبل كده بالظبط.
  - فلترة البحث بقت على `item.name` بدل `item["name"]!`.
- `FoodInfoDetailsView` في `lib/view/meal_planner/food_info_details_view.dart`:
  - الباراميتران `mObj` و`dObj` بقوا `MealCatalogItem`.
  - `FoodDetails.fromCatalog` في `lib/view/meal_planner/models/food_details.dart` اتحولت لتاخد الموديل الـtyped بدل خرايط، ونفس منطق التنقية والاستخراج اتنقل لحقول الموديل: الحقائق من `kcal` و`fats` و`proteins` و`carbs`، والسعرات أول رقم في نص الـ`kcal`، والجرامات أول رقم في نص كل ماكرو، وصورة الجدول من `bigImage` وإلا `image`، والوصفة من قائمتي المكونات والخطوات مع تجاهل الفاضي.
  - اختلاف مقصود واحد موثق: اسم الطعام الناقص كان بيظهر حرفياً `null` في العنوان والسطر المشترك كان بيبقى `null` كمان. دلوقتي الاسم الفاضي هو نص فاضي، وهو ده بالظبط إصلاح الـfallback المطلوب في بريف الموجة.
- المستدعين اتحدثوا كلهم:
  - `MealPlannerView.findEatArr` بقت قائمة `MealCatalogItem` ودالة `_openMealFoodDetails` بقت تستقبل الموديل.
  - حاوية `MealPlannerFindEatSection` بقت typed بالكامل من غير كاست.
  - التنقلات الداخلية من `MealFoodDetailsView` لشاشة تفاصيل الطعام بقت تمرر عناصر الكتالوج الـtyped كما هي.
- التيستات:
  - `test/widget/meal_and_misc_typing_test.dart` فيها حالتان لكل خلية من الأربع: موديل كامل بيطبع الاسم وسطر المقاييس بنفس صيغة القديم، وموديل فاضي من غير نص `null`. خلية الفئة بتتشغل في `SizedBox` بارتفاع 120 زي الاستخدام الحقيقي في الشريط الأفقي لأن الويدجت فيها `Flexible` محتاج ارتفاع محدود، وده ضبط إطار تيست مش تغيير في الويدجت.
  - `test/view/meal_planner/meal_typing_test.dart` فيها: `MealFoodDetailsView` موديل كامل بيطبع `Breakfast` وموديل فاضي من غير `null`، و`FoodInfoDetailsView` موديل كامل بيطبع اسم الطعام وسطر الإضافة للوجبة المقصودة وموديل فاضي من غير `null`، وحالة وحدة للموديل نفسه بتثبت إن `FoodDetails.fromCatalog` بيقرأ الحقول الـtyped ويستخرج السعرات والمكونات والخطوات صح.
  - قبل التحويل: ملفا التيست دول فشلوا في التحميل بخطأ `Method not found: 'MealCatalogItem'` وغيره، وخرج التشغيل بكود 1 من غير ما ولا حالة تكمل. بعده: الحالات الست في ملف الوجبات والثماني حالات بتوع الخلايا عدوا ضمن التشغيل المشترك 32 حالة ناجح.

### 8: `NutritionRow`

- الموديل: `NutritionRowData` في نفس الملف `lib/widget/nutritions_row.dart`. الحقول: `title` و`image` و`unitName` نصوص، و`value` و`maxValue` من نوع `double` بديفولت صفر، مع `fromMap` بيحول النصوص أو الأرقام القديمة بأمان.
- تغيير الكونستركتور: `nObj` من `Map` لـ`NutritionRowData`.
- العرض: القيمة بتتظهر من غير كسور لو هي عدد صحيح، فالمجموع 450 بيطبع `450 kcal` زي القديم بالظبط. نسبة شريط التقدم بقت صفر عند غياب القيمة القصوى بدل قسمة احتياطية على 1 كانت بتخلي الشريط ممتلئ في حالة البيانات الناقصة. ده اختلاف في حالة الناقص بس وموثق هنا، ومفيش أي فرق في البيانات الكاملة.
- المستدعي اتحدث: `MealScheduleView._nutritionObj` بقت ترجع الموديل مباشرة من مجموع سعرات اليوم، والقيمة القصوى 2000 أو المجموع لو أكبر زي قبل كده.
- التيست: حالتان في ملف التيست المشترك: موديل كامل بأرقام `double` بيطبع `Calories` و`450 kcal`، وموديل فاضي من غير نص `null` ومن غير بقاء مؤقت معلق. إطار التيست بيقدم الوقت 6 ثواني بعد الرسم لأن شريط التقدم بيتأنيم على 5 ثواني، وده سلوك الويدجت الأصلي مش تغيير.
- قبل التحويل: فشل تحميل عام. بعده: الحالتان عدوا.

### 11: `LatestActivityRow`

- الموديل: `LatestActivityData` في نفس الملف بحقول `image` و`title` و`time` نصوص، و`kcal` و`duration` اختياريين `String?` ومعاهم `fromMap` تحويلي.
- تغيير الكونستركتور: `wObj` من `Map` لـ`LatestActivityData`.
- منطق العرض اتنقل كما هو: السعرات الناقصة أو `--` بتطبع `--`، والمدة الناقصة بتطبع `--` من خلال نفس دالة التوطين، فالمخرجات الكاملة مطابقة للقديم.
- المستدعين اتحدثوا: `LatestActivitySection` بقت `List<LatestActivityData>`، و`ActivityTrackerView._latestActivities` بقت تبني الموديل من دخلات الجدول المكتملة مع تمرير الناقص كـ`null` عشان يظهر `--` زي قبل كده.
- التيست: حالتان: موديل كامل بيرسم العنوان والوقت المضى والسعرات والمدة، وموديل فاضي من غير نص `null`. لاحظ إن الموديل الفاضي هنا بيطبع `--` الحرفي للمقاييس وهو سلوك الويدجت الأصلي المقصود مش نص `null`.
- قبل التحويل: فشل تحميل عام. بعده: الحالتان عدوا.

### ملخص نتيجة التيستات الجديدة

- ملف دفعة التمارين: 9 حالات.
- ملف التيست المشترك للويدجت: 18 حالة، حالتان لكل ويدجت من التسعة المتبقين باستثناء العيلة اللي في ملفها الخاص.
- ملف تيست شاشتي الوجبات: 5 حالات، منها حالة وحدة على مستوى الموديل.
- المجموع: 32 حالة جديدة. الحساب بيطابق فرق التشغيل الكامل بالظبط: 852 قاعدة زائد 32 يساوي 884.

## تحديث التيستات القائمة

ثمانية ملفات تيست قديمة كانت بتبني الخرايط بنفسها للويدجت دي، فاتحدثت لبناء الموديلات الـtyped مع بقاء كل التأكيدات (assertions) حرفياً زي ما هي من غير أي تخفيف:

- `test/widget/notification_row_test.dart`
- `test/view/workout_tracker/workout_detail_view_test.dart`
- `test/view/workout_tracker/exercises_step_details_test.dart`
- `test/view/w3_copy_rendering_test.dart`
- `test/view/uncovered_screens_test.dart`
- `test/view/meal_planner/overflow_g2_g5_g6_test.dart`
- `test/view/meal_planner/meal_food_details_recipe_test.dart`
- `test/view/meal_planner/food_info_details_view_test.dart`

في ملف `food_info_details_view_test.dart` دالة بناء طعام البانكيك بقت ترجع `MealCatalogItem` بقائمتي مكونات وخطوات typed بدل خريطة المفاتيح المرقمة، وكل مواقع الاستدعاء بقت تمرر موديلات. ملحوظة أمانة: حالة في `w3_copy_rendering_test.dart` كانت بتمرر مفتاح `name` لشاشة تفاصيل التمرين والكود القديم كان بيقرأ `title` فكان المفتاح ده مهمل عملياً والتأكيدات كانت على لصق الصعوبة بس. عند التحويل المفتاح المهمل بقى حقل `title` الصح في الموديل، والتأكيدات فضلت كما هي.

## القسم 3: الويدجت اللي ما اتحولتش

مفيش ولا ويدجت من الخمسة عشر المحولة وقفت في النص. الكل اتحول واتغطى بتيست. اللي ماتحولش وهو خارج نطاق الويدجت أصلاً:

- `lib/view/home/daily_target_store.dart` فيه `static final Map<String, int> _memory` وهو كاش تخزين داخلي مش باراميتر عرض، فهو مش من عيلة P26 وماتلمسش. ده تأكيد بحثي: بقى هو أثر `final Map` الوحيد المتبقي في `lib/view` بعد التحويل.
- عناصر P27 لحد P43 خارج النطاق صراحة حسب البريف، ومتسجلين هنا كمتابعات بس، ومفيش أي محاولة لإصلاحهم في الموجة دي: مشاكل التخزين والتوطين والفايض المذكورة في تقرير الفحص الكامل فضلت زي ما هي.

## القسم 4: أرقام التحقق المقاسة

كل الأرقام اللي تحت اتقاست حية في الجلسة دي على الفرع `fix/nutrifix-p26-typing-wave` عند قاعدة `e67a4083136168258566a2ac3798323f29e06f3a` زائد فروق الموجة قبل الكوميت:

- تشغيل الـbaseline الكامل قبل أي كود على الهيد: 852 ناجح، صفر فشل، تغطية `LH=11167 LF=13908 PCT=80.29`. تخطي القياس اترفض بالأدلة الموثقة في أول التقرير.
- اختبارات RED لدفعة التمارين قبل الكود: فشل تحميل الملف بخطأ `Method not found` للموديلات الجديدة وكود خروج 1.
- اختبارات RED لبقية الويدجت قبل الكود: فشل تحميل الملفين بخطأ `Method not found: 'MealCatalogItem'` وغيره وكود خروج 1 من غير اكتمال أي حالة.
- اختبارات الأنواع الجديدة بعد التحويل مجمعة: 32 ناجح وصفر فشل في التشغيل المشترك للملفات التلاتة.
- التشغيل المركز الأول (مجلدات `workout_tracker` و`meal_planner` و`home` و`widget` زائد ملفي `w3_copy_rendering_test.dart` و`uncovered_screens_test.dart`): 216 ناجح وصفر فشل.
- التشغيل المركز الثاني (مجلدا `sleep_tracker` و`core`): 322 ناجح وصفر فشل. لا يوجد مجلد `test/app` في الريبو فمفيش ما يتشغل منه.
- التحليل الثابت: `flutter analyze --no-pub` طلع `No issues found!` في التشغيل النهائي قبل التشغيل الكامل الأخير. تشغيل وسيط قبل إصلاح ترتيب الاستيرادات كان مطلع 3 ملاحظات `info` بس على ترتيب الاستيرادات في ملفات تيست، واتصلحت واختفت.
- التنسيق: اتشغل `dart format` على الـ40 ملف Dart المعدل في الموجة فاتغير 7 منهم تنسيقياً بس في التشغيل الأول. فحص نهائي بـ`--set-exit-if-changed` على كل الـ40 ملف طلع بكود خروج صفر من غير أي تغيير مطلوب.
- التشغيل الكامل النهائي مع التغطية مرة واحدة بعد آخر تغيير كود، بالأمر `flutter test --coverage --no-pub`: 884 ناجح وصفر فشل. الحساب: 852 قاعدة زائد 32 تيست نوع جديد يساوي 884 بالظبط.
- التغطية النهائية من ملف `coverage/lcov.info` المولد في التشغيل الكامل: `LH=11211 LF=14050 PCT=79.79`. الحد الأدنى المطلوب 70.0% ومتعدي. الزيادة عن القاعدة `LH` زادت 44 و`LF` زادت 142 بسبب أسطر الموديلات الجديدة.
- حقل ما بعد آخر تغيير: التشغيل الكامل الأخير اتشغل بعد آخر تعديل كود وبعد التنسيق النهائي، على شجرة عمل قاعدتها `e67a4083136168258566a2ac3798323f29e06f3a` زائد فروق هذه الموجة غير المكوميتة وقت القياس. شا الكوميت الخاصة بالموجة نفسها مش ممكن تنكتب جوة التقرير لأنه جزء من الكوميت، فهي مسجلة في رسالة التسليم للمالك وتتأكد من `git log` بعد الكوميت. كتابة التقرير نفسه بعد التشغيل ده ملف وثائق بس ومش تغيير كود.
- فحص البقايا: بحث `final Map` في `lib/widget` طلع صفر، وفيه خريطة الكاش الداخلية الوحيدة في `daily_target_store.dart` الموثقة في القسم 3. بحث فهارس الخرايط `["` في ملفات الويدجت المحولة طلع صفر.
- اختلافات موثقة عن التعليمات أو الحالة المتوقعة:
  - العدد الحقيقي 15 مش 13، والفرق موثق بالأدلة في القسم 1، والموجة كملت بالـ15 كلهم بدل الوقوف عند الرقم.
  - تخطي الـbaseline اترفض بالأدلة الآلية الأربعة، فاتعمل تشغيل baseline كامل إضافي قبل الكود.
  - اتستخدم `--no-pub` في كل التشغيلات المعلنة لأن البريف بيجيز كده عند احتمال نفاد الذاكرة مع `pub get`، وده مصرّح بيه هنا صراحة. القياسات كلها على نفس التبعيات المقفلة.
  - مفيش أي شغل جهاز أو محاكي في الموجة دي، ومفيش نشر ولا دمج ولا تاج ولا أي تغيير في تبعيات أو مخطط قاعدة بيانات أو سلوك بصري في البيانات الكاملة.
  - ملف `coverage/lcov.info` المولد اتعاد إنشاؤه في التشغيلات الكاملة ومش داخل في الكوميت.
  - ملف `docs/nutrifix-master-audit-report-2026-12-07.md` غير المتتبع من قبل الموجة فضل بره الكوميت زي ما كان.
