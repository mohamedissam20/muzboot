# الدليل العربي الكامل: ماذا بنينا في Auth وProfile ولماذا؟

> هذا هو دليل التسليم والشرح الرئيسي لمسار المستخدم الجديد في تطبيق `shopping`.
> يشرح القرارات، التدفق، REST، الجلسات، قاعدة البيانات، الملفات، سبب الاختيارات،
> ما جرى تصحيحه أثناء التنفيذ، وما لم يُنفذ أو يُختبر. أسماء الملفات والأنواع
> ومسارات Supabase مكتوبة كما تظهر في المصدر حتى يسهل البحث عنها.

## خريطة القراءة

1. اقرأ **الحالة النهائية** لتعرف ما يعمل في المصدر وما يحتاج إعدادًا خارجيًا.
2. اقرأ **سجل القرارات** لترى كيف استقر نطاق العمل بعد أسئلتك وإجاباتك.
3. اقرأ **رحلة التطبيق** لفهم الترتيب من فتح التطبيق حتى دخول المستخدم.
4. اقرأ التدفق الذي تريد فهمه من قسم البريد أو الهاتف أو OAuth أو الاستعادة.
5. استخدم **دليل الملفات** للوصول إلى الكود الفعلي لكل مسؤولية.
6. راجع **التشغيل والتحقق** قبل إعداد مشروع Supabase أو اعتماد النسخة.
7. لو أردت النص البرمجي نفسه كما هو، افتح [ملحق المصدر الحرفي](AUTH_PROFILE_SOURCE_APPENDIX_AR.md):
   يحتوي ملفات التنفيذ الجديدة وبصمات SHA-256 وفروق الملفات القائمة.

### حدود هذا الدليل

لا يوجد في المستودع سجل أحداث مؤرخ لكل ثانية أو نسخة محفوظة لكل أمر كتبه الطرفية.
لذلك يعيد هذا الدليل بناء الرحلة من تسلسل القرارات، والملفات الموجودة، والتغييرات
التي راجعناها. هذا ترتيب عمل موضوعي، وليس ادعاءً بوجود timestamp لكل خطوة.

الملفات البرمجية المشار إليها هي مصدر التنفيذ. الملحق الحرفي يعطيك لقطة قابلة
للمقارنة بالنص البرمجي وقت التسليم؛ والملف البرمجي في `lib/` يظل المرجع عند أي
تعديل مستقبلي.

---

## 1. الحالة النهائية باختصار دقيق

### الموجود في ملفات المشروع

- نقطة بدء تطبيق المستخدم أصبحت مسار Supabase مستقلًا، من غير استعادة جلسة
  Firebase ومن غير فتح تدفق PIN أو Home القديم.
- تدفق تسجيل/دخول بالبريد وكلمة المرور، وتأكيد بريد برمز.
- Login وCreate account للبريد في نموذج واحد قابل للتبديل؛ Remember me يخزن
  البريد وحده. تكرار البريد المؤكد أثناء signup يحول إلى Login.
- Continue with phone يرسل OTP في كل مرة؛ الرقم المسجل يكمل كدخول للهوية نفسها.
- تدفق Google وApple من خلال متصفح النظام وOAuth PKCE وdeep link.
- استعادة كلمة مرور البريد لحساب Email + Password، مع رفض تحويل حساب OAuth-only
  إلى حساب بكلمة مرور.
- إدارة جلسة Supabase منفصلة: حفظ refresh token، استعادة الجلسة، تجديدها، وإخراج
  الجهاز من الجلسة المحلية/البعيدة حسب نتيجة الشبكة.
- إعداد ملف أول مرة: اسم مطلوب، إحداثيات Home مطلوبة، وصورة اختيارية.
- Migration لـPostgres وRLS وRPC إنشاء profile + Home، وbucket صور عام بسياسات
  كتابة داخل مجلد المستخدم.
- شاشة Home مؤقتة تعرض الملف والموقع وتسمح بالخروج؛ ليست إعادة بناء للتسوق.
- شاشات Auth/Profile تستخدم الثيم الحالي وScreenUtil الموجودين. النصوص داخل الشاشات
  الجديدة حاليًا باللغة الإنجليزية؛ كتابة هذا الدليل بالعربية لم تُترجم واجهة
  التطبيق.
- دليل إعداد للمشروع ودليل معماري ودليل عربي تفصيلي.

### ما لم يكن قد حدث عند كتابة النسخة الأولى من هذا الدليل

النقاط التالية تسجل الحالة السابقة لإعداد Supabase الذي أُنجز في 2 ديسمبر 2026؛
هي سجل تاريخي وليست وصفًا للحالة الحالية:

- لم ننقل أي مستخدم أو ملف أو صورة من Firebase.
- لم نضع project URL أو publishable key أو Google/Apple secrets في المصدر.
- لم نختبر OAuth بحساب حقيقي، ولم نختبر على جهاز فعلي.
- لم نعد بناء Home الفعلية أو الكتالوج أو السلة أو الطلبات أو المحادثات أو بقية
  مزايا Firebase.
- لم نكتب أو نشغل اختبارات حسب تعليمات المشروع التي تقول عدم إضافة/تشغيل اختبارات
  إلا إذا طُلب ذلك.

### إعداد Supabase الذي أُنجز لاحقًا — 2 ديسمبر 2026

- Migration الخاصة بـAuth/Profile مطبقة على مشروع Supabase المختار.
- دالتا Edge Function باسم send-email وsend-sms منشورتان ونشطتان؛ Send Email Hook
  وSend SMS Hook مفعّلان ومربوطان بهما. إعداد `Verify JWT` معطّل للدالتين؛ التحقق
  من الطلب يتم بتوقيع الـHook داخل الكود.
- أسماء أسرار EmailJS وYCloud وأسرار التوقيع الثمانية موجودة في Edge Function
  Secrets. قيم EmailJS وYCloud لم تُعرض ولم تدخل المستودع أو ملفات التوثيق.
- أثناء فحص Hooks أظهرت طبقة الوصول للوحة قيم سرّي التوقيع كنص رغم إخفائهما
  بصريًا. لم تُنسخ القيم إلى المصدر أو التوثيق. طلب المستخدم إبقاء الأسرار
  الحالية وعدم تدويرها أو إنشاء غيرها الآن، وينوي استبدالها بنفسه بعد تشغيل
  النظام. عند التدوير يجب تحديث القيمة في إعداد الـHook وفي Edge Function Secret
  المطابق معًا.
- التسجيل مسموح، وEmail provider وPhone provider وتأكيد البريد والهاتف مفعّلة.
  الربط اليدوي وتسجيل الدخول المجهول غير مفعّلين.
- إعداد كلمة المرور: حد أدنى 8 أحرف، تغيير البريد وتغيير كلمة المرور الآمنان
  مفعّلان، وMagic Link/Email OTP معطّل. لم يُضبط شرط تركيبة أحرف إضافية. خيار منع
  كلمات المرور المسرّبة غير متاح في خطة المشروع الحالية. اشتراط كلمة المرور
  الحالية عند تغييرها معطّل؛ هذا إعداد منفصل عن تغيير كلمة المرور الآمن.
- الهاتف يستخدم OTP من 6 أرقام وصلاحيته 60 ثانية. Google وApple ما زالا معطلين؛
  بيانات اعتمادهما لم تجهز.
- إعداد مزود SMS المباشر ظاهر باسم Twilio لكنه معطّل من Supabase لأن Send SMS Hook
  مفعّل؛ الدالة ترسل عبر YCloud، ولا تستخدم بيانات Twilio.
- Site URL هو com.example.shopping.auth://callback، والـredirect allow-list
  يحتوي com.example.shopping.auth://callback?state=* لمطابقة state المتغير الذي
  يضيفه التطبيق في طلب OAuth.
- لم نرسل Email أو SMS حقيقيًا، ولم نختبر تسجيلًا أو دخولًا حيًا من التطبيق؛
  تفعيل Hook وربط الأسرار لا يثبت نجاح التسليم عند EmailJS أو YCloud.

المعنى الحالي: **Migration وإعدادات Auth الأساسية والدوال والـHooks موجودة على
Supabase، لكن البريد وSMS وOAuth لم تمر باختبار حي end-to-end.** لا يصح وصف تدفقات
الدخول بأنها متحققة تشغيليًا قبل إجراء اختبار برسالة حقيقية وبيانات OAuth جاهزة.

---

## 2. سجل القرارات من البداية إلى الاستقرار

هذا القسم يجمع اختيارات المنتج التي غيّرت التصميم. نذكر السبب والأثر على الكود.

### 2.1 نقطة البداية: الملف الذي أرسلته مرجع، وليس قيدًا على النسخ

بدأ العمل بمراجعة مستند Supabase Auth/Database/Profile الذي أرسلته. الهدف كان
استخدامه لبناء تصميم سليم، مع السماح بالبدء في ملفات جديدة. لذلك لم يكن المطلوب
ترقيع كل تفاصيل تدفق Firebase الموجود أو ترحيل الحسابات القديمة.

**الأثر:** أُنشئت مساحة مستقلة في `lib/user/features/authentication/` و
`lib/user/core/features/user_profile/` ومسار تشغيل مستقل.

### 2.2 البدء من الصفر وعدم نقل شيء

حسمت مرتين أنك لا تريد نقل أي حساب أو بيانات. هذا يعني أن Auth user الجديد يبدأ
من قاعدة Supabase الجديدة، ولا توجد مطابقة أو ترحيل تلقائي لملفات Firebase.

**لماذا:** معرف Firebase ليس بديلًا لمعرف Supabase، وتوكن أحدهما لا يمنح صلاحية
للآخر. محاولة دمجهما افتراضيًا كانت ستنشئ ادعاءً أمنيًا خاطئًا أو تحتاج خدمة ترحيل
خاصة وموافقة مختلفة.

**الأثر:** كل profile جديد يرتبط بـ`auth.users.id` من Supabase. بيانات Firebase
القديمة ومزاياها لم تتغير أو تنتقل.

### 2.3 `Home` والإحداثيات فقط، بلا PIN

قررت أن أول موقع `Home` يكفي مع latitude/longitude، وأن PIN سيُلغى.

**لماذا لا نخزن عنوانًا يدويًا؟** العنوان النصي أو geocoding ليس شرطًا لتحقيق
المتطلب الذي أكدته؛ إحداثيات الخريطة هي المصدر المطلوب الآن.

**لماذا `Home` ثابت؟** الإصدار الحالي يحتاج نقطة واحدة واضحة. دعم `Work` أو عدة
أماكن يوسّع السطح الوظيفي والسياسات قبل الحاجة إليه.

**الأثر:** لا يوجد PIN في المسار الجديد. الشاشة تستخدم منتقي الخريطة الحالي كأداة
اختيار إحداثيات فقط، مع `dontUpdateRemotely: true` كي لا يحفظ الموقع إلى Firebase.
إنشاء `Home` يحصل داخل RPC الخاصة بإكمال الملف.

### 2.4 الهاتف دائمًا OTP

وضحت أن Phone + Password ليس تدفقًا موجودًا عندك: الهاتف يستعمل OTP كل مرة.

**الأثر:**

