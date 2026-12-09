# تقرير موجة P27: إزالة static flags الثيم والنصوص

النتيجة: `P27_THEME_WAVE_COMPLETE`

- الفرع: `fix/nutrifix-p27-theme-wave`
- نقطة الأساس: `364b9304afe5f85a08c4354fe1785aaf22e453f8` (قمة موجة P26)
- Flutter: `3.47.5`
- نطاق الموجة: إزالة حقل `AppColor.isDark` العام القابل للتعديل وكل statics الخاصة ب `AppStrings`، واستبدالها بآلية الثيم والترجمة المولدة. الألوان والنصوص والتصميم كما هي حرفيا، التغيير في الآلية فقط.

## 1) الجرد قبل أي تعديل

الجرد تم بسكربت قراءة قبل كتابة أي كود، على شجرة الأساس `364b930`، وشمل كل قراءة وكتابة في `lib/` و `test/`:

| العنصر | العدد المقاس |
|---|---|
| `lib`: كتابة خارجية على `AppColor.isDark` | 1 (في `lib/core/settings/theme_controller.dart`) |
| `lib`: قراءات داخلية غير مؤهلة ل `isDark` داخل getters الملف القديم | 44 |
| `lib`: إجمالي استخدامات أعضاء `AppColor.` | 925 |
| `lib`: قراءات `AppStrings.` | 525 |
| `lib`: كتابات `AppStrings` (استدعاء `attach`) | 1 (في `lib/core/settings/locale_controller.dart`) |
| `test`: كتابات `AppColor.isDark` | 48 |
| `test`: قراءات `AppColor.isDark` | 6 |
| `test`: قراءات `AppStrings.` | 153 |
| `test`: كتابات `AppStrings` (استدعاءات `attach`) | 8 |
| أعضاء `AppStrings` المميزة في `lib` و `test` معا | 189 |

ملاحظات من الجرد:

- القيم الداكنة كانت مضمنة داخل كل getter في الملف القديم، وقيم `primaryColor4` و `primaryColor7` و `primaryColor8` و `teal` و `warning` و `success` و `dangerSoft` و `splash` متطابقة في الثيمين.
- أعضاء الـ facade في `AppStrings` كانت مرآة واحد لواحد لأعضاء `AppLocalizations` المولدة (getters و methods)، فالاستبدال الجماعي حافظ على أسماء الأعضاء.
- خط الأساس المقاس قبل التعديل: full suite نجح بالكامل بعدد 884 تيست ناجح و0 فاشل، والتغطية `LH=11211` و `LF=14050` بنسبة `79.79%`.

## 2) الاستبدال لكل موقع ونتيجة التيستات

### أ) آلية الثيم الجديدة

- ملف `lib/core/utils/app_colors.dart` اتكتب من جديد: كلاس `AppColorTheme` يمتد من `ThemeExtension<AppColorTheme>`، وفيه نسختان ثابتتان `AppColorTheme.light` و `AppColorTheme.dark` بنفس قيم hex القديمة بالحرف، مع `copyWith` و `lerp`.
- الوصول من الودجتات عن طريق extension باسم `context.appColors`. لما يكون مفيش extension مسجل (هوستات تيست عارية كثيرة)، الـ fallback هو `AppColorTheme.light`، وهو نفس سلوك الفاتح الافتراضي القديم.
- التسجيل بيحصل في `lib/main.dart` داخل `_lightTheme` و `_darkTheme`.
- حقل `isDark` اتحذف نهائيا من الملف. الكاتب الوحيد الخارجي كان `ThemeController.setDark` وبقى بيغير حالة الـ provider بس من غير لمس أي static.

### ب) الودجتات التي فيها `BuildContext`

- الاستبدال الجماعي كان: `AppColor.X` تتحول ل `context.appColors.X`، و `AppStrings.X` للترجمة تتحول ل `AppLocalizations.of(context).X` بنفس اسم العضو.
- ثوابت الخطوط ومفتاح التخزين الخمسة (`fontFamilyPoppins` و `fontFamilyBody` و `fontFamilyCairo` و `fontFamilyKhand` و `onBoardingkey`) اتنقلت لملف جديد ثابت فقط اسمه `lib/core/utils/app_constants.dart`، وكل قراءاتها بقت `AppConstants.X`.
- `appBar` و `appBarTitle` في `lib/core/ui/app_bar.dart` بقوا extension methods على `BuildContext`، ومواقع استدعائهم بقت `context.appBar(...)` و `context.appBarTitle(...)`. الدالتان `appBarBackButton` و `appBarMoreButton` فضلوا كما هما لأنهما لا تقرآن لونا ولا نصا.
- `buildKeyPointText` في `lib/core/helper/learn_more_text.dart` بقى بياخد `BuildContext` كأول باراميتر، ومواقع استدعائه الأربعة في `learn_more.dart` اتحدثت.
- مساعدات `app_feedback.dart` بتقرأ الألوان من root overlay context، ولو مش موجود بتقع على `AppColorTheme.light`.

