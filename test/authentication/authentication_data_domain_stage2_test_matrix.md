# مصفوفة Stage 2 — Authentication Data وDomain

## النطاق وطريقة الاختبار

هذه الجولة تختبر طبقتي **Data** و**Domain** في ميزة Authentication فقط. استخدمت اختبارات محلية وبدائل حتمية:

- لا يوجد اتصال بمشروع Supabase أو إرسال بريد أو OTP حقيقي.
- طلبات REST تمر عبر `RecordingAuthenticationAdapter`؛ لذلك نتحقق من العنوان والطريقة والـquery والـbody والـrequest extras بدون شبكة.
- التخزين المحلي يُختبر عبر SharedPreferences المزيفة وبديل يسجل عمليات Secure Storage ويتيح فرض فشل محدد.
- الـRepository يُختبر ببدائل Remote وLocal قابلة للتحكم في الردود والفشل وترتيب الخطوات.
- Domain use cases تُختبر ببديل Repository، مع التحقق من تمرير الوسائط والنتيجة كما هي.

## نتائج المراجعة التي أصلحتها

1. **قرار صفحة البداية كان يثق بقيمة `isLoggedIn` وحدها.** صار التطبيق يتأكد من وجود access token وrefresh token صالحين شكليًا قبل اختيار Home. لو الجلسة ناقصة، يمسح الجلسة النشطة ويختار صفحة الحساب المحفوظ أو التسجيل، مع إظهار Failure مناسب في نتيجة القرار.
2. **جلسة Guest أو Recovery المؤقتة كانت تظل في التخزين بعد إعادة فتح التطبيق.** عندما تكون `isLoggedIn=false`، قرار البداية يمسح التوكنات النشطة، لكنه يترك Remember Me وrefresh token المحفوظ كما هما.
3. **تدوير refresh token لم يكن يحدّث النسخة المحفوظة.** إذا كان active refresh token هو نفسه Remember Me refresh token، تُحفظ النسخة الجديدة في المكانين قبل اكتمال العملية. إذا رفض الخادم التوكن القديم أو أعاد Session غير صالحة، تُمسح بيانات الحساب المحفوظ المطابقة. الحساب المحفوظ المختلف يظل كما هو.
4. **قرار remote logout كان يعتمد على وجود Remember Me فقط.** صار يعتمد على مقارنة refresh token النشط بالمحفوظ: إذا كانا متطابقين نتجنب إبطال جلسة الحساب المحفوظ؛ وإذا كانا مختلفين نسجل خروج الجلسة النشطة ونحتفظ بالحساب المحفوظ. عند تعذر قراءة توكنات المقارنة، نمسح الحالة النشطة محليًا ونرجع الفشل بدل المخاطرة بإبطال الحساب المحفوظ. عند عدم وجود Remember Me نحاول remote logout حتى لو refresh token النشط مفقود.
5. **فشل حفظ علامة Remember Me بعد حفظ التوكن كان قد يترك توكنًا محفوظًا بلا علامة.** عند فشل كتابة العلامة، نحاول إزالة التوكن والعلامة الجزئية، ثم ننظف الجلسة النشطة. إذا فشل التنظيف أيضًا، نرجع `CacheWriteFailure` يضم سببي الفشل.
6. **Sign up لم يكن يفحص الإلغاء قبل استدعاء REST.** صار يرجع `CancelledRequestFailure` قبل أي طلب أو كتابة محلية.
7. **Session model كان يحوّل قيم expiration العشرية بصمت إلى أعداد صحيحة.** صار يرفض `expires_in` و`expires_at` إذا لم يكونا أعدادًا صحيحة، بدل إخفاء response غير مطابق.
8. أضفت [data.dart](../../lib/user/features/authentication/data/data.dart) كمدخل موحد لطبقة Data؛ وكان `domain.dart` موجودًا بالفعل.

## مصفوفة Data