- التسجيل يطلب OTP مع `create_user: true`.
- الدخول يطلب OTP مع `create_user: false`.
- لا يُطلب من مستخدم الهاتف إنشاء كلمة مرور.
- لا تُقبل شاشة الدخول كطريقة لإنشاء رقم جديد.
- أي دخول جديد يتطلب القدرة الحالية على استلام رسالة الرقم.

### 2.5 فقد رقم الهاتف أو حساب OAuth

قررت قبول أن فقد الشريحة من دون recovery قد يؤدي إلى فقد الوصول للحساب، وكذلك
فقد حساب Google/Apple إذا لم يعد المستخدم قادرًا على دخوله.

لاحقًا وافقت على قبول خطر إعادة تخصيص شركة الاتصالات لرقم قديم. مالك الرقم الجديد
قد يستقبل OTP. هذا ليس ضمانًا أن المستخدم الجديد هو صاحب الحساب التاريخي؛ OTP يثبت
السيطرة الحالية على الرقم فقط.

**الأثر:** يظهر تحذير صريح في شاشة تسجيل الهاتف. لا توجد حاليًا آلية دعم إداري أو
استعادة للهاتف أو OAuth-only. جلسة قائمة على جهاز لا تُلغى آليًا لمجرد فقد الشريحة؛
تظل وفق عمر الجلسة حتى انتهائها/الخروج/الإبطال.

### 2.6 استخدام REST عبر Dio، من دون Supabase SDK

ذكّرت أن التطبيق يستخدم REST لا SDK.

**الأثر:** لا نستخدم `supabase_flutter` ولا `SupabaseClient`. كل Auth وPostgREST
وStorage requests تنفذ عبر `DioHelper` الموجود، مع رؤوس الطلب الصريحة وDTOs خاصة
بشكل استجابة REST.

**لماذا أبقينا DioHelper؟** يتيح الحفاظ على Error Mapper وCancelToken وبنية الشبكة
الموجودة. أُضيف إليه نوعا توكن يحددان هل الطلب بلا توكن (`NoAccessToken`) أو يحمل
توكنًا خاصًا بطلب Supabase (`SpecialAccessToken`) من دون تفعيل مجدد جلسة Firebase.

### 2.7 إلغاء الهوية الثانوية بالكامل

في مرحلة الاستيضاح وافقت أولًا على إبقاء هوية ثانية موثقة لنفس الحساب. ثم ألغيت
هذا القرار صراحةً وطلبت حذف مفهوم الهوية الثانوية.

**المطبق:** لا شاشة أو use case لإضافة أو فصل بريد/هاتف أو مزود، ولا إضافة كلمة
مرور إلى حساب Google/Apple. استعادة كلمة مرور البريد متاحة لحساب Email + Password
فقط؛ لا تُستخدم لإضافة وسيلة دخول لحساب OAuth-only.