### ج) مواقع من غير `BuildContext`

- اتضاف `appLocalizationsProvider` في `lib/core/settings/locale_controller.dart` مشتق من `localeProvider` الحالي، وهو مسار القراءة للـ controllers والـ notifiers.
- مواقع صلبة أخدت باراميتر اختياري `AppLocalizations? l10n` مع fallback صريح ل `AppLocalizationsEn()`، وهو نفس fallback الـ facade القديم بالضبط، والمستدعون الحقيقيون في الإنتاج بيعدوا لهم القيمة الحقيقية: دوال `TextValidator` الاثنتا عشرة في `lib/core/utils/validators/validators.dart`، و `NutritionModelNew.fromMap`، ومصانع `MealPlan` و `WorkoutPlan`، و `NutritionAiService.parseNutritionResponse` و `getNutritionValues`، و `DashboardStats.load` و `loadAsync` و `displayNameFor`، ومساعدات الرسائل `showPlanSavedSnackBar` و `showPlanFailureSnackBar` في `ai_plan_messenger.dart`.
- الـ mixin في `lib/core/ai/saved_plan_actions.dart` بقى فيه getter مجرد اسمه `planLocalizations`، مطبق في الـ viewmodels للخطط عن طريق `ref.read(appLocalizationsProvider)`.
- `BMIController` بقى بياخد نص النوع من الـ provider، ودالتا `statusColor` و `statusTextColor` في `BmiState` بقوا methods بتاخد `AppColorTheme` كباراميتر بدلا من قراءة الفلاج العالمي. `_labelFor` حل محل كتلة النطاقات الملونة لأن اللون بقى محسوبا وقت الرسم من الثيم الحالي.

### د) مواقع `initState`

- اكتشفت التيستات الفاشلة أن مواقع في `initState` لا ينفع فيها `AppLocalizations.of(context)` لأن الـ inherited lookup قبل اكتمال `initState` يرمي assertion. المواقع دي كانت تستدعى `_weekdayLabel` في `lib/view/home/home_view.dart`، و `_weekdayLabel` و `_weekdayCompleteLabel` في `lib/view/home/activity_tracker_view.dart` عن طريق `_rebuildTrend`.
- الإصلاح في الملفين: قراءة `ref.read(appLocalizationsProvider)` داخل دوال التسمية، وهو نفس النمط المستخدم أصلا في `initState` الخاص ب `home_view.dart` عند تحميل الإحصائيات.
- تم فحص باقي ملفات `lib` بحثا عن نفس النمط (مباشر أو عبر helper أو عبر callback مؤجل بعد أول فريم أو بعد await)، والمواقع المتبقية سليمة لأنها بتشتغل بعد اكتمال `initState` أو من callbacks واجهة.

### ه) ملفات محذوفة

- `lib/core/utils/app_strings.dart`: الـ facade المولد كله اتحذف.
- `lib/core/constants.dart`: مستدعوه اتنقلوا ل `context.appColors.info` و `context.appColors.accent` و `context.appColors.gray`، والموقع الوحيد من غير context اتعامل في قسم المواقع غير المستبدلة.
- `lib/core/utils/ui_reassemble.dart`: مستخدماه الوحيدان كانا الـ controllers، وبعد إزالة الـ `attach` والـ repaint الفوري بقى بلا مستخدمين فاتحذف.
- `tools/generate_app_strings.dart`: كان بيولد الـ facade المحذوف فقط، فاتحذف معه. ذكر المولد في `README.md` موثق كمتابعة في القسم الثالث.

### و) التيستات

