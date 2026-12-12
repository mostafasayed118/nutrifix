# NutriFix Master Audit Report

- التاريخ: 2026-12-07
- الريبو: `E:\old_flutter\fitness_workout_app_1-fitness_app`
- HEAD المحلي: `7bd1580` على `main`، شجرة نظيفة (`git status --porcelain` فاضي)
- الـ baseline المطلوب: `9a012de` (2026-12-06 23:29 UTC)
- Flutter: 3.47.5 (النسخة المثبتة على PATH، مطابقة للـ pinned في CI وREADME)
- منهجية: قراءة الـ 9 مستندات المطلوبة أولا، بعدين الكود، بعدين قياس حي لكل رقم. أي رقم متقاس بيظهر جنبه الـ HEAD اللي اتقاس عليه. أي حاجة مش متأكد منها مكتوب عليها unverified وسببها.

## ملاحظة STEP 0: الفرق بين الـ baseline والـ HEAD المحلي

الحالة المحلية مختلفة عن الـ baseline بشكل متعمد: فيه 24 commit فوق `9a012de` (حملة إصلاح audit اتنفذت على نفس الجهاز). مفيش switch branches ولا pull ولا clean اتعمل. الفروق المتقاسة:

| البند | baseline at 9a012de | المحلي at 7bd1580 |
|---|---|---|
| HEAD | 9a012de | 7bd1580 |
| commits since 3d0f003 | 36 | 60 |
| full suite | 803 passed (CI Run #40) | 826 passed (قياس محلي) |
| coverage | 80.98% (10654/13156) من CI log | 80.18% (11026/13751) قياس محلي |
| README test pin | 737 حسب الـ baseline (الملف اتحدث بعده) | 797 (line 201) |
| README ARB pin | 614 حسب الـ baseline | 616 (line 128 و 204) |
| firestore.rules size | 2,596 B | 2,991 B |
| CI على الـ HEAD الحالي | green | مفيش run (الـ 24 commit مش pushed) |

الـ 36 commit بين `3d0f003` و `9a012de` اتأكدت محليا (`git rev-list --count` = 36). الـ PR #1 اتأكد إنه MERGED بتاريخ 2026-12-04 عبر `gh pr list --state merged`، ومفيش PRs مفتوحة.

---

# الجزء 1: كل اللي اتعمل

## 1.1 Features

- **Auth & onboarding**: login، register، complete profile، goal picker، welcome، verify email، forgot password (`lib/view/login_and_register/` 6 ملفات + `lib/forget_password/password_forget_page_one.dart`).
- **Home & dashboard**: home، activity tracker، finished workout، notifications (`lib/view/home/` 20 ملف).
- **Workout tracker**: schedule CRUD، تفاصيل التمرين، AI workout plans (`lib/view/workout_tracker/` 14 ملف + `lib/river_workout/features/`).
- **Meal planner**: schedule CRUD، تفاصيل الأكل، AI meal plans (`lib/view/meal_planner/` 17 ملف + `lib/river_meal/features/`).
- **Sleep tracker**: schedule و bed/wake alarms (`lib/view/sleep_tracker/` 13 ملف).
- **Water tracker، BMI calculator، Photo progress، Medicine reminders** (`lib/view/water_tracker`، `lib/view/bmi`، `lib/view/photo_progress` 11 ملف، `lib/view/reminder` 15 ملف).
- **River AI**: calorie scanner + meal/workout plans + saved requests (`lib/river_calories` 9، `lib/river_meal` 5، `lib/river_workout` 5).
- **Navigation**: 45 route في الجدول المركزي (`lib/app/app_routes.dart:173-270`)، و39 شاشة بتستخدم الـ shared app bar (`lib/core/ui/app_bar.dart` مستورد في 39 ملف، commit b206e67).
- **i18n**: en/ar فقط (`lib/main.dart:207`)، 616 ARB key في الاتنين (مقاس بـ ConvertFrom-Json)، RTL، و`AppStrings` مولد من الـ l10n (`lib/core/utils/app_strings.dart:1`).

## 1.2 Architecture as built

- **State**: Riverpod 3.5.0 (`pubspec.yaml:26`)، مفيش GetX ولا get_storage في الـ dependencies، والـ README:37 بيوصف نفس الحالة.
- **Navigation**: native Navigator + الجدول المركزي، مع nested navigators لكل tab (`lib/app/app_routes.dart:91-103,323-335`).
- **Persistence**: `Storage` seam فوق SharedPreferences (`lib/core/storage/storage.dart`) و`storageProvider` في `lib/app/composition/service_providers.dart`.
- **Backend**: Firebase Auth + Firestore (`lib/core/data/repositories/`)، Firebase project `nutrifix-8650f` (مؤكد في `.firebaserc`).
- **River proxy**: مفتاح River مش موجود في الـ client، اتأكدت بـ grep على `RIVER_API_KEY|rv_` = 0 matches في `lib/`.

## 1.3 Tests

- 144 test file في `test/`.
- **826 test passed، 0 failed، 0 skipped** في run واحد كامل بـ `--coverage` على `7bd1580` (`skip:` hits = 0).
- عدد التعريفات في السورس 804 `test(`/`testWidgets(`, والفرق عن 826 بسبب tests مولدة جوه loops، فالرقم الرسمي هو عدد التشغيل 826.
- التوزيع: `test/view` 68 ملف، `test/core` 29، `test/widget` 13، `test/a11y` 8، `test/river_calories` 6، `test/i18n` 3، `test/river_meal` 3، `test/river_workout` 3، `test/integration` 2، `test/notification` 2، `test/forget_password` 1، `test/common` 1، `test/coverage` 1.
- فيه harness مشترك حقيقي: `test/support/pump_app.dart`، `temp_storage.dart`، `fake_river.dart`.
- **Coverage: 80.18% (11026/13751)** من الـ lcov (227 ملف في التقرير)، فوق الـ floor 70.0.

## 1.4 Docs الموجودة

`README.md` (234 سطر)، `docs/design-parity-plan.md` (365)، `docs/superpowers/plans/2026-11-07-responsive-adaptive.md` (384)، `docs/superpowers/specs/2026-11-07-responsive-adaptive-design.md` (90)، `docs/play-store-exact-alarm-justification.md`، `tools/river-proxy/README.md` (155)، و`docs/remediation-plan.md` (حملة الإصلاح الأخيرة).

## 1.5 Backend

- `firestore.rules` (2,991 B at 7bd1580): كل document مفتاحه UID صاحبه، shape allowlist لكل الحقول، deny-all catch-all (`firestore.rules:68-70`)، والكتابة كمان بتحتاج `email_verified` (`:23-25,56-66`).
- River worker: JWT verification + rate limits 20/min per UID و60/min per IP + model allowlist + payload rebuild (`tools/river-proxy/README.md:71-121`، مؤكد في `wrangler.toml`).
- الموديلات الأربعة مؤكدة في `ALLOWED_MODELS`: DeepSeek V4.1 Flash، DeepSeek V4.1 Flash 1017، GLM 5.3 Flash، Nemotron 3.5 Super VL.
- App Check متوصل برمجيا: `lib/main.dart:101` و`lib/core/services/app_check_service.dart`.

## 1.6 CI

- الـ workflow (` .github/workflows/ci.yml`) بيعمل: pub get، gen-l10n، format gate، `analyze --fatal-infos`، `test --coverage`، coverage floor، Worker tests، debug + release APK builds، ورفع lcov.
- آخر run على main: id `47716920878`، Success، 13m59s، بتاريخ 2026-12-06، على HEAD `9a012de`. مفيش run للـ HEAD المحلي لأنه مش pushed.
- من الـ CI log: `Line coverage: 80.98% (10654/13156), minimum 70.00%`، وهو مطابق للـ baseline.

## 1.7 Read-only gates at 7bd1580

- `flutter analyze --fatal-infos`: **No issues found** (43.8s).
- `dart format --output=none --set-exit-if-changed lib test`: **379 files, 0 changed**, exit 0.
- `dart run tools/check_coverage.dart 70.0`: **Line coverage: 80.18% (11026/13751), minimum 70.00%**، exit 0.

## 1.8 إضافات جيدة (مع السبب)

- **Riverpod migration** (PR #1، merge 2026-12-04): إزالة GetX وget_storage قللت الحالة العامة والـ magic singletons، والخريطة الحالية provider واحدة في الـ composition root (`lib/app/composition/service_providers.dart`).
- **Responsive/adaptive retrofit** (W0-W4): الـ core مطابق للـ spec حرفيا (breakpoints 600/1024 في `responsive.dart:7-11`، cap 720/960 في `:43-52`، clamp 0.85-1.3 في `:56`)، والـ tests `w1_overflow` إلى `w4_rtl_text` موجودة.
- **Exact alarms**: `SCHEDULE_EXACT_ALARM` في الـ manifest (`AndroidManifest.xml:5`) وتبرير مكتوب لـ Play، مع rescheduling عند الـ boot (`lib/main.dart:122-135`).
- **Transsion Hiber warning**: commit `f52fc90` موجود في التاريخ، والملاحظة على شاشة الإشعارات مع channel خاصة بالجهاز.
- **Firestore read-back**: موجود فعلا في production: `ProfileSyncService.sync` بيقرأ الـ remote profile ويدمجه عند sign-in (`lib/core/data/repositories/profile_sync_service.dart:133`، من `lib/view/login_and_register/login_view.dart:214`).
- **Shared app bar**: `lib/core/ui/app_bar.dart` بيوحد 39 شاشة، بدل app bar مكرر في كل شاشة.
- **Sensitive storage hardening**: `FLAG_SECURE`، backup disabled، وiOS file protection موثقين.

## 1.9 Progress مقارنة بالخطط

| البند | الحالة | الدليل |
|---|---|---|
| W1-W12 fix wave | ACHIEVED | 13 branch محلية `fix/nutrifix-w*` موجودة، وtests `w1_overflow`..`w4_rtl_text`، وREADME بيوثقها |
| Riverpod migration | ACHIEVED | `pubspec.yaml:26`، مفيش GetX/get_storage، PR #1 MERGED |
| Responsive/adaptive W0-W4 | ACHIEVED | `responsive.dart` مطابق للـ spec، والـ plan/spec مكتوب عليهم Status: implemented |
| Design parity (54 screens) | ACHIEVED (لوجود الشاشة) | 54 صف في `design-parity-plan.md`، 40 مسار منهم موجود حرفيا بالـ HEAD الحالي؛ الـ 14 الباقيين screens موجودة لكن المسارات قديمة (انظر 2.4) |
| Notification reliability | ACHIEVED | exact alarm + history + Transsion note + reschedule at start |
| Photo progress / water / BMI / sleep alarms | ACHIEVED | ملفات الميزات + tests (`test/view/photo_progress`، `sleep_tracker`، `bmi`، `water_tracker`) |
| Health Connect | NOT ACHIEVED (مؤجل بقرار المالك) | مفيش أي dependency صحية في `pubspec.yaml`؛ الموجود `manual_health_entry_dialog.dart` |
| Store publishing | NOT ACHIEVED | مفيش أي store metadata أو fastlane في الريبو |
| Device verification للـ fix wave | NOT ACHIEVED | بند مفتوح في سجل المشروع، ومفيش جهاز في الـ audit |
| Deploy الـ rules الحالية | جزئي | الـ baseline بيقول النسخة القديمة (2,596 B) اتنشرت 2026-11-29؛ الملف الحالي 2,991 B فيه `email_verified`، يعني محتاج deploy جديد |

---

# الجزء 2: اللي ناقص ومش متعمل

## 2.1 Features / device

- **On-device verification مفتوح**: AC2/AC3/AC4 destinations، W5 dialogs/read-back، W8 device check. السبب: محتاج جهاز، والمالك هو اللي يقدر يعمله.
- **3 overflow follow-ups مفتوحة** (reproduce-first): G2 N26 at 1280x800 64px، G5 N25 large-width، G6 Meal Schedule at 390px 31px. مش قادر أعيد إنتاجها في audit من غير تشغيل على الجهاز، فمكتوبة unverified.
- **Health Connect**: مؤجل بقرار 2026-11-29 (manual entry أولا)، مش ملغي.

## 2.2 Backend / deployment

- **iOS signing**: `DEVELOPMENT_TEAM` مش موجود أصلا في `ios/Runner.xcodeproj/project.pbxproj` (0 matches)، والـ README:184 بيقول لازم يتحط من Xcode على macOS.
- **App Check enforcement**: الكود متوصل، بس enforcement في الـ Firebase Console مش حاجة الريبو يقدر يثبتها (unverified).
- **App Check token verification على River proxy**: الـ worker بيتحقق من Firebase ID token، لكن App Check token verification لسه خطوة deployment حسب `tools/river-proxy/README.md:148-155`.
- **قيود GCP API keys**: مش قابلة للتحقق من الريبو، والـ README نفسه بيقول تتظبط من الـ console (`README.md:189`).
- **Deploy rules النسخة الحالية**: `firestore.rules` عند 7bd1580 = 2,991 B، والنسخة المنشورة حسب الـ baseline = 2,596 B. يعني الـ `email_verified` الجديدة مش منشورة لسه.

## 2.3 Release readiness

- التطبيق مش منشور على أي store، والملك بيجهز Quran App كأول release (بيان من سجل المشروع، مش قابل للتحقق من الريبو).
- مفيش `LICENSE` ولا `CHANGELOG.md` في الريبو (Test-Path = False).
- مفيش fastlane أو store metadata في الريبو.
- platform folders الموجودة: `android` و`ios` فقط. مفيش `web`، `linux`، `macos`، `windows`. الـ spec بتاعة responsive بتذكر web/desktop في الـ scope، بس مفيش target أصلا في الريبو (doc vs code).

## 2.4 Docs قديمة ��و متناقضة (كلها بـ file:line)

- `README.md:128`: بيقول AppStrings "mirrors the English literals from app_en.arb as a fallback". الكود الحالي بيستخدم `AppLocalizationsEn()` ومولد من الـ l10n (`app_strings.dart:1`). **الكود صح والـ README قديم**.
- `README.md:201`: "Tests: 797 passed". المقاس الحالي 826.
- `README.md:202`: "Coverage: 81.3%". المقاس الحالي 80.18%.
- `README.md:214`: "Gradle 8.14.0". الـ wrapper الحالي `gradle-9.1.0-all.zip` (`android/gradle/wrapper/gradle-wrapper.properties`). **README قديم**، وAGP 8.11.1 وKotlin 2.2.20 مطابقين.
- `README.md:226`: "These hardened rules still need to be deployed". الـ baseline بيقول اتنشرت 29 نوفمبر، لكن النسخة المحلية الحالية اتغيرت بعدها، فالجملة صحيحة للنسخة الحالية وغالطة للنسخة القديمة. محتاجة إعادة صياغة.
- `README.md:209`: "the Firestore copy is a write-only backup until a read-back screen is added". الكود بيقرأ remote عند sign-in (`profile_sync_service.dart:133`). **الكود فيه read-back فعلي، الـ README بيقلل من الوصف** (مفيش شاشة read-back، لكن المزامنة بتحصل).
- `README.md:197`: "(private)" للريبو. `gh repo view --json isPrivate` رجّع **isPrivate: false**، أي إن الريبو **public** حاليا. تناقض حقيقي بين المستند والواقع، ومهم أمنيا.
- `firestore.rules:20-22`: كومنت "the app never reads the Firestore copy back". غير صحيح، `profile_sync_service.dart:133` بيقرأ. **الكود صح والكومنت غلط**.
- `docs/design-parity-plan.md:5`: "Last updated: 2026-12-01" لكن فيه كلام GetX/GetStorage قديم من قبل الـ Riverpod migration: `:170` "setDark now schedules Get.forceAppUpdate()" و`:315` "dismissing it is stored in GetStorage".
- `docs/design-parity-plan.md`: 14 مسار مش موجود حرفيا بالـ HEAD الحالي: N04 `lib/view/login_and_register/create_account.dart` (الملف الحقيقي `lib/view/on_boarding/create_account.dart`، كان غلط حتى قبل الـ rename)، N30 `learn_more_sleep_view.dart` (الحقيقي `learn_more.dart`)، N43 `cam_nav.dart` (بقى `camera_nav.dart`)، و11 مسار `lib/river_*/new/...` (بقوا `features/`). باقي 40/54 موجودين.
- `docs/superpowers/specs/2026-11-07-responsive-adaptive-design.md:6`: الـ scope بيقول web/desktop، والريبو فيه android/ios فقط.
- `README.md:3`: "cross-platform" مع وجود Android وiOS فقط. الوصف عام لكن ممكن يوحي بوجود targets تانية.

## 2.5 Code-level backlog

- باقي Map-typed widget APIs (اتوثقت في تقرير الموجة 7d): `exercises_row.dart` (widget ميت حاليا)، `find_eat_cell.dart`، `workout_detail_view.dart`، `upcoming_workout_row.dart`، `what_train_row.dart`، `notification_row.dart`، `today_sleep_schedule_row.dart`، `meal_recommend_cell.dart`، `meal_category_cell.dart`، `popular_meal_row.dart`، `nutritions_row.dart`، `latest_activity_row.dart`، `exercises_step_details.dart`.
- `textTheme.*!` force-unwraps (~20 موقع) لسه موجودة عمدا.
- `AppColor.isDark` static global flag لسه موجود (`lib/core/utils/app_colors.dart:6`).
- Codegen للموديلز (json_serializable/freezed) مش متطبق. ده قرار tooling مش معماري فقط.
- `get_storage` cache القديم مش migrated: المستخدم اللي جاي من build قديم بيفقد saved plans/water/profile مرة واحدة (موثق في `README.md:203`).

---

# الجزء 3: اللي ممكن يكمل المشروع

## 3.1 شغل المالك (محتاج جهاز أو console أو حساب)

1. **On-device verification**: AC2/AC3/AC4، W5 dialogs/read-back، W8، و3 overflow follow-ups على Infinix X6882. ده آخر بند حقيقي في الـ fix wave.
2. **iOS signing**: `DEVELOPMENT_TEAM` من Xcode على macOS.
3. **Firebase console**: deploy النسخة الحالية من `firestore.rules` (2,991 B)، تفعيل App Check enforcement لـ Auth/Firestore، ومراجعة قيود API keys.
4. **River proxy hardening**: App Check token verification أو Cloudflare Access حسب `tools/river-proxy/README.md:148-155`.
5. **Play Store**: listing assets، privacy policy URL، data safety form، وقرار نشر NutriFix نفسه.
6. **Health Connect**: قرار المنتج (manual entry أولاً قرار سابق).

## 3.2 شغل ممكن أعمله كـ agent

1. **Doc truth pass**: تحديث `README.md:128,201,202,214,226`، إصلاح مسارات `design-parity-plan.md` الـ14، شيل كلام GetX/GetStorage، وتصحيح كومنت `firestore.rules:20-22` والـ read-back description في `README.md:209`.
2. **Coverage** الرجوع لـ 81%+ لو مهم: تغطية `photo_progress` والـ stores الجديدة.
3. **textTheme extension** لشيل الـ 20 force-unwrap.
4. **Typed DTOs** لباقي الـ Map widgets.
5. **Codegen** لو وافقت على الـ tooling.

---

# الجزء 4: اللي مش متضاف ومحتاج يتضاف

## 4.1 Features

- **Health data source** (Health Connect أو ما يعادله): step counter وheart rate لسه بيظهروا `--` حسب `README.md:211`، لأن مفيش sensor/health source متوصل.
- **Read-back UI**: مفيش شاشة بتعرض البروفايل القادم من السيرفر؛ الدمج بيحصل صامت عند sign-in.
- **Web/desktop targets** لو الـ cross-platform marketing هيفضل: مفيش folders للمنصات دي.

## 4.2 Tests

- مفيش golden tests: كل الـ visual a11y tests بتقيس أحجام وoverflows، مش pixels.
- مفيش integration tests على جهاز حقيقي في الـ CI (الاتنين الموجودين unit-style في `test/integration`).
- مفيش tests للـ Firestore rules (مفيش emulator setup في الريبو).

## 4.3 Docs

- مفيش `CHANGELOG.md` ولا `LICENSE`.
- الـ README محتاج الـ truth pass المذكور فوق.
- الـ parity plan محتاج مسارات محدثة وتاريخ حقيقي.

## 4.4 Backend

- **App Check token verification** جوه الـ Worker (حاليا Firebase ID token بس).
- **Deploy** للـ rules الحالية.
- **GCP API key restrictions** مؤكدة (unverified حاليا).
- مفيش Firestore indexes file (`firestore.indexes.json`) رغم إن الاستعلامات الحالية doc-key فقط، فمش مطلوب حاليا.

## 4.5 CI

- مفيش CI run للـ 24 commit المحلية (محتاج push).
- مفيش خطوة نشر للـ rules في الـ CI (ده مقصود لأنه remote mutation).

## 4.6 Release readiness

- iOS signing.
- Store listing (metadata، screenshots، privacy URL، data safety).
- نسخة release موقعة للـ QA (الـ keystore موجود محليا ومستثنى من git).

---

# Top 3 Recommendations

1. **Push الـ 24 commit الحالية وشغّل CI عليها، وبعدها deploy الـ rules الحالية (2,991 B) وفعّل App Check.**
   - ليه: الـ HEAD المحلي أخضر محليا (826 test، 80.18% coverage، analyze 0) لكن مش متحقق في CI، والـ `email_verified` في الـ rules لسه مش منشورة.
   - الخطوة: GO للـ push من المالك، وبعدها `firebase deploy --only firestore:rules` وتفعيل App Check من الـ console.
   - مين: المالك (push وconsole).

2. **Doc truth pass على README وdesign-parity-plan وكومنت الـ rules.**
   - ليه: 6 أرقام/جمل غلط في README، 14 مسار قديم، كلام GetX/GetStorage، وكومنت بيقول مفيش read-back والكود فيه read-back.
   - الخطوة: موجة واحدة محدودة: update 5 pins، fix 14 paths، correct 2 comments.
   - مين: agent.

3. **اقفل الـ on-device verification backlog: AC2/AC3/AC4، W5، W8، والـ 3 overflow follow-ups على Infinix X6882.**
   - ليه: ده آخر بند مفتوح في الـ fix wave، ومفيش test آلي بيثبت سلوك الجهاز الحقيقي.
   - الخطوة: session على الجهاز، reproduce-first للـ 3 overflows، وتسجيل النتائج في الـ parity plan.
   - مين: المالك (جهاز)، والـ agent يصلح أي عيب يظهر.
