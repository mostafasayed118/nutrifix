# تقرير جلسة تحضير قواعد Firestore وApp Check

## نطاق الجلسة

- المهمة: التحقق من `firestore.rules` ضد كل مسارات Firestore التي يستخدمها التطبيق، وإصلاح أي فجوات بأقل تغيير ممكن على فرع، وتجهيز تحقق App Check في عامل River عند غيابه معلمًا مطفيًا، وكتابة دفتر تشغيل للمالك وتقرير الجلسة داخل طلب سحب مفتوح.
- الفرع: `fix/nutrifix-firestore-rules-appcheck-prep` منشأ من `main` عند `e694b43894712eb9e24c035978e6f3db3edeaa42`.
- ما لم يحدث في هذه الجلسة عمدا: لا نشر قواعد، لا تفعيل فرض App Check، لا أي تعديل في كونسول Firebase، لا دمج لطلب السحب، ولا أي مساس بالمشروع `fitness-workout-9785b`.
- المشروع الصحيح الوحيد: `nutrifix-8650f` تحت حساب جوجل `/u/3`.
- دفتر التشغيل المرافق: `docs/nutrifix-firestore-rules-appcheck-runbook-2026-12-12.md`.

## الخطوة 0: الجرد

### مسارات Firestore التي يستخدمها التطبيق

| المسار | العملية | موضع الكود | التوقيت في رحلة المستخدم |
|---|---|---|---|
| `users/{uid}` | قراءة | `lib/core/data/repositories/user_profile_repository.dart:58-65` عبر `fetchProfileForUid` في الأسطر 232-238 | عند فتح Profile وعند تسجيل الدخول الموثق عبر `ProfileSyncService.sync` |
| `users/{uid}` | كتابة `set(merge: true)` | `user_profile_repository.dart:67-76` و`saveAccount` في 113-131، و`pushLocalProfile` في 159-193 | الحفظ الأول وقت التسجيل قبل التحقق من البريد، ثم إعادة محاولة عند فتح Profile وتسجيل الدخول |
| `usersExtraInfo/{uid}` | قراءة | نفس `fetchProfileForUid` في 232-238 | عند فتح Profile وتسجيل الدخول الموثق |
| `usersExtraInfo/{uid}` | كتابة `set(merge: true)` | `saveExtraInfo` في `user_profile_repository.dart:133-153` | من شاشة CompleteProfile في `complete_profile_view.dart:288` فور التسجيل وقبل التحقق، ومن وضع التعديل داخل التطبيق بعد التحقق |
| `users/{uid}/plans/current` | قراءة | `lib/core/data/repositories/plan_sync_service.dart:103-114` | عند مزامنة الخطط بعد تسجيل دخول موثق أو فتح شاشات الخطط |
| `users/{uid}/plans/current` | كتابة `set(merge: true)` | `plan_sync_service.dart:116-136` مع جسم المستند في 262-265 | بعد حفظ ناجح في شاشات الخطط (`meal_plan_viewmodel.dart:137-142`) وبعد تسجيل دخول موثق (`auth_controller.dart:175`) |

