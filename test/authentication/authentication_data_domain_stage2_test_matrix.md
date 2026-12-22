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
4. **فشل حفظ علامة Remember Me بعد حفظ التوكن كان قد يترك توكنًا محفوظًا بلا علامة.** عند فشل كتابة العلامة، نحاول إزالة التوكن والعلامة الجزئية، ثم ننظف الجلسة النشطة. إذا فشل التنظيف أيضًا، نرجع `CacheWriteFailure` يضم سببي الفشل.
5. **Sign up لم يكن يفحص الإلغاء قبل استدعاء REST.** صار يرجع `CancelledRequestFailure` قبل أي طلب أو كتابة محلية.
6. **Session model كان يحوّل قيم expiration العشرية بصمت إلى أعداد صحيحة.** صار يرفض `expires_in` و`expires_at` إذا لم يكونا أعدادًا صحيحة، بدل إخفاء response غير مطابق.
7. أزيلت ملفات التجميع؛ كل مستهلك يستورد مصدر البيانات أو كيان المجال أو حالة العرض مباشرة من ملفها.

## مصفوفة Data

| الجزء | السيناريوهات المغطاة | الحالة | ملف الاختبار |
|---|---|---|---|
| `AuthenticationUserModel` | بيانات اختيارية غائبة، القيم المستخدمة في Domain، anonymous flag، metadata وidentities، حقول مطلوبة أو أنواع خاطئة، round trip | ناجح | `data/authentication_models_test.dart` |
| `SessionModel` | Session صحيحة، `expires_at` الاختياري، حقول ناقصة أو فارغة، أنواع غير صحيحة، expiration صفرية/سالبة/عشرية، user متداخل غير صالح، round trip | ناجح | `data/authentication_models_test.dart` |
| Local preferences | قراءة onboarding/login/Remember Me، القيم الافتراضية، النوع المخزن الفاسد، كتابة وإزالة علامة Remember Me | ناجح | `data/authentication_local_data_source_test.dart` |
| Local secure storage | مفاتيح منفصلة للـaccess/active refresh/saved refresh، مسح بيانات الجلسة النشطة مع الحفاظ على الحساب المحفوظ، إكمال التنظيف بعد أول فشل، والحفاظ على Failure القراءة الأصلي | ناجح | `data/authentication_local_data_source_test.dart` |
| REST login وsignup | `POST /token?grant_type=password` و`POST /signup`، body والـJWT/API-key mode | ناجح | `data/authentication_remote_data_source_test.dart` |
| Anonymous وOTP | anonymous signup body، resend signup، verify OTP مع email/token/type، وطريقة ومكان الإرسال | ناجح | `data/authentication_remote_data_source_test.dart` |
| Recovery وreset | `POST /recover` مع redirect اختياري، و`PUT /user` مع special access token | ناجح | `data/authentication_remote_data_source_test.dart` |
| Refresh | refresh grant ووسم منع retry للطلبات التي لا ينبغي إعادة محاولتها | ناجح | `data/authentication_remote_data_source_test.dart` |
| أخطاء REST | refresh token غير موجود أو مستخدم، إبقاء أخطاء الخادم الأخرى ضمن الـFailure المركزي، HTTP 503، إلغاء طلب قبل وصوله للـadapter | ناجح | `data/authentication_remote_data_source_test.dart` |
| Startup routing | يقرأ Splash حالة onboarding ويعالج الجلسة عبر Core refresh؛ المستخدم العادي يتجه إلى Basic Info أو الموقع أو Home حسب flags، والضيف المستعاد يذهب إلى Home | التغطية منقولة؛ لم تُعد بعد فصل الملكية | `../splash/data/splash_startup_resolution_test.dart` |
| Email/password | signup دون إنشاء Session، الإيميل المكرر، response غير صالح، إلغاء قبل الطلب، login مع Remember Me وبدونه، منع تلوث الحساب المحفوظ عند فشل marker | ناجح | `data/authentication_repository_test.dart` |
| Anonymous وOTP | anonymous يكتب بيانات الجلسة النشطة فقط، signup OTP يحفظ الحساب عند عدم وجود محفوظ ويحافظ على الحساب الموجود، فشل marker، وrecovery OTP لا يفعّل تسجيل الدخول ولا يستبدل الحساب المحفوظ | ناجح | `data/authentication_repository_test.dart` |
| Recovery/reset | resend وطلب recovery عمليتان remote-only، reset يمسح الجلسة المؤقتة ويحفظ Remember Me، وresponse reset غير الصالح لا يمنع تنظيف الجلسة | ناجح | `data/authentication_repository_test.dart` |
| Refresh الحالي | access token الفارغ/المفقود، تدوير النشط، مزامنة saved token المطابق، إزالة جلسة محفوظة منتهية، الحفاظ على حساب مختلف عند انتهاء النشط، الإبقاء على الجلسة عند خطأ شبكي مؤقت، والتعامل مع response فاسد | التغطية منقولة؛ لم تُعد بعد فصل الملكية | `../core/features/refresh_token/refresh_token_repository_test.dart` |
| Refresh المحفوظ | تدوير saved token وحده، انتهاء الجلسة، خطأ مؤقت يحفظ الحساب، وresponse فاسد يمسح بيانات الحساب المحفوظ | التغطية منقولة؛ لم تُعد بعد فصل الملكية | `../core/features/refresh_token/refresh_token_repository_test.dart` |
| إدارة الحساب والجلسة | تفعيل الحساب المحفوظ وإرجاع مستخدمه، رفض tokens فارغة، إزالة الحساب المحفوظ، ونتيجة جزئية عند فشل حذف بياناته | ناجح | `data/authentication_repository_test.dart` |

