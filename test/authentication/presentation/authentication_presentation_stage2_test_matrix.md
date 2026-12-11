# مصفوفة Stage 2 — Authentication module

## النطاق

اختبارات حتمية للموديول الحالي تحت `lib/user/modules/authentication/`، مع
بدائل محلية للشبكة والمخزن والمشغل المرئي. لا تتصل الاختبارات بـSupabase ولا
ترسل بريدًا أو OTP حقيقيًا. التحقق بالهاتف يظل خارج نطاق Authentication
module.

## التغطية

| الجزء | السيناريوهات المختبرة |
|---|---|
| Data وDomain | parsing ورفض البيانات المشوهة، تفضيلات Cache وSecure Storage، REST methods والـheaders والـbody، إلغاء الطلب، startup والـfallback، تدوير وحفظ الجلسات، الحساب المحفوظ، فشل التخزين وLogout، تمرير نتائج كل Use Case |
| Register | رفض الحقول غير الصالحة، تطبيع البريد، مطابقة كلمتي المرور، منع الإرسال المكرر، نجاح login وsignup وguest، Failure وإزالة حالة التحميل |
| Forget/Reset Password | التحقق من البريد وكلمتي المرور، منع الإرسال المكرر، تمرير recovery token، نجاح التنقل، استعادة الحالة بعد Failure |
| Remember Me | تحميل الحساب، فصل token مفقود عن الخطأ المؤقت، منع التفعيل المكرر، إزالة الحساب مع إظهار فشل التنظيف، إلغاء الطلب عند إغلاق Cubit |
| Verify OTP | قبول ستة أرقام فقط، الاحتفاظ بالرمز عند الخطأ المؤقت ومسحه عند OTP غير صالح، فصل signup عن recovery، resend cooldown، إلغاء الطلب عند الإغلاق |
| Splash | بدء مرة واحدة، نتيجة الوجهة مع المستخدم، وعدم استكمال startup بعد الإغلاق |
| تكامل الموديول | تسجيل DI في GetIt مستقل، استخدام factory للـCubit، إنشاء route من locator المضيف، إغلاق Cubit عند الخروج من ShellRoute |
| Cache helper | القيمة الافتراضية المفقودة، القيم المنطقية الصحيحة، ورفض القيمة المخزنة ذات النوع الخاطئ |

## نتيجة التشغيل

```text
flutter test test/authentication/data test/authentication/domain test/authentication/presentation
125 tests passed

flutter test test/authentication/cache_helper_session_test.dart
1 test passed

flutter analyze lib/user/modules/authentication lib/user/core/router/routes.dart lib/user/injection_container.dart lib/user/main_user.dart test/authentication/data test/authentication/domain test/authentication/presentation
No issues found
```

مجموعة Data/Domain وPresentation أعلاه اجتازت التشغيل. اختبار Cache helper
اجتاز تشغيلًا منفصلًا بعد استبدال assertion قديم كان يستخدم قيمة ثابتة بدل
استدعاء API الفعلي.

## اختبارات المستودع القديمة وحدود المرحلة

`flutter test test/authentication` لم يجتز. المجلد يضم اختبارات أقدم لميزات
ومسارات لم تعد موجودة في `lib`، مثل create account وcheck email وpayment PIN
وsession management. فحص المراجع وجد 126 مرجعًا غير محلول من هذه الاختبارات.
كما أن المجلد يشمل اختبارات phone منفصلة، وهي خارج نطاق هذا الموديول. لم أعدّل
هذه الاختبارات لإعادة بناء ميزات غير موجودة.

لم تختبر هذه المرحلة إعدادات Supabase الحية أو تسليم البريد، Secure Storage
الحقيقي على Android/iOS، قتل التطبيق أثناء كتابة الجلسة، أو اختبارًا يدويًا على
جهاز. لذلك فالنتيجة تثبت المسارات المغطاة ببدائل حتمية داخل المشروع؛ ولا تثبت
صلاحية الخدمة الحية أو أن الموديول حزمة مستقلة قابلة للنقل بلا تهيئة من التطبيق
المضيف.