| الجزء | السيناريوهات المغطاة | الحالة | ملف الاختبار |
|---|---|---|---|
| `AuthenticationUserModel` | بيانات اختيارية غائبة، القيم المستخدمة في Domain، anonymous flag، metadata وidentities، حقول مطلوبة أو أنواع خاطئة، round trip | ناجح | `data/authentication_models_test.dart` |
| `SessionModel` | Session صحيحة، `expires_at` الاختياري، حقول ناقصة أو فارغة، أنواع غير صحيحة، expiration صفرية/سالبة/عشرية، user متداخل غير صالح، round trip | ناجح | `data/authentication_models_test.dart` |
| Local preferences | قراءة onboarding/login/Remember Me، القيم الافتراضية، النوع المخزن الفاسد، كتابة وإزالة علامة Remember Me | ناجح | `data/authentication_local_data_source_test.dart` |
| Local secure storage | مفاتيح منفصلة للـaccess/active refresh/saved refresh، logout يمسح النشط فقط، يكمل بقية التنظيف بعد أول فشل، ويحافظ على Failure القراءة الأصلي | ناجح | `data/authentication_local_data_source_test.dart` |
| REST login وsignup | `POST /token?grant_type=password` و`POST /signup`، body والـJWT/API-key mode | ناجح | `data/authentication_remote_data_source_test.dart` |
| Anonymous وOTP | anonymous signup body، resend signup، verify OTP مع email/token/type، وطريقة ومكان الإرسال | ناجح | `data/authentication_remote_data_source_test.dart` |
| Recovery وreset | `POST /recover` مع redirect اختياري، و`PUT /user` مع special access token | ناجح | `data/authentication_remote_data_source_test.dart` |
| Refresh وlogout | refresh grant ووسم منع retry، وlogout المحلي بـ`scope=local` وJWT المخزن | ناجح | `data/authentication_remote_data_source_test.dart` |
| أخطاء REST | refresh token غير موجود أو مستخدم، إبقاء أخطاء الخادم الأخرى ضمن الـFailure المركزي، HTTP 503، إلغاء طلب قبل وصوله للـadapter | ناجح | `data/authentication_remote_data_source_test.dart` |
| Startup | عند حالة دخول محفوظة، يعمل refresh بالـrefresh token، يحفظ الـaccess والـrefresh الجديدين، ويحمل `AuthenticationUserEntity` إلى Home؛ خطأ مؤقت لا يمسح الجلسة، والـrefresh غير الصالح أو المفقود يوجّه للحساب المحفوظ أو Register | اجتاز الاختبار الموجّه بعد التعديل | `data/authentication_repository_test.dart` |
| Email/password | signup دون إنشاء Session، الإيميل المكرر، response غير صالح، إلغاء قبل الطلب، login مع Remember Me وبدونه، منع تلوث الحساب المحفوظ عند فشل marker | ناجح | `data/authentication_repository_test.dart` |
| Anonymous وOTP | anonymous يكتب النشط فقط، signup OTP يحفظ الحساب عند عدم وجود محفوظ ويحافظ على الحساب الموجود، فشل marker، recovery OTP لا يفعّل تسجيل الدخول ولا يستبدل الحساب المحفوظ | توقعاته محدثة؛ لم يُعد تشغيله | `data/authentication_repository_test.dart` |
| Recovery/reset | resend وطلب recovery عمليتان remote-only، reset يمسح الجلسة المؤقتة ويحفظ Remember Me، وresponse reset غير الصالح لا يمنع تنظيف الجلسة | ناجح | `data/authentication_repository_test.dart` |
| Refresh الحالي | access token الفارغ/المفقود، تدوير النشط، مزامنة saved token المطابق، إزالة جلسة محفوظة منتهية، الحفاظ على حساب مختلف عند انتهاء النشط، الإبقاء على الجلسة عند خطأ شبكي مؤقت، التعامل مع response فاسد | ناجح | `data/authentication_repository_test.dart` |
| Refresh المحفوظ | تدوير saved token وحده، انتهاء الجلسة، خطأ مؤقت يحفظ الحساب، response فاسد يمسح بيانات الحساب المحفوظ | ناجح | `data/authentication_repository_test.dart` |
| إدارة الحساب والجلسة | تفعيل الحساب المحفوظ وإرجاع مستخدمه للتنقل إلى Home، رفض tokens فارغة، إزالة الحساب المحفوظ قبل الجلسة النشطة، نتيجة جزئية عند فشل حذف بياناته | توقعاته محدثة؛ لم يُعد تشغيله | `data/authentication_repository_test.dart` |
| Logout | revoke عند عدم وجود حساب محفوظ، الحفاظ على الجلسة المتطابقة، revoke للحساب النشط المختلف، عدم revoke عند تعذر المقارنة، وتنظيف محلي عند فشل remote مع إظهار فشل التنظيف | ناجح | `data/authentication_repository_test.dart` |

## مصفوفة Domain

