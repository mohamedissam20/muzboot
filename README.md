# shopping

تطبيق Flutter يحتوي مسار مستخدم جديدًا لإدارة الحساب والملف الشخصي عبر Supabase.

## دليل Auth/Profile

- [الدليل العربي الكامل](supabase/AUTH_PROFILE_COMPLETE_GUIDE_AR.md): سجل القرارات،
  شرح تدفقات الدخول والجلسات والصورة والخريطة، سياسات قاعدة البيانات، فهرس الملفات،
  التحقق والحدود.
- [ملحق المصدر الحرفي](supabase/AUTH_PROFILE_SOURCE_APPENDIX_AR.md): محتوى ملفات
  التنفيذ الجديدة كما هو، وبصمات SHA-256، وفروق الملفات القائمة.
- [دليل الإعداد السريع](supabase/AUTH_PROFILE_IMPLEMENTATION.md): تطبيق Migration
  وإعداد Supabase والبريد والهاتف وGoogle/Apple وتشغيل التطبيق.
- [وثيقة المعمارية](supabase/AUTH_PROFILE_ARCHITECTURE_DRAFT.md): الحدود والقرارات
  والعقود المعمارية.

## تشغيل نسخة المستخدم

يتصل التطبيق بـSupabase Auth وPostgREST وStorage عبر REST باستخدام Dio. لا يستخدم
Supabase Flutter SDK في هذا التدفق.

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

استخدم publishable key فقط. لا تضع service-role أو secret key في التطبيق. قبل
توقع الدخول الحي، طبّق Migration واضبط البريد/SMS ومزودي OAuth وروابط الرجوع.

## النطاق الحالي

- حسابات Supabase جديدة؛ لا ترحيل أو نقل لحسابات أو بيانات Firebase.
- Email + Password، Phone OTP في كل دخول، Google، Apple.
- profile يتطلب الاسم وإحداثيات Home؛ صورة عامة اختيارية.
- لا PIN ولا إدارة هوية ثانوية أو ربط يدوي.
- شاشة ما بعد الدخول مؤقتة؛ مزايا التسوق القديمة المعتمدة على Firebase مؤجلة.
- فقد رقم الهاتف أو حساب المزود قد يؤدي لفقد الدخول بعد انتهاء الجلسة؛ التطبيق
  يوضح مخاطرة إعادة تخصيص الرقم.
- Migration وإعداد المزودين والاختبارات الحية لم تنفذ بعد.
