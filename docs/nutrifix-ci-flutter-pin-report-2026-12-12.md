# تقرير تثبيت Flutter في CI على 3.50.3 (2026-12-12)

## (0) حالة Step 0 والتثبيت كما وُجد

- `git rev-parse --abbrev-ref HEAD` أعطى `fix/nutrifix-phase4-food-search`، و`git rev-parse HEAD` أعطى `10b121ce2573f2b460f43b50b7f8c6d14a3edf90`، و`git status --porcelain` فارغ تمامًا. مطابق للمتوقع حرفيًا بلا أي تعارض يغير الخطة.
- ملف `.github/workflows/ci.yml` قُرئ كاملًا (61 سطرًا). آلية التثبيت إجراء `subosito/flutter-action@v2` بقيمة `flutter-version` وقناة `stable` وخيار `cache: true` من دون مفتاح كاش يدوي يضمّن الإصدار. الأسطر ذات الصلة كما هي:
  - السطر 19: ‏`- uses: subosito/flutter-action@v2`
  - السطر 21: ‏`flutter-version: '3.47.5'`
  - السطر 22: ‏`channel: stable`
  - السطر 23: ‏`cache: true`
  - السطر 31: ‏`- run: dart run tools/check_coverage.dart 70.0`
- الوظيفة الوحيدة `checks` على `ubuntu-latest` وخطواتها بالترتيب: ‏checkout، وتحرير مساحة القرص، وتثبيت Flutter، و`flutter pub get`، و`flutter gen-l10n`، وفحص format، و`flutter analyze --fatal-infos`، و`flutter test --coverage` بمتغير `TZ: Africa/Cairo`، وبوابة التغطية 70.0، وتيستات Worker الخاصة بـriver-proxy، وتكوين keystore مؤقت، وبناء Android debug، وبناء Android release، ورفع artifact التغطية كخطوة اختيارية.
- أرضية التغطية كما وُجدت وكما بقيت طوال الجلسة: ‏70.0 في السطر 31، ولم تتغير.

## (1) فرق تثبيت Flutter الدقيق

تغيرت قيمة الإصدار وحدها في السطر 21 من `3.47.5` إلى `3.50.3`، بلا أي تغيير في وظيفة أو خطوة أو بوابة أو أرضية تغطية أو كاش:

```diff
-          flutter-version: '3.47.5'
+          flutter-version: '3.50.3'
```

الإجراء ثبّت الإصدار الجديد بنجاح في تشغيل CI أدناه، فلم يلزم أي بديل ولا أي قناة غير مستقرة، والتثبيت الدقيق المعتمد هو `3.50.3` على قناة `stable` كما قضى قرار المالك.

## (2) فحص السلامة المحلي

- `flutter --version` محليًا أعطى: ‏Flutter 3.50.3 على قناة stable مع Dart 3.14.3، مطابقًا للمتوقع.
- المجموعة المركزة لمجلدات التخزين التي فشلت في CI سابقًا شُغلت بالأمر التالي: ‏`flutter test test/core/storage test/core/settings test/core/auth test/core/data/repositories test/core/controller test/river_meal/features/viewmodels test/river_workout/viewmodels test/view/home/manual_health_test.dart test/view/profile/profile_view_test.dart test/integration --no-pub`، والنتيجة `exit=0` مع سطر الختام `+261: All tests passed!`. لا تشغيل كامل محليًا لأن تغيير هذه الجلسة إعداد CI فقط، ولم يُلمس أي كود Dart (حالة git قبل الالتزام أظهرت `.github/workflows/ci.yml` وحده معدلًا).

## (3) الدفع ورؤوس الـPR

- التزم تغيير الـworkflow وحده في commit ‏`3b036a7a02c6c0d9404c44b6c1947176a0adba6c` بعنوان `ci: pin Flutter 3.50.3 to match the SDK the code and Android template require` (ملف واحد، إدخال واحد وحذف واحد).
- دُفع لفرع `fix/nutrifix-phase4-food-search` وحده دفعًا طبيعيًا بلا force وبلا أي فرع آخر وبلا وسوم: ‏`10b121c..3b036a7` مع `push-exit=0`. رأس الـPR رقم 2 بعد الدفع: ‏`3b036a7a02c6c0d9404c44b6c1947176a0adba6c`، والحالة OPEN.
- هذا التقرير يُلتزم ويُدفع لاحقًا للفرع نفسه كتحديث وثائقي أخير، ورقم التزامه يظهر في رأس الـPR النهائي بسطر الحكم الختامي للجلسة.