اختُبر كل Use Case موجود في Domain وعددها 15: تمرير بيانات الطلب أو `SessionEntity` أو `CancelToken` إلى الميثود المطابقة في `AuthenticationRepositoryAbstraction`. Login و`verifyEmailOtp` وتفعيل الحساب المحفوظ يرجعون `AuthenticationUserEntity` بعد أن يحفظ Repository الجلسة. وStartup لا يعلن الوصول إلى Home إلا بعد تحميل المستخدم الموثق. Guest وSign Up يرجعان `Unit`؛ Guest لا يمرر User entity، وSign Up لا يعتمد على الهوية غير الموثقة. في كل الحالات يمرر Use Case نفس `Either` دون تحويل أو ابتلاع للـFailure.

- `ActivateSavedAccountUseCase`
- `GetAccessTokenUseCase`
- `GetAuthenticationStartupResolutionUseCase`
- `LogoutUseCase`
- `RefreshCurrentSessionUseCase`
- `RefreshRememberedSessionUseCase`
- `RemoveSavedAccountUseCase`
- `ResendEmailVerificationUseCase`
- `ResetPasswordUseCase`
- `SendPasswordRecoveryEmailUseCase`
- `SignInAnonymouslyUseCase`
- `SignInWithEmailAndPasswordUseCase`
- `SignUpWithEmailAndPasswordUseCase`
- `VerifyEmailOtpUseCase`
- `VerifyPasswordRecoveryOtpUseCase`

اختبار إضافي يتحقق صراحةً أن Failure القادم من Repository يرجع بنفس المرجع، من غير إعادة تغليفه أو تبديله. اختبارات Login وOTP وتفعيل الحساب وStartup تتحقق من عقد `AuthenticationUserEntity` الجديد.

## نتيجة التشغيل

آخر تشغيل كامل سابق لهذا التعديل:

```text
flutter test test\authentication\data test\authentication\domain
95 tests passed

dart analyze lib\user\features\authentication\data lib\user\features\authentication\domain test\authentication\data test\authentication\domain
No issues found
```

بعد هذا التعديل شغّلت اختبارات Repository وUse Cases المرتبطة بالعقد الجديد:

```text
flutter test test/authentication/data/authentication_repository_test.dart test/authentication/domain/authentication_use_cases_test.dart
67 tests passed

dart analyze lib/user/features/authentication/data/repository_implementation/authentication_repository_implementation.dart lib/user/features/authentication/domain/entities/authentication_startup_resolution_entity.dart lib/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart lib/user/features/authentication/domain/use_cases/activate_saved_account_use_case.dart lib/user/features/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart lib/user/features/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart lib/user/features/authentication/domain/use_cases/verify_email_otp_use_case.dart lib/user/features/authentication/presentation/register/controller/register_cubit.dart lib/user/features/authentication/presentation/register/controller/register_states.dart test/authentication/data/authentication_test_fakes.dart test/authentication/data/authentication_repository_test.dart test/authentication/domain/authentication_use_cases_test.dart
No issues found
```

## ما لم تختبره هذه المرحلة

- إعدادات Supabase الفعلية، كشف وجود البريد على المشروع، قوالب البريد، وصول OTP، وطلبات الخدمة الحية. الاختبارات لا تثبت أن إعدادات المشروع أو EmailJS تعمل.
- التخزين الآمن الحقيقي على جهاز Android/iOS، وانقطاع التطبيق بالقوة بين عمليتي كتابة؛ بديل التخزين يختبر ترتيب العمليات والفشل المعلن، لكنه لا يحاكي قتل العملية أو عطل نظام التشغيل.
- الإلغاء الذي يصل بعد نجاح الخادم وقبل انتهاء حفظ الجلسة، أو تزامن عمليات دخول مختلفة. Interceptor الحالي يشارك refresh request الجاري عبر `refreshTask`، لكن اختبار ذلك ينتمي إلى تكامل Core/Networking وليس إلى اختبارات Data/Domain هنا.
- واجهات Authentication والـCubit والـroutes والـtoast وحالات التنقل؛ هذه خارج Stage 2 الحالي وستدخل في مراجعة Presentation.
- انتهاء صلاحية أو حذف حساب anonymous من جهة الخادم. الاختبار يثبت فقط أن التوكن النشط لا يبقى محفوظًا كتسجيل دخول بعد بدء التطبيق من جديد.
- التحليل الشامل لكل `lib/user/features/authentication` و`test/authentication` ما زال يفشل بسبب مراجع قديمة في مسارات `create_account` و`remember_me` و`register` إلى ملفات `session_management` المحذوفة. الملفات التي تغيرت في هذا التعديل اجتازت التحليل الموجّه؛ المسارات القديمة خارج نطاقه ولم تُعدّل.

لهذا Stage 2 هنا يثبت سلوك Data/Domain مع ردود تخزين وشبكة مصطنعة، ولا يثبت اكتمال التشغيل الحي أو تدفق Presentation.
