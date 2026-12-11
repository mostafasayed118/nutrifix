# تقرير دفع Phase 4 وفتح الـPR الواحد (2026-12-11)

## (0) أدلة طوبولوجيا Step 0 (قراءة فقط، بلا أي كتابة ولا fetch)

الأوامر نُفذت حية على الريبو `E:\old_flutter\fitness_workout_app_1-fitness_app`، وكل رقم موسوم برأسه.

- `git branch -v` أعطى كل الفروع المحلية والرؤوس، ومنها: ‏`main 7bd1580 [ahead 24] docs(audit): close the campaign ledger`، و‏`fix/nutrifix-phase4-food-search 90c8a44 docs: record Phase 4 food search implementation and verification` (مع نجمة الفرع الحالي)، و‏`fix/nutrifix-doc-truth-pass 517f056`، و‏`fix/nutrifix-readme-210 4588542`، و‏`fix/nutrifix-drift-read-switch-android-template 524d9db`. بقية الفروع المحلية (سلسلة fix/nutrifix-* التاريخية وbackup/pre-integration-91cce62) مسجلة في مخرجات الجلسة ولم يتغير أي منها.
- `git status --porcelain --branch` عند البداية: ‏`## fix/nutrifix-phase4-food-search` وسطر وحيد `?? docs/nutrifix-master-audit-report-2026-12-07.md`، وهو الملف غير المتتبع الوحيد المتوقع.
- `git rev-parse HEAD` أعطى `90c8a44320f4e6565f2ca74e0d4031e76ba011d2`، مطابقًا للمتوقع حرفيًا.
- فحوص النسب بمخرجات الخروج: ‏`git merge-base --is-ancestor 7bd1580 90c8a44` أعطى `exit=0`، ونفس الفحص لـ517f056 أعطى `exit=0`، ولـ4588542 أعطى `exit=0`. إذن الـlocal main سلف، وإصلاحا الوثائق كلاهما سلفان أصلًا من الـtip.
- `git rev-parse --verify '9a012de^{commit}'` نجح محليًا وأعطى `9a012de5fc9d656471150df9ef01a906dea9c81f` مع `exit=0`، فالـremote ref موجود محليًا ولم يحتج أي fetch (ولم يتم أي fetch أصلًا فلم يتغير أي فرع محلي). و‏`git rev-parse origin/main` أعطى نفس الـsha، والـremote هو `https://github.com/mostafasayed118/nutrifix.git`.
- أعداد الـcommits: ‏`git rev-list --count 9a012de..90c8a44` أعطى 48، و‏`git rev-list --count 9a012de..7bd1580` أعطى 24، و‏`git rev-list --count 7bd1580..90c8a44` أعطى 24. و‏`git log --merges --oneline 9a012de..90c8a44` لم يطبع أي سطر (لا merges)، و‏`--first-parent` أعطى 48 أيضًا، فالسلسلة خطية تمامًا وبطول 48 فوق GitHub main.
- فحص تخطي خط الأساس الميكانيكي بخمسة شروط لم يتحقق ولم يُدّعَ: الـporcelain عند Step 0 لم يكن فارغًا (فيه تقرير التدقيق غير المتتبع)، والرأس طابق 90c8a44، لكن البحث المرساة `^FULL_SUITE: PASS` في تقرير Phase 4 أعطى `anchored-fullsuite-exit=1` والبحث `^REVIEW: ACCEPT` أعطى `anchored-review-exit=1` (الصيغتان مذكورتان نثرًا داخل فقرة فقط بلا أسطر حالة). لذلك لا تخطي، وقياس Step 2 الكامل هو القياس الإلزامي المنجز أدناه على الشجرة النهائية (والكود لم يتغير عن 90c8a44 بفضل أن Step 1 وثائقي فقط).
- لا تعارض حي يغير الخطة: كل المتوقع تحقق، ولم يُنفذ أي switch أو pull أو clean.

## (1) Step 1: دمج الوثائق وتحديث الـREADME