- هجرة جماعية على 33 ملف تيست: توقعات النصوص الإنجليزية بقت تقرأ من `AppLocalizationsEn()`، وقراءات الألوان في هوستات عارية بقت من `AppColorTheme.light`، وأسطر إعادة ضبط الفلاج اتحذفت لأن مفيش فلاج أصلا.
- ملفات اتعملت يدويا بالكامل: تيستات الثيم والدارك والتباين في `test/a11y/` و `test/core/`، وتيستات BMI، و `cam_nav_view_test`، و `select_view_test`، و `food_info_details_view_test`، و `meal_food_details_recipe_test`، واختبارات الـ viewmodels للخطط حيث استبدل `AppStrings.attach` بضبط اللغة عن طريق `localeProvider`، و `medicine_card_test`، و `lib_import_smoke_test`، و `locale_rtl_test` حيث تأكيد اللغة بقى عبر `container.read(localeProvider).languageCode` بدلا من الـ seam المحذوف `currentLanguageCode`.
- هوستات الدارك في التيستات بقت بتمرر `ThemeData` فيه `AppColorTheme.dark` صراحة، وحلقات الثيمين في تيستات التباين بقت تختار بين `AppColorTheme.light` و `AppColorTheme.dark` محليا داخل كل تيست.
- نتيجة التشغيل المركز الأول على ملفات الهجرة اليدوية ومجلد `test/core/`: 386 ناجحا و11 فاشلا، وكل الفاشلة من `select_view_test` بسبب مشكلة `initState` في `home_view.dart` الموثقة أعلاه. بعد الإصلاح: ملف `select_view_test` نجح بالكامل بعدد 12 تيستا.

## 3) مواقع لم تستبدل

- `lib/view/reminder/medicine_reminder_scheduler.dart`: قراءة لون LED في بناء تفاصيل إشعار ثابتة من غير أي `BuildContext` متاح. القيمة ثابتة التعريف لأن `teal` قيمته `0xFF59C1BD` متطابقة حرفيا في الثيمين، فالقراءة من `AppColorTheme.light.teal` دقيقة وليست تقريبا. هذا هو الموقع الثابت الوحيد المتبقي، وهو يقرأ من حامل الرموز الجديد وليس من فلاج محذوف.
- `README.md` السطر 128: ما زال يذكر `AppStrings` وملف المولد المحذوف `tools/generate_app_strings.dart` وعدد مفاتيح قديم. الملف خارج مجموعة الملفات المسموحة في هذه الموجة، فسجل كمتابعة صريحة ولم يتم لمسه.
- بنود `P28` إلى `P43` لم يتم لمسها، وهي متابعات لاحقة خارج نطاق هذه الموجة.

## 4) تيست تبديل الثيم: فشل قبل وبعد

- التيست الجديد: `test/core/settings/theme_switch_test.dart`. الـ host مربوط بحالة `themeProvider` عن طريق `ThemeController`، والـ probe يقرأ `context.appColors.primaryText`. التيست بيبدل بين الفاتح والداكن عن طريق `ThemeController.setDark` من غير أي فلاج static، وبيتأكد أن لون الـ probe يتغير في الاتجاهين.
- قبل التعديل على الكود القديم عند الأساس `364b930`: التيست فشل في التحميل بخطأ ترجمة (exit 1) لأن `AppColorTheme` و `context.appColors` غير موجودين أصلا. المخرجات مسجلة وقت التنفيذ.
- بعد التعديل: نفس التيست نجح (exit 0)، وهو ضمن التشغيل المركز والتشغيل الكامل النهائي.
- ملحوظة تنفيذية: التيست يستخدم `pumpAndSettle` بعد التبديل لأن تبديل الثيم في Flutter متحرك، والضخ الواحد كان يلتقط لونا وسيطا.

## 5) أرقام التحقق المقاسة

كل الأرقام التالية مقاسة حيا في مسار العمل هذا، وما لم يقس فهو موسوم صراحة كغير مقاس.

| البند | الأساس `364b930` | النهائي |
|---|---|---|
| full suite | 884 ناجح، 0 فاشل | 882 ناجح، 0 فاشل |
| التغطية | `LH=11211` و `LF=14050` بنسبة `79.79%` | `LH=11115` و `LF=13338` بنسبة `83.33%` |
| حد التغطية المطلوب | 70.0% | محقق في القياسين |
| analyze على `lib` و `test` | نظيف | `No issues found` |
| format | نظيف | `dart format` على الملفات المعدلة، وفحص عدم التغيير صفر تغييرات على 389 ملفا |
| بحث `AppColor.` و `AppStrings.` في `lib` | موجود (925 استخداما لأعضاء الألوان و525 لقراءات النصوص) | صفر نتائج |
| بحث `AppColor.` و `AppStrings.` في `test` | موجود (48 كتابة فلاج و153 قراءة نصوص) | صفر نتائج |

