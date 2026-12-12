# تقرير التحقق على الجهاز: Nutrifix fix wave (W9 / W5 / W8 + G2 / G5 / G6)

**التاريخ:** 2026-12-07
**الريبو:** `E:\old_flutter\fitness_workout_app_1-fitness_app`
**نوع العمل:** verification فقط. لم يتم إصلاح أي شيء.

---

## حالة البداية (Step 0) والانحرافات عن البيسلاين

الأوامر المنفذة:

```
git rev-parse --abbrev-ref HEAD   -> fix/nutrifix-readme-210
git rev-parse HEAD               -> 45885422c75e3f3c1fa6da363557671a31393b68
git status --porcelain           -> ?? docs/nutrifix-master-audit-report-2026-12-07.md
git log --oneline -3             -> 4588542 docs: correct the notifications scheduling sentence in README
                                   517f056 docs: correct stale numbers, paths and claims in README, parity plan and rules comment
                                   7bd1580 docs(audit): close the campaign ledger
```

**الانحراف عن البيسلاين المكتوب في البرومبت:** البرومبت توقع `main` عند `7bd1580`. الحالة الفعلية كانت الفرع `fix/nutrifix-readme-210` عند `4588542`، وهو `7bd1580` زائد commitين docs-only (`517f056` ثم `4588542`). حسب التعليمات: لم أعمل switch ولا pull ولا clean، وكملت على الـ HEAD الفعلي `4588542`. كل القياسات في التقرير ده اتعملت عند `4588542`. الشجرة نظيفة ما عدا التقرير الأوديت غير المتعقب `docs/nutrifix-master-audit-report-2026-12-07.md`.

**ملاحظة على الملفات:** البرومبت ذكر `lib/view/meal_planner/food_info_details.dart`، لكن الملف الفعلي اسمه `lib/view/meal_planner/food_info_details_view.dart`. ده الملف اللي قريته واختبرته.

**الأداة:** البرومبت طلب Flutter `3.47.5` (وهو pin الـ CI في `.github/workflows/ci.yml:21`). النسخة دي غير مثبتة على الجهاز. المتاح: `3.47.8` و`3.50.0`. استخدمت `C:\Users\ASUS\fvm\versions\3.47.8\bin\flutter.bat` (أقرب patch، نفس الـ minor)، ولم أعمل `fvm use`.

---

## الجزء 1: W9 navigation على الجهاز (AC2 / AC3 / AC4)

**الحالة: NOT DONE.**

السبب: تركيب الـ APK فشل على الجهاز (تفاصيله في قسم الجهاز). لم يتم فتح التطبيق أصلاً، فمافيش أي check من دول اتنفذ:

| Check | الحالة | السبب |
|---|---|---|
| Tab state retention (Workout deep ثم Meal ثم رجوع) | NOT DONE | الـ APK لم يُثبّت |
| نفس الاختبار لزوج تابات تاني | NOT DONE | الـ APK لم يُثبّت |
| System back داخل تاب nested (pop level واحد، مش exit ومش tab switch) | NOT DONE | الـ APK لم يُثبّت |
| Tab root restoration من deep route | NOT DONE | الـ APK لم يُثبّت |
| الـ 7 SelectView destinations (Home, Meal Planner, Workout Tracker, Sleep Tracker, Photo Progress, Calories Estimation, Reminder) | NOT DONE | الـ APK لم يُثبّت |
| logcat E/flutter count | NOT DONE | التطبيق لم يُشغّل؛ لا يصح الإبلاغ عن 0 بدون قياس |

---

## الجزء 2: W5 health dialogs و read-back على الجهاز

**الحالة: NOT DONE.**

السبب: نفس مانع التركيب. لم يتم الدخول بحساب الاختبار ولا الوصول لشاشة Home:

| Check | الحالة | السبب |
|---|---|---|
| فتح dialog الـ steps وإدخال قيمة وحفظها وظهورها على الكارت | NOT DONE | الـ APK لم يُثبّت |
| فتح dialog الـ heart-rate وإدخال قيمة وحفظها | NOT DONE | الـ APK لم يُثبّت |
| Pre-fill عند إعادة الفتح | NOT DONE | الـ APK لم يُثبّت |
| الثبات بعد relaunch كامل | NOT DONE | الـ APK لم يُثبّت |
| قيمة غير صالحة (validation) | NOT DONE | الـ APK لم يُثبّت |

القيم المدخلة والظاهرة: لا توجد، لأن المرحلة لم تنفذ.

---

## الجزء 3: W8 exact alarms على الجهاز