- الدمج لم يلزم: 517f056 و4588542 كلاهما سلفان من الـtip (exit 0 أعلاه)، فسُجل ذلك وتُخطي الدمج بلا أي تعارض ملفات وبلا أي حل.
- التزم تقرير التدقيق وحده كما هو بلا تعديل محتوى في commit مستقل: ‏`c8ce44c513377b299787f73441bbbcd61b3bc798` بعنوان `docs: commit master audit report of record` (ملف واحد، 234 إدخالًا).
- حُدّثت pins الـREADME في commit وثائقي مستقل: ‏`5d0e305ce55c0a6eba728abb643e5772f3d5aa9e` بعنوان `docs: refresh README pins to Phase 4 measured numbers` (4 أسطر). الأسطر التي فُحصت وبقيت كما هي: رؤية الريبو public في السطر 197 موجودة أصلًا، وجملة جدولة الإشعارات بالإنذارات الدقيقة في السطر 210 مطابقة للكود وبقيت، ووصف قراءة Firestore الراجعة في السطر 209 مطابق للكود وبقي. التغييرات المنفذة: سطر الاختبارات من 826 عند `7bd1580` إلى 997 عند `90c8a44`، وسطر التغطية من 80.18% (11026/13751 عند `7bd1580`) إلى 80.05% (12368/15451 عند `90c8a44`)، وسطر الترجمة من 616 إلى 641، وسطر الترجمة الطويل (السطر 128) من 616 وواجهة AppStrings القديمة إلى 641 مع الحقيقة الحالية أن الواجهة تستعمل `AppLocalizations` المولدة (بحث `AppStrings` في `lib` لم يعط أي نتيجة بعد موجة P27، وعدد ARB أعيد حسابه حيًا بـpython فأعطى 641 في en و641 في ar قبل التعديل). وفحص CI في الـREADME بقي صحيحًا كما هو: بحث الـworkflow أعطى اختبار Worker واحد فقط لـriver-proxy عند `.github/workflows/ci.yml:32`، فلا جملة CI قديمة تحتاج تصحيحًا. وثائقي فقط، بلا أي تغيير كود.

## (2) Step 2: قياس الشجرة المراد دفعها عند الرأس `5d0e305`

- محاولة أولى غير صالحة بُينت بصدق: التشكيلة الأولى انهارت بنيتها التحتية عند 82 ناجحًا بلا فشل اختبار واحد (اختفاء VM Service و`ForceShutdownIsolate` وخطآ تحميل بسبب انقطاع الخدمة)، ثم علقت بلا تقدم فأنهيت شجرة عمليتها بـtaskkill وأعيد القياس من الصفر بعد إعادة تشغيل الخادم وغياب أي عمليات تيست متزامنة. المحاولة المنهارة لا تُحسب قياسًا ولا تغطية.
- المحاولة الصالحة الوحيدة (الأمر: `flutter test --coverage --no-pub`) عند الرأس `5d0e305ce55c0a6eba728abb643e5772f3d5aa9e` أعطت `exit=0` وسطر الختام `01:45 +997: All tests passed!`، والتغطية من نفس التشغيل: ‏`LH=12368 LF=15451 PCT=80.05`، فوق أرضية 70.0 ومطابقة حرفيًا لpins الـREADME المحدثة، فلم يلزم أي إصلاح pins بعد القياس.
- `flutter analyze` كاملًا أعطى: ‏`warnings=0 errors=0 infos=252`. ملاحظات الـinfo كلها من عائلة إهمال الـSDK الحالية (`material.dart` في SDK المحلي 3.50.3)، وسير الـCI يستعمل Flutter 3.47.5 كما في `.github/workflows/ci.yml:21`.
- فحص التنسيق (`dart format --output=none --set-exit-if-changed lib test`، بنمط عدم الكتابة على الشجرة) أعطى: ‏`Formatted 419 files (0 changed)` مع `format-exit=0`.
- الحقل المطلوب: ‏`full suite run after last code change: yes` عند الـsha ‏`5d0e305ce55c0a6eba728abb643e5772f3d5aa9e`. آخر تغيير كود كان قبل القياس بمراحل (سلسلة Phase 4)، وكل ما بعدها وثائقي، ولا تغيير كود بعد هذا القياس إلا التزام هذا التقرير الوثائقي نفسه.
- مجموعة التركيز في هذه الجلسة: فرق Step 1 وثائقي فقط (تقرير تدقيق وREADME) لا يلمس أي شجرة feature، فالتشكيلة الكاملة في Step 2 هي مجموعة القياس الوحيدة وهي هنا القياس النهائي نفسه. فحص الكود المشترك: لا ملفات كود تغيرت في هذه الجلسة أصلًا، والتشكيلة الكاملة إلزامية بموجب البرومبت ومنفذة.