- لا يوجد أي استدعاء حذف لمستند Firestore في كود التطبيق. البحث عن `.delete()` في `lib/` أعاد حذف مستخدم Auth فقط عند التراجع عن التسجيل في `authentication_repository.dart`، وليس حذف مستندات.
- أشكال المستندات المكتوبة فعليا: `users` فيه `fullName` و`phoneNumber` و`email` و`country` و`uid` و`createdAt` و`updatedAt` (الأسطر 119-124 و201-206)، و`usersExtraInfo` فيه `dateOfBirth` و`weight` و`height` و`uid` و`createdAt` و`updatedAt` مع `gender` عند وجوده (الأسطر 139-146 و186-191)، و`plans/current` فيه `mealPlans` و`workoutPlans` و`uid` و`updatedAt` (الأسطر 262-265 و129-133). الطوابع الزمنية كلها `FieldValue.serverTimestamp()`.
- ترتيب التسجيل المثبت من الكود: إنشاء حساب Auth ثم إرسال رسالة التحقق (`authentication_repository.dart:127-132`)، ثم حفظ بيانات الحساب فورا من شاشة التسجيل (`register_view.dart:226-228`)، ثم الانتقال لشاشة CompleteProfile (`register_view.dart:248-249`) وحفظ المعلومات الإضافية هناك. كل هذا يحدث قبل أن يتمكن المستخدم من الضغط على رابط التحقق في بريده.
- معالجة فشل دفع البروفايل: الحفظ المحلي أولا دائما، ودالة `_pushOrLog` في `user_profile_repository.dart:195-212` تلتقط أي خطأ دفع وتسجله من غير رمي، وإعادة المحاولة تحدث عبر `pushLocalProfile` عند كل فتح Profile وكل تسجيل دخول موثق (`profile_sync_service.dart:124-128`، ولا تستدعى المزامنة أصلا إلا بعد التحقق كما في `login_view.dart:195-226`).
- وضع App Check في التطبيق: المزودات في `lib/core/services/app_check_service.dart:26-37` (debug أثناء التطوير وPlay Integrity في الإصدار)، والتفعيل في `lib/main.dart:119` وانتظاره في السطر 126 بعد تهيئة Firebase وقبل `runApp`، والدالة الأساسية لا ترمي خطأ أبدا: أي فشل يسجل ويكمل التطبيق من غير توكن.
- إرسال الترويسة لعامل River: خدمة الذكاء الاصطناعي في `lib/core/services/river_ai_service.dart:121` ترسل `Authorization: Bearer` بتوكن هوية Firebase فقط، ولا ترسل ترويسة `X-Firebase-AppCheck` في أي موضع. البحث في `lib/` عن `getToken` الخاص بApp Check لم يجد إلا نداء التهيئة والتسجيل في خدمة التفعيل.
- عامل River اليوم: كامل التحقق الموجود هو تحقق توكن هوية Firebase (دالة `verifyFirebaseIdToken` في `tools/river-proxy/worker.js:225`) مع حدي المعدل لكل IP ولكل مستخدم. بحث `app.?check` داخل `tools/river-proxy` أعاد ذكرا في README فقط. لا يوجد أي تحقق App Check في العامل.
- لا توجد في المستودع أي اختبارات قواعد ولا اعتماد محاكي: البحث عن `rules-unit-testing` وعن ملفات بنمط `*rules*test*` أعاد لا شيء. لذلك دليل صحة القواعد في هذه الجلسة هو المصفوفة وتحليل الأسطر أسفله، وهذا حد موثق بصراحة: لم تنشر القواعد ولم تختبر على محاكي حي.

### نص `firestore.rules` الأصلي كاملا عند `e694b43`

الحجم الحي المقاس 2993 بايت، وبصمة القطعة في Git هي `a9036421f57340b201e86f57677fcceef530a6db`.

```rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Invariant: a profile document is keyed by its owner's Firebase UID
    // (docId == request.auth.uid) and its `uid` field must equal that same
    // UID. Because every write must resend `uid == request.auth.uid`, the
    // field is effectively immutable: a document can never be repointed at
    // another account. Writes are also shape-checked (exact key allow-list,
    // field types and size caps) so a client cannot smuggle arbitrary data
    // into the collection.

    function signedIn() {
      return request.auth != null;
    }

    function isOwner(uid) {
      return signedIn() && uid == request.auth.uid;
    }

    // The app reads its own profile back at sign-in and merges it into the
    // local copy (local values win), so reads and deletes stay owner-only.
    // Writes additionally require a verified email address.
    function emailVerified() {
      return signedIn() && request.auth.token.email_verified == true;
    }

    function validString(value, maxLength) {
      return value is string && value.size() <= maxLength;
    }

    function validAccount(data) {
      return data.keys().hasAll(['fullName', 'phoneNumber', 'email', 'country', 'uid', 'createdAt', 'updatedAt'])
        && data.keys().hasOnly(['fullName', 'phoneNumber', 'email', 'country', 'uid', 'createdAt', 'updatedAt'])
        && data.uid == request.auth.uid
        && validString(data.fullName, 120)
        && validString(data.phoneNumber, 30)
        && validString(data.email, 320)
        && validString(data.country, 80)
        && data.createdAt is timestamp
        && data.updatedAt is timestamp;
    }

    function validExtraInfo(data) {
      return data.keys().hasAll(['dateOfBirth', 'weight', 'height', 'uid', 'createdAt', 'updatedAt'])
        && data.keys().hasOnly(['dateOfBirth', 'gender', 'weight', 'height', 'uid', 'createdAt', 'updatedAt'])
        && data.uid == request.auth.uid
        && validString(data.dateOfBirth, 40)
        && validString(data.weight, 10)
        && validString(data.height, 10)
        && data.createdAt is timestamp
        && data.updatedAt is timestamp
        // `gender` stays optional so legacy documents without it remain updatable.
        && (!data.keys().hasAny(['gender']) || validString(data.gender, 20));
    }

    match /users/{uid} {
      allow read, delete: if isOwner(uid);
      allow create: if isOwner(uid) && emailVerified() && validAccount(request.resource.data);
      allow update: if isOwner(uid) && emailVerified() && validAccount(request.resource.data);
    }

    match /usersExtraInfo/{uid} {
      allow read, delete: if isOwner(uid);
      allow create: if isOwner(uid) && emailVerified() && validExtraInfo(request.resource.data);
      allow update: if isOwner(uid) && emailVerified() && validExtraInfo(request.resource.data);
    }

    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## الخطوة 1: مصفوفة التحقق والإجابات الخمس

المصفوفة التالية مبنية على النص الأصلي أعلاه قبل أي إصلاح. المالك يعني مسجل دخوله بنفس uid، والأجنبي يعني مسجل دخوله بuid مختلف، وغير المسجل يعني بلا جلسة.

| المسار والعملية | المالك الموثق | المالك غير الموثق | الأجنبي | غير المسجل | سطر القاعدة الحاكم |
|---|---|---|---|---|---|
| `users/{uid}` قراءة | سماح | سماح | رفض | رفض | 57 وقاعدة الرفض الشامل 68-70 |
| `users/{uid}` إنشاء | سماح بشرط الشكل | رفض | رفض | رفض | 58 |
| `users/{uid}` تحديث | سماح بشرط الشكل | رفض | رفض | رفض | 59 |
| `users/{uid}` حذف | سماح | سماح | رفض | رفض | 57 |
| `usersExtraInfo/{uid}` قراءة وحذف | سماح | سماح | رفض | رفض | 63 |
| `usersExtraInfo/{uid}` إنشاء | سماح بشرط الشكل | رفض | رفض | رفض | 64 |
| `usersExtraInfo/{uid}` تحديث | سماح بشرط الشكل | رفض | رفض | رفض | 65 |
| `users/{uid}/plans/current` قراءة | رفض | رفض | رفض | رفض | لا قاعدة مطابقة، فيحكم الرفض الشامل 68-70 |
| `users/{uid}/plans/current` إنشاء وتحديث | رفض | رفض | رفض | رفض | لا قاعدة مطابقة، فيحكم الرفض الشامل 68-70 |

الإجابات الخمس الصريحة من نص القواعد الأصلي:

1. تغطية الخطط للمالك: لا توجد. المسار الفرعي `users/{uid}/plans/current` لا تطابقه قاعدة `users/{uid}` في السطر 56، ولا توجد قاعدة `plans` أصلا، فيقع تحت قاعدة الرفض الشامل في الأسطر 68-70 وترفض كل قراءة وإنشاء وتحديث وحذف حتى للمالك الموثق. عمليا مزامنة الخطط السحابية معطلة بالكامل تحت قواعد المستودع، لكن التطبيق يتدهور برقة إلى نتيجة `failed` مع بقاء الخطط محلية.
2. أثر اشتراط البريد الموثق على التسجيل: نعم يرفض كتابتي التسجيل حرفيا، لأن إنشاء الحساب في السطر 58 وإنشاء المعلومات الإضافية في السطر 64 يشترطان `emailVerified()` بينما الكتابتان تحدثان قبل أي إمكانية تأكيد بريد. لكن الأثر على رحلة المستخدم ممتص بالتصميم: الحفظ المحلي أولا، و`_pushOrLog` يبتلع الرفض ويسجله من غير رمي، ثم تعاد المحاولة بعد التحقق عند تسجيل الدخول الموثق وفتح Profile. أي أن الانكسار هو غياب صامت للنسخة السحابية الأولى حتى أول مزامنة بعد التحقق، وليس انكسار رحلة. عولج كفجوة لأنه أول اتصال سحابي لكل حساب جديد.
3. اتساق قوائم السماح مع الأشكال المكتوبة: مستندا `users` و`usersExtraInfo` متسقان مفتاحا بمفتاح ونوعا مع الدالتين `validAccount` و`validExtraInfo`، بما فيه `createdAt` و`updatedAt` بطابع الخادم، ولا حقل مكتوب سيرفض. الاستثناء الوحيد هو مستند الخطط الذي لا توجد له قائمة سماح أصلا فيرفض كله. ملاحظة حدية لم تغير: حد `fullName` في القاعدة 120 حرفا بينما مدقق الاسم في التطبيق لا يفرض حدا أقصى، فاسم أطول من 120 حرفا سيرفض دفعه صامتا للأبد، وهو إدخال نظري لم يثبت أن أي رحلة حالية تنتجه.
4. مسار قابل للكتابة من أجنبي أو غير مسجل: لا يوجد. كل السماحات تمر عبر `isOwner(uid)` الذي يشترط جلسة وتطابق uid، والباقي مرفوض بقاعدة الرفض الشامل. فجوة الخطط هي فجوة إتاحة للمالك، ليست فجوة أمنية.
5. قاعدة مفرطة الاتساع: لا توجد. لا يوجد نمط متكرر يمنح الوصول تحت `users/{uid}`، ونمط `/{document=**}` في الأسطر 68-70 يمنح الرفض فقط، ودالتا `signedIn` و`emailVerified` لا تستخدم إلا داخل قيود المالك. قاعدة حذف مستند المالك في السطرين 57 و63 أوسع من حاجة التطبيق الحالي الذي لا يحذف مستندات أبدا، لكنها مالك فقط فبقيت كما هي احتراما لمبدأ أقل تغيير.

## الفجوات والإصلاحات سطرا بسطر

الفجوة الأولى: غياب قاعدة الخطط، فكل عمليات المالك على `users/{uid}/plans/current` ترفض بالسطرين 68-70 من النص الأصلي. الإصلاح في الملف الجديد:

- دالة جديدة `validPlans` في الأسطر 62-69 من الملف الجديد تشترط المفاتيح الأربعة بالضبط (`mealPlans` و`workoutPlans` و`uid` و`updatedAt`) مع تطابق `uid` مع المالك، وكون القائمتين من نوع `list` و`updatedAt` من نوع `timestamp`، مطابقة لشكل الكتابة الحرفي من `set(merge: true)`.
- قاعدة فرعية جديدة `match /plans/current` داخل كتلة `users/{uid}` في الأسطر 76-79: قراءة للمالك فقط، وإنشاء وتحديث للمالك الموثق بشرط الشكل. أبقي الحذف بلا سماح فهو مرفوض افتراضيا لأن التطبيق لا يحذف هذا المستند أبدا. اشتراط البريد الموثق هنا آمن لأن مواضع الاستدعاء الثلاثة الوحيدة أثبتت أنها بعد التحقق، على عكس كتابتي التسجيل.

الفجوة الثانية: اشتراط `emailVerified()` على إنشاء البروفايل وقت التسجيل في السطرين 58 و64 من النص الأصلي. الإصلاح في الملف الجديد:

- السطر 73 النهائي: إنشاء `users` صار `isOwner(uid)` مع شرط الشكل فقط، بحذف `emailVerified()` من الإنشاء وحده.
- السطر 83 النهائي: نفس الحذف من إنشاء `usersExtraInfo`.
- التحديث بقي مشترطا للبريد الموثق في السطرين 74 و85 لأن كل مواضع التحديث مثبتة بعد التحقق: تعديل البروفايل من وضع التعديل داخل التطبيق، وإعادة دفع `pushLocalProfile` التي لا تستدعى إلا بعد دخول موثق أو فتح Profile داخل التطبيق الموثق.
- التعليق التفسيري في الأسطر 20-25 من الملف الجديد محدث ليطابق هذا الترتيب سببا وأثرا.

ما لم يتغير عمدا: سماحا القراءة والحذف للمالك، ودالتا الشكل `validAccount` و`validExtraInfo` كما هما، وقاعدة الرفض الشامل كما هي. الملف الجديد حجمه 3953 بايت وبصمته SHA256 هي `23EA710C7533FEE8909BD9A875716C2FC8D6B066F5B028E364E8682E99F7F8B2`، وعدد أسطره 92 سطرا.

## عامل River: النتيجة والتغيير

- النتيجة: العامل لم يكن فيه أي تحقق App Check قبل هذه الجلسة، والبحث عن ترويسة `X-Firebase-AppCheck` في المستودع كله لم يجد إلا ذكرا توثيقيا في README العامل.
- التغيير: أضيفت دالة مصدرة `verifyAppCheckToken` في `tools/river-proxy/worker.js` على نفس نمط `verifyFirebaseIdToken`، تتحقق من توكن RS256 موقعة بمفاتيح جوجل العامة لخدمة App Check من الرابط الرسمي `https://firebaseappcheck.googleapis.com/v1/jwks` (تم التحقق من الرابط حيا أثناء الجلسة وأعاد مفاتيح RSA صالحة)، مع اشتراط أن المصدر والجمهور هما رقم مشروع Firebase وهو `504512244225` وهو نفسه `messagingSenderId` المسجل في `lib/firebase_options.dart`. للخدمة كاش مفاتيح منفصل بنفس قاعدة إعادة الجلب عند دوران المفاتيح.
- نقطة الفرض: في `handleRequest` بعد نجاح تحقق توكن الهوية وقبل حد معدل المستخدم، وبشرط العلم فقط، فلا تتغير أي سلوكيات قائمة والتحققان الحاليان من الهوية وحدا المعدل لم يمسا.
- العلم: `REQUIRE_APP_CHECK` في قسم `[vars]` داخل `tools/river-proxy/wrangler.toml` وقيمته الافتراضية `"false"`. عند التفعيل وغياب الترويسة أو فساد التوكن يرجع العامل خطأ JSON نظيفا بحالة 403 ونص `App Check verification failed.`، وعند غياب `FIREBASE_PROJECT_NUMBER` يفشل مغلقا بحالة 500 من غير بلوغ المنبع.
- الاختبارات: 11 تيستا جديدة في `tools/river-proxy/worker.test.mjs` تغطي التوكن الصالح والمفقود والمنتهي والجمهور الخاطئ والمصدر الخاطئ و`alg: none` والتوقيع المزور على مستوى المحقق، وحالات العلم المطفي والتوكن المفقود والتوكن الفاسد والتوكن الصالح وغياب رقم المشروع على مستوى المعالج الكامل.
- شرط القلب كما هو موثق في الدفتر: التطبيق اليوم لا يرسل `X-Firebase-AppCheck` أبدا، فقلب العلم قبل تغيير كود منفصل يرسلها سيكسر كل توليد الذكاء الاصطناعي. العلم يقلب فقط بعد إرسال التطبيق الموثوق للترويسة واكتمال مراقبة App Check في الكونسول.