**الحالة: NOT DONE.**

السبب: نفس مانع التركيب.

ما تم قياسه فعلاً وبشكل read-only قبل التوقف:

```
adb shell date                     -> Mon Dec  7 23:39:22 EET 2026
adb shell getprop persist.sys.timezone -> Africa/Cairo
adb shell appops get com.nutrifix.app SCHEDULE_EXACT_ALARM
   -> No operations.
      Default mode: default
```

المانيفست يعلن `SCHEDULE_EXACT_ALARM` و`POST_NOTIFICATIONS` (`android/app/src/main/AndroidManifest.xml` السطور 4 و5). لم أغيّر أي إعداد أو صلاحية على الجهاز.

| Check | الحالة | السبب |
|---|---|---|
| إنشاء تذكير دواء 3-5 دقائق قدام وتسجيل الوقتين | NOT DONE | الـ APK لم يُثبّت |
| ظهور التذكير في القائمة | NOT DONE | الـ APK لم يُثبّت |
| وصول الإشعار في الوقت (التطبيق في الخلفية) | NOT DONE | الـ APK لم يُثبّت |
| فحص التأخير بسبب Hiber | NOT DONE | لا يوجد تذكير أصلاً |
| logcat حول وقت التذكير وتسجيل الـ alarm | NOT DONE | لا يوجد تذكير أصلاً |
| حالة صلاحية exact alarm داخل التطبيق | NOT DONE | قرأت appop فقط، والقيمة أعلاه هي ما وجدته |

---

## الجزء 4: reproduce-first لـ G2 / G5 / G6 (widget tests)

**الحالة: تم التنفيذ.** الملف المؤقت `test/tmp_overflow_repro_test.dart` اتعمل ثم اتحذف بعد التشغيل. الريبو لم يكسب أي test file.

**الأوامر المستخدمة** (بعد `$env:NO_PROXY='localhost,127.0.0.1'`):

```
C:\Users\ASUS\fvm\versions\3.47.8\bin\flutter.bat test test/tmp_overflow_repro_test.dart
C:\Users\ASUS\fvm\versions\3.47.8\bin\flutter.bat test test/tmp_overflow_repro_test.dart --plain-name "G2 Food Info at 1280x800"
C:\Users\ASUS\fvm\versions\3.47.8\bin\flutter.bat test test/tmp_overflow_repro_test.dart --plain-name "G5 MealCategoryCell at 1280 width"
```

الملف كان يعمل pump لـ:
- G2: `FoodInfoDetailsView` داخل `MaterialApp` عند `1280x800`.
- G5: 4 خلايا `MealCategoryCell` داخل `SizedBox(height: 120)` و`ListView` أفقي عند عرض `1280`.
- G6: `MealScheduleView` عند `390x844`.

### G2: Food Info عند 1280x800

**REPRODUCED.** الـ overflow: **64 pixels على الأسفل**.

```
A RenderFlex overflowed by 64 pixels on the bottom.
The relevant error-causing widget was:
  Column
  Column:file:///E:/old_flutter/fitness_workout_app_1-fitness_app/lib/view/meal_planner/widgets/food_info_add_to_meal_bar.dart:22:14
The overflowing RenderFlex has an orientation of Axis.vertical.
constraints: BoxConstraints(0.0<=w<=1280.0, 0.0<=h<=40.0)
size: Size(1280.0, 40.0)
mainAxisAlignment: end
```

الرقم (64px) مطابق للبلاغ. الـ widget المسبب: `Column` في `lib/view/meal_planner/widgets/food_info_add_to_meal_bar.dart:22`.

### G5: MealCategoryCell عند عرض 1280

**REPRODUCED.** الـ overflow: **27 pixels على الأسفل في كل خلية (4 خلايا)**.

```
A RenderFlex overflowed by 27 pixels on the bottom.
The relevant error-causing widget was:
  Column
  Column:file:///E:/old_flutter/fitness_workout_app_1-fitness_app/lib/widget/meal_category_cell.dart:26:14
The overflowing RenderFlex has an orientation of Axis.vertical.
G5 EXCEPTION: Multiple exceptions (4) were detected during the running of the current test
```

الـ widget المسبب: `Column` في `lib/widget/meal_category_cell.dart:26`. السبب المرئي من الكود: الـ cell بتتحسب `containerWidth = width * 0.2` (عند 1280 = 256) لكن الصورة جواها مربعة بحجم `containerWidth * 0.4375` (112) والنص تحتها، والـ `ListView` الأصلي ارتفاعه 120، فالارتفاع الكلي يتعدى 120.