- فرق عدد التيستات ناقص اثنين (884 مقابل 882) سببه موثق: تيست الباريتي اتكتب من جديد من 9 تيستات إلى 6 تيستات لأن اختبارات الـ facade نفسه لم تعد موجودة أصلا، وتيست تبديل الثيم الجديد أضاف تيستا واحدا. الصافي ناقص اثنين بالضبط.
- `full suite run after last code change: yes`. التشغيل الكامل النهائي حصل بعد آخر تعديل كود، والشجرة المختبرة هي نفسها محتوى الكوميت باستثناء ملف هذا التقرير ومخرجات التغطية.
- التشغيلات الكاملة الوسيطة قبل النهائي، بصراحة: تشغيل أول 870 ناجحا و12 فاشلا (أخطاء `initState` في ملفين و regex الخاص بمراجعة الألوان الخام)، ثم تشغيل ثان 880 ناجحا وفاشلان في `welcome_view_test` لأن هوست التيست العاري كان بلا delegates ترجمة فتعطل `of(context)`، ثم التشغيل النهائي 882 ناجحا و0 فاشل بعد إصلاح هوست التيست. تأكيدات التيستات نفسها لم تتغير في أي من هذه الإصلاحات عدا مواقع الـ facade المحذوفة الموثقة في الانحرافات.
- `flutter test --coverage --no-pub` على Flutter `3.47.5`. لم يتم أي عمل على جهاز أو محاكي.
- ملف `coverage/lcov.info` أعيد توليده محليا من التشغيل النهائي وهو متجاهل من git (مسجل في `.gitignore`) وغير مضمن في الكوميت.
- ملفات متغيرة في الكوميت: 159 ملفا متتبعا في `lib` إضافة إلى ملف جديد واحد فيها (`lib/core/utils/app_constants.dart`)، و52 ملفا متتبعا في `test` إضافة إلى ملف جديد واحد فيها (`test/core/settings/theme_switch_test.dart`)، وحذف ملف المولد في `tools`، وملف التقرير هذا. الإحصاء الكلي قبل كتابة التقرير: 212 ملفا متتبعا متغيرا بـ 2797 إضافة و4198 حذفا. الملف غير المتتبع `docs/nutrifix-master-audit-report-2026-12-07.md` كان موجودا قبل الموجة وبقي كما هو خارج الكوميت.

## انحرافات صريحة عن النص الحرفي للمطلوب

- تيست الباريتي `test/i18n/app_strings_parity_test.dart` أعيدت كتابته: اختبارات ذكر الـ facade صراحة (هيدر التوليد، الأعضاء المفوضة، `AppStrings.keys`، وتطابق الحالة النصي بين مفاتيح ARB وأعضاء الـ facade) حذفت لأن الـ facade محذوف، وحل محلها تأكيدات على نفس النية: قيم `AppLocalizationsEn` تطابق ARB، وكل مفتاح ARB معلن في `AppLocalizations` المولدة والعكس، وتساوي مجموعة مفاتيح اللغتين، وعدم تصادم الحالة النصية في المفاتيح والأعضاء المعلنة. عدد التيستات في هذا الملف انتقل من 9 إلى 6.
- تيست مراجعة ألوان الثيم الخام `test/a11y/theme_literal_audit_test.dart`: الـ regex الأصلي يطابق كلمة `Colors.` حتى داخل `context.appColors.` فنتجت مئات النتائج الكاذبة. تم تجاهل المطابقات الملتصقة بمعرف سابق فقط، لأنها أكسيسور رمز لا حرف لون خام، كما أعيد توجيه regex رموز السطح ليتعرف على صيغة `appColors` الجديدة. قوة الحارس محفوظة لأن أي `Colors.` خام مستقل ما زال يفشل التيست.
- هوست `welcome_view_test` العاري أضيف له `localizationsDelegates` الخاصة بالإنتاج، وتأكيدات التيست نفسها لم تتغير.
- تأكيد `locale_rtl_test` انتقل من الـ seam المحذوف `currentLanguageCode` إلى قراءة `localeProvider` وهو نفس مصدر الحقيقة في الإنتاج الآن.
- حذف `tools/generate_app_strings.dart` خارج المجموعة الثلاثية الحرفية (تقرير و `lib` و `test`)، وفعل ذلك لأن الملف كان يولد الـ facade المحذوف وحده. مقابل ذلك بقي ذكر المولد في `README.md` متابعة موثقة في القسم الثالث.
- لا توجد أي تغييرات في الألوان أو النصوص أو التخطيط أو التصميم، ولا تغيير قرار مخطط الوجبات أحادي اللوحة، ولا تغيير تبعيات، ولا دفع أو دمج أو وسم أو نشر.
