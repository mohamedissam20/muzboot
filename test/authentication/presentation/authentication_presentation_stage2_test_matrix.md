# مصفوفة Stage 2 — Authentication Presentation

## النطاق

اختبارات حتمية لمسارات العرض والتحكم في Authentication. تعتمد الاختبارات على
Use Cases وبدائل واجهات خارجية يمكن التحكم بردودها؛ لا تتصل بـSupabase ولا ترسل
بريدًا أو OTP حقيقيًا. التحقق بالهاتف خارج نطاق هذا الموديول.

## التغطية

| الجزء | السيناريوهات المختبرة |
|---|---|
| Register | رفض المدخلات غير الصالحة، تطبيع البريد، مطابقة كلمتي المرور، منع الطلب المكرر، نجاح تسجيل الدخول وإنشاء الحساب وGuest، Failure، وحالات تحميل منفصلة لكل إجراء أثناء بقاء الحقول مقفولة خلال أي إجراء نشط |
| Forget/Reset Password | التحقق من البريد وكلمتي المرور، منع الطلب المكرر، تمرير recovery token، النجاح والتنقل، واستعادة الحالة بعد Failure |
| Remember Me | تحميل الحساب المحفوظ، معالجة فشل refresh، منع التفعيل أو الحذف المكرر، حالات تحميل مستقلة للتحميل والتفعيل والحذف، وإلغاء الطلب عند إغلاق Cubit |
| Verify OTP | قبول ستة أرقام فقط، مسح الرمز غير الصالح والاحتفاظ به عند الخطأ المؤقت، التفريق بين signup وrecovery، cooldown، فصل مؤشري التحقق وإعادة الإرسال، التعافي بعد فشل resend، وإلغاء الطلب عند الإغلاق |
| Splash | بدء مرة واحدة، حالات الوجهة مع بيانات المستخدم، وعدم استكمال startup بعد إغلاق Cubit |
| تكامل الموديول | تسجيل DI في GetIt مستقل، إنشاء Cubit من factory، إنشاء المسارات باستخدام locator المضيف، وإغلاق Cubit عند مغادرة ShellRoute |
| حقول Authentication | التحقق من البريد وكلمة المرور والتأكيد والاسم ورقم الهاتف وفق قواعد الحقول القائمة |

## نتيجة التشغيل

```text
flutter test test/authentication --reporter expanded
147 tests passed

flutter analyze lib/user/modules/authentication lib/user/core/components/verification_screen_body.dart lib/user/features/check_phone_and_send_verification test/authentication
No issues found
```

الاختبارات تستخدم بدائل حتمية. لم تختبر إعدادات Supabase الحية أو تسليم البريد،
ولا تمثل اختبارًا يدويًا على جهاز فعلي.