**استثناء المنتج الذي اعتمدته:** Supabase نفسه يستطيع الربط التلقائي لبعض حسابات
OAuth عند تطابق البريد. التطبيق لا ينفذ ربطًا يدويًا ولا يملك إعدادًا لإيقاف هذا
السلوك من REST. [توثيق Supabase للهويات](https://supabase.com/docs/guides/auth/identities)

### 2.8 تنفيذ Auth/Profile الآن وتأجيل بقية التطبيق

كان هناك 57 ملفًا قديمًا تعتمد على Firebase أو توكنه، وHome الحالية تشغّل خدمات
Firebase. اخترت تنفيذ Auth/Profile وتأجيل إعادة بناء بقية المزايا.

**الأثر:** نقطة تشغيل المستخدم لا تصل إلى Home القديمة بعد الدخول. تعرض بدلًا منها
`SupabaseHomeScreen` مؤقتة. بقية الميزات ظلت في مصدرها ولم نعلن أنها تعمل على
حسابات Supabase.

### 2.9 صورة profile عامة

في الاختيار بين رابط عام ومسار Storage خاص، اخترت الرابط العام للصورة.

**الأثر:** `image_link` يخزن URL عامًا تحت `avatars`. قراءة الصورة متاحة لمن يملك
الرابط؛ الرفع/التعديل/الحذف فقط داخل مجلد Auth UID الخاص بصاحب الجلسة.

### 2.10 ترتيب إنشاء الجلسة: تصحيح من مراجعة الكود

المعمارية الأولية وصفت حفظ refresh token قبل قراءة الملف. المراجعة الفعلية أظهرت أن
ذلك قد يترك جلسة محلية محفوظة خلف شاشة خطأ إذا فشلت قراءة profile.

**الترتيب المصحح في الكود:** نجاح Auth → قراءة profile مؤقتًا باستخدام access
token → إذا نجحت القراءة نحفظ refresh token → نعيد النتيجة. إذا فشلت القراءة نحاول
إبطال الجلسة غير المحفوظة، ثم نعيد Failure قراءة profile نفسها.

**لماذا هذا الترتيب؟** يجعل الحالة التي يراها المستخدم متوافقة قدر الإمكان مع
الجلسة المخزنة. فشل إبطال الشبكة يظل احتمالًا خارجيًا موثقًا؛ لا يمكن للعميل ضمان
إبطال خادمي إذا لم تصل رسالة الإبطال.

### 2.11 قفل الكتابة المباشرة للمواقع

أثناء إعداد هذا الدليل، قارنا قرار `Home` الوحيد مع grants في Migration. كانت
النسخة الأولية تسمح للعميل بإضافة وتعديل وحذف locations من REST، رغم أن المنتج لا
يحتاج هذه الإمكانات الآن.

**التصحيح:** الآن العميل يقرأ موقع المستخدم فقط. إنشاء profile + Home يتم من خلال
`complete_my_profile` وحدها. لا تمنح Migration صلاحيات INSERT/UPDATE/DELETE مباشرة
على `user_locations`.

**سبب التضييق:** إخفاء أزرار الواجهة لا يمنع استدعاء REST يدويًا. تقليل صلاحيات
Postgres يفرض قرار المنتج من جهة الخادم كذلك.

### 2.12 تحديث تدفق شاشة الدخول والتسجيل بعد التسليم الأول

في 2 ديسمبر 2026 طلبت أن يعيد التطبيق المستخدم إلى Login عند اكتشاف حساب بريد
مؤكد فقط، وفي حالة signup بالبريد وكلمة المرور. التسجيل الجديد بالبريد وحده لا
يرجع session عند انتظار تأكيد البريد، لذلك لا يكفي غياب session لمعرفة أن البريد
مكرر.

**التدفق الحالي:**

- Login: بريد + كلمة مرور، Forgot password، Remember me، وزر Login.
- Create account: بريد + كلمة مرور + تأكيد كلمة المرور وزر إنشاء الحساب.
- تعارض البريد المؤكد في signup يعرض رسالة ثم يبدل الشاشة إلى Login مع إبقاء البريد.
- Continue with phone يبدأ طلب OTP بوضع إنشاء المستخدم. إذا أفاد Supabase أن
  الرقم مسجل، يطلب الكود مرة أخرى بوضع الدخول ويكمل بعد التحقق بالجلسة.
- Google وApple يظلان مساري OAuth مستقلين؛ التبديل بين Login وCreate account لا
  يغير مسار المزود ولا يمنع متابعة جلسة OAuth.
- Remember me يكتب البريد المنسق إلى CacheHelper على الجهاز فقط. إلغاء الخيار
  يمسح البريد المحفوظ عند ضغط Login؛ كلمة المرور لا تُحفظ، والجلسة تظل تحت إدارة
  Supabase session management المعتادة.
- أزلنا من `CacheHelper` واجهة `isLoggedIn` و`wasRememberMe` القديمة؛ لا يوجد
  مستهلك لهما في التطبيق. هذا يمنع خلط تذكر البريد بحفظ جلسة Supabase.

تحديث هذا السلوك لا يغير لقطة [ملحق المصدر الحرفي](AUTH_PROFILE_SOURCE_APPENDIX_AR.md)
المؤرخة في 1 ديسمبر؛ اللقطة تحفظ حالة المصدر في ذلك اليوم. هذا الدليل والكود في
`lib/` يصفان السلوك الأحدث.

---

## 3. ما الذي نملكه في المعمارية؟

### 3.1 الرسم العام

```text
Flutter Screen
   ↓ فعل المستخدم
Cubit / handler
   ↓ Use Case واحد للعملية كاملة
Auth Repository ───── Session Repository ───── User Profile Repository
   ↓ REST source             ↓ REST + secure storage       ↓ REST + file source
                    DioHelper / Supabase REST endpoints
                             ↓ HTTPS
        Supabase Auth / PostgREST RPC / Supabase Storage
```

### 3.2 معنى كل طبقة في هذا التنفيذ

| الطبقة | ما تملكه هنا | ما لا تفعله |
|---|---|---|
| Presentation | حقول وإظهار loading/error، handlers، Cubit وحالات typed، اختيار صورة/موقع | لا تكتب JSON REST ولا تقرر ملكية user_id |
| Domain | Use cases التي تمثل فعلًا كاملًا، كيانات محايدة، عقود repository | لا يعرف endpoint أو DTO Supabase |
| Data | Dio requests، نماذج JSON، تخزين PKCE، mapping، compensation | لا يقرر وجهة Navigation |
| Core | DioHelper، FailureMapper، SecureStorageHelper، إعداد المشروع، router | لا يخزن منطق خاص بكل زر |
| Supabase | Auth وتوثيق OTP، Postgres وRLS، Storage | Migration وإعدادات Auth والـHooks والروابط مطبقة؛ الإرسال والدخول الحي لم يُختبرا |

### 3.3 لماذا نفصل ثلاثة capabilities؟

1. `account_access` يملك إثبات الهوية وعمليات OAuth/OTP/كلمة المرور.
2. `supabase_session_management` يملك refresh token وتجديد الجلسة والخروج.
3. `user_profile` يملك الاسم والصورة والموقع. موقعه تحت `core/features` لأن بيانات
   المستخدم الحالية قدرة مشتركة ستحتاجها ميزات أخرى، لا لأنها Auth.

لا يُنشئ كل مصدر بيانات repository مستقلًا؛ لكل capability contract وتنفيذ
repository واحد، ومصادر محلية/بعيدة حسب الحاجة.

---

## 4. رحلة التطبيق من الضغط على الأيقونة حتى الشاشة

### 4.1 قبل تشغيل الواجهة

الملف [main_user.dart](../lib/user/main_user.dart) ينفذ بالترتيب:

1. `WidgetsFlutterBinding.ensureInitialized()` لتهيئة Flutter قبل استدعاء المنصات.
2. يستدعي `initSupabaseAuth()` لتسجيل dependencies المقصودة لبوابة Supabase
   وقراءة تفضيل الثيم الموجود.
3. يركب `MyBlocObserver` الذي يسجل أنواع الحالات والانتقالات فقط.
4. ينشئ `UserApp` مع `AccountAccessCubit` والثيم الابتدائي.

الـobserver لا يطبع state object كاملًا؛ لأن state قد يحوي بريدًا أو رقمًا أو
إحداثيات أو بيانات profile. هذا تصحيح خصوصية مهم: سجلات debug ليست مكانًا لنسخ
المدخلات الشخصية.

### 4.2 بناء التطبيق والـrouter

الملف [muzboot_app.dart](../lib/user/muzboot_app.dart) يبني `ScreenUtilInit` و
`MaterialApp.router` باستخدام الثيم الموجود. ينشئ:

- `SupabaseRouterRefreshListenable` ليستدعي router عند تغير حالة Auth.
- `GoRouter` من `SupabaseRoutes.createRouter`.
- يبدأ استعادة الجلسة في `initState`.

التفضيل المحفوظ للثيم يُقرأ من CacheHelper فقط؛ لا نحتاج إنشاء Firebase-dependent
`AppCubit` كي نرسم شاشة تسجيل الدخول.

### 4.3 قرار المسار

الـrouter يعرض بوابة Auth أثناء استعادة الجلسة. من النتيجة:

| النتيجة | الوجهة |
|---|---|
| لا يوجد refresh token صالح | واجهة الدخول/التسجيل |
| توجد جلسة صالحة ولا يوجد profile أو Home | Profile Setup |
| توجد جلسة وprofile وHome | `SupabaseHomeScreen` المؤقتة |
| تعطل الشبكة/JSON/صلاحية | حالة فشل قابلة للعرض، وليس profile فارغًا |

التمييز بين `[]` وبين HTTP failure مهم: الملف الغائب يعني إعدادًا لم يكتمل؛ أما
timeout أو 403 فلا يعني أن profile غير موجود.

---

## 5. تفاصيل تسجيل البريد والهاتف

### 5.1 إنشاء حساب بالبريد

**رحلة البيانات:**

1. المستخدم يدخل البريد وكلمة المرور.
2. الشاشة تتحقق من النموذج؛ Use Case يتحقق من البريد وكلمة المرور مرة أخرى عند
   الحد المنطقي.
3. Repository يطبع البريد بـ`trim().toLowerCase()`.
4. Remote source يرسل:

   ```http
   POST {projectUrl}/auth/v1/signup
   apikey: {publishableKey}
   Content-Type: application/json
   ```

   ```json
   {"email":"person@example.com","password":"entered-password"}
   ```

5. لا ننشئ صف `public.users` هنا. خدمة Auth هي التي تنشئ الهوية وترسل كود
   التأكيد؛ بعد نجاح الطلب ينشئ Domain `VerificationChallengeEntity` بغرض
   `emailSignUp`.
6. تظهر شاشة الرمز. عند نجاح `/verify` تُقرأ بيانات profile ثم تُحفظ الجلسة.
7. إن لم يوجد profile، يتجه المستخدم لإكمال الاسم وHome.

**لو البريد المؤكد موجود بالفعل:** ينظر Remote source إلى رد signup: إذا كان `user`
يحتوي `identities: []`، أو رجع خطأ duplicate صريحًا، يرجع
`EmailAlreadyInUseFailure`. الـhandler يمرر الفشل إلى الـCubit، والـCubit يحدّث
نفس كائن `AccountAccessState`: يحفظ نص الرسالة، ويضبط
`isEmailAlreadyExists`، ويحوّل `isCreatingAccount` إلى `false`. الشاشة تقرأ هذه
المتغيرات بـ`BlocSelector` فتظهر Login مع الاحتفاظ بالبريد. لا نستنتج التكرار من session غائبة؛
التسجيل الجديد مع تأكيد البريد قد يرجع بلا session أيضًا. هذا القرار يطبق فقط على
Email + Password signup. طلب إعادة تسجيل بريد غير مؤكد قد يعيد إرسال كود التأكيد
بدلًا من التحويل إلى Login كي يستطيع المستخدم إكمال التفعيل. الرسالة الصريحة
تكشف لمقدم الطلب أن البريد المؤكد مسجل؛ هذا trade-off مقصود بناء على طلبك.

**لماذا لا نكتب profile لحظة signup؟** قد يتطلب البريد تأكيدًا. ربط صف بعملية
غير مؤكدة يترك ملفات غير مكتملة ويسمح بتجاوز إثبات البريد.

### 5.2 إنشاء حساب برقم الهاتف

الطلب إلى:

```http
POST {projectUrl}/auth/v1/otp
```

التسجيل يرسل حقولًا من هذا الشكل:

```json
{
  "phone": "+201000000000",
  "create_user": true,
  "data": {"country_code":"20","country_key":"EG"}
}
```

رقم الهاتف يُرسل بصيغة دولية E.164. بيانات الدولة metadata مساعدة للـUI فقط،
وليست مصدر تفويض؛ المستخدم يمكن أن يعدل user metadata.

إذا كان الرقم جديدًا ينجح الطلب وينتقل إلى `VerificationRequired` بغرض
`phoneAccess`. التحقق يستخدم نوع `sms`. بعد التحقق ثم قراءة profile ثم حفظ الجلسة،
ينشأ profile + Home في خطوة مستقلة.

### 5.3 Continue with phone والدخول برمز في كل مرة

واجهة Continue with phone تبدأ بطلب التسجيل التالي:

```json
{"phone":"+201000000000","create_user":true}
```

تبدأ الشاشة بمحاولة `create_user: true` لتسمح بإنشاء هوية جديدة. لو أعاد Supabase
خطأ أن الرقم مستخدم، يكتشفه `SupabaseFailureMapper` كـ`PhoneAlreadyInUseFailure`
ويعيد Repository الطلب بالتالي:

```json
{"phone":"+201000000000","create_user":false}
```

الـ`false` يمنع المحاولة الثانية من إنشاء هوية جديدة. سواء نجح الطلب الأول أو
إعادة المحاولة، يصدر Repository التحدي بغرض `phoneAccess`؛ تأكيد الكود من
`/auth/v1/verify` بالنوع `sms` يقرأ profile ويحفظ session. توحيد الغرض مهم لأن
طلب OTP قد يسمح بالدخول على رقم موجود حتى مع `create_user: true`؛ لا نستنتج هل
هذه هوية جديدة من قيمة الحقل وحدها.

تكرار الرقم ينتج محاولة إرسال ثانية، وقد تخضع للـrate limits أو التكلفة الخاصة
بالمزود؛ Supabase ومزود الرسائل يظلان صاحبي الحد الفعلي للمحاولات والإرسال.

**المخاطرة المقبولة:** إعادة تخصيص رقم قديم تسمح لصاحب الرقم الحالي باستلام OTP
للهوية القديمة. النص في شاشة الدخول يشرح هذه المخاطرة. لا يستطيع العميل معرفة
التاريخ الحقيقي لملكية الشريحة.

### 5.4 تأكيد الكود وإعادة إرساله

`VerificationPurpose` يفرق بين:

- `emailSignUp`
- `phoneAccess`
- `passwordRecovery`

هذا يمنع استخدام challenge لغرض مختلف. كود البريد يستخدم `type: signup` أو
`recovery` حسب العملية. كود الهاتف يستخدم `type: sms` سواء أنشأ هوية أو دخل إلى
هوية موجودة؛ وجود session وprofile بعد التحقق يحسم النتيجة.

التحقق المحلي يقبل 4 إلى 10 أرقام لحقل OTP؛ Supabase هو من يقرر صلاحية الرمز
الحقيقي وإعداده. واجهة إعادة الإرسال تبدأ cooldown قدره 60 ثانية. هذا حارس UX
محلي، وليس بديلًا عن server rate limits.

الإعادة تستخدم `/resend` لتأكيد signup، أو `/recover` لإرسال رمز استعادة البريد.
تعطيل الزر أثناء الانتظار وتقليل duplicate submission لا يغنيان عن الحدود
الخادمية.

### 5.5 دخول البريد وكلمة المرور

الطلب:

```http
POST {projectUrl}/auth/v1/token?grant_type=password
Content-Type: application/json
```

```json
{"email":"person@example.com","password":"entered-password"}
```

يطبع البريد كما سبق، ولا يطبع أو يخزن كلمة المرور محليًا. نرسلها عبر HTTPS كما
يتوقع Supabase Auth؛ لا نعمل hash في Flutter، لأن hash العميل سيصبح هو كلمة المرور
التي تُعاد عبر الشبكة ويصبح سرًا قابلًا لإعادة الاستخدام. التحقق والتخزين السري
من مسؤولية مزود Auth.

إذا نجح Auth، نقرأ profile باستخدام access token المؤقت. لا نضع access token
كـdefault Dio header؛ يمر للطلب المحمي وحده. بعد نجاح قراءة profile نحفظ refresh
token. غياب profile نتيجة `ProfileRequired`، وليس خطأ مصادقة.

---

## 6. Google وApple: OAuth وPKCE خطوة بخطوة

### 6.1 المفردات

- `codeVerifier`: سر مؤقت يظل على الجهاز الذي بدأ العملية.
- `codeChallenge`: SHA-256 للـverifier بعد Base64URL، ويُرسل للمزود.
- `state`: قيمة عشوائية منفصلة تمنع قبول callback لم يبدأه هذا التطبيق.
- authorization `code`: رمز قصير العمر يستخدم مرة واحدة للتبادل.
- callback/deep link: رابط يعيد المتصفح إلى التطبيق.

### 6.2 بداية OAuth في المصدر

في `AccountAccessRepositoryImplementation.startOAuthSignIn`:

1. ينشئ `Random.secure()`.
2. يسحب 48 byte عشوائية للـverifier، و32 byte للـstate.
3. يحول القيم إلى Base64URL ويحذف padding `=`.
4. يحسب SHA-256 للـverifier ثم Base64URL كـchallenge.
5. يحفظ verifier وstate كلًا في SecureStorage عبر Local Data Source.
6. ينشئ رابط authorize للمزود المختار.
7. handler يفتح رابط النظام عبر `url_launcher` ويدخل حالة انتظار.

حفظ verifier قبل فتح المتصفح لازم؛ التطبيق يحتاجه عند رجوع authorization code.
التخزين العام أو SharedPreferences غير مناسبين لهذه المعاملة السرية.

### 6.3 رابط التفويض

Remote source يبني `/auth/v1/authorize` ويحدد:

- `apikey` العام للمشروع.
- `provider=google` أو `provider=apple`.
- `redirect_to`، ويضيف `state` للـcallback.
- `code_challenge` و`code_challenge_method=s256`.

التطبيق يستخدم متصفح النظام بدل WebView مضمن حتى يبقى الدخول عبر وسيط OAuth خارجي
معتمد وبمسار PKCE.

### 6.4 استقبال callback والتحقق

`AppLinks` يوفّر رابط بدء التطبيق ورابطًا واردًا أثناء عمله. الـCubit:

1. يقبل scheme/host/path المحددة في `authCallbackUrl` فقط.
2. يستخرج `code` و`state`.
3. Repository يقرأ verifier/state من SecureStorage.
4. يرفض callback لو state لا يطابق، ويمسح transaction best-effort.
5. يرسل code وverifier إلى `/auth/v1/token?grant_type=pkce`.
6. يمسح PKCE transaction بعد محاولة التبادل. فشل تنظيف المفاتيح غير الحرج لا
   يُسقط session صالحة أعادها Auth.
7. يقرأ profile بالجلسة المؤقتة؛ بعدها فقط يحفظ refresh token.

إذا كان الرابط ناقصًا أو التطبيق لم يفتح نفس المعاملة، يعاد المستخدم لمسار فشل
آمن ليبدأ OAuth من جديد. لا نأخذ access token من fragment أو clipboard.

### 6.5 إعداد redirect

إعداد Supabase يجب أن يقبل قيمة `state` المتغيرة؛ الدليل التشغيلي يذكر:

```text
com.example.shopping.auth://callback?state=*
```

والـscheme نفسها موجودة في AndroidManifest وiOS Info.plist. عند تغيير package أو
bundle identifier يجب تحديث الثلاثة: Dart configuration، إعداد المنصة، وSupabase
allow-list. [مرجع redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls)

### 6.6 لماذا ليس native ID token؟

النسخة المختارة OAuth authorize/redirect + PKCE من REST. مسار Native يحتاج تكامل
هوية Google/Apple خاصًا بكل منصة وتغييرات إضافية. لا نعتمد صيغة Auth غير مؤكدة أو
حزمة SDK تخالف طلب REST. [مرجع PKCE](https://supabase.com/docs/guides/auth/sessions/pkce-flow)

---

## 7. الاستعادة وكلمة المرور والهويات

### 7.1 استعادة كلمة مرور البريد

1. المستخدم يكتب email في واجهة الدخول.
2. الشاشة تتحقق من حقل البريد نفسه؛ لا تشترط كلمة مرور عند الضغط على «نسيت كلمة
   المرور».
3. POST `/auth/v1/recover` يطلب رسالة استعادة.
4. يدخل المستخدم الرمز في `VerificationScreen` ثم كلمة مرور جديدة.
5. POST `/auth/v1/verify` بنوع `recovery` يرجع جلسة مؤقتة.
6. نقرأ `app_metadata.providers` من استجابة Auth. إذا لم توجد `email`، نرفض
   تحديث كلمة المرور ونحاول revoke، ولا نحفظ recovery session.
7. إذا كان الحساب مؤهلًا، PUT `/auth/v1/user` مع access token يغير كلمة المرور.
8. نقرأ profile ثم نحفظ refresh token بعد نجاح القراءة.

المقصد من فحص `app_metadata.providers` ألا يحول recovery حساب Google/Apple-only
إلى حساب Email + Password ضمنيًا. هذه البيانات server-managed حسب Supabase؛ إذا
كانت غير موجودة أو غير صالحة، فالسلوك fail-closed: لا نفترض وجود email identity.

إذا فشل update، يحاول التطبيق revoke ويرجع Failure الأصلي. هذا revoke best-effort؛
الشبكة قد تمنع تأكيد الإبطال. لا نخفي فشل كلمة المرور بسبب فشل التنظيف.

### 7.2 لا يوجد recovery للهاتف أو مزود OAuth

Recovery البريد لا يعيد الهاتف أو حساب Google/Apple. فقد وسيلة الدخول قد يقفل
الحساب بعد انتهاء الجلسة الحالية. إضافة وسيلة بديلة أو دعم إداري قرار مستقبلي
ويحتاج تصميمًا جديدًا، ولم يُنفذ في هذه المرحلة.

### 7.3 الربط التلقائي في Supabase

التطبيق لا يستدعي link/unlink identity ولا يعرض زرًا لهذه الوظيفة. Supabase قد
يربط OAuth تلقائيًا إذا طابقت الهوية بريدًا موثقًا وفق سياسة Auth. لا ندمج بجهدنا
حسابين بريديهما مختلفان، ولا نضمن أن رقم الهاتف وبريد Apple الخاص يمثلان هوية
واحدة. قد ينتج حساب منفصل عند اختلاف البريد.

---

## 8. ملكية الجلسة والتخزين والخروج

### 8.1 ما الذي يُخزن؟

- `accessToken`: يظل في ذاكرة `SupabaseSessionRepositoryImplementation` قدر
  الإمكان ويُرفق بالطلب المحمي المطلوب فقط.
- `refreshToken`: يكتب/يقرأ/يحذف من `SecureStorageHelper`.
- tokens لا تدخل SharedPreferences أو state/UI أو logs.
- `expiresAt` يحسب من expires_at أو expires_in في response.
- قائمة providers تُقرأ لغرض منع recovery من إضافة طريقة دخول، ولا تُستخدم كبديل
  عن تحقق server.

السبب: access token قصير العمر نسبيًا ويحتاجه الطلب الحالي؛ refresh token أطول
عمرًا ويستطيع إصدار access جديد، لذلك هو السر الذي يجب حفظه على الجهاز بأمان.

### 8.2 استعادة الجلسة

عند بدء التطبيق:

1. Local source يقرأ refresh token.
2. لا يوجد token يعني Signed Out، وليس خطأ قاعدة بيانات.
3. يوجد token: `POST /auth/v1/token?grant_type=refresh_token`.
4. Auth يصدر access/refresh جديدين؛ refresh tokens يمكن تدويرها.
5. Manager يكتب الجديد قبل إكمال العملية ويمنع refresh متوازيًا عبر `activeRefresh`.
6. إذا كان الخطأ يدل على token باطل/منتهي، يمسح token المحلي ويعرض Sign In.
7. الخطأ المؤقت لا يفسر على أنه تسجيل خروج نهائي.
8. بعد refresh الناجح نقرأ profile وHome ثم نوجه.

### 8.3 فشل حفظ token بعد refresh

لو Auth دوّر refresh token لكن Secure Storage فشل في حفظه، فالـrefresh token
القديم قد يصبح غير صالح. الكود يحاول revoke للجلسة الجديدة، ويمسح القيمة القديمة
best-effort، ثم يرجع Storage failure الأصلية. لا يعرض نجاحًا بينما لا يستطيع
التطبيق استعادة الجلسة لاحقًا.

### 8.4 تسجيل الخروج

يحاول remote source إبطال الجلسة الحالية عبر Auth logout، ثم يمسح refresh token
محليًا. نتيجة `remoteRevocationConfirmed` تقول هل أكد الخادم الإبطال. حتى لو الشبكة
مقطوعة، الخروج المحلي يجب أن يتم؛ لكن لا ندعي أن الخادم أبطل refresh tokens إذا
لم يصل تأكيده.

### 8.5 لماذا لا يوجد interceptor عام لـSupabase؟

`ExpiredTokenInterceptor` الموجود في التطبيق يخدم مسارات Firebase القديمة. وضع
Supabase token في default Authorization قد يرسله إلى مزود خاطئ أو يفعّل refresh
Firebase. لذلك الطلبات تستخدم `SpecialAccessToken` الخاص بالطلب. لا نكرر إعادة
الكتابة أو العمليات غير الآمنة تلقائيًا بعد 401؛ يقرر workflow ما يلزم.

---

## 9. الملف الشخصي والصورة والخريطة

### 9.1 بيانات الشاشة

مطلوب:

- `full_name`: بعد trim، من 1 إلى 120 حرفًا.
- إحداثي latitude بين -90 و90.
- إحداثي longitude بين -180 و180.

اختياري:

- صورة JPEG أو PNG أو WebP فقط، حجمها حتى 5 MiB (5,242,880 bytes).
- واجهة اختيار الصورة تضغطها بـ`imageQuality: 88`، لكن data source يتحقق من MIME
  والحجم أيضًا؛ فحص الواجهة وحده ليس حدًا موثوقًا.

### 9.2 اختيار Home

شاشة `ProfileSetupScreen` تمرر الإحداثيات الابتدائية إلى `/profile/map` وتطلب
`dontUpdateRemotely: true`. هذه نقطة مهمة: شاشة الخريطة القديمة تظل أداة اختيار
لكن لا تحفظ في Firebase. عند رجوع النتيجة، تحتفظ الشاشة بـLatLng وتعرضه للمستخدم.

قبل استدعاء use case، نرفض غياب الموقع ونرفض الاسم غير السليم. الـUse Case يعيد
التحقق من الاسم والإحداثيات كي لا يعتمد على UI.

### 9.3 رفع الصورة

1. Local source يقرأ الملف من المسار، ويتحقق من وجوده وحجمه وامتداده المطابق لـMIME.
2. Remote source ينشئ اسمًا عشوائيًا بـ18 byte آمنًا، ويحفظه تحت
   `{authUserId}/{randomName}.{extension}`.
3. الطلب يرسل bytes مباشرة إلى Storage REST مع `Content-Type` المناسب وBearer
   token و`x-upsert: false` كي لا يكتب فوق اسم موجود.
4. يبني public URL ويعيده للـrepository.
5. الـRPC تسجل الرابط في `image_link`.

**لماذا اسم عشوائي؟** يمنع تصادم الاسم والكتابة فوق صورة موجودة من دون حذف صريح.
**لماذا نقيّد المجلد بـUID؟** سياسة Storage لا تثق بمسار يختاره المستخدم وحده؛
تتحقق من أول جزء في object path مقابل `auth.uid()`.

### 9.4 تعويض الصورة عند فشل إنشاء الملف

الصورة والصف في Postgres موردان في خدمتين مختلفتين؛ لا توجد transaction واحدة
بينهما. إذا رفضت RPC برمز HTTP يؤكد أن الكتابة لم تُقبل، يحاول repository حذف
الصورة ويرجع الفشل الأصلي.

إذا كان الرد timeout أو نتيجة ملتبسة، لا نحذف الصورة؛ قد تكون RPC حفظت URL قبل
انقطاع الرد. الحذف عندئذ قد يكسر profile نجح بالفعل. الثمن المحتمل ملف يتيم إذا لم
تنجح RPC فعلًا. هذا best-effort compensation، وليس ذرية كاملة.

### 9.5 الاسم والصورة بعد الإكمال

إصدارنا يركز على أول إنشاء للـprofile. لا يفتح REST direct update لاسم/profile أو
تغيير الصورة. تطوير هذه العمليات يحتاج contracts واضحة وسياسات update مستقلة.

### 9.6 اتجاه الواجهة الحالي

اعتمدت الشاشات على `AppThemes` و`ColorScheme` و`ScreenUtil` الموجودين بدل إنشاء
لوحة ألوان أو نظام حقول منفصل. استخدمت القوائم القابلة للتمرير لاستيعاب لوحة
المفاتيح والشاشات القصيرة، ورسائل validation/errors، و`BlocSelector` للحالات التي
تغير جزءًا من الواجهة. تدفق Account Access يستخدم كلاس state واحدًا يحتوي
`AccountAccessStatus` والبيانات/الأعلام اللازمة؛ واجهته تقرأه عبر `BlocSelector`
بدل كلاس مستقل لكل حالة. `ProfileSetupCubit` منفصل ويستخدم `BlocListener` عند
اكتمال إعداد الملف الشخصي.

هذا وصف لما طبقه الكود وليس ادعاءً باجتياز اختبار إمكانية وصول أو responsive فعلي
على كل مقاس جهاز؛ لا توجد مراجعة جهاز حقيقي في هذه المرحلة. النصوص الحالية في
الواجهة إنجليزية، ويمكن جعل التعريب مرحلة منتج مستقلة.

---

## 10. قاعدة البيانات وRLS وRPC كما هي في Migration

Migration: `supabase/migrations/20261201000000_auth_profile.sql`.

### 10.1 `public.users`

| الحقل | النوع/الشرط | المعنى |
|---|---|---|
| `id` | UUID primary key، FK إلى `auth.users(id)` مع `ON DELETE CASCADE` | نفس مالك Auth، بلا user id يرسله العميل عند الإنشاء |
| `full_name` | text مطلوب، trim length بين 1 و120 | اسم التطبيق |
| `image_link` | text nullable | URL عام للصورة أو null |

لا نضيف email أو phone أو PIN أو completed أو latitude هنا. بيانات Auth تظل لدى
Auth، والموقع له جدول مستقل.

### 10.2 `public.user_locations`

| الحقل | النوع/الشرط | المعنى |
|---|---|---|
| `id` | UUID primary key مع `gen_random_uuid()` | معرف صف الموقع |
| `user_id` | UUID مطلوب وFK إلى `public.users(id)` مع cascade | مالك الموقع |
| `name` | text، طول trim من 1 إلى 80 | في الإصدار الأول الاسم الثابت `Home` |
| `latitude` | double precision بين -90 و90 | خط العرض |
| `longitude` | double precision بين -180 و180 | خط الطول |

يوجد partial unique index باسم `user_locations_one_home_per_user` يضمن Home واحدة
لكل مستخدم. وجود قيد قاعدة البيانات يمنع التكرار حتى لو جاء طلبان من عميل معدل.

### 10.3 صلاحيات الجداول وسياسات RLS

كلا الجدولين عليهما RLS. يبدأ SQL بسحب الصلاحيات عن `anon` و`authenticated` ثم
يمنح:

- `authenticated`: قراءة `users` فقط.
- `authenticated`: قراءة `user_locations` فقط.
- لا يمنح العميل insert/update/delete مباشرًا على أي موقع.
- لا يمنح العميل insert/update/delete مباشرًا على profile.

سياسات القراءة تشترط `id = auth.uid()` أو `user_id = auth.uid()`. لا توجد قراءة
عامة للجدولين. إخفاء UI ليس حماية؛ RLS/grants هي الحد الخادمي.

**لماذا RPC لإنشاء الموقع؟** نحتاج إنشاء صفين معًا وبملكية ثابتة، بلا نافذة بين
طلب profile وطلب Home. دالة واحدة تعمل داخل transaction Postgres وتشتق المالك من
الجلسة.

### 10.4 `complete_my_profile`

دالة `SECURITY DEFINER` مع `search_path = ''`، وكل جدول محدد بـ`public.`. تفعل
بالترتيب:

1. تقرأ `auth.uid()` وترفض الجلسة الفارغة.
2. تتحقق من الاسم.
3. تتحقق من latitude/longitude.
4. لو يوجد image URL، تفرض طولًا لا يتجاوز 2048 وأن يكون رابط HTTPS ضمن bucket
   `avatars` ومسار UID الحالي.
5. تدخل profile باستخدام `ON CONFLICT (id) DO NOTHING`؛ إعادة المحاولة لا تستبدل
   الاسم أو الصورة الحالية بصمت.
6. تدخل Home باستخدام `ON CONFLICT ... WHERE name = 'Home' DO NOTHING`.
7. تقرأ الصفين الخاصين بالمستخدم وتعيد JSON فيه `user` و`home`.

ثم تسحب EXECUTE من `public` و`anon` و`authenticated` قبل منحها لـ`authenticated`
فقط. لأن الدالة تعمل بصلاحية مالكها، يمكنها الإدراج الذي لا يملكه العميل مباشرة؛
ويظل فحص `auth.uid()` داخلها حاسمًا.

### 10.5 bucket `avatars`

- عام للقراءة حسب قرار المنتج.
- حد حجم الملف 5,242,880 bytes.
- MIME allow-list: JPEG وPNG وWebP.
- كتابة وتعديل وحذف `storage.objects` مشروط بمجلد UID للمستخدم.
- عملية رفع الصورة تظل خارج transaction profile/Home.

### 10.6 حالة تطبيق Migration

طُبقت الـMigration على مشروع Supabase الجديد المختار في 2 ديسمبر 2026، وفُحصت
بنيتها على المشروع. لم نستخدم `psql`؛ عدم استخدامه لا يعني أن الـMigration لم
تُنفّذ. ملف SQL يرفض الاستمرار إذا وجد bucket باسم `avatars` موجودًا لكنه خاص،
بدل تحويله تلقائيًا إلى bucket عام. لا تعِد تطبيقها على المشروع نفسه.

---

## 11. الأخطاء والنتائج التي يراها التطبيق

### 11.1 القاعدة العامة

النتيجة منطقية بصيغة `Either<Failure, T>`: إما قيمة ناجحة typed، أو Failure. لا
نحوّل الفشل إلى قيمة نجاح فارغة، ولا نستخدم `Either.fold` في تدفقات الميزة.

### 11.2 أمثلة تمييز الحالات

| الحالة | تفسير التطبيق |
|---|---|
| Auth أعاد بيانات جلسة صحيحة | أكمل workflow |
| بريد signup موجود و`identities` فارغة أو duplicate error صريح | حوّل إلى Login برسالة؛ هذا الحكم خاص بـEmail + Password signup |
| بريد signup جديد لكن بلا session بسبب تأكيد البريد | اعرض شاشة challenge؛ هذا نجاح انتظار تأكيد وليس duplicate |
| Phone OTP request نجح | اعرض challenge بغرض `phoneAccess`؛ لم يثبت دخول بعد |
| Phone OTP signup أعاد duplicate صريحًا | أعد طلب OTP بـ`create_user: false` ثم أكمل نفس تحقق SMS |
| profile GET أعاد قائمة فارغة | ملف جديد/إكمال Profile |
| profile GET أعاد HTTP 401 | جلسة منتهية أو غير صالحة، لا ملف مفقود |
| profile GET أعاد 403 | صلاحية/RLS/configuration، أظهر فشلًا |
| Dio timeout | خطأ شبكة/نتيجة غير مؤكدة، لا تفترض commit أو rollback |
| استجابة JSON ناقصة/نوع غير صحيح | `InvalidResponseFailure` |
| OTP خطأ أو منتهٍ | `InvalidOtpFailure` وفق error mapper والسياق |
| Auth rate limit | `TooManyRequestsFailure` |
| secure storage فشل | Failure تخزين؛ لا تدّعِ حفظ الجلسة |
| المستخدم أغلق OAuth | إلغاء العملية، لا تسجل دخولًا |

### 11.3 `SupabaseFailureMapper`

يأخذ failure التي أنشأها DioHelper ويقرأ response status/body بحذر. يحول الشائع
في سياق العملية: 429 إلى rate-limit، refresh token المرفوض إلى refresh invalid،
رمز OTP الخاطئ إلى InvalidOtp، بريد غير مؤكد إلى EmailNotVerified، وبيانات اعتماد
البريد الخاطئة إلى InvalidCredential، وتكرار الهاتف إلى `PhoneAlreadyInUseFailure`
كي يقرر Account Access Repository إعادة OTP بوضع الدخول. Remote source يتعرف أيضًا
على استجابة البريد ذات `identities: []`. إذا لم تنطبق قاعدة، يعيد failure الأصلية
ليحتفظ بالتفاصيل والـstack trace.

لا نحتاج نظام Failure منفصلًا لـSupabase؛ نستخدم hierarchy الموجودة مثل
`InvalidResponseFailure` و`OperationNotAllowedFailure` و`CancelledRequestFailure`.

### 11.4 لماذا طلبات GET متسلسلة؟

قراءة profile تحدد هل نحتاج الاستعلام التالي لموقع Home؛ إذا لم يوجد profile لا
حاجة للاستعلام الثاني. لذلك جعلناها متسلسلة وتجنبنا طلبًا غير لازم، وفق قاعدة
المستودع للـGETs المستقلة فقط عند وجود استقلال فعلي.

### 11.5 إلغاء الطلبات ودورة الحياة

الـhandlers تحتفظ بـ`CancelToken` nullable خاص بكل operation. تمنع التكرار، تلغي
الطلب في dispose، ولا تحدث Cubit مغلقًا أو request أُلغي. Profile Setup يملك
handler خاصًا. لا تغلق الميزة dependency لا تملكه.

---

## 12. فهرس الملفات: كل ما أُضيف أو عُدّل ولماذا

### 12.1 البنية المضافة بحسب الميزة

البنية المتخصصة عند لقطة 1 ديسمبر احتوت 83 ملفًا: 42 في Account Access، و13 في Session Management،
و28 في User Profile. أُضيفت أيضًا ملفات دعم مشتركة وملفات تشغيل ومنصات وتوثيق.

تعديل 2 ديسمبر أضاف use cases تذكر البريد، فصار Account Access يحتوي 44 ملفًا.
الملحق الحرفي يعرض قائمة الملفات وبصماتها التاريخية قبل هذا التعديل.

#### A. `account_access` — 42 ملفًا

**مدخلات الميزة والتصدير**

- [`feature.dart`](../lib/user/features/authentication/account_access/feature.dart):
  مدخل عام للميزة وتصدير ما ينبغي أن يعرفه التطبيق المضيف.
- [`feature_dependency_injection.dart`](../lib/user/features/authentication/account_access/feature_dependency_injection.dart):
  يربط مصادر البيانات وrepositories/use cases/Cubit في GetIt.
- [`data/data.dart`](../lib/user/features/authentication/account_access/data/data.dart):
  barrel لصادرات Data العامة.
- [`domain/domain.dart`](../lib/user/features/authentication/account_access/domain/domain.dart):
  barrel للكيانات والعقود والـuse cases.
- [`presentation/presentation.dart`](../lib/user/features/authentication/account_access/presentation/presentation.dart):
  barrel لعناصر Presentation العامة.

**Data**

- [`data/data_source/remote/remote_data_source_abstraction.dart`](../lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart):
  عقد طلبات Auth REST.
- [`data/data_source/remote/remote_data_source_implementation.dart`](../lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_implementation.dart):
  `/signup`, `/otp`, `/token`, `/verify`, `/resend`, `/recover`, `/user` وروابط
  OAuth، مع JSON parsing وfailure mapping. فحص `identities: []` يميز البريد
  الموجود عن signup ينتظر التأكيد، من غير الاستنتاج من session الغائبة.
- [`data/data_source/local/local_data_source_abstraction.dart`](../lib/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart):
  عقد معاملة PKCE وقراءة/حفظ البريد المتذكر.
- [`data/data_source/local/local_data_source_implementation.dart`](../lib/user/features/authentication/account_access/data/data_source/local/local_data_source_implementation.dart):
  حفظ verifier وstate في SecureStorage، واكتشاف المعاملة الناقصة ومسحها؛ البريد
  فقط في CacheHelper العادي، مع حذف البريد إذا أوقف المستخدم Remember me.
- [`data/data_source/local/oauth_callback_data_source.dart`](../lib/user/features/authentication/account_access/data/data_source/local/oauth_callback_data_source.dart):
  يربط AppLinks برابط البدء وتدفق callbacks.
- [`data/models/oauth_transaction_model.dart`](../lib/user/features/authentication/account_access/data/models/oauth_transaction_model.dart):
  يحفظ verifier/state كبيانات معاملة Data.
- [`data/repository_implementation/account_access_repository_implementation.dart`](../lib/user/features/authentication/account_access/data/repository_implementation/account_access_repository_implementation.dart):
  يطبع المدخلات، ينشئ تحدي `phoneAccess`، يعيد طلب الهاتف بـ`create_user: false`
  بعد duplicate error فقط، يبني PKCE، ويطابق state.

**Domain**

- [`domain/entities/account_access_entities.dart`](../lib/user/features/authentication/account_access/domain/entities/account_access_entities.dart):
  `phoneAccess` الموحد، بقية أغراض التحقق، مزود OAuth، تحدي الرمز، نتيجة المصادقة،
  callback والنتائج المحايدة عن JSON.
- [`domain/entities/relied_supabase_session_entity.dart`](../lib/user/features/authentication/account_access/domain/entities/relied_supabase_session_entity.dart):
  thin re-export لكيان الجلسة الذي تملكه ميزة الجلسات.
- [`domain/entities/relied_user_profile_entities.dart`](../lib/user/features/authentication/account_access/domain/entities/relied_user_profile_entities.dart):
  thin re-export لكيانات profile التي تملكها capability الملف.
- [`domain/repository_abstraction/account_access_repository_abstraction.dart`](../lib/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart):
  عقد عمليات البريد والهاتف وOAuth والاستعادة.
- [`domain/repository_abstraction/oauth_callback_stream_abstraction.dart`](../lib/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart):
  عقد استقبال callback من المنصة من دون جعل Cubit يعتمد على AppLinks مباشرة.
- [`domain/repository_abstraction/relied_supabase_session_repository.dart`](../lib/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart):
  إعادة تصدير عقد الجلسة المملوك للميزة canonical.
- [`domain/repository_abstraction/relied_user_profile_repository.dart`](../lib/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart):
  إعادة تصدير عقد profile المملوك للـCore capability.
- [`domain/repository_abstraction/relied_repositories.dart`](../lib/user/features/authentication/account_access/domain/repository_abstraction/relied_repositories.dart):
  يجمع ملفات العقود المعاد تصديرها لتسهيل استعمالها.
- [`domain/use_cases/sign_up_with_email_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart):
  يتحقق من مدخلات البريد ويبدأ signup ويرجع challenge.
- [`domain/use_cases/request_phone_otp_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart):
  يبدأ تسجيل الهاتف أو الدخول حسب createUser.
- [`domain/use_cases/sign_in_with_email_password_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart):
  يصادق بالبريد، يقرأ profile، ثم يحفظ الجلسة؛ يعوض بإبطال مؤقت لو فشلت القراءة.
- [`domain/use_cases/verify_account_code_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart):
  يتحقق من الرمز، ثم يقرأ profile، ثم يحفظ الجلسة.
- [`domain/use_cases/resend_verification_code_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart):
  يعيد الإرسال بناء على purpose.
- [`domain/use_cases/restore_account_access_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart):
  يطلب session صالحة، ثم يقرأ profile/Home لتحديد حالة الاستعادة.
- [`domain/use_cases/sign_out_account_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart):
  ينسق خروج الجلسة عبر المالك.
- [`domain/use_cases/start_oauth_sign_in_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart):
  يبدأ معاملة OAuth ويرجع authorization URL.
- [`domain/use_cases/complete_oauth_sign_in_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart):
  يبادل callback، يقرأ profile، ثم يحفظ الجلسة.
- [`domain/use_cases/cancel_oauth_sign_in_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart):
  يمسح transaction عند إلغاء المستخدم.
- [`domain/use_cases/request_password_recovery_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart):
  يبدأ recovery ويعيد challenge من دون كشف وجود البريد.
- [`domain/use_cases/complete_password_recovery_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart):
  يتحقق من الرمز والمزوّد، يغير كلمة المرور عند السماح، يقرأ profile ثم يحفظ
  الجلسة.
- [`domain/use_cases/load_remembered_email_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/load_remembered_email_use_case.dart)
  و[`save_remembered_email_use_case.dart`](../lib/user/features/authentication/account_access/domain/use_cases/save_remembered_email_use_case.dart):
  يقرآن أو يحفظان البريد فقط؛ لا يحفظان كلمة المرور ولا يغيران سياسة حفظ الجلسة.

**Presentation**

- [`presentation/controller/account_access_cubit.dart`](../lib/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart):
  ينسق handlers وعمليات تذكر البريد ويملك حالات الدخول والـOAuth callback، ولا
  ينفذ HTTP.
- [`presentation/controller/account_access_states.dart`](../lib/user/features/authentication/account_access/presentation/controller/account_access_states.dart):
  كلاس `AccountAccessState` واحد فيه `AccountAccessStatus` ورسالة/بيانات المسار
  وأعلام الواجهة مثل `isCreatingAccount` و`isPhoneMode` و`isEmailAlreadyExists`؛
  لا توجد subclasses منفصلة لحالات التدفق.
- [`presentation/controller/handlers/authentication_flow_handler.dart`](../lib/user/features/authentication/account_access/presentation/controller/handlers/authentication_flow_handler.dart):
  تسجيل البريد والهاتف والدخول والتحقق وإعادة الإرسال مع cancel token ومنع
  التكرار؛ duplicate email يطلب من Cubit تحديث نفس كائن الحالة إلى Login.
- [`presentation/controller/handlers/session_access_handler.dart`](../lib/user/features/authentication/account_access/presentation/controller/handlers/session_access_handler.dart):
  استعادة الجلسة وتسجيل الخروج.
- [`presentation/controller/handlers/oauth_access_handler.dart`](../lib/user/features/authentication/account_access/presentation/controller/handlers/oauth_access_handler.dart):
  فتح المتصفح وانتظار callback وإلغاؤه.
- [`presentation/controller/handlers/password_recovery_handler.dart`](../lib/user/features/authentication/account_access/presentation/controller/handlers/password_recovery_handler.dart):
  بدء recovery وإنهاؤه وإظهار نتيجة typed.
- [`presentation/screen/auth_gate_screen.dart`](../lib/user/features/authentication/account_access/presentation/screen/auth_gate_screen.dart):
  بوابة الاستعادة أثناء معرفة حالة الجلسة.
- [`presentation/screen/account_access_screen.dart`](../lib/user/features/authentication/account_access/presentation/screen/account_access_screen.dart):
  Login/Create account، حفظ البريد فقط، استمرار الهاتف كبديل OTP، واختيارات
  Apple/Google ورسائل الحدود/التحذير.
- [`presentation/screen/verification_screen.dart`](../lib/user/features/authentication/account_access/presentation/screen/verification_screen.dart):
  إدخال OTP وتغيير كلمة مرور recovery والـcooldown.
- [`presentation/screen/supabase_home_screen.dart`](../lib/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart):
  وجهة مؤقتة بعد اكتمال Profile تعرض البيانات الأساسية والخروج.

#### B. `supabase_session_management` — 13 ملفًا

- [`feature.dart`](../lib/user/features/authentication/supabase_session_management/feature.dart):
  المدخل العام لميزة الجلسة.
- [`feature_dependency_injection.dart`](../lib/user/features/authentication/supabase_session_management/feature_dependency_injection.dart):
  تسجيل Local/Remote source وSession Repository.
- [`data/data.dart`](../lib/user/features/authentication/supabase_session_management/data/data.dart):
  exports لطبقة Data.
- [`data/data_source/local/local_data_source_abstraction.dart`](../lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart):
  عقد قراءة/كتابة/مسح refresh token.
- [`data/data_source/local/local_data_source_implementation.dart`](../lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_implementation.dart):
  ينفذ العقد عبر SecureStorageHelper.
- [`data/data_source/remote/remote_data_source_abstraction.dart`](../lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart):
  عقد refresh وrevoke.
- [`data/data_source/remote/remote_data_source_implementation.dart`](../lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_implementation.dart):
  Auth REST لتجديد الجلسة وإبطال الجلسة.
- [`data/models/supabase_session_model.dart`](../lib/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart):
  يتحقق من JSON ويحوّله إلى Entity؛ يقرأ providers من app_metadata.
- [`data/repository_implementation/supabase_session_repository_implementation.dart`](../lib/user/features/authentication/supabase_session_management/data/repository_implementation/supabase_session_repository_implementation.dart):
  يملك currentSession وrefresh serialization والحفظ والتنظيف والخروج.
- [`domain/domain.dart`](../lib/user/features/authentication/supabase_session_management/domain/domain.dart):
  exports للعقد والكيانات.
- [`domain/entities/supabase_session_entity.dart`](../lib/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart):
  قيمة الجلسة ومزوّدوها ووقت انتهائها.
- [`domain/entities/supabase_logout_result_entity.dart`](../lib/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart):
  يوضح هل تأكد revoke البعيد.
- [`domain/repository_abstraction/supabase_session_repository_abstraction.dart`](../lib/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart):
  العقد العام لحفظ/استعادة/تجديد/إبطال/خروج الجلسة.

#### C. `core/features/user_profile` — 28 ملفًا

**مدخلات وتصدير**

- [`feature.dart`](../lib/user/core/features/user_profile/feature.dart):
  API العامة لـUser Profile.
- [`feature_dependency_injection.dart`](../lib/user/core/features/user_profile/feature_dependency_injection.dart):
  يربط repository وuse cases وProfileSetupCubit.
- [`data/data.dart`](../lib/user/core/features/user_profile/data/data.dart):
  exports للـData.
- [`domain/domain.dart`](../lib/user/core/features/user_profile/domain/domain.dart):
  exports للـDomain.
- [`presentation/presentation.dart`](../lib/user/core/features/user_profile/presentation/presentation.dart):
  exports للـPresentation.

**Domain**

- [`domain/entities/user_profile_entity.dart`](../lib/user/core/features/user_profile/domain/entities/user_profile_entity.dart):
  profile محايد عن JSON.
- [`domain/entities/user_location_entity.dart`](../lib/user/core/features/user_profile/domain/entities/user_location_entity.dart):
  موقع المستخدم والإحداثيات.
- [`domain/entities/user_profile_lookup_entity.dart`](../lib/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart):
  يجمع نتيجة profile وHome ويميز الملف المكتمل.
- [`domain/entities/profile_setup_input_entity.dart`](../lib/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart):
  مدخل الاسم والإحداثيات ومسار الصورة/MIME.
- [`domain/entities/completed_user_profile_entity.dart`](../lib/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart):
  نتيجة كاملة للملف وHome بعد النجاح.
- [`domain/repository_abstraction/user_profile_repository_abstraction.dart`](../lib/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart):
  عقد قراءة وإكمال الملف.
- [`domain/repository_abstraction/relied_supabase_session_repository.dart`](../lib/user/core/features/user_profile/domain/repository_abstraction/relied_supabase_session_repository.dart):
  إعادة تصدير عقد الجلسة التي يستعملها Use Case الإكمال.
- [`domain/use_cases/get_my_profile_use_case.dart`](../lib/user/core/features/user_profile/domain/use_cases/get_my_profile_use_case.dart):
  قراءة البيانات للمستهلكين عبر العقد.
- [`domain/use_cases/complete_my_profile_use_case.dart`](../lib/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart):
  يتحقق من المدخلات، يحصل على session صالحة، ثم يطلب الإكمال من repository.

**Data**

- [`data/data_source/local/local_data_source_abstraction.dart`](../lib/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart):
  عقد قراءة الصورة محليًا.
- [`data/data_source/local/local_data_source_implementation.dart`](../lib/user/core/features/user_profile/data/data_source/local/local_data_source_implementation.dart):
  يقرأ bytes ويتحقق من الحجم وMIME/امتداد الملف.
- [`data/data_source/remote/remote_data_source_abstraction.dart`](../lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart):
  عقد قراءة profile/Home ورفع/حذف صورة وRPC إكمال.
- [`data/data_source/remote/remote_data_source_implementation.dart`](../lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart):
  ينفذ PostgREST وStorage calls ويحلل الاستجابات.
- [`data/models/user_profile_model.dart`](../lib/user/core/features/user_profile/data/models/user_profile_model.dart):
  DTO ومحول إلى UserProfileEntity.
- [`data/models/user_location_model.dart`](../lib/user/core/features/user_profile/data/models/user_location_model.dart):
  DTO ومحول موقع.
- [`data/models/completed_user_profile_model.dart`](../lib/user/core/features/user_profile/data/models/completed_user_profile_model.dart):
  يحلل JSON المتداخل الذي تعيده RPC.
- [`data/models/profile_image_data_model.dart`](../lib/user/core/features/user_profile/data/models/profile_image_data_model.dart):
  bytes وMIME وامتداد صورة محلية.
- [`data/models/uploaded_avatar_model.dart`](../lib/user/core/features/user_profile/data/models/uploaded_avatar_model.dart):
  مسار object والرابط العام بعد الرفع.
- [`data/repository_implementation/user_profile_repository_implementation.dart`](../lib/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart):
  ينسق الرفع ثم RPC ثم التعويض ويحافظ على الفشل الأصلي.

**Presentation**

- [`presentation/controller/profile_setup_cubit.dart`](../lib/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart):
  ينسق handler ويعرض الحالات.
- [`presentation/controller/profile_setup_states.dart`](../lib/user/core/features/user_profile/presentation/controller/profile_setup_states.dart):
  Initial/Working/Failure/Completed.
- [`presentation/controller/handlers/profile_setup_handler.dart`](../lib/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart):
  يمنع الإرسال المكرر ويملك CancelToken وينفذ use case.
- [`presentation/screen/profile_setup_screen.dart`](../lib/user/core/features/user_profile/presentation/screen/profile_setup_screen.dart):
  نموذج الاسم والخريطة والصورة والتنقل عند نجاح الإكمال.

### 12.2 ملفات Core/App الموجودة التي تغيرت لدعم المسار

- [`lib/user/core/failures/supabase_failure_mapper.dart`](../lib/user/core/failures/supabase_failure_mapper.dart):
  يترجم الأخطاء المعروفة حسب Auth operation، ومنها duplicate phone، ويترك غير
  المعروف دون إخفاء.
- [`lib/user/core/failures/bad_response/auth_failures/auth_failures.dart`](../lib/user/core/failures/bad_response/auth_failures/auth_failures.dart)
  و[`failure_catalog.dart`](../lib/user/core/failures/failure_catalog.dart):
  يضيفان `PhoneAlreadyInUseFailure` كي يرجع Account Access Repository بطلب OTP
  الدخول للحساب الموجود.
- [`lib/user/core/services/local/cache_helper.dart`](../lib/user/core/services/local/cache_helper.dart):
  لم يعد يعرّف `isLoggedIn` أو `wasRememberMe` غير المستخدمين؛ Auth الحالي يملك
  الجلسة، وRemember me يخزن البريد فقط.
- [`lib/user/core/services/remote/supabase_rest_configuration.dart`](../lib/user/core/services/remote/supabase_rest_configuration.dart):
  يقرأ `SUPABASE_URL` و`SUPABASE_PUBLISHABLE_KEY` من build environment ويبني
  endpoints وcallback.
- [`lib/user/core/router/supabase_routes.dart`](../lib/user/core/router/supabase_routes.dart):
  routes للبوابة والتحقق والملف والوجهة المؤقتة والخريطة.
- [`lib/user/core/services/remote/dio_helper.dart`](../lib/user/core/services/remote/dio_helper.dart):
  إضافة `NoAccessToken` و`SpecialAccessToken` لدعم مصادقة الطلب المحددة من دون
  تغيير Firebase token path.
- [`lib/user/core/utils/bloc_observer.dart`](../lib/user/core/utils/bloc_observer.dart):
  تغيير logging من state values إلى state type names لحماية البيانات.
- [`lib/user/injection_container.dart`](../lib/user/injection_container.dart):
  `initSupabaseAuth` وترتيب تسجيل Supabase dependencies المطلوبة.
- [`lib/user/main_user.dart`](../lib/user/main_user.dart):
  يبدأ التطبيق الجديد ويحقن AuthCubit والثيم.
- [`lib/user/muzboot_app.dart`](../lib/user/muzboot_app.dart):
  يبني Supabase router والثيم بدل مسار AppCubit/Firebase في entrypoint المستخدم.

### 12.3 ملفات منصة وتبعيات ووثائق تغيرت

- [`pubspec.yaml`](../pubspec.yaml) و[`pubspec.lock`](../pubspec.lock):
  إضافة `app_links` لاستقبال deep link، و`crypto` لـSHA-256، و`url_launcher` لفتح
  متصفح النظام.
- [`android/app/src/main/AndroidManifest.xml`](../android/app/src/main/AndroidManifest.xml):
  تسجيل callback scheme للتطبيق.
- [`ios/Runner/Info.plist`](../ios/Runner/Info.plist): تسجيل callback scheme على iOS.
- `linux/flutter/generated_plugin_registrant.cc` و
  `linux/flutter/generated_plugins.cmake`: ملفات Flutter مولدة للتبعيات.
- `macos/Flutter/GeneratedPluginRegistrant.swift`: تسجيل plugins مولد لـmacOS.
- `windows/flutter/generated_plugin_registrant.cc` و
  `windows/flutter/generated_plugins.cmake`: تسجيل plugins مولد لـWindows.
- [`.gitignore`](../.gitignore): تجاهل ملف ephemeral مولد غير مخصص للمصدر.
- [`README.md`](../README.md): تعليمات نقطة التشغيل ومفاتيح Supabase وحدود المرحلة.
- [`AUTH_PROFILE_ARCHITECTURE_DRAFT.md`](AUTH_PROFILE_ARCHITECTURE_DRAFT.md):
  سجل القرارات والتصميم الذي استقر عليه التنفيذ.
- [`AUTH_PROFILE_IMPLEMENTATION.md`](AUTH_PROFILE_IMPLEMENTATION.md):
  إعداد بيئة المشروع ومزودي الرسائل وOAuth.
- [`migrations/20261201000000_auth_profile.sql`](migrations/20261201000000_auth_profile.sql):
  schema وRLS وRPC وbucket.

ملفات platform الخاصة بـLinux/macOS/Windows ظهرت من plugin registration. مسار
التوثيق الرئيسي للمصادقة يستهدف user flavor على Android/iOS؛ يجب التحقق من plugins
والـdeep links على أي منصة أخرى قبل إعلانها مدعومة.

---

## 13. ما الذي راجعناه وصححناه أثناء الطريق؟

### 13.1 تسريب محتمل في BlocObserver

كان نمط المراقبة القديم يطبع الحالة كاملة. الحالة قد تحمل البريد/الهاتف/الإحداثيات.
أصبح يسجل اسم class الحالي والقادم فقط، مع lifecycle ids من دون قيم بيانات
المستخدم.

### 13.2 شرط خاطئ في نموذج استعادة كلمة المرور

كان نموذج واحد يشترط تعبئة كلمة المرور حتى يستطيع المستخدم طلب رسالة recovery.
أُصلح التحقق بحيث يطبق على email عند طلب الرسالة، وعلى الرمز وكلمة المرور في شاشة
الإكمال فقط.

### 13.3 فترة إعادة إرسال OTP

الـUI بدأ بـ30 ثانية، ووثيقة الإعداد كانت تشير إلى حد 60 ثانية الموصى به. أصبح
cooldown المحلي 60 ثانية. السيرفر يظل صاحب الحد النهائي إذا تغيّرت إعداداته.

### 13.4 الكود لا يجب أن يحفظ جلسة مع فشل profile

كما شرحنا في 2.10، تغير ترتيب 4 workflows (email password، OTP، OAuth، recovery)
بحيث نقرأ profile قبل حفظ refresh token. عند failure نحاول revoke للجلسة المؤقتة.

### 13.5 OAuth-only لا يتحول إلى Email + Password

استعادة كلمة المرور قد تعيد جلسة recovery. قبل PUT password أُضيف فحص
`app_metadata.providers`. إذا لم يكن `email` مسموحًا للحساب، يرفض التحديث ويحاول
revoke ولا يخزن الجلسة. هذا يحترم إلغاء الهوية الثانوية.

### 13.6 صلاحيات locations أضيق من التصور الأول

تم حذف grants/policies insert/update/delete المباشرة؛ يظل إنشاء Home داخل RPC فقط.
عدّلنا هذا أثناء تجهيز الوثيقة لكي يطابق المواصفة: موقع Home واحد في المرحلة
الحالية.

### 13.7 README كانت تصف مدخل Firebase القديم

عُدلت التعليمات الجذرية لتشغيل user flavor مع تعريفات Supabase، مع توضيح أن بيانات
Firebase لا تُنقل وأن ميزات التسوق القديمة غير موصولة.

---

## 14. إعداد وتشغيل مشروع Supabase الخارجي

Migration وإعدادات Auth الأساسية والدوال والـHooks وروابط الرجوع جرى تطبيقها على
المشروع في 2 ديسمبر 2026. يشرح هذا القسم الحالة الحالية وما بقي.

### 14.1 تشغيل التطبيق

استخدم project URL وpublishable key من المشروع وقت التشغيل:

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

استخدم publishable/anon client key فقط. لا تضع `service_role` أو Supabase secret
في Flutter أو `--dart-define` أو ملف إعدادات يُشحن للهاتف. المفتاح العام لا يلغي
RLS.

### 14.2 Migration

Migration الخاصة بـAuth/Profile طُبقت على المشروع المختار في 2 ديسمبر 2026
وتحققت بنيتها. لا تعِد تطبيقها على المشروع نفسه. إنشاء bucket `avatars` العام
وسياساته جزء من Migration.

### 14.3 Email

Email provider وتأكيد البريد مفعّلان. الحد الأدنى لكلمة المرور 8، وتغيير البريد
الآمن وتغيير كلمة المرور الآمن مفعّلان. Magic Link/Email OTP معطّل؛ تسجيل البريد
يستخدم كلمة المرور ورمز تأكيد البريد فقط.
اشتراط كلمة المرور الحالية عند تحديثها معطّل. هذا لا يعطّل خيار تغيير كلمة المرور
الآمن، فهما إعدادان منفصلان.

Send Email Hook مربوط بدالة `send-email` ويستخدم EmailJS. إعدادات مزود EmailJS
موجودة في Edge Function Secrets. لم تُرسل رسالة حقيقية؛ يجب قبل اعتماد الإرسال
التأكد من أن قالب EmailJS يقبل `to_email` و`otp` و`email_action_type`.

### 14.4 SMS

Phone provider وتأكيد الهاتف مفعّلان. رمز الهاتف 6 أرقام وصلاحيته 60 ثانية.
Send SMS Hook مربوط بدالة `send-sms` ويستخدم YCloud، ومفاتيحه محفوظة في Edge
Function Secrets.
إعدادات SMS الخاصة بـTwilio معطّلة تلقائيًا بينما الـHook مفعّل؛ لا يرسل هذا
التدفق عبر Twilio.

لم نرسل SMS حقيقيًا. لم يُثبت بعد أن YCloud يقبل قيمة `YCLOUD_FROM_NUMBER` التي
تمررها الدالة إلى حقل `senderId` في منطقة الإرسال الخاصة بالحساب. CAPTCHA غير
مفعّل لأن التطبيق لا يرسل challenge token.

### 14.5 Google وApple وروابط الرجوع

Google وApple ما زالا معطلين لأن بيانات اعتماد المزودين غير جاهزة. عندما تتوفر،
أضف إعدادات التطبيق إلى Supabase ولوحة المزود؛ Google يحتاج Supabase Auth callback
في إعداد OAuth، وApple يحتاج Services ID/domain/callback/signing credentials.
لا تضع أي signing secret في Flutter.

Site URL مضبوط على `com.example.shopping.auth://callback`، والـredirect allow-list
يحتوي `com.example.shopping.auth://callback?state=*`. scheme مسجلة على Android وiOS.
لم يُختبر OAuth بحساب حقيقي أو على جهاز فعلي.

### 14.6 روابط رسمية

- [Supabase Auth REST API](https://github.com/supabase/auth/blob/master/openapi.yaml)
- [Supabase SignUp: الجلسة تنتظر تأكيد البريد عند تفعيل Confirm Email](https://supabase.com/docs/reference/javascript/v1/auth-signup)
- [Supabase SignUpAsync: الهويات الفارغة أو خطأ UserAlreadyRegistered للحساب الموجود](https://supabase.com/docs/reference/csharp/auth-signupasync)
- [مصدر Supabase Auth OTP للهاتف: تعامل مسار OTP مع الهاتف المسجل](https://github.com/supabase/auth/blob/master/internal/api/otp.go)
- [Phone login](https://supabase.com/docs/guides/auth/phone-login)
- [OAuth Google](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [OAuth Apple](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [Redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls)
- [PKCE](https://supabase.com/docs/guides/auth/sessions/pkce-flow)
- [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Storage security](https://supabase.com/docs/guides/storage/security/access-control)

---

## 15. التحقق: ما الدليل الذي لدينا؟

### تم تشغيله

- مراجعة 2 ديسمبر شغلت `dart format` على ملفات Auth التي تغيرت.
- شُغل `dart analyze lib/user/features/authentication/account_access lib/user/core/failures`
  بعد تعديل Login/Create account: **No issues found**.
- `flutter analyze` على ملفات Supabase Auth/Profile والـrouter والـbootstrap في
  تسليم 1 ديسمبر: **No issues found**.
- `git diff --check`: لا أخطاء whitespace. Git أصدر تحذيرات line endings من LF إلى
  CRLF لبعض ملفات المنصة، وليست أخطاء whitespace.
- فحص الملفات الجديدة بحثًا عن trailing whitespace: لم يجدها.
- بحث موجه أكد عدم وجود `supabase_flutter` أو `SupabaseClient` أو
  `linkIdentity`/`unlinkIdentity` في مسارات Auth/Profile الجديدة.
- تحقق XML لإعداد Android/iOS تم خلال المراجعة السابقة.

### لم يتم تشغيله

- اختبارات unit/widget/integration: لم تُضف ولم تُشغل وفق اتفاق المستودع.
- `psql` لم يُستخدم؛ Migration طُبقت على مشروع Supabase في 2 ديسمبر 2026 وفُحصت بنيويًا.
- اتصالات Auth/PostgREST/Storage حقيقية: لم تتم.
- رسائل email/SMS أو رموز حقيقية: لم تُرسل.
- Google/Apple OAuth وdeep link على الهاتف: لم يُختبرا يدويًا.
- اختبار physical device أو network interruption: لم ينفذ.

### تفسير الثقة

نجاح analyzer يثبت أن Dart code اجتاز static analysis في النطاق المحدد؛ ومراجعة
Dashboard أثبتت حفظ إعدادات Auth والـHooks والروابط المرئية. لا يثبت أي منهما وصول
رسالة فعلية، ولا صحة قبول YCloud لقيمة senderId، ولا نجاح تدفقات REST كاملة.

---

## 16. ما الذي لا يزال مؤجلًا، ولماذا؟

| المؤجل | السبب | شرط فتحه |
|---|---|---|
| استعادة حساب الهاتف المفقود | لم نختر وسيلة موثوقة ولا نريد إنشاء هوية ثانوية الآن | قرار منتج جديد وتصميم threat model |
| استعادة OAuth-only | تتطلب مزودًا أو دعمًا موثوقًا؛ password recovery لا يجوز أن تضيف هوية | تصميم مستقل وموافقة |
| مزايا التسوق القديمة | تعتمد على Firebase وتحتاج عقود Supabase منفصلة | ميزة واحدة في كل مرة، لا تمرير JWT بين المزودين |
| أسماء وصور المستخدمين في المحادثات | لا توجد سياسة مشاركة عامة للـprofile | علاقة عضوية conversation + RPC ضيقة |
| تعديل profile بعد الإنشاء | النسخة الأولى تسجل الإنشاء فقط | endpoints/Use Cases وصلاحيات owner محددة |
| مواقع إضافية | المطلوب الآن Home فقط | توسيع feature والصلاحيات بعد مراجعة |
| حذف الحساب الكامل | حذف Auth مع Storage/profile يحتاج سيرفر موثوق وتعويض | endpoint server-side؛ لا service key على العميل |
| اختبار Email/SMS حي | الـHooks مفعّلان لكن لم يُثبت التسليم أو قبول senderId/قالب EmailJS | اختبار مصرح على بريد ورقم يحددهما المستخدم |
| CAPTCHA | لا challenge UI ولا token في REST requests | تنفيذ challenge وتمرير token ثم تفعيل Auth setting |

---

## 17. قاموس المصطلحات

| المصطلح | المقصود هنا |
|---|---|
| Auth user | الهوية لدى Supabase Auth؛ لها UUID وتصدر الجلسة |
| Profile | صف التطبيق في `public.users`؛ ليس هو Auth account نفسه |
| Home location | صف مستقل في `public.user_locations` يحوي الإحداثيات |
| OTP | رمز قصير يصدر/يتحقق منه Supabase Auth، لا التطبيق |
| Access token | صلاحية مؤقتة ترسل مع طلب المستخدم المصدق |
| Refresh token | سر أطول عمرًا يجدد الجلسة؛ يخزن في Secure Storage |
| RLS | سياسة Postgres تحدد الصفوف التي يقرأها/يعدلها دور المستخدم |
| RPC | دالة Postgres تعرض عملية قاعدة بيانات واحدة عبر REST |
| PKCE | حماية OAuth بverifier سري وchallenge عام |
| `state` | nonce يقارن عند callback لحماية معاملة OAuth |
| DTO/Model | شكل REST وJSON في Data layer |
| Entity | مفهوم Domain لا يعتمد على JSON/endpoint |
| compensation | محاولة تنظيف مورد أنشأته خطوة سابقة بعد فشل لاحق |
| best-effort | محاولة قد تفشل؛ لا تساوي ضمانًا خادميًا |
| publishable key | مفتاح مشروع مخصص للعميل؛ لا يتجاوز RLS |
| service/secret key | مفتاح صلاحيات عالية لا يوضع في تطبيق الهاتف |

---

## 18. أسرع طريقة لتتبع عملية بعينها في الكود

### مثال: تسجيل هاتف جديد

ابدأ من `account_access_screen.dart`، ثم:

1. `AccountAccessCubit.requestPhoneOtp`.
2. `AuthenticationFlowHandler.requestPhoneOtp`.
3. `RequestPhoneOtpUseCase.call`.
4. `AccountAccessRepositoryImplementation.requestPhoneOtp`.
5. `RemoteDataSourceImplementation.requestPhoneOtp`.
6. `DioHelper.post`.
7. بعد إدخال الرمز: `verification_screen.dart` → handler →
   `VerifyAccountCodeUseCase`.
8. use case يقرأ profile ثم يطلب `persistSession`.
9. profile غير الموجود يقود إلى `ProfileSetupScreen`.
10. الإكمال: `CompleteMyProfileUseCase` → profile repository → قراءة صورة محلية
    عند وجودها → Storage upload اختياري → RPC `complete_my_profile` → typed
    `ProfileSetupCompleted` → Auth state واحد بقيمة
    `status == AccountAccessStatus.ready` وبيانات الحساب داخل `profile`.

### مثال: الاستعادة عند تشغيل التطبيق

1. `main_user.dart` → `initSupabaseAuth()`.
2. `MuzbootApp.initState` → `restoreAccount()`.
3. `SessionAccessHandler` → `RestoreAccountAccessUseCase`.
4. session repository يقرأ SecureStorage ويجدد refresh عند اللزوم.
5. profile repository يقرأ المستخدم ثم Home، بالتسلسل.
6. Cubit يحول النتيجة إلى ProfileRequired أو Ready؛ router يتبع الحالة.

---

## 19. الخلاصة التي ينبغي أن تظل في ذهنك

النسخة التي جهزناها ليست نقلًا لتطبيق Firebase كله. هي مدخل مستخدم جديد مبني حول
Supabase Auth/Profile: Supabase يثبت الهوية، طبقة الجلسة تحمي refresh token، قاعدة
البيانات تخزن الاسم وموقع Home تحت RLS، وStorage يحفظ صورة عامة اختيارية. حدود
التطبيق واضحة بين Auth وSession وProfile. كل طلب REST يصرح بالمفتاح العام وBearer
المستخدم عند الحاجة.

الاختيارات التي قد تسبب فقد وصول للحساب مقصودة ومعلنة: الهاتف يعتمد على الشريحة،
وGoogle/Apple يعتمدان على حساب المزود، ولا توجد secondary identity أو recovery
للحالات دي الآن. استعادة كلمة مرور البريد تقتصر على هويات البريد الموجودة أصلًا.

الخطوة التالية قبل اعتماد الدخول الحي هي اختبار إرسال واحد مضبوط إلى بريد ورقم
اختبار يحددهما المستخدم، بعد التأكد من إعداد قالب EmailJS وقبول YCloud لقيمة
senderId. Google وApple يحتاجان بيانات المزودين وإعداد callback لديهما، ثم اختبارًا
على جهاز فعلي. لم يحدث إرسال أو دخول حي حتى الآن. بعد ذلك يُعاد بناء بقية الميزات
واحدة واحدة بعقود Supabase مستقلة.