### G6: Meal Schedule عند عرض 390

**REPRODUCED، لكن القياس مختلف عن البلاغ.** البلاغ قال 31px. القياس الفعلي: **49 pixels على اليمين** في الـ header Row، و**5.0 pixels على اليمين** في Row بتاعة Today Meal Nutrition.

```
A RenderFlex overflowed by 49 pixels on the right.
The relevant error-causing widget was:
  Row
  Row:file:///E:/old_flutter/fitness_workout_app_1-fitness_app/lib/view/meal_planner/meal_schedule_view.dart:97:16

A RenderFlex overflowed by 5.0 pixels on the right.
The relevant error-causing widget was:
  Row
  Row:file:///E:/old_flutter/fitness_workout_app_1-fitness_app/lib/view/meal_planner/meal_schedule_view.dart:194:28

G6 EXCEPTION: Multiple exceptions (2) were detected during the running of the current test
```

الـ widgets المسببة: `Row` عند `meal_schedule_view.dart:97` (عنوان القسم + عدّاد السعرات) و`Row` عند `meal_schedule_view.dart:194` (عنوان Today Meal Nutrition).

**فحص G6 على الجهاز:** NOT DONE، لأن الـ APK لم يُثبّت. لا أستطيع تأكيد أو نفي ظهور الـ overflow على شاشة الهاتف.

---

## قسم الجهاز (Device)

```
adb devices -l
13372704AR007777       device product:X6882-OP model:Infinix_X6882 device:Infinix-X6882 transport_id:10
```

الـ adb شايف الموبايل (Infinix X6882، Android 14، وشاشة 1080x2460 حسب البرومبت).

**بناء الـ APK** (من HEAD `4588542`):

```
C:\Users\ASUS\fvm\versions\3.47.8\bin\flutter.bat build apk --debug
√ Built build\app\outputs\flutter-apk\app-debug.apk
```

ملاحظة: `flutter build` عمل `pub get` تلقائياً ونجح، فلم أحتج `--no-pub`.

- **APK path:** `E:\old_flutter\fitness_workout_app_1-fitness_app\build\app\outputs\flutter-apk\app-debug.apk`
- **الحجم:** `251,165,917` bytes
- **SHA-256:** `6D4FE7EB00250792394CC621739A061DCECF2FB3FF79FFBB6D9CBD9BD8477A8B`

**محاولة التركيب:**

```
adb install -r build\app\outputs\flutter-apk\app-debug.apk
Performing Streamed Install
adb.exe: failed to install ...: Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: Existing package com.nutrifix.app signatures do not match newer version; ignoring!]
```

حسب البرومبت: التوقيع مختلف عن نسخة QA المثبتة، فالتقرير ده يوقف مراحل الجهاز ولا يعمل uninstall للتطبيق القديم. التطبيق القديم موجود على الجهاز بتوقيع مختلف، ولم ألمسه.

---

## Verdicts

| Phase | Verdict |
|---|---|
| 1. W9 navigation | NOT DONE (blocked: install signature mismatch) |
| 2. W5 dialogs and read-back | NOT DONE (blocked: install signature mismatch) |
| 3. W8 exact alarms | NOT DONE (blocked: install signature mismatch) |
| 4. G2 / G5 / G6 reproduction | PASS كعملية تحقق (كل الحالات الثلاث اتعادت إنتاجها)، وهي FAILs في التطبيق نفسه |

