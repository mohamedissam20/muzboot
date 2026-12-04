# تدفق Supabase Auth وملف المستخدم

## حدود التصميم

- تطبيق Flutter يتصل بـSupabase Auth عبر REST باستخدام Dio؛ لا يستخدم Supabase SDK.
- Supabase Auth هو المسؤول عن إنشاء OTP وانتهائه والتحقق منه وحدود إعادة الإرسال.
- Edge Functions ترسل الرسائل فقط؛ لا تنشئ OTP ولا تتحقق منه.
- مفاتيح EmailJS وYCloud وأسرار توقيع الـHooks تبقى داخل Supabase Edge Function Secrets.
- لا تضع `service_role` أو Secret API key أو أي مفتاح خاص في Flutter أو `--dart-define`.

## تدفقات التطبيق

### إنشاء حساب بالبريد وكلمة المرور

```http
POST /auth/v1/signup
apikey: <publishable-key>
Content-Type: application/json
```

```json
{
  "email": "person@example.com",
  "password": "user-entered-password"
}
```

تأكيد البريد يظل مفعّلًا. Auth ينشئ OTP ثم يستدعي Send Email Hook. بعد إدخال الرمز، يرسله التطبيق إلى:

```http
POST /auth/v1/verify
```

```json
{
  "type": "signup",
  "email": "person@example.com",
  "token": "user-entered-code"
}
```

التسجيل الجديد قد يرجع من دون جلسة إلى أن يؤكد المستخدم بريده. لذلك غياب الجلسة وحده لا يعني أن البريد مكرر. إذا أعاد Supabase هوية بلا `identities` أو خطأً صريحًا بأن البريد موجود، يعيد التطبيق المستخدم إلى Login مع الاحتفاظ بالبريد؛ هذا السلوك خاص بتسجيل البريد وكلمة المرور.

### إنشاء حساب أو تسجيل الدخول بالهاتف

التطبيق يطلب الرمز من:

```http
POST /auth/v1/otp
apikey: <publishable-key>
Content-Type: application/json
```

التسجيل يرسل `{"phone":"+15551234567","create_user":true}`. إذا كان الرقم مسجلًا، يطلب التطبيق OTP للهوية الموجودة باستخدام `create_user:false`. تسجيل الدخول بالهاتف يستخدم `create_user:false` من البداية. الحالتان ترسلان OTP عبر Send SMS Hook، ثم يتحقق التطبيق من الرمز عبر `/auth/v1/verify` بالنوع `sms`.

### تسجيل الدخول بالبريد واستعادة كلمة المرور

- دخول البريد وكلمة المرور: `POST /auth/v1/token?grant_type=password`.
- استعادة كلمة المرور تبدأ بطلب `/auth/v1/recover`، ثم تتحقق من OTP عبر `/auth/v1/verify` بالنوع `recovery`، وتحدّث كلمة المرور عبر `PUT /auth/v1/user`.
- إعادة إرسال تأكيد البريد تستخدم `/auth/v1/resend` بالنوع `signup`، وإعادة إرسال OTP الهاتف تستخدم النوع `sms`.

### إكمال الملف الشخصي

بعد إنشاء Auth session، التطبيق يكمل ملف المستخدم وHome coordinates عبر قاعدة البيانات وStorage حسب Migration الموجودة هنا. إنشاء `public.users` و`public.user_locations` يتم داخل `complete_my_profile` في transaction واحدة لقاعدة البيانات. رفع الصورة وكتابة رابطها عمليتان منفصلتان؛ قد ينتج ملف صورة يتيم عند فشل جزئي. Bucket `avatars` عام للقراءة، لذلك الصورة متاحة لمن يملك رابطها؛ بيانات الملف والإحداثيات تخضعان لـRLS.

## إعداد إرسال البريد وSMS على الخادم

كود الـHooks موجود ومنشور كـEdge Functions في المشروع:

- `functions/send-email/index.ts`
- `functions/send-sms/index.ts`

الوظيفتان حالتهما `ACTIVE` و`verify_jwt = false`. تستخدمان Standard Webhooks للتحقق من توقيع Supabase قبل قراءة أو إرسال أي OTP. تعطيل فحص JWT مطلوب لأن Supabase Auth يستدعيهما قبل إصدار جلسة للمستخدم؛ التحقق الحقيقي داخل الوظيفة يعتمد على توقيع الـHook. لا تستدعِ هذه العناوين من Flutter.

العنوانان اللذان يوضعان في Dashboard هما:

```text
https://YOUR_PROJECT_REF.supabase.co/functions/v1/send-email
https://YOUR_PROJECT_REF.supabase.co/functions/v1/send-sms
```

### أسماء أسرار المزودين