## مصفوفة Domain

اختُبرت Use Cases الخاصة بالعمليات الموثقة هنا: تمرير بيانات الطلب أو `SessionEntity` أو `CancelToken` إلى الميثود المطابقة في `AuthenticationRepositoryAbstraction`. Login و`verifyEmailOtp` وتفعيل الحساب المحفوظ يرجعون `AuthenticationUserEntity` بعد حفظ Repository للجلسة. Guest وSign Up يرجعان `Unit`؛ Guest لا يمرر User entity، وSign Up لا يعتمد على الهوية غير الموثقة. في كل الحالات يمرر Use Case نفس `Either` دون تحويل أو ابتلاع للـFailure.

- `ActivateSavedAccountUseCase`
- `GetAccessTokenUseCase`
- `RemoveSavedAccountUseCase`
- `ResendEmailVerificationUseCase`
- `ResetPasswordUseCase`
- `SendPasswordRecoveryEmailUseCase`
- `SignInAnonymouslyUseCase`
- `SignInWithEmailAndPasswordUseCase`
- `SignUpWithEmailAndPasswordUseCase`
- `VerifyEmailOtpUseCase`
- `VerifyPasswordRecoveryOtpUseCase`

اختبار إضافي يتحقق صراحةً أن Failure القادم من Repository يرجع بنفس المرجع، من غير إعادة تغليفه أو تبديله. اختبارات Login وOTP وتفعيل الحساب تتحقق من عقد `AuthenticationUserEntity` الجديد. Startup resolution أصبح مملوكًا لـSplash، وعمليات refresh أصبحت مملوكة لميزة Core مستقلة.

## نتيجة التشغيل السابقة

```text
flutter test test/authentication --reporter expanded
147 tests passed

flutter analyze lib/user/modules/authentication lib/user/core/components/verification_screen_body.dart lib/user/features/check_phone_and_send_verification test/authentication
No issues found
```

هذه نتيجة تشغيل سابقة قبل فصل Splash وميزة Core refresh. لم تُعد الاختبارات بعد هذا النقل، لذلك لا تعتبر الأرقام أعلاه تحققًا من النسخة الحالية. الاختبارات تستخدم بدائل حتمية ولا تتصل بخدمة Supabase الحية أو ترسل بريدًا أو OTP حقيقيًا.

## الاختبارات القديمة المؤرشفة

نُقلت 47 ملفًا قديمًا أو خارج نطاق Authentication الحالي إلى `legacy_tests/authentication/` من غير حذفها. تضمنت ملفات تستورد مسارات لم تعد موجودة بعد الانتقال إلى `lib/user/modules/authentication/`، واختبارات لميزات خارج الموديول مثل فحص الهاتف وPayment PIN. هذه الملفات محفوظة للرجوع إليها، لكنها غير مشمولة في نتيجة التشغيل أعلاه. مصفوفتا التغطية النشطتان موجودتان في هذا المجلد وفي `presentation/authentication_presentation_stage2_test_matrix.md`.

## حدود التحقق

- لم يُختبر مشروع Supabase الحقيقي أو تسليم البريد أو انتهاء OTP من الخدمة.
- لم يُجر اختبار يدوي على جهاز حقيقي؛ بدائل التخزين لا تحاكي قتل التطبيق أثناء الكتابة أو عطل نظام التشغيل.
- إعدادات مشروع Supabase الحي وسياسات RLS خارج نتيجة اختبارات Flutter؛ راجع [توثيق إعداد الخادم](../../lib/user/modules/authentication/SERVER_SIDE.md) وتحقق من المشروع المستهدف بصورة منفصلة.