## (3) Step 3: فحوص أمان ما قبل الدفع (كلها ناجحة)

- `git status --porcelain` النهائي فارغ (المخرج كان فارغًا قبل علامة الفصل في الأمر)، والشجرة نظيفة عند الرأس `5d0e305` بعد القياس.
- لا artifacts متتبعة: ‏`git ls-files coverage build .env` لم يطبع أي سطر، فلا `coverage/lcov.info` ولا مخرجات build ولا ملفات `.env` متتبعة.
- مسح الأسرار على الفرق الكامل المضاف فوق GitHub main (الأمر يستعمل النطاق `9a012de..HEAD` وهو نفسه `origin/main..HEAD` لأن الـshaين متطابقان): المسح الأول بأنماط المفاتيح الخاصة وعناوين الرؤوس الخاصة وأنماط المفاتيح المعروفة لم يطبع أي نتيجة. مسح `USDA_API_KEY` أظهر فقط اسم متغير السر وقرارات `wrangler secret put USDA_API_KEY` التعليمية وثابتًا تجريبيًا وهميًا داخل تيستات الـWorker وحالة غياب صريحة في التيست، بلا أي قيمة مفتاح حقيقية في أي سطر مضاف. مسح إسنادات كلمات المرور ومفاتيح الـAPI رُوجع سطرًا سطرًا: قراءات من خصائص keystore المحلية، ومتغيرات كلمات مرور بلا قيم، وتسميات ترجمة، وقيم كلمات مرور تجريبية معروفة داخل تيستات المصادقة، و`apiKey` مقروء من متغير بيئة الـWorker حصرًا. لا سر حقيقي، ولا قيمة سر اقتُبست في هذا التقرير.
- الدفع طبيعي لفرع واحد فقط، بلا force وبلا دفع main وبلا أي وسم.

## (4) Step 4: الدفع وفتح الـPR ونتائج CI