هذه الأسماء موجودة كـEdge Function Secrets في المشروع، ولا توجد قيمها في Git:

- `EMAILJS_SERVICE_ID`
- `EMAILJS_TEMPLATE_ID`
- `EMAILJS_PUBLIC_KEY`
- `EMAILJS_PRIVATE_KEY`
- `YCLOUD_API_KEY`
- `YCLOUD_FROM_NUMBER`

قالب EmailJS الواحد يستقبل `email` و`passcode` و`app_name` و`email_action_type`. اضبط حقل المستلم في قالب EmailJS على `{{email}}`، وضع `{{passcode}}` في نص الرسالة. يجب أن يدعم القالب النوعين `signup` و`recovery`؛ الكود يرفض أنواع البريد غير المدعومة بدل اعتبار الرسالة غير المرسلة نجاحًا.

واجهة YCloud الرسمية لإرسال SMS هي `POST https://api.ycloud.com/v2/sms`، والمصادقة تكون عبر `X-API-Key`. جسم الطلب يدعم `to` و`text` وحقل `senderId` اختياريًا، ولا يحتوي حقلًا منفصلًا اسمه `from`. لذلك تمرر الوظيفة قيمة `YCLOUD_FROM_NUMBER` إلى `senderId`. تأكد من أن YCloud سجّل هذه القيمة وقبلها كـSender ID صالح لحسابك ومنطقة الإرسال؛ اسم المتغير لا يجعل الرقم تلقائيًا رقم إرسال مدعومًا من الـAPI.

### أسرار توقيع الـHooks

عند إنشاء Send Email Hook وSend SMS Hook من Supabase Dashboard، يولّد كل Hook secret بصيغة `v1,whsec_...`. أضف نسخة كل secret في Edge Function Secrets بالاسم المطابق:

- `SEND_EMAIL_HOOK_SECRET` لدالة `send-email`.
- `SEND_SMS_HOOK_SECRET` لدالة `send-sms`.

لا تضع قيم التوقيع في Flutter أو Git أو في هذا الملف. يجب أن تطابق قيمة Function Secret السر المحفوظ في إعداد الـHook نفسه. تقبل الدالتان أكثر من سر مفصولًا بعلامة `|` لتدوير السر دون انقطاع.

### حالة ربط Dashboard

تم تفعيل Send Email Hook وSend SMS Hook كـHTTPS endpoints وربطهما بالدالتين
المنشورتين. أسرار توقيع كل Hook محفوظة كـEdge Function Secret بالاسم المطابق.
قيم الأسرار لا تدخل Git أو ملفات المشروع.

Email وPhone providers مفعّلان، وتأكيد البريد والهاتف مطلوب. Google وApple ما زالا
معطلين لعدم توفر بيانات اعتمادهما. CAPTCHA غير مفعّل لأن التطبيق لا يرسل CAPTCHA
token إلى Supabase.

تفعيل Hook يجعل Auth يعتمد على وظيفته في إرسال الرسائل؛ أي خطأ توقيع أو مزود يعيد فشلًا إلى طلب Auth.

## عقد أخطاء Auth وHooks

كل خطأ محلي من Edge Function يرجع JSON بالشكل التالي:

```json
{
  "error": {
    "http_code": 502,
    "error_code": "EMAILJS_TEMPLATE_NOT_FOUND",
    "message": "AUTH_ERROR_CODE=EMAILJS_TEMPLATE_NOT_FOUND; EmailJS could not find the configured email template."
  }
}
```

`error_code` هو الحقل المهيأ للتشخيص المباشر من Edge Function. Supabase Auth لا يمرر كل حقول رد الـHook؛ لذلك تكرر الوظيفة الكود في بداية `message` تحت العلامة `AUTH_ERROR_CODE=`. كود Flutter عبر REST يستخرج العلامة قبل اختيار رسالة الخطأ، ويعرض رسالة مفهومة مع الكود في نهاية الـToast. أخطاء Auth الأصلية تُقرأ من `error_code` أو `code` و`message` أو `msg` بدل الاعتماد على HTTP status وحده.