**Verdict النهائي:** STOPPED عند التركيب بـ `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. الجهاز موصول والـ adb شايفه، لكن الـ APK المبني من HEAD لا يمكن تركيبه فوق نسخة QA الموقعة بتوقيع مختلف. ده مش أي من الأحكام الثلاثة المسماة في البرومبت (DEVICE_VERIFICATION_COMPLETE / STOPPED_AT_PRECHECK / DEVICE_NOT_CONNECTED) بالحرف: الـ device موجود، والـ precheck المحلي فيه انحراف موثق، والتحقق على الجهاز لم يبدأ.

## العيوب المرصودة (بدون إصلاح)

1. **G2:** overflow 64px (bottom) عند 1280x800. المكان: `Column` في `lib/view/meal_planner/widgets/food_info_add_to_meal_bar.dart:22` (constraints ارتفاع 40).
2. **G5:** overflow 27px (bottom) لكل خلية عند عرض 1280 داخل سياق ارتفاع 120. المكان: `Column` في `lib/widget/meal_category_cell.dart:26`.
3. **G6:** overflow 49px (right) عند عرض 390. المكان: `Row` في `lib/view/meal_planner/meal_schedule_view.dart:97`. وoverflow إضافي 5.0px في `Row` عند `meal_schedule_view.dart:194`.
4. **بيئي مش كود:** نسخة QA المثبتة على الموبايل موقعة بتوقيع مختلف عن debug build محلي، فمنع التركيب. يحتاج قرار من المالك (uninstall أو توقيع مختلف) قبل أي verification على الجهاز.

## ملاحظات على الاكتمال

- **Full suite:** لم يُشغّل. البرومبت ينص أنه لا تغيير كود في هذا التحقق، والملف المؤقت الوحيد اتحذف. لا يوجد قياس coverage جديد.
- **E/flutter logcat count:** غير مقاس (التطبيق لم يعمل).
- **W5 values / W8 reminder times:** غير موجودة (المراحل لم تنفذ).
- لم يُعمل push ولا PR ولا tag. الـ commit المحلي يحتوي التقرير ده فقط.

---

# إعادة تشغيل 2026-12-08 (محاولة تانية)

ملاحظة: الملف ده كان موجود وcommit-ed من محاولة 2026-12-07 (`601bb57`). التعليمات بتنص على عدم الكتابة فوق ملف موجود، فالمحاولة الجديدة دي متضافة تحت المحتوى القديم وليست بديلا عنه.

## STEP 0 (الحالة الفعلية)

```
git rev-parse --abbrev-ref HEAD  -> fix/nutrifix-device-verification
git rev-parse HEAD              -> 601bb5773dd0bfb8d82b7276e08829869897f3f9
git status --porcelain          -> ?? docs/nutrifix-master-audit-report-2026-12-07.md
```

الانحراف عن البرومبت: البرومبت توقع `main` عند `7bd1580`. الحالة الفعلية: فرع التحقق نفسه عند `601bb57` وهذا `7bd1580` + 3 commits docs-only (`517f056`, `4588542`, `601bb57`). حسب التعليمات لم أعمل switch ولا pull ولا clean، وكملت على الـ HEAD الفعلي. كل الأرقام هنا مقاسة عند `601bb57`. كود التطبيق مطابق لـ main: `git diff --stat 7bd1580..601bb57` يعرض 5 ملفات docs/firestore comment فقط.

Flutter: `3.47.5` موجودة على PATH في هذه المحاولة، واستخدمتها (المحاولة السابقة استخدمت 3.47.8 من fvm). لا يوجد FVM في الريبو.

## الجهاز (مقاس)

```
adb devices -l            -> 13372704AR007777  device
wm size                   -> 1080x2460
wm density                -> 480  (أي 360dp عرض منطقي)
ro.build.version.release  -> 14
ro.product.model          -> Infinix X6882
date                      -> Tue Dec  8 00:20:23 EET 2026
```

## بناء الـ APK والتركيب

**Debug (المطلوب أولا):** `flutter build apk --debug --no-pub` من HEAD `601bb57`:

```
build\app\outputs\flutter-apk\app-debug.apk
size   = 251,142,040 bytes
sha256 = 3C2466B422396AB73EBA323EC1C836F6C4D8EFBE69E10DCCEBA7B7C71E83358B
```

`adb install -r` فشل:

```
Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: Existing package com.nutrifix.app signatures do not match newer version; ignoring!]
```

**سبب الفشل (مقاس):** النسخة المثبتة موقعة بمفتاح الـ upload:

```
CN=NutriFix, OU=Mobile, O=NutriFix, L=Cairo, ST=Cairo, C=EG
SHA-256: b87bf1c69cbeac0e80a8e439a2a0e8c3eb7bf710d10ea45f1e98fdce99bdcbd5
```

بينما الـ debug keystore المحلي:

```
SHA-256: B9:95:23:DA:5E:E0:0C:8B:7D:0E:4F:6E:B8:3B:EB:ED:A2:97:3B:59:2D:9E:8C:E9:4A:0A:5B:34:66:F5:97:03
```

**بعد سؤال المالك وموافقته الصريحة** على مسار غير مدمّر (تركيب release مطابق للتوقيع بدل uninstall):

`flutter build apk --release --no-pub`:

```
build\app\outputs\flutter-apk\app-release.apk
size   = 72,831,943 bytes
sha256 = 9FB7EA7E51E6E13D4947EF0DCC451963FB6AD9B48B2A98EBA52559FF12B295F0
V2 Signer SHA-256 = b87bf1c69cbeac0e80a8e439a2a0e8c3eb7bf710d10ea45f1e98fdce99bdcbd5  (مطابق للمثبت)
adb install -r  -> Success
lastUpdateTime  -> 2026-12-08 00:13:29
```

الـ QA install تم استبدال الـ APK بتاعه لكن داتاه لم تُمسح (install update بنفس التوقيع، بدون uninstall).

## الجزء 1: W9 navigation (AC2 / AC3 / AC4)

**الحالة: NOT DONE.**

- الفتح: Welcome In -> Get Started -> Skip -> Login.
- تسجيل الدخول بالحساب `w7-verify-20261129-0359@nutrifix.test` نجح، لكن التطبيق عرض شاشة "Verify your email": "Your email is not verified yet. Check your inbox or resend the verification email." والضغط على "I've verified my email" أعاد نفس المنع: "Please verify your email to continue".
- حسب البرومبت: لا أنشئ حساب جديد ولا أعدّل Firebase، فتوقفت هنا.
- كل الـ checks (state retention, nested back, root restoration, 7 destinations): NOT DONE.

`E/flutter` في logcat بعد المحاولة: **0**.

## الجزء 2: W5 dialogs و read-back

**الحالة: NOT DONE.** نفس المانع: مافيش وصول لشاشة Home. لم تُدخل أي قيم، فلا قيم مقاسة.

## الجزء 3: W8 exact alarms

**الحالة: NOT DONE.** نفس المانع. لم يُنشأ تذكير، ف��ا وقت تذكير ولا وقت إشعار. لم أغيّر أي صلاحية أو إعداد على الجهاز.

## الجزء 4: reproduce-first لـ G2 / G5 / G6

الملف المؤقت `test/tmp_overflow_repro_test.dart` اتعمل ثم اتحذف. الأمر:

```
flutter test --no-pub test/tmp_overflow_repro_test.dart
```

| الحالة | النتيجة | الـ overflow | المكان |
|---|---|---|---|
| G2 Food Info at 1280x800 | **REPRODUCED** | 64 pixels bottom | `Column` في `lib/view/meal_planner/widgets/food_info_add_to_meal_bar.dart:22` (constraints h<=40) |
| G5 MealCategoryCell at 1280 | **REPRODUCED** | 27 pixels bottom لكل خلية (4 خلايا) | `Column` في `lib/widget/meal_category_cell.dart:26` (constraints w=256 h=112) |
| G6 Meal Schedule at 390 | **REPRODUCED** | 49 pixels right + 5.0 pixels right | `Row` في `lib/view/meal_planner/meal_schedule_view.dart:97` و`Row` في `:194` |

فحص G6 على شاشة الجهاز الفعلية: **NOT DONE** (مافيش وصول للشاشة بدون تسجيل دخول).

## Verdicts (محاولة 2026-12-08)

| Phase | Verdict |
|---|---|
| 1. W9 navigation | NOT DONE (blocked: test account email unverified) |
| 2. W5 dialogs and read-back | NOT DONE (same block) |
| 3. W8 exact alarms | NOT DONE (same block) |
| 4. G2 / G5 / G6 | PASS كعملية إعادة إنتاج (الثلاثة اتعادوا)، وهي FAILs حقيقية في التطبيق |

## العيوب المرصودة (بدون إصلاح)

1. **G2:** overflow 64px bottom عند 1280x800. `lib/view/meal_planner/widgets/food_info_add_to_meal_bar.dart:22`.
2. **G5:** overflow 27px bottom لكل خلية عند 1280. `lib/widget/meal_category_cell.dart:26`.
3. **G6:** overflow 49px right عند 390. `lib/view/meal_planner/meal_schedule_view.dart:97`، و5.0px عند `:194`.
4. **بيئي:** حساب الاختبار غير موثق، وهذا يمنع أي verification للشاشات الداخلية. يحتاج من المالك توثيق الإيميل في Firebase Console أو حساب اختبار موثق.

## ملاحظات على الإكمال

- Full suite: **لم يُشغّل** في هذه المحاولة. لا تغيير كود دائم، والملف المؤقت الوحيد اتحذف، والبرومبت ينص على عدم تشغيله لهذه المهمة.
- field: full suite run after last code change: **no** (آخر تشغيل full suite كان في مهمة سابقة عند 7bd1580).
- E/flutter logcat count: 0 (لكن المراحل نفسها لم تنفذ).
- W5 values و W8 reminder times: غير موجودة (المراحل لم تنفذ).
- لم يُعمل push ولا PR ولا tag.