- دُفع الفرع وحده: ‏`git push origin fix/nutrifix-phase4-food-search` أعطى نجاحًا مع `* [new branch]` و`push-exit=0`، ورابط إنشاء الـPR الذي طبعه الـremote. وقبل الدفع أظهر `gh auth status` تسجيل دخول صالحًا لحساب المالك بأد-scope repo وworkflow، وأظهر بحث الـremote أن الفرع غير موجود على الـorigin بعد. لم يُطلب أي توكن في المحادثة ولم يُضمّن أي توكن في رابط remote.
- فُتح PR واحد ضد main: ‏#2، الرابط https://github.com/mostafasayed118/nutrifix/pull/2 ، بالعنوان `Dynamic transformation: full-check fixes, Drift store, WGER exercises, food search, plan sync` وبلا أي em dash في العنوان أو الجسم. رأس الـPR عند الإنشاء: ‏`5d0e305ce55c0a6eba728abb643e5772f3d5aa9e`، والحالة OPEN.
- CI فشل أحمر في التشغيل 48889418154 (الوظيفة الوحيدة `checks` برقم 150351762072، المدة 1h15m58s، والنتيجة `failure` مع `watch-exit=1`): خطوات checkout وpub get وgen-l10n وفحص format و`flutter analyze --fatal-infos` نجحت كلها، ثم فشلت خطوة `Run flutter test --coverage` بـexit code 1 (`947 tests passed, 50 failed`)، وتُخطيت بعدها خطوات بوابة التغطية وتيستات Worker وفحصا بناء Android ورفع الـartifact فلم تحصل على نتيجة في هذا التشغيل. الفاشلون الخمسون موزعون على ملفات تخزين محلي في الغالب: manual_health بـ7، وprofile_view بـ7، وlocal_profile بـ4، وmeal_plan_viewmodel وwater_intake_card وworkout_ai_flow وauthentication_repository وprofile_sync_service بـ3 لكل منها، والبقية في activity tracker وnew entry وworkout plan وcorrupted container وlocal auth باثنين لكل منها، وواحد في كل من splash routing وgoal وcomplete profile وwelcome وregistration flow وwater controller وuser profile repository. عينات الخطأ من السجل: ‏`SavedPlanStore.storage: type 'String' is not a subtype of type 'List<dynamic>?' in type cast` مع ‏`TimeoutException after 0:10:00` في تيست تبديل اللغة لخطة محفوظة، وطوابع زمنية متباعدة عشر دقائق بين فشل وآخر تدل على مهلات اختبار منتهية. للمقارنة، آخر خمسة تشغيلات على main كلها `success` بين 2026-12-03 و2026-12-06 بمدد 9 إلى 14 دقيقة، فالworkflow نفسه كان أخضر قبل هذه السلسلة. محليًا نفس الشجرة عند `5d0e305` نجحت 997 بلا فشل تحت Flutter 3.50.3، بينما الـCI يثبت Flutter 3.47.5 في `.github/workflows/ci.yml:21`، فالفشل فرق بيئة وسلامة تخزين تحت SDK الـCI لا خلل وثائق ولا تنسيق. لم تُحاول أي إصلاحات لأن السبب ليس واضحًا داخل نطاق الوثائق أو التنسيق المسموح وحده، وقواعد الجلسة تمنع أي تغيير كود آخر. لم يُدمج الـPR ولم يُفعّل أي auto-merge ولم تُعطَ أي موافقة ذاتية.
- التزام هذا التقرير ودفعه كتحديث وثائقي أخير للفرع نفسه يجري بعد معرفة نتيجة CI، ورأس الـPR النهائي بعد هذا الدفع يُسجل في سطر الحكم الختامي للجلسة لأن رقم التزام التقرير نفسه لا يمكن أن يظهر داخل التقرير ذاته.

## (5) ما يبقى للمالك

- قرار دمج الـPR بعد خضرة CI، فالوكيل لا يدمج أبدًا ولا يوافق ذاتيًا.
- إصلاح أحمر CI في جلسة متابعة منفصلة: ‏50 اختبار تخزين محلي فاشلًا تحت Flutter 3.47.5 في الـCI بينما المحلي 3.50.3 أخضر بـ997 اختبارًا، بلا أي تغيير كود في هذه الجلسة التزامًا بالمنع. شرط الفك: جلسة إصلاح تجعل قراءات التخزين متسامحة مع تمثيل القيم تحت SDK الـCI أو قرار مالك بمحاذاة تثبيت Flutter في الـCI مع النسخة المحلية، ثم تشغيل CI أخضر قبل أي دمج.
- نشر بروكسي USDA باتباع `tools/usda-proxy/README.md`: مفتاح USDA حر من المالك، و`wrangler secret put USDA_API_KEY`، ونشر الـWorker، ثم إعادة بناء التطبيق بـ`--dart-define=USDA_PROXY_BASE_URL=<الرابط المنشور>` على الثابت `kUsdaProxyBaseUrl`. إلى ذلك يبقى USDA معطلًا بهدوء وبحث OFF وحده يعمل.
- نشر رابط سياسة الخصوصية المستضافة (داخل التطبيق فقط اليوم).
- نشر قواعد Firestore بعد الدمج وتفعيل App Check في وحدة تحكم Firebase.
- مسح الباركود بالكاميرا متابعة لاحقة بشرط حزمة مسح وجهاز حقيقي، والباركود كتابة ولصق فقط في هذا الـPR.
- التحقق على جهاز حقيقي أبعد من الموجة المسجلة يبقى مسدودًا بحساب تيست غير موثق.