## القياسات

- تخطي الأساس رفض آليا: فحص الشروط الخمسة الميكانيكية ضد تقرير التنظيف السابق أعاد غياب سطري الإثبات المثبتين (`FULL_SUITE: PASS` و`REVIEW: ACCEPT` غير موجودين بصيغة مرساة ولا حرة، وكل بحث أعاد رمز خروج 1)، فشُغل الأساس الكامل من الصفر عند `e694b43894712eb9e24c035978e6f3db3edeaa42`.
- أساس السويت عند `e694b43`: تشغيل `flutter test` من غير تغطية أعاد 997 ناجحا ورمز خروج 0 في 1:46. محاولة التغطية الأولى علقت بعد موت خدمة VM أثناء جمع التغطية عند 557 ناجحا وبقيت بلا أي كتابة في سجلها 82 دقيقة فأنهيت عمليتها تحديدا وأعيد التشغيل من غير تغطية، ثم نجح تشغيل التغطية النهائي نفسه بعد التغييرات.
- التشغيل النهائي بعد آخر تغيير كود: `full suite run after last code change: yes` عند الشجرة المبنية على `e694b43894712eb9e24c035978e6f3db3edeaa42` وتشمل كل تعديلات الجلسة، وأعاد `flutter test --coverage` نتيجته 997 ناجحا ورمز خروج 0 في 2:09، وتغطية 80.03% (12366 من 15451) فوق الأرضية 70.0 بفحص أداة المستودع نفسها.
- فحص الكود المشترك ثنائي الاتجاه: ملفات الجلسة المعدلة هي `firestore.rules` وملفات `tools/river-proxy`، ولا واحد منها يقع على `lib/core` أو `lib/app` أو `lib/l10n` أو المسارات أو الثيم أو حقن التبعيات أو النماذج أو الخدمات، فلا ينطبق إلزام تشغيل إضافي خاص بالكود المشترك، والمجموعة المركزة المقدرة بالقاعدة الحتمية هي السويت الكامل زائد سويت العامل، وكليهما شُغل كما هو موثق أعلاه.
- سويت العامل: الأساس 48 ناجحا، مرحلة حمراء موقعة برمز خروج 1 قبل التنفيذ لعدم وجود `verifyAppCheckToken`، ثم خضراء نهائية 59 ناجحا ورمز خروج 0 بعد التنفيذ.
- لم يضف أي اعتماد محاكي أو اختبار قواعد، ولم تتغير أي تبعية، ولم يضعف أو يحذف أو يتخطى أي تيست.

