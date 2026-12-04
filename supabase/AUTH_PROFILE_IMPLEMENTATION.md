# دليل الإعداد السريع لـSupabase Auth/Profile

> الشرح الكامل للقرارات والتدفق وكل الملفات موجود في
> [`AUTH_PROFILE_COMPLETE_GUIDE_AR.md`](AUTH_PROFILE_COMPLETE_GUIDE_AR.md).
> محتوى ملفات التنفيذ الجديدة حرفيًا موجود في
> [`AUTH_PROFILE_SOURCE_APPENDIX_AR.md`](AUTH_PROFILE_SOURCE_APPENDIX_AR.md).
> هذا الملف يلخص ما يحتاجه المطور لتوصيل التطبيق بمشروع Supabase بعد مراجعة الدليل.

## الحالة والنطاق

- تطبيق المستخدم يبدأ مسار Supabase Auth/Profile عبر REST باستخدام Dio. لا توجد
  حزمة Supabase Flutter SDK في هذا التدفق.
- Migration الخاصة بـAuth/Profile طُبقت على مشروع Supabase الجديد في 2 ديسمبر 2026.
- أضاف المستخدم أسرار EmailJS وYCloud إلى Supabase Edge Function Secrets. قيم هذه
  الأسرار لم تُعرض ولم تُنسخ إلى المستودع.
- Send Email Hook وSend SMS Hook مفعّلان ومربوطان بدالتيهما؛ السرّان محفوظان في
  إعداد الـHook وفي Edge Function Secret المطابق. أظهرت طبقة الوصول للوحة قيم
  سرّي التوقيع كنص رغم إخفائهما بصريًا؛ لم تُنسخ القيم إلى المصدر أو التوثيق.
  طلب المستخدم إبقاء الأسرار الحالية وعدم تدويرها أو إنشاء غيرها الآن، وينوي
  استبدالها بنفسه بعد تشغيل النظام. عند التدوير يجب تحديث كل قيمة في الجهتين
  المطابقتين معًا.
- Auth يسمح بالتسجيل، وEmail/Phone providers وتأكيد البريد والهاتف مفعّلة. الحد
  الأدنى لكلمة المرور 8، وتغيير البريد وكلمة المرور الآمنان مفعّلان، وMagic
  Link/Email OTP معطّل. اشتراط كلمة المرور الحالية عند تغييرها معطّل. Google
  وApple والربط اليدوي والدخول المجهول معطلة.
- Site URL مضبوط على `com.example.shopping.auth://callback`، والـredirect
  allow-list يحتوي `com.example.shopping.auth://callback?state=*`.
- بيانات Google وApple غير جاهزة بعد؛ لا تفعّل المزودين قبل تجهيز بياناتهما.
- محاولة التسجيل الحية الأولى على Android انتهت برسالة `internal server error` قبل إرسال البريد. كان طول OTP في Supabase هو 8 أرقام بينما دالة `send-email` كانت تقبل 6 فقط؛ عُدّل التحقق لقبول 4–10 أرقام ونُشرت الدالة على مشروع Production. لم يصل بريد أو OTP ولم تكتمل تجربة تسجيل الدخول؛ إعادة الاختبار بعد التصحيح ما زالت مطلوبة.
- لم تُنقل حسابات Firebase أو بياناته، وميزات Firebase القديمة غير متاحة من مسار
  الدخول الجديد إلى أن يعاد بناؤها.
- الملف المطلوب: اسم وHome coordinates؛ الصورة اختيارية ورابطها عام.
- الهاتف يستخدم OTP في التسجيل وكل دخول. لا توجد استعادة عند فقد الرقم حاليًا؛
  الرقم المعاد تخصيصه قد يستقبل رموز الحساب القديم، والتطبيق ينبه المستخدم.
- لا توجد إدارة هوية ثانوية أو ربط يدوي. تظل سياسة Supabase للربط التلقائي بين
  OAuth والهويات ذات البريد الموثق قائمة.
- ملحق المصدر الحرفي لقطة تاريخية من 1 ديسمبر؛ السلوك الأحدث في دليل Auth/Profile
  الكامل والملفات الحالية تحت `lib/`.

## سلوك شاشة Login وCreate account

- وضع Login يطلب البريد وكلمة المرور، ويعرض Forgot password وRemember me.
  Remember me يخزن البريد فقط على الجهاز؛ كلمة المرور والجلسة لا يتحكم بهما.
  مفاتيح Remember Me القديمة التي كانت تمثل اختيار حفظ الجلسة أزيلت من
  `CacheHelper` لأنها غير مستخدمة في المسار الحالي.