| الرمز | السبب الذي يوضحه |
| --- | --- |
| `EMAILJS_TEMPLATE_ID_MISSING` / `EMAILJS_TEMPLATE_NOT_FOUND` | سر قالب EmailJS ناقص أو أن القالب الذي يشير إليه غير موجود. |
| `EMAILJS_SERVICE_ID_MISSING` / `EMAILJS_SERVICE_NOT_FOUND` | خدمة EmailJS ناقصة أو أن معرّفها لا يشير لخدمة موجودة. |
| `EMAILJS_PUBLIC_KEY_MISSING` / `EMAILJS_PUBLIC_KEY_INVALID` | مفتاح EmailJS العام ناقص أو مرفوض. |
| `EMAILJS_PRIVATE_KEY_MISSING` / `EMAILJS_PRIVATE_KEY_INVALID` | مفتاح EmailJS الخاص ناقص أو مرفوض. |
| `YCLOUD_API_KEY_MISSING` / `YCLOUD_API_KEY_REJECTED` | مفتاح YCloud ناقص أو غير مقبول. |
| `YCLOUD_FROM_NUMBER_MISSING` / `YCLOUD_SENDER_ID_UNAVAILABLE` | مرسل SMS ناقص، غير مسجل، أو ما زال قيد المراجعة لدى YCloud. |
| `YCLOUD_RATE_LIMITED` | YCloud رفض الرسالة بسبب حد الإرسال. |
| `YCLOUD_ACCOUNT_LIMITED` / `YCLOUD_ACCOUNT_UNAVAILABLE` | YCloud قيّد الحساب أو أوقفه؛ وقد تتطلب الحسابات التجريبية التحقق من رقم المستلم أولًا. |
| `YCLOUD_BALANCE_INSUFFICIENT` | رصيد حساب YCloud لا يكفي لإرسال الرسالة. |
| `YCLOUD_REGION_UNSUPPORTED` | YCloud لا يدعم الإرسال إلى منطقة رقم الهاتف الحالية. |
| `YCLOUD_RECIPIENT_BLOCKED` | الرقم موجود في قائمة الحظر أو ألغى الاشتراك في الرسائل لدى YCloud. |
| `YCLOUD_PARAMETER_INVALID` / `YCLOUD_CONTENT_PROHIBITED` / `YCLOUD_CONTENT_TOO_LARGE` | YCloud رفض إعدادات الطلب أو محتوى الرسالة. |
| `EMAILJS_RATE_LIMITED` | EmailJS رفض الرسالة بسبب حد الإرسال. |
| `EMAILJS_REQUEST_REJECTED` / `YCLOUD_<provider-code>` | المزود رفض الطلب؛ يظهر للمستخدم سبب مُعدّ للعرض مع كود المزود، وتبقى تفاصيل YCloud الداخلية خارج الـToast. |
| `EMAIL_HOOK_SIGNATURE_INVALID` / `SMS_HOOK_SIGNATURE_INVALID` | توقيع الـHook لا يطابق إعداد Supabase. |
| `EMAIL_HOOK_PAYLOAD_INVALID` / `SMS_HOOK_PAYLOAD_INVALID` | جسم الطلب الذي أرسله Auth لا يطابق الحقول المتوقعة. |
| `EMAIL_RECIPIENT_INVALID` / `SMS_RECIPIENT_INVALID` | عنوان البريد أو تنسيق رقم الهاتف في payload غير صالح. |
| `EMAIL_OTP_INVALID` / `SMS_OTP_INVALID` | طول أو تنسيق الرمز القادم من Auth لا يطابق تنسيق هذا المسار. |

تستخدم أخطاء provider status `502` من دون `retry-after`؛ لا نطلب من Auth إعادة إرسال رسالة آليًا بعد رفض المزود أو مهلة الاتصال، لتجنب تكرار OTP إذا كان المزود قد قبل الرسالة بالفعل لكن الرد لم يصل. يطلب التطبيق من المستخدم إعادة المحاولة يدويًا. قد يظل رد Auth نفسه عامًا إذا انتهت مهلة الـHook قبل أن يعيد JSON؛ عندها يظهر `hook_timeout` أو `hook_timeout_after_retry` بدل كود المزود.

لا تسجل الوظائف البريد أو رقم الهاتف أو OTP أو سرًا. تسجل رمز الخطأ وحالة HTTP ومعرّف الطلب الآمن القادم من YCloud عند توفره. يستقبل التطبيق رسالة صالحة للعرض مع كود ثابت؛ لا يرسل Hook تفاصيل YCloud الداخلية الخام إلى الـToast.

في إعداد Phone، يظهر Twilio كاختيار في قائمة مزود SMS، لكن Supabase يعطّل إعداداته
ويستخدم Send SMS Hook بدلًا منه ما دام الـHook مفعّلًا. الإرسال الفعلي يمر إلى
YCloud من داخل الدالة؛ لا توجد بيانات Twilio مطلوبة لهذا المسار.

## الروابط وبيانات تشغيل التطبيق

Site URL الافتراضي في المشروع هو رابط callback المسجل في Android وiOS:

```text
com.example.shopping.auth://callback
```

قائمة redirect allow-list تحتوي النمط التالي؛ التطبيق يضيف state عشوائيًا إلى
callback عند بدء OAuth:

```text
com.example.shopping.auth://callback?state=*
```

