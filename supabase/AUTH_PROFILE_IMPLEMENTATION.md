# دليل الإعداد السريع لـSupabase Auth/Profile

> الشرح الكامل للقرارات والتدفق وكل الملفات موجود في
> [`AUTH_PROFILE_COMPLETE_GUIDE_AR.md`](AUTH_PROFILE_COMPLETE_GUIDE_AR.md).
> محتوى ملفات التنفيذ الجديدة حرفيًا موجود في
> [`AUTH_PROFILE_SOURCE_APPENDIX_AR.md`](AUTH_PROFILE_SOURCE_APPENDIX_AR.md).
> هذا الملف يلخص ما يحتاجه المطور لتوصيل التطبيق بمشروع Supabase بعد مراجعة الدليل.

## الحالة والنطاق

- تطبيق المستخدم يبدأ مسار Supabase Auth/Profile عبر REST باستخدام Dio. لا توجد
  حزمة Supabase Flutter SDK في هذا التدفق.
- لم تُطبق Migration على مشروع Supabase ولم تُجهز بيانات اعتماد Email/SMS/Google/
  Apple ولم تُختبر عمليات حية.
- لم تُنقل حسابات Firebase أو بياناته، وميزات Firebase القديمة غير متاحة من مسار
  الدخول الجديد إلى أن يعاد بناؤها.
- الملف المطلوب: اسم وHome coordinates؛ الصورة اختيارية ورابطها عام.
- الهاتف يستخدم OTP في التسجيل وكل دخول. لا توجد استعادة عند فقد الرقم حاليًا؛
  الرقم المعاد تخصيصه قد يستقبل رموز الحساب القديم، والتطبيق ينبه المستخدم.
- لا توجد إدارة هوية ثانوية أو ربط يدوي. تظل سياسة Supabase للربط التلقائي بين
  OAuth والهويات ذات البريد الموثق قائمة.

## 1. تطبيق Migration

راجع `migrations/20261201000000_auth_profile.sql` ثم طبقه مرة واحدة في مشروع Supabase
الجديد أو من خلال workflow الـmigrations.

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

1. فعّل Email في Supabase Auth وحدد سياسة تأكيد البريد.
2. اضبط قوالب تأكيد البريد واستعادة كلمة المرور لتضمين OTP token: `{{ .Token }}`.
3. جهز SMTP إنتاجي قبل الاعتماد على وصول الرسائل.

### SMS

1. فعّل Phone في Auth.
2. اضبط SMS provider أو Send SMS Hook.
3. ضع أسرار المزود في خدمة موثوقة فقط، وليس Flutter.
4. راجع حدود الإرسال والمحاولات والتكلفة.
5. CAPTCHA غير موصل من واجهة التطبيق؛ لا تجعل إعداد Supabase يتطلب CAPTCHA token
   قبل تنفيذ challenge في العميل وإرسال الرمز.

واجهة إعادة الإرسال تنتظر 60 ثانية. حد Supabase الخادمي يظل المرجع النهائي.

## 3. إعداد Google وApple وروابط الرجوع

أضف نمط deep link التالي إلى Supabase Auth redirect allow-list:

```text
com.example.shopping.auth://callback\?state=*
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

شُغل targeted Flutter analyzer وانتهى بـ`No issues found`. فُحص التنسيق والمسافات.
لم تُشغل اختبارات، ولم نتصل بمشروع Supabase، ولم نرسل Email/SMS، ولم نجرب Google/
Apple على جهاز فعلي. الخطوات الحية تتطلب إعداد الخدمة ومفاتيحها وموافقة على وجهة
الاختبار.

## مراجع رسمية

- [Supabase Auth REST API](https://github.com/supabase/auth/blob/master/openapi.yaml)
- [قوالب Email](https://supabase.com/docs/guides/auth/auth-email-templates)
- [دخول الهاتف](https://supabase.com/docs/guides/auth/phone-login)
- [Google OAuth](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Apple OAuth](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [قائمة Redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls)
- [PKCE](https://supabase.com/docs/guides/auth/sessions/pkce-flow)
- [RLS](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [أمان Storage](https://supabase.com/docs/guides/storage/security/access-control)