- وضع Create account يطلب البريد وكلمة المرور وتأكيد كلمة المرور.
- تكرار البريد المؤكد الذي يصنفه Supabase كحساب موجود يحول المستخدم إلى Login مع
  الاحتفاظ بالبريد. هذا خاص بتسجيل البريد وكلمة المرور؛ عدم وجود session وحده لا
  يعني أن البريد مكرر، لأن التسجيل الجديد قد ينتظر تأكيد البريد. الرسالة الصريحة
  تكشف لمقدم الطلب أن البريد المؤكد مسجل، وهذا مقصود في تجربة الاستخدام المعتمدة.
- Continue with phone يطلب OTP. إذا كان الرقم موجودًا، يطلب OTP دخول للهوية
  الموجودة ويكمل بجلسة التحقق. Google وApple يكملان بالجلسة التي يرجعها OAuth.
- خيارات Phone وApple وGoogle متاحة أسفل تبديل Login/Create account.

## 1. تطبيق Migration

راجع `migrations/20261201000000_auth_profile.sql`. طُبقت Migration مرة واحدة على
مشروع Supabase الجديد في 2 ديسمبر 2026. لا تعِد تطبيقها على المشروع نفسه.

ينشئ:

- `public.users` و`public.user_locations` مرتبطين بمستخدم Auth نفسه.
- RLS وسياسات قراءة بيانات المستخدم المالك فقط.
- لا توجد grants مباشرة لإضافة/تعديل/حذف locations من تطبيق الهاتف.
- `complete_my_profile` تنشئ profile وHome في transaction قاعدة بيانات واحدة.
- bucket `avatars` عام للقراءة، مع الكتابة داخل مجلد Auth UID فقط.

إذا كان bucket `avatars` موجودًا مسبقًا لكنه خاص، راجعه قبل تطبيق migration؛ SQL
يرفض تحويله تلقائيًا إلى bucket عام.

## 2. إعداد البريد والهاتف

### Email

1. Email provider وتأكيد البريد مفعّلان في المشروع؛ التسجيل لا يكتمل قبل تأكيد البريد.
2. كود الإرسال موجود في `functions/send-email/index.ts` ويستخدم EmailJS REST API؛
   Send Email Hook منشور ومفعّل بدل SMTP المدمج.
3. قالب EmailJS يستقبل `to_email` و`otp` و`email_action_type`. اضبط خانة المستلم
   إلى `{{to_email}}` وضع `{{otp}}` داخل الرسالة. القالب الواحد يخدم التسجيل
   واستعادة كلمة المرور.
4. الأسرار التي أُضيفت إلى Edge Function Secrets: `EMAILJS_SERVICE_ID`,
   `EMAILJS_TEMPLATE_ID`, `EMAILJS_PUBLIC_KEY`, و`EMAILJS_PRIVATE_KEY`.

### SMS

1. Phone provider وتأكيد الهاتف مفعّلان؛ Auth يرسل OTP قبل إكمال الدخول.
2. كود الإرسال موجود في `functions/send-sms/index.ts` ويستخدم YCloud REST API.
   ترسل الوظيفة `X-API-Key` إلى `POST https://api.ycloud.com/v2/sms`.
3. YCloud API يوثق حقل `senderId` ولا يوثق حقل `from` للطلب؛ الكود يمرر
   `YCLOUD_FROM_NUMBER` إلى `senderId`. تأكد من أن YCloud يقبل القيمة كـSender ID
   مسجل للمنطقة التي ترسل إليها.
4. الأسرار التي أُضيفت إلى Edge Function Secrets: `YCLOUD_API_KEY` و
   `YCLOUD_FROM_NUMBER`.
5. CAPTCHA غير موصل من واجهة التطبيق؛ لا تجعل إعداد Supabase يتطلب CAPTCHA token
   قبل تنفيذ challenge في العميل وإرسال الرمز.

### ربط Auth Hooks

الدالتان `send-email` و`send-sms` منشورتان ونشطتان، والـHooks المقابلة مفعّلة في
`Authentication > Hooks` ومربوطة بعناوين الدوال. كل Hook له secret منفصل؛ القيم
المطابقة موجودة في إعداد كل Hook وفي Edge Function Secrets بالاسم المطابق
(`SEND_EMAIL_HOOK_SECRET` أو `SEND_SMS_HOOK_SECRET`) ولا تحفظ في المشروع.
الوظيفتان تضبطان `verify_jwt = false` لأن Auth يستدعيهما قبل إصدار session، وتتحققان
بدلًا من ذلك من ترويسات Standard Webhooks. لا تستدعِ العناوين من Flutter.

واجهة إعادة الإرسال تنتظر 60 ثانية. حد Supabase الخادمي يظل المرجع النهائي.

## 3. إعداد Google وApple وروابط الرجوع