## (4) نتائج CI لكل وظيفة في تشغيلات هذه الجلسة

التشغيل الوحيد المنجز بالكامل في هذه الجلسة على رأس التثبيت هو 48955209354 على الرأس `3b036a7`:

- الوظيفة `checks` برقم 150571516953 نتيجتها `failure` في 1m23s مع `watch-exit=1`.
- ناجحة: إعداد الوظيفة، وcheckout، وتحرير مساحة القرص، وإجراء `subosito/flutter-action@v2` نفسه (أي أن 3.50.3 متاح ومثبت فعليًا على قناة stable)، و`flutter pub get`، و`flutter gen-l10n`، وفحص `dart format --output=none --set-exit-if-changed`.
- فاشلة: خطوة `Run flutter analyze --fatal-infos` وحدها، وانتهت بـexit code 1 مع تعليق `.github#376`. أول خطأ من السجل حرفيًا: ‏`info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/app/app_routes.dart:1:1 • deprecated_member_use`، وعدد أسطر `deprecated_member_use` في السجل 252، وآخرها ينتهي بـ`##[error]Process completed with exit code 1.`.
- متخطاة بعد الفشل: ‏`flutter test --coverage` وبوابة التغطية وتيستات الـWorker وبناءا Android ورفع الـartifact. أي أن نتيجة خطوة التيستات تحت 3.50.3 في الـCI لم تُثبت بعد في أي اتجاه، لأن الوظيفة توقفت قبلها.
- لم يُحاول أي تصحيح إعدادات إضافي: السجل يثبت أن إدخال الإجراء سليم وأن التثبيت نجح، فلا خطأ كاش ولا خطأ إدخال من Step 1. الفشل سببه ظهور عائلة ملاحظات إهمال جديدة كاملة في SDK 3.50.3 تصطدم ببوابة `--fatal-infos` القائمة، وإزالة تلك البوابة تغيير بوابة خارج تفويض هذه الجلسة، وإصلاح الاستيرادات الـ252 تغيير كود Dart محظور هنا. للسياق فقط، التشغيلان السابقان 48889418154 و48900679819 على الرأس `10b121c` كانا أحمرين في خطوة التيستات تحت 3.47.5 بـ947 ناجحًا و50 فاشلًا، ولم يُعادا في هذه الجلسة.

## (5) ما يبقى للمالك

- قرار حاكم مطلوب قبل أي دمج، بمسارين بديلين لا ثالث لهما في جلسة متابعة: ‏(أ) جلسة إعداد CI فقط تخفف بوابة التحليل من `--fatal-infos` لهذه العائلة تحديدًا بقرار مالك صريح، ليصل الـCI إلى خطوة التيستات تحت 3.50.3 ويُحسم بها أصلًا ما إذا كانت نظرية إصدار الـSDK تفسر فشل التخزين الخمسين؛ أو (ب) جلسة كود Dart تهاجر استيرادات `material.dart` إلى `material_ui` في المواضع الـ252 مع تشكيلة كاملة ملزمة قبل الدفع. إلى أن يُحسم أحد المسارين وتخضر كل الوظائف، يبقى الـPR مفتوحًا أحمر ولا يُدمج.
- قرار الدمج نفسه بعد الخضرة الكاملة هو قرار المالك وحده، ولم يُدمج شيء ولم يُفعّل auto-merge ولم تُعطَ أي موافقة ذاتية.
- نشر بروكسي USDA باتباع `tools/usda-proxy/README.md` ثم إعادة البناء بالثابت `kUsdaProxyBaseUrl`، ونشر رابط سياسة الخصوصية المستضافة، ونشر قواعد Firestore وتفعيل App Check بعد الدمج. كلها بنود مالك قائمة كما هي.