## طلب السحب ونتيجة CI

- طلب السحب: https://github.com/mostafasayed118/nutrifix/pull/4 (رقم 4)، مفتوح ضد `main` من الفرع `fix/nutrifix-firestore-rules-appcheck-prep`، وحالته `MERGEABLE` عند كتابة هذا القسم. لم يدمج في هذه الجلسة.
- كوميت الكود الأول داخل الطلب: `66a12838efc1b4d44c8395c4237bf4961749ab15` ويحمل تعديلات القواعد والعامل والدفتر.
- تشغيل CI الأول على ذلك الكوميت: معرف التشغيل `49020338537` بحالة ناجحة كاملة:
  - وظيفة `checks`: ناجحة، معرف الوظيفة `150780194880`، في 14m17s.
  - فحص `Sourcery review`: ناجح في 4m2s.
  - فحص `CodeSnif`: بحالة `skipping` كما في تشغيلات المشروع السابقة.
- هذا التقرير نفسه يصل في كوميت توثيق ثان على نفس الفرع بعد معرفة نتيجة التشغيل الأول، فسيطلق تشغيل CI ثان على رأس الطلب الجديد. معرف ذلك التشغيل ونتيجته موثقان في رسالة إغلاق الجلسة للمالك، لأن كتابتهما هنا سيتطلب كوميتا ثالثا يطلق رابعا بلا نهاية. كوميتا التوثيق لا يغيران أي كود، ونتيجة تشغيل الكود الحقيقية هي التشغيل الأول أعلاه.