التطبيق يقرأ عنوان المشروع وpublishable key وقت التشغيل:

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

المفتاح publishable مخصص للعميل ولا يتجاوز RLS. لا تستخدم service-role key أو secret key في هذه القيم.

## القيود والمخاطر المعروفة

- التطبيق لا يستخدم Supabase SDK؛ طلبات Auth وData API وStorage تمر عبر REST/Dio.
- الهاتف يتطلب OTP عند كل دخول. لا توجد حاليًا وسيلة استعادة إذا فُقد الرقم أو الحساب الخارجي.
- إعادة تخصيص شركة الاتصالات للرقم قد تجعل مالكه الجديد يستقبل OTP للحساب القديم؛ التطبيق يحذر من هذا الخطر.
- قبول HTTP `2xx` من YCloud يعني أن المزود قبل الطلب، وليس تأكيدًا أن الهاتف استلم الرسالة. تتبع حالة التسليم يكون من لوحة YCloud، ولم نضف Delivery webhook.
- Supabase Auth ينتظر نتيجة Hook ضمن مهلة قصيرة؛ أخطاء الاتصال الخارجية قد تمنع بدء التسجيل/الدخول. لا تسجل OTP أو payloads أو عناوين البريد/الهاتف في logs.
- إرسال البريد وSMS يمر عبر مزود خارجي. إذا قبل المزود الرسالة ثم انتهت مهلة الاتصال قبل رجوع استجابته، لا يستطيع التطبيق التأكد هل أُرسلت؛ إعادة الطلب يدويًا قد ترسل رسالة أخرى. لا يستخدم هذا التكامل مفتاح idempotency.

## حالة الإعداد

- Migration الحساب والملف الشخصي طُبقت على مشروع Supabase الذي اختاره المستخدم.
- لوحة Edge Function Secrets تعرض أسماء الأسرار الستة لمزودي EmailJS وYCloud، بالإضافة إلى `SEND_EMAIL_HOOK_SECRET` و`SEND_SMS_HOOK_SECRET`. قيم أسرار EmailJS وYCloud لم تُعرض ولم تُنسخ إلى المستودع.
- كانت الدالتان `send-email` و`send-sms` منشورتين قبل هذا التعديل، ثم نُشرت النسختان المحدّثتان لعقد الأخطاء إلى مشروع `main` (Production) من لوحة Supabase. أكدت اللوحة نجاح تحديث كل دالة برسالة `Successfully updated edge function`. لم نرسل رسالة بريد أو SMS فعلية أثناء النشر. إعداد `verify_jwt` معطل لهما لأنهما تتحققان من توقيع Standard Webhooks.
- Send Email Hook وSend SMS Hook مفعّلان ومربوطان بالدالتين؛ secret كل واحد محفوظ في إعداد الـHook وفي Edge Function Secrets المطابق.
- إعدادات Email: تأكيد البريد مفعّل، أقل طول لكلمة المرور 8، تغيير البريد الآمن وتغيير كلمة المرور الآمن مفعّلان، واشتراط كلمة المرور الحالية عند تغييرها معطّل، ودخول Magic Link/Email OTP معطّل.
- إعدادات Phone: مزود الهاتف وتأكيد الهاتف مفعّلان، والرمز 6 أرقام وصلاحيته 60 ثانية. إعداد مزود SMS المباشر معطّل تلقائيًا لأن الـHook يتولى الإرسال.
- السماح بالتسجيل مفعّل؛ الربط اليدوي وتسجيل الدخول المجهول معطلان. Google وApple معطلان حتى تجهيز بيانات الاعتماد.
- Site URL أصبح com.example.shopping.auth://callback، وأضيف نمط callback ذي state إلى redirect allow-list.
- لم تُرسل رسائل حقيقية ولم تُختبر عملية تسجيل بحساب أو رقم حقيقي.
- لم يُتحقق بإرسال حي من قبول YCloud لقيمة senderId أو من إعداد قالب EmailJS؛ إعداد الأسرار والـHooks لا يثبت وحده وصول الرسائل.

### ملاحظة تشغيلية عن الأسرار

أثناء فحص إعدادات Hooks، أظهرت طبقة الوصول للوحة قيم سرّي التوقيع كنص رغم ظهورهما
مقنّعين بصريًا. لم تُنسخ القيم إلى المصدر أو التوثيق. طلب المستخدم الإبقاء على
الأسرار الحالية وعدم تدويرها أو إنشاء غيرها الآن، وينوي استبدالها بنفسه بعد تشغيل
النظام. عند تدوير أي Hook secret لاحقًا، يجب تحديثه في إعداد الـHook وفي Edge
Function Secret المطابق معًا. هذا السجل لا يحتوي على أي قيمة سرية.