Site URL الافتراضي مضبوط على callback التطبيق:

```text
com.example.shopping.auth://callback
```

وقائمة redirect allow-list تحتوي النمط التالي لأن التطبيق يضيف state عشوائيًا
إلى callback:

```text
com.example.shopping.auth://callback?state=*
```

القيمة `state` عشوائية وتتغير مع كل محاولة؛ لذلك callback ثابت بلا query لا يطابق
المعاملة. scheme نفسها مسجلة في Android Manifest وiOS Info.plist. إذا تغير package
أو bundle identifier، حدّث:

1. `SupabaseRestConfiguration.authCallbackUrl`.
2. Android intent filter وiOS URL type.
3. Supabase redirect allow-list.

فعّل Google وApple وأدخل credentials المطلوبة في Dashboard ولوحة المزود. Google
يحتاج Supabase Auth callback في إعدادات OAuth الخاصة به. Apple يحتاج إعداد Apple
Developer المناسب (Services ID/domain/callback/signing credentials). لا تضع أي
signing secret في تطبيق Flutter. المسار الحالي يفتح متصفح النظام ويستخدم PKCE على
Android وiOS؛ لم نختبر إعداد المزود الحي.

## 4. تشغيل التطبيق

استخدم URL و**publishable key** من مشروعك وقت التشغيل:

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

مفتاح publishable مخصص للعميل، لكنه لا يمنح صلاحية بدل RLS. لا تضع `service_role`
أو أي secret key في source أو `--dart-define` أو نسخة الهاتف.

## حدود الأمان والتشغيل

- Auth يستخدم `apikey` العام؛ طلب profile/Storage المصدق يضيف access token الحالي.
- `DioHelper` لا يجعل Supabase token هو Authorization الافتراضي؛ يتحدد token لكل
  طلب حتى لا يذهب إلى Firebase interceptor.
- refresh token محفوظ في secure storage، وaccess token في ذاكرة session manager.
- لا تُحفظ جلسة Auth الجديدة حتى تنجح قراءة profile. عند فشل القراءة نحاول revoke
  للجلسة غير المحفوظة ونعيد failure الأصلي.
- `complete_my_profile` تستخرج المالك من `auth.uid()` ولا تقبل user ID من العميل.
- رفع الصورة وRPC عمليتان منفصلتان؛ عند timeout لا نحذف الصورة تلقائيًا لأن RPC قد
  تكون حفظت الرابط. قد ينتج ملف يتيم، وهذه ليست transaction مشتركة بين Storage وDB.
- الصورة عامة لمن يملك URL؛ الإحداثيات وبيانات profile خلف RLS.
- recovery بالبريد لا يسمح بإضافة password identity إلى OAuth-only، ويتطلب وجود
  `email` في `app_metadata.providers` الذي يرسله Supabase.
- لا يوجد recovery للهاتف أو OAuth عند فقد المزود/الرقم في النسخة الحالية.

## التحقق الذي تم وما لم يتم

في 2 ديسمبر 2026 شُغل `dart analyze lib/user/features/authentication/account_access lib/user/core/failures`
وانتهى بـ`No issues found`. شُغل `dart format` على ملفات Auth المتغيرة.
فُحص التنسيق والمسافات.
Migration طُبقت وتحققت بنيويًا على المشروع. نُشرت الدالتان وفُحصت حالتهما ومصدرهما
من Supabase؛ كلتاهما `ACTIVE` و`verify_jwt=false`. لم تُشغل اختبارات لهذه التغييرات.
لم يُرسل Email أو SMS حقيقي، ولم تُختبر Google/Apple على جهاز فعلي. اختبار
الرسائل الحية يحتاج اختيار بريد ورقم اختبار وموافقة صريحة على الإرسال.

## مراجع رسمية

- [Supabase Auth REST API](https://github.com/supabase/auth/blob/master/openapi.yaml)
- [قوالب Email](https://supabase.com/docs/guides/auth/auth-email-templates)
- [Auth Hooks](https://supabase.com/docs/guides/auth/auth-hooks)
- [Send Email Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-email-hook)
- [Send SMS Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-sms-hook)
- [EmailJS REST API](https://www.emailjs.com/docs/rest-api/send/)
- [YCloud Send SMS API](https://ycloud.readme.io/reference/sms-send)
- [YCloud API Authentication](https://ycloud.readme.io/reference/authentication)
- [دخول الهاتف](https://supabase.com/docs/guides/auth/phone-login)
- [Google OAuth](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Apple OAuth](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [قائمة Redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls)
- [PKCE](https://supabase.com/docs/guides/auth/sessions/pkce-flow)
- [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [أمان Storage](https://supabase.com/docs/guides/storage/security/access-control)