## خطوات المالك التالية بالترتيب الدقيق

1. راجع طلب السحب وادمجه بنفسك حين تقرر، فالدمج قرار مالك لا ينفذ من هذه الجلسة.
2. اتبع القسم 1 من دفتر التشغيل `docs/nutrifix-firestore-rules-appcheck-runbook-2026-12-12.md` لنشر `firestore.rules` الجديد على المشروع `nutrifix-8650f` تحت حساب `/u/3` فقط، مع التأكد من الحجم 3953 بايت والبصمة الموثقة فيه قبل اللصق، وأي تحذير صريح من لمس `fitness-workout-9785b`.
3. نفذ فحوص القسم 2 الحية كلها بالترتيب: قراءة وكتابة المالك، حفظ وتحميل الخطط في `plans/current`، رفض الأجنبي بالمحاكاة، رفض غير المسجل بالمحاكاة، واختبار تسجيل ببريد جديد كامل قبل التحقق وبعده.
4. نفذ خطوات App Check في القسم 3 من الدفتر بترتيبها: تأكيد تسجيل تطبيق Android، تفعيل Play Integrity للإنتاج، تسجيل سر الdebug للتطوير من سجلات الجهاز، المراقبة من غير فرض حتى تقترب النسب من الاكتمال، ثم تفعيل الفرض لFirestore وAuthentication أخيرا، مع معرفة أن الفرض المبكر سيكسر تسجيل الدخول والبيانات لكل نسخة بلا توكن سليم وأن التراجع منه فوري من نفس الصفحة.
5. لقلب علم عامل River اتبع القسم 4 من الدفتر: أولا تغيير كود منفصل يجعل التطبيق يرسل ترويسة `X-Firebase-AppCheck` مع كل طلب ذكاء اصطناعي، ثم فقط قلب `REQUIRE_APP_CHECK` إلى `"true"` ونشر العامل وفحص الدخان (نجاح توليد من التطبيق، و403 JSON نظيف لطلب صحيح الهوية بلا ترويسة).
6. عند أي حاجة للرجوع اتبع القسم 5 من الدفتر: إعادة نشر إصدار القواعد المنشور بتاريخ 2026-11-29 من سجل الإصدارات في الكونسول كما هو من غير تعديل، ثم إعادة فحوص القراءة وحفظ الخطط مع العلم أن الإصدار القديم بلا قاعدة خطط.
