# معمارية الحساب والملف الشخصي باستخدام Supabase REST

**الحالة حتى 2 ديسمبر 2026:** نُفذت بنية Auth/Profile، وطُبقت Migration، ونُشرت دالتا البريد والرسائل وربطت بهما Auth Hooks، وضُبطت إعدادات Auth والـredirect. لم يُختبر إرسال حي أو تسجيل REST end-to-end؛ Google وApple ما زالا بانتظار بيانات اعتماد. الشرح التفصيلي في `AUTH_PROFILE_COMPLETE_GUIDE_AR.md`، وخطوات الإعداد في `AUTH_PROFILE_IMPLEMENTATION.md`.
**المرجع الوظيفي:** ملف المعمارية الذي أرسله محمد.
**آخر تحديث للقرارات:** البدء من الصفر، عدم نقل أي حسابات أو بيانات، إلغاء PIN، واعتماد REST بدل Supabase SDK.

## 1. القرارات المؤكدة

1. إنشاء نظام مستخدمين جديد بالكامل؛ لا استيراد لحسابات Firebase القديمة أو بياناتها.
2. Flutter يتواصل مع Supabase عبر REST باستخدام Dio المركزي. لن نضيف supabase_flutter أو Supabase SDK.
3. طرق الدخول المطلوبة: Email + Password، Phone + OTP في كل دخول، Google، وApple.
4. التحقق من البريد والهاتف يكون بكود يصدره Supabase Auth ويرسله مزود البريد/SMS؛ التطبيق لا ينشئ OTP ولا يخزنه ولا يتحقق منه محليًا.
5. ملف المستخدم مرتبط بنفس UUID الخاص بـ Auth user. جدول public.users يلتزم بالأعمدة المطلوبة في الملف: id وfull_name وimage_link فقط.
6. أول موقع محفوظ اسمه Home ويحتوي إحداثيات latitude/longitude. لا PIN ولا حقل عنوان يدوي مطلوب لإكمال الإنشاء.
7. لا نحذف Auth user لمجرد أن صف الملف الشخصي غير موجود. هذا يعني أن الإعداد لم يكتمل، ويوجه المستخدم لإكماله.
8. دخول الهاتف يعتمد دائمًا على OTP إلى الرقم الحالي؛ فقدان الوصول للشريحة يمنع دخولًا جديدًا. لا توجد وسيلة استرداد لحساب الهاتف عند فقد الرقم في الإصدار الحالي؛ أي مسار مستقبلي يحتاج قرارًا وتصميمًا منفصلين. جلسة صحيحة موجودة على جهاز لا تُلغى تلقائيًا عند فقد الشريحة، وتستمر وفق عمر الجلسة حتى الخروج أو الإبطال أو انتهائها. حساب Google/Apple كذلك يعتمد على بقاء الوصول إلى حساب المزود، ما لم توجد هوية أخرى ربطها Supabase تلقائيًا.
9. أُلغي مفهوم الهوية الثانوية من المنتج بالكامل: لا شاشة أو use case لإضافة بريد/هاتف، ولا ربط أو فصل مزود يدويًا، ولا إضافة كلمة مرور إلى حساب OAuth. يظل Supabase وحده قادرًا على الربط التلقائي عند تطابق البريد الموثق، حسب القرار المؤكد أدناه. استعادة كلمة مرور Email + Password موجودة في التنفيذ الحالي؛ أما استرداد الحساب عند فقد وسيلة الدخول نفسها (الهاتف أو Google/Apple) فمؤجل.
10. قبول محمد مؤقتًا خطر إعادة تخصيص شركات الاتصالات لأرقام الهاتف: المالك الجديد للرقم قد يستقبل OTP الموجّه لحساب Auth القديم. يجب توضيح الخطر للمستخدم إلى أن يُصمم مسار استرداد مستقل لحساب الهاتف.

## 2. النطاق

### داخل التصميم والتنفيذ الأول

- التسجيل بالبريد أو رقم الهاتف، وتأكيد البريد، وتسجيل الدخول بالهاتف عبر OTP في كل مرة.
- تسجيل الدخول بالبريد وكلمة المرور، وبـ OTP للهاتف عند كل دخول، وبـ Google/Apple.
- إدارة كلمة المرور واستعادتها لحسابات البريد وكلمة المرور فقط من خلال Supabase Auth. الهاتف لا يستخدم كلمة مرور. لا نضيف طريقة دخول ثانية للحسابات ولا نضيف كلمة مرور لحساب Google/Apple.
- استعادة الجلسة وتجديدها وتسجيل الخروج.
- إعداد الاسم وصورة اختيارية وموقع Home.
- صورة الملف تُرفع إلى bucket عام اختير صراحةً؛ `image_link` يحمل الرابط العام. يظل رفع الصورة اختياريًا، وتقتصر صلاحيات الكتابة والحذف على مجلد المستخدم.
- التحقق من الملكية، RLS، وسياسات الوصول لبيانات الملف والموقع.
- حالات الحساب غير المكتمل، الأخطاء، التكرار، انتهاء الجلسة، ومحاولات OTP.
- بوابة بدء تشغيل تستعيد جلسة Supabase وتوجّه المستخدم إلى الدخول أو إكمال الملف أو وجهة Supabase المؤقتة بعد اكتمال الملف.
- وجهة Supabase مؤقتة تعرض بيانات الملف وموقع Home وتسجيل الخروج فقط. لا تستخدم HomeLayout أو HomeCubit الحاليين لأنهما يحمّلان Firebase.

### خارج النطاق حاليًا

- نقل أي بيانات أو حسابات موجودة.
- إعادة بناء كل مزايا التطبيق التي تعتمد حاليًا على Firebase.
- حذف حساب Auth مع تنظيف كل بياناته وملفاته. هذه العملية تحتاج مسارًا موثوقًا على الخادم، ولا يجوز وضع service_role في تطبيق Flutter.
- إعادة بناء الكتالوج والمفضلة والمحادثات والسلة والطلبات والحضور وغيرها. تظل هذه المزايا مؤجلة وغير متاحة من مسار مستخدم Supabase إلى أن يُعاد بناؤها بعقود Supabase مستقلة.

لو كانت مزايا Firebase القديمة ستُعاد لاحقًا، فستبدأ بياناتها فارغة للمستخدمين الجدد وتُحوّل كل ميزة على حدة إلى عقد Supabase مناسب. لن نمرر Supabase JWT إلى Firebase على افتراض أنه بديل صالح؛ التوكنان يصدران من نظامين مختلفين.

كل طلب REST يحدد صراحةً نوع الجلسة: طلبات Auth العامة تستخدم مفتاح المشروع العام فقط، وطلبات PostgREST/Storage للمستخدم الموثق تستخدم Supabase access token. لا نضع Firebase token أو Supabase token كـ Authorization افتراضي على Dio كله. عند وجود أنظمة متوازية أثناء التنفيذ، يحدد الطلب مالك التوكن بوضوح حتى لا يصل توكن من مزود إلى مزود آخر.

### نقاط التكامل التي ظهرت من مراجعة الكود الحالي

- تسجيل الدخول الحالي ما زال يستخدم Firebase Auth ثم يقرأ بيانات Firebase قبل اكتمال الدخول؛ لا يميز ملف Supabase المفقود كحالة إعداد ملف.
- إنشاء الحساب الحالي يكتب هوية Firebase وملف Firestore وصورة اختيارية، ثم يوجه إلى PIN. هذا التدفق لا يطابق المعمارية الجديدة وسيُستبدل من الصفر حسب طلب محمد؛ لا توجد بيانات أو حسابات لننقلها.
- Splash الحالي يعتمد أيضًا على تفضيلات محلية للحساب المحفوظ. التدفق الجديد يجعل refresh token الصالح هو دليل وجود الجلسة، ثم يتحقق من profile row؛ لا نستخدم `isLoggedIn` أو Remember Me لإثبات أن الجلسة ما زالت صالحة.
- بعد Auth الناجح، نقرأ `public.users` باستخدام access token المؤقت أولًا. إذا فشلت القراءة، نحاول إبطال الجلسة غير المحفوظة ونرجع فشل القراءة نفسه. إذا نجحت، نحفظ refresh token في التخزين الآمن؛ وجود profile وHome يحدد الوجهة، وغياب أي منهما يحدد Profile Setup. فشل القراءة لا يُعامل كصف مفقود، ولا ننتظر favorites أو بيانات ميزات أخرى لكي نعتبر Auth ناجحًا.
- `DioHelper` الحالي يضيف `AppConstants.accessToken` عند `UserAccessToken`، و`ExpiredTokenInterceptor` يجدد جلسات Firebase فقط. ممنوع تمرير Supabase access token عبر هذا المسار بالخطأ. سنستخدم `SpecialAccessToken` مع `apikey` صريح في Headers الطلب؛ هذا يضيف Bearer Supabase للطلب فقط من دون تفعيل تجديد Firebase أو تغيير السلوك المشترك.
- إعدادات التطبيق الحالية لا تحتوي على OAuth callback/deep link أو حزمة مخصصة لاستلامه؛ لذلك Google/Apple يحتاجان إعدادات منصة وروابط موثقة وحزمة مناسبة عند بدء التنفيذ.
- مسارات Session Management وUser Data الحالية مملوكة لتدفق Firebase؛ لا نغير عقودها أو نعيد استخدامها كسجل جلسة Supabase إلا بعد تحديد نطاق انتقال المزايا التابعة لها.
- البحث في المصدر وجد 57 ملفًا تعتمد على Firebase أو توكنه عبر authentication وprofile وcart وconversations وhome وغيرها. أكد محمد تنفيذ Auth/Profile الآن وتأجيل بقية المزايا. لا نمرر هوية أو JWT من Supabase إلى هذه الملفات، ولا نعلن أن هذه المزايا تعمل لحسابات Supabase.
- حزمة `authentication/session_management` الموجودة مستخدمة من تدفقات Firebase؛ لن نستبدلها في هذه المرحلة. جلسة Supabase لها حزمة مستقلة باسم `supabase_session_management` ومفاتيح Secure Storage منفصلة.
- الـ `DioHelper` يدعم `SpecialAccessToken` ورؤوسًا خاصة بالطلب من دون وسم `UserAccessToken` الخاص بتجديد Firebase؛ لذلك يمكن استخدامه مباشرةً لطلبات Supabase مع `apikey` صريح وBearer الخاص بجلسة Supabase عند الحاجة، من دون تغيير الترويسة الافتراضية أو توسيع سلوك Firebase.
- عند بدء التطبيق، نتجاوز Splash/Session Resolution الحاليين الخاصين بـ Firebase ونستخدم بوابة Supabase. نحتفظ بالتدفقات القديمة في مصدرها مؤقتًا، لكن لا نربطها بمسار Auth الجديد.

## 3. التدفق العام

Flutter Screen → Cubit + workflow handler → High-level Use Case → AuthenticationRepositoryAbstraction + SessionRepositoryAbstraction + UserProfileRepositoryAbstraction → REST data sources عبر Dio المركزي → Supabase Auth REST / PostgREST RPC / Storage.

- الـ Use Case ينسق فعل المستخدم الكامل بين العقود المالكة له، مثل تأكيد OTP ثم قراءة الملف الشخصي بجلسة مؤقتة ثم حفظ الجلسة بعد نجاح القراءة. إذا فشلت القراءة، يحاول إبطال الجلسة المؤقتة ويرجع الفشل الأصلي.
- كل Repository Implementation يتعامل مع عملياته ومصادره فقط؛ لا يستدعي Repository لميزة أخرى.
- Data تحتوي DTOs وطلبات REST وتحويلات الاستجابة. Domain يظل مستقلًا عن شكل رد Supabase. Presentation تعرض نتيجة مكتوبة النوع ولا تتعامل مع JSON أو endpoints.
- النتيجة تستخدم عقد المشروع المعتاد مثل Either<Failure, T>. غياب الملف الشخصي نتيجة حالة طبيعية منفصلة عن خطأ الشبكة أو RLS أو JSON التالف.

## 4. التسجيل والدخول بالبريد أو الهاتف

### تسجيل البريد وإنشاء الحساب

1. التحقق محليًا من الحقول المطلوبة وتطبيع البريد أو الرقم لصيغة موحدة؛ رقم الهاتف يُرسل بصيغة E.164.
2. تسجيل البريد وكلمة المرور يستخدم POST /auth/v1/signup. لا نضع كلمة المرور في user_metadata ولا نسجلها في logs.
3. تسجيل الهاتف يستخدم POST /auth/v1/otp مع create_user=true، دون كلمة مرور. نرسل country_code وcountry_key داخل بيانات metadata مع الطلب.
4. Supabase Auth يرسل OTP للتأكيد. لا ننشئ صف الملف الشخصي أو الموقع قبل تأكيد الهوية.
5. لا نفترض أن signup أنشأ جلسة؛ لو مطلوب التأكيد، نعرض انتظار OTP وإعادة الإرسال بعد cooldown.
6. الواجهة لا تكشف هل البريد/الرقم مسجل بالفعل؛ نعرض نتيجة محايدة لتقليل كشف الحسابات الموجودة.

في التسجيل برقم الهاتف، نرسل country_code وcountry_key ضمن user metadata بالطريقة الرسمية التي يدعمها Auth. هذه البيانات قابلة للتعديل من المستخدم، لذلك لا تُستخدم أبدًا للتفويض أو قرارات الأمان، ولا تُضاف إلى public.users.

### تأكيد البريد أو OTP الهاتف

- إرسال الرمز يتم من Auth، والتحقق يتم من POST /auth/v1/verify؛ تأكيد البريد يستخدم نوع signup، وOTP الهاتف يستخدم نوع sms.
- إعادة الإرسال تستخدم POST /auth/v1/resend مع احترام rate limits.
- OTP له عمر وعدد محاولات يحددهما Supabase وإعداد المشروع. لا نختلق مدة أو حدًا محليًا يوحي بضمان غير موجود.
- لأن OTP الهاتف مطلوب في كل دخول، يجب ضبط rate limits وحماية إعادة الإرسال لتقليل إساءة الاستخدام والتكلفة. واجهة CAPTCHA غير مدمجة في إصدار التطبيق الحالي؛ لا تفعّل CAPTCHA في إعداد Auth قبل إضافة token challenge إلى الواجهة وطلبات REST. خادم Auth يظل صاحب القرار النهائي عند حد الإرسال.
- عند النجاح، نفحص الاستجابة، ونقرأ الملف الشخصي بالـ access token المؤقت، ثم نحفظ الجلسة في مدير الجلسة الآمن. لو فشلت قراءة الملف، نحاول إبطال الجلسة المؤقتة ونرجع نفس Failure؛ لا نترك جلسة محفوظة خلف شاشة فشل.
- لا يقرأ التطبيق قائمة هويات إضافية ولا يبني عليها ميزة أو claim؛ ربط Supabase التلقائي يظل سلوكًا داخليًا لإكمال مصادقة OAuth فقط.

### تسجيل الدخول بالبريد وكلمة المرور

- POST /auth/v1/token?grant_type=password، بإرسال email مع password.
- البريد يجب أن يكون مؤكدًا حسب إعدادات Auth. فشل كلمة المرور ورسائل الخطأ لا تكشف وجود مستخدم بعينه.
- بعد نجاح Auth، نقرأ الملف الشخصي قبل حفظ الجلسة. الصف غير الموجود يعني Profile Setup Required؛ خطأ REST يظل خطأ مستقلًا، وتُبطل الجلسة المؤقتة best-effort بدل تحويل الخطأ إلى ملف فارغ.

### تسجيل الدخول بالهاتف وOTP

- كل محاولة دخول بالهاتف ترسل POST /auth/v1/otp مع create_user=false. لا يسمح مسار الدخول بإنشاء مستخدم جديد لمجرد كتابة رقم جديد.
- التحقق من الرمز يتم عبر POST /auth/v1/verify بالنوع sms. لا كلمة مرور، ولا دخول بالهاتف من دون امتلاك الرقم وقت تسجيل الدخول.
- استجابة /auth/v1/otp محايدة سواء كان الرقم موجودًا أم لا؛ الواجهة تقول «لو الرقم مسجل، هنبعت رمز» ولا تكشف وجود الحساب.
- OTP يثبت السيطرة الحالية على الرقم فقط، وليس أن المستخدم هو مالكه التاريخي؛ قد تعيد شركة الاتصالات تخصيص رقم متروك، وصاحبه الجديد قد يستقبل OTP لحساب مرتبط به. هذا خطر متبقٍ مقبول مؤقتًا بقرار محمد ويجب توضيحه للمستخدم.
- رقم جديد أو غير مسجل لا ينشئ حسابًا من شاشة الدخول. التسجيل منفصل ويستخدم create_user=true، ثم يتطلب تأكيد الرمز.
- لا يوجد حاليًا استرداد لحساب الهاتف عبر بريد بديل أو دعم إداري. طريقة استرداد مستقبلية خارج النطاق.

## 5. Google وApple دون Supabase SDK

المسار الموصى به هو OAuth من خلال متصفح النظام وPKCE:

1. التطبيق ينشئ code_verifier عشوائيًا قويًا وcode_challenge بطريقة S256، وينشئ state عشوائيًا منفصلًا.
2. يحفظ verifier وstate مؤقتًا في تخزين آمن، ويرفض أي callback لا يطابق state المتوقع أو redirect URI المسجل.
3. يفتح رابط Supabase Auth OAuth client: /auth/v1/authorize?provider=google أو provider=apple مع redirect_to وPKCE parameters.
4. Supabase يتولى تحويل المستخدم إلى Google/Apple ثم يرجعه إلى deep link موثوق في التطبيق ومعه authorization code.
5. التطبيق يرسل POST /auth/v1/token?grant_type=pkce مع auth_code وcode_verifier ويتحقق من شكل الاستجابة.
6. نقرأ ملف المستخدم بالجلسة المؤقتة؛ إذا فشلت القراءة نحاول إبطال الجلسة المؤقتة، وإذا نجحت نحفظ الجلسة. أول دخول عبر OAuth قد ينشئ Auth user بلا ملف، فيُعرض استكمال الاسم وHome.

هذا OAuth client flow عبر REST/متصفح، وليس OAuth server الخاص بـ Supabase ولا يحتاج supabase_flutter. لا نستخدم implicit flow ولا نخزن access token في رابط أو clipboard. يجب تسجيل deep link وredirect URI في إعدادات التطبيق وSupabase وقبول callbacks المتوقعة فقط.

هناك مسار Native يأخذ ID token من حزمة Google أو Apple ثم يرسله إلى Auth. لكنه يحتاج حزم مزود الهوية، وواجهة Auth REST الحالية تصف grant_type=id_token كتجريبي؛ لذلك لا نعتمده كخيار افتراضي قبل قرار واعٍ واختبار توافق موثق. وثائق Supabase نفسها تميز هذا المسار عن OAuth redirect.

## 6. عدم وجود إدارة ربط هويات في المنتج

- واجهة المنتج لا تحتوي إضافة/تبديل/فصل طريقة دخول، ولا تستخدم manual identity linking، ولا تضيف password لحساب Google/Apple.
- المستخدم يختار طريقة التسجيل الأولى: Email + Password أو Phone + OTP أو Google أو Apple. لا توجد في التطبيق إدارة لإضافة طريقة أخرى. فقدان رقم الهاتف يمنع تسجيل الدخول الجديد عبر ذلك الرقم؛ إذا لم يوجد ربط تلقائي آخر ولم تعد الجلسة الحالية صالحة، فالحساب غير قابل للاسترجاع في الإصدار الحالي.
- القرار المعتمد: نترك Supabase Auth يربط OAuth تلقائيًا عندما يطابق البريد الموثق حسابًا موجودًا. هذا سلوك داخلي موثق وليس ميزة اختيارية في الواجهة؛ وثائق Supabase لا تعرض إعدادًا لإيقافه. الربط اليدوي يظل غير مستخدم.
- جلسة هاتف موثقة ومفتوحة لا تُلغى تلقائيًا لمجرد فقد الشريحة؛ النظام لا يملك إشارة موثوقة بأن الهاتف فُقد. يظل الجهاز قادرًا على استخدام جلسته حتى تنتهي أو تُسجل الخروج، لكن أي دخول جديد بالهاتف يحتاج OTP من الرقم.
- الربط التلقائي لا يضمن أن كل طرق الدخول التي تخص الشخص نفسه تصل للحساب نفسه: حساب الهاتف الذي لا يحمل بريدًا مطابقًا لا يمكن ربطه تلقائيًا بتسجيل Google/Apple، وبريد Apple الخاص قد لا يطابق البريد المسجل سابقًا. في هذه الحالات قد ينشئ Auth حسابًا منفصلًا، والتطبيق لا يدمج الحسابين. نوضح هذا القيد للمستخدم قبل أن يختار طريقة مختلفة.
- إذا حاول مستخدم التسجيل بالبريد وكلمة مرور وبريده موثق أصلًا مع Google/Apple، قد يرجع Auth استجابة signup مبهمة بدون إنشاء حساب أو إرسال تأكيد. لا نعتبر الرد الظاهري إنشاء حساب جديد، ولا نضيف password بعد تسجيل OAuth. نوجه المستخدم لتسجيل الدخول برسالة محايدة دون كشف وجود حساب.
- لا ندمج حسابين لهما بريدان مختلفان، ولا نستدعي manual linking ولا ننشئ عملية دمج خاصة؛ طريقة تسجيل أخرى لا يربطها Supabase تلقائيًا تعني حسابًا منفصلًا.
- لا توجد آلية لاسترداد حساب الهاتف عند فقد الرقم، أو حساب Google/Apple عند فقد الوصول لمزود الهوية، ولا يوجد دعم إداري في المرحلة الحالية. استعادة كلمة مرور البريد موجودة لحساب Email + Password فقط ولا تضيف طريقة دخول إلى حساب OAuth.
- قبل تحديث كلمة المرور بعد OTP recovery، نتحقق من قائمة providers التي يديرها Supabase في `app_metadata`؛ لا نسمح لمسار استعادة البريد بإضافة password identity لحساب OAuth-only. إذا لم توجد هوية email، لا نحفظ جلسة recovery ونحاول إبطالها. حتى عند نجاح التحديث، لا تُحفظ الجلسة إلا بعد نجاح قراءة الملف الشخصي.

## 7. الجلسة والتخزين

مدير الجلسة هو المالك الوحيد للتوكنات:

- access token يبقى في الذاكرة قدر الإمكان؛ refresh token فقط هو ما يحتاج تخزينًا محليًا محميًا.
- استخدام abstraction التخزين الآمن المعتمد بالمشروع، ومراجعة إعداداته على Android وiOS قبل التنفيذ. لا نخزن refresh token في SharedPreferences أو logs أو crash reports.
- لكل استجابة Auth نتحقق من access_token وrefresh_token وexpires_in وuser.id والأنواع المطلوبة قبل اعتمادها.
- مفاتيح PKCE وstate تستخدم لمعاملة OAuth واحدة. التطبيق يمسحها بعد callback أو الإلغاء؛ لو فشل المسح بعد تبادل code ناجح، يحتفظ بالجلسة الصحيحة ولا يعرضها للفقد، وتُستبدل المفاتيح عند بدء محاولة OAuth التالية.
- عند بدء التطبيق، نقرأ refresh token ونستعيد الجلسة باستدعاء POST /auth/v1/token?grant_type=refresh_token. إذا فشل بسبب إبطال/انتهاء الجلسة، نمسح بيانات الجلسة ونعرض تسجيل الدخول؛ إذا كان الفشل مؤقتًا فلا نمسحها كأنها ملغاة.
- Supabase يدوّر refresh tokens. لذلك يجب أن يكون التجديد عملية واحدة متسلسلة لكل جلسة: لا نرسل نفس refresh token بالتوازي، ونكتب refresh token الجديد قبل السماح بطلب تجديد آخر. كل طلب محمي يقرأ access token الحالي من نفس المالك.
- قبل استدعاءات الملف الشخصي، يطلب الـuse case جلسة صالحة من Session Management. لا يوجد في هذه المرحلة interceptor عام يعيد كل طلب محمي تلقائيًا بعد 401؛ الفشل يظل ظاهرًا للـworkflow كي لا يعاد تنفيذ كتابة ذات نتيجة مبهمة.
- تسجيل الخروج الافتراضي يطلب `scope=local` صراحةً حتى يخرج الجهاز الحالي فقط، ثم يمسح المفاتيح المحلية في كل الأحوال ويحدث الحالة إلى signed out. لو الشبكة غير متاحة، يكتمل الخروج المحلي لكن قد تظل جلسة الخادم قابلة للتجديد من أي refresh token مسروق سابقًا؛ لا نزعم إبطالًا عن بُعد لم يصل تأكيده. لا يغلق مدير الجلسة Cubits أو repositories لا يملكها.

## 8. الملف الشخصي والموقع

### مخطط مبدئي

public.users:

- id UUID primary key ويرتبط بـ auth.users.id مع ON DELETE CASCADE.
- full_name نص مطلوب.
- image_link نص اختياري يحتوي URL الصورة فقط، وليس بيانات الصورة الثنائية.
- لا نضيف email أو phone أو حقول الدولة أو الموقع أو PIN أو completed إلى هذا الجدول.

public.user_locations:

- id UUID مولد تلقائيًا وهو المفتاح الأساسي.
- user_id UUID ويرتبط بصف public.users.
- name نص؛ أول موقع مطلوب اسمه Home. المستخدم يقدر يضيف مواقع أخرى مثل Work لاحقًا.
- latitude وlongitude مع قيود تمنع القيم خارج النطاق.
- لا نخزن عنوانًا مكتوبًا يدويًا ولا نضع المواقع كـ JSON داخل users.
- لا رقم PIN ولا عنوان أو بيانات موقع إضافية غير مطلوبة.

الصورة تُرفع إلى bucket عام باسم `avatars` كخطوة منفصلة، ويُحفظ رابطها العام في `image_link`. لا نخزن image binary داخل الجدول. وافق محمد صراحة على أن الصورة العامة هي السلوك المطلوب. قراءة bucket عامة فقط؛ رفع الملفات وتعديلها وحذفها مقيد بمجلد Auth UID الخاص بالمستخدم. لا نسمح بتغيير روابط أو ملفات مستخدم آخر.

لا نضيف created_at أو updated_at أو أي أعمدة إضافية للجداول قبل إثبات الحاجة والحصول على موافقة؛ الملف المرجعي يقيد public.users بالأعمدة الثلاثة أعلاه.

### إنشاء الملف الأول

- حساب البريد/الهاتف لا ينشئ الملف قبل نجاح التأكيد؛ OAuth ينشئه بعد أول جلسة موثقة.
- تطبيق Flutter يستدعي RPC واحدة مثل complete_my_profile، تحتوي الاسم والإحداثيات ورابط الصورة الاختياري. الدالة تستخرج user_id من auth.uid() ولا تقبل user_id من العميل.
- لأن إنشاء صف users يجب ألا يتم من طلب منفصل يتجاوز Home، نسحب صلاحية INSERT المباشرة على public.users ونسمح بإنشائه عبر RPC فقط. تكون RPC `SECURITY DEFINER` مع `search_path = ''`، وتأهيل كل الجداول بالـ schema، وفحص auth.uid() والقيم، ومنح EXECUTE لـ authenticated فقط بعد سحبها من PUBLIC وanon. لا تستخدم SQL ديناميكيًا ولا تقرأ بيانات مستخدم آخر.
- RPC تنشئ users وHome location في transaction واحدة؛ نجاحها يعني اكتمال الاثنين، وفشلها يعني rollback للاثنين. نضيف قيدًا فريدًا جزئيًا يضمن Home واحدًا لكل user. إعادة المحاولة بعد timeout لا تنشئ صفوفًا مكررة؛ إذا كان الملف موجودًا، ترجع الدالة الحالة الموجودة دون استبدال الاسم أو الموقع المرسلَين بصمت، ثم يعيد العميل قراءتها.
- وجود صف users وحده هو المصدر الوحيد لإكمال الملف؛ لا نضيف عمود completed أو claim أو نسخة ثانية من حالة الإكمال.
- نبقي RLS لتقييد قراءة المستخدم لصفه ومواقعه. في النسخة الأولى لا توجد واجهة أو صلاحية REST لتعديل الاسم أو الصورة أو الموقع؛ إنشاء profile وHome يمر عبر RPC. إذا كان profile موجودًا من دون Home، لا نستنتج أن الإعداد مكتمل بلا فحص للموقع.
- شاشة Complete Profile تجمع الاسم الكامل الإلزامي، موقعًا واحدًا على الأقل مختارًا من الخريطة، وصورة اختيارية فقط. يمكن تخطي الصورة، لكن لا يمكن إكمال الملف بلا اسم وموقع.
- التنفيذ الأول يقرأ الملف والموقع وينشئ الملف الأول وHome ذريًا. تعديل الاسم والصورة وإضافة/تعديل/حذف مواقع أخرى تبقى خارج نطاق النسخة الأولى؛ أي تنفيذ لها يحتاج عقدًا واضحًا وصلاحية ضيقة محمية بملكية المستخدم وRLS. عدم وجود profile ليس إذنًا لحذف Auth user.
- لو اختار المستخدم صورة وفشل الرفع، نعرض الخطأ ونسمح بإعادة المحاولة أو المتابعة بلا صورة. بعد الرفع نمرر public URL إلى RPC. إذا فشلت RPC برد رفض مؤكد، نحاول حذف الملف ونحافظ على الفشل الأصلي؛ أما النتيجة المبهمة مثل timeout فنحتفظ بالملف لاحتمال أن قاعدة البيانات حفظت رابطه بالفعل. هذا تعويض best-effort وليس معاملة ذرية مع Storage، وقد يترك ملفًا يتيمًا عند فشل RPC فعلي غير معلوم. لا نخزن صورة binary في Postgres.

## 9. RLS والخصوصية

- تفعيل RLS على كل جداول public المعنية ومنح الأدوار أقل صلاحية ممكنة.
- صاحب الجلسة يقرأ صفه وموقعه فقط؛ الشرط يعتمد على auth.uid() = id/user_id. لا يمنح الإصدار الحالي العميل صلاحيات INSERT أو UPDATE أو DELETE مباشرة على `user_locations`.
- إنشاء صف الملف وموقع Home يتم من خلال `complete_my_profile` فقط. تعديل الموقع أو إضافة مواقع أخرى تحتاج عقدًا/إجراءً موثوقًا جديدًا ومراجعة صلاحيات قبل فتحها.
- لا توجد قراءة عامة لجدول users ولا user_locations. لا نعتمد على إخفاء زر في الواجهة كوسيلة حماية.
- بيانات المحادثة تحتاج عرضًا محدودًا للاسم والصورة فقط. التصميم المقترح يسمح بذلك للأشخاص الذين يثبت عضويتهم في نفس المحادثة عبر RPC ضيقة، ولا يعرض الإحداثيات أو البريد أو الهاتف أو بيانات Auth.
- أي دالة أو view تتجاوز RLS يجب أن تكون لها مراجعة أمنية مستقلة واختبار أن المستخدم لا يطلب بيانات أشخاص خارج العلاقة المسموحة.
- لا نضع Supabase secret/service_role key في التطبيق. مفتاح publishable/anon ليس بديلًا عن RLS ولا يمنح حقًا لقراءة الصفوف المحمية.

## 10. Auth Hooks والبريد والرسائل

التنفيذ المختار هو Send Email Hook وSend SMS Hook مع Edge Functions في `supabase/functions/send-email` و`supabase/functions/send-sms`. تستخدم الأولى EmailJS والثانية YCloud عبر REST. الدالتان منشورتان، والـHooks مفعّلة في Dashboard، وأسرار التوقيع ومفاتيح المزودين محفوظة في Supabase Edge Function Secrets فقط. قيم EmailJS وYCloud لم تُعرض ولم تدخل المصدر أو Git. أثناء فحص إعدادات Hooks أظهرت طبقة الوصول قيم سرّي التوقيع كنص رغم إخفائهما بصريًا؛ لم تُنسخ القيم إلى المصدر أو التوثيق. قرر المستخدم الإبقاء على الأسرار الحالية وعدم تدويرها أو إنشاء غيرها الآن، وسيتولى استبدالها بنفسه بعد تشغيل النظام. عند التدوير يجب تحديث السر في إعداد الـHook وEdge Function Secret المطابق معًا. لم نرسل رسالة حقيقية؛ لذلك إعداد القالب وقبول YCloud لقيمة senderId ونجاح التسليم ما زالت غير متحققة حيًا. مفاتيح المزود لا تدخل التطبيق أو Git. التفاصيل الحالية في `README.md`.

Hook الإرسال يستقبل OTP نفسه، لذلك يرسله مباشرة للمزود دون تسجيله أو حفظه أو إرساله إلى analytics. نتحقق من توقيع طلب Hook باستخدام السر المخصص، ونرفض الطلبات غير الموثوقة. Supabase Auth يظل المسؤول عن إنشاء OTP والتحقق منه وانتهاء صلاحيته. حد HTTP Hook خمس ثوانٍ حاليًا (وPostgres Hook ثانيتان)؛ فشل Hook قد يمنع إكمال طلب المصادقة، وAuth Hooks ما زالت مصنفة Beta في صفحة الميزات الرسمية.


## 11. حالات الاستخدام والنتائج

النتائج المتوقعة تتضمن، بحسب الفعل:

- VerificationRequired.
- SignedIn مع User ID وجلسة محفوظة.
- ProfileRequired.
- ProfileReady مع UserProfile وHome location.
- InvalidCredentials أو InvalidOtp.
- RateLimited مع وقت انتظار إن أعاده الخادم.
- NetworkFailure أو ServiceFailure أو StorageFailure.
- InvalidResponse للـ JSON الناقص/المختلف.
- SessionExpired عند رفض refresh token.
- OAuthCancelled أو OAuthCallbackInvalid عند رفض المستخدم/فشل state.

نفصل الحالة الفارغة عن الخطأ: استعلام profile يرجع [] = ProfileRequired؛ استجابة 401 = جلسة تحتاج تجديدًا؛ 403 = سياسة وصول أو صلاحية؛ timeout = شبكة؛ وJSON غير صحيح = InvalidResponse. لا نستخدم empty model أو حذف الحساب كحل احتياطي.

## 12. مسارات REST الرئيسية

| العملية | مسار Supabase REST |
| --- | --- |
| تسجيل البريد وكلمة المرور | POST /auth/v1/signup |
| بدء تسجيل الهاتف (create_user=true) | POST /auth/v1/otp |
| دخول الهاتف وإرسال OTP (create_user=false) | POST /auth/v1/otp |
| تسجيل دخول البريد وكلمة المرور | POST /auth/v1/token?grant_type=password |
| بدء استعادة كلمة مرور Email + Password | POST /auth/v1/recover |
| تأكيد رمز الاستعادة واعتماد كلمة المرور الجديدة | POST /auth/v1/verify ثم PUT /auth/v1/user |
| تأكيد البريد/الهاتف | POST /auth/v1/verify |
| إعادة إرسال تأكيد البريد أو SMS قائم | POST /auth/v1/resend |
| بدء Google/Apple OAuth | فتح /auth/v1/authorize?provider=... في متصفح النظام |
| إنهاء OAuth PKCE | POST /auth/v1/token?grant_type=pkce |
| تجديد جلسة | POST /auth/v1/token?grant_type=refresh_token |
| تسجيل الخروج | POST /auth/v1/logout |
| الملف الشخصي | REST على /rest/v1/users |
| إنشاء profile + Home ذريًا | POST /rest/v1/rpc/complete_my_profile |

كل endpoint ومخطط JSON النهائي يجب التحقق منه أثناء التنفيذ من نسخة Supabase Auth API والإعدادات الفعلية، مع DTOs واختبارات fake. الجدول هنا حدود معمارية وليس وصفة إعداد إنتاج.

## 13. هيكل الحزم المقترح

الأسماء مبدئية، والطبقات موجودة فقط حيث توجد مسؤولية فعلية:

```text
lib/user/features/authentication/account_access/
  data/
    data_source/remote/
      remote_data_source_abstraction.dart
      remote_data_source_implementation.dart
    models/
    repository_implementation/
    data.dart
  domain/
    entities/
    repository_abstraction/
    use_cases/
    domain.dart
  presentation/
    controller/
      handlers/
    screen/
    presentation.dart
  feature_dependency_injection.dart
  feature.dart

lib/user/features/authentication/supabase_session_management/
  data/
    data_source/local/
    data_source/remote/
    models/
    repository_implementation/
    data.dart
  domain/
    entities/
    repository_abstraction/
    use_cases/
    domain.dart
  feature_dependency_injection.dart
  feature.dart

lib/user/core/features/user_profile/
  data/
    data_source/remote/
    models/
    repository_implementation/
    data.dart
  domain/
    entities/
    repository_abstraction/
    use_cases/
    domain.dart
  presentation/
    controller/
    screen/
    presentation.dart
  feature_dependency_injection.dart
  feature.dart
```

- Account Access يملك Auth REST، OTP، البريد وكلمة المرور، OAuth، وكلمات مرور البريد. حالات OTP وOAuth المنفصلة ترجع نتائج typed؛ النجاح الموثق يُنسق مع Session Management لحفظ الجلسة، ومع User Profile لمعرفة إن كان الملف موجودًا.
- Use cases الأساسية: طلب تسجيل البريد، طلب OTP لتسجيل الهاتف، دخول البريد بكلمة مرور، طلب OTP لدخول الهاتف، تأكيد OTP، إكمال OAuth PKCE، وبدء/إكمال استعادة كلمة مرور البريد. لا use case لإضافة أو فصل identity.
- Supabase Session Management يملك تخزين refresh token واستعادته وتجديده وتسجيل الخروج. Remote source يتعامل مع Auth token/logout endpoints؛ Local source يستخدم secure storage. مفتاح Supabase يكون منفصلًا عن مفاتيح Firebase الحالية وعن `authentication/session_management` القائم.
- User Profile يملك قراءة profile وlocations وإنشاء profile + Home ذريًا ورفع الصورة الاختيارية إلى bucket عام. لا نضيف Local source حتى يوجد cache/local behavior مطلوب فعلًا.
- Account Access يعتمد على عقود Supabase Session Management وUser Profile عند تنسيق الدخول؛ تُعاد تصدير العقود من ملفات رفيعة في Domain عند الحاجة، ولا تتكرر ملكية repository أو use case.
- Presentation فيها `AccountAccessCubit` منسقًا، مع handlers منفصلة للتدفق ذي المسؤولية الحقيقية: البريد/كلمة المرور، الهاتف وOTP، وOAuth. Profile Setup له controller في User Profile. حالات الانتظار للتحقق، والملف المطلوب، والملف الجاهز تكون typed؛ `BlocListener` ينفذ الانتقال بعد نجاح workflow، ولا يوجد navigation في `build` أو داخل Cubit.
- كل request يملكه handler يحتفظ بـ CancelToken خاص به؛ نمنع duplicate submit وstale result وemit بعد الإغلاق. الواجهات تستخدم نظام التصميم الموجود، مع states للتحميل والفشل وإعادة المحاولة واختيار الموقع، وتسمح بتخطي الصورة الاختيارية.
- يضيف Account Access بوابة بدء التشغيل وواجهة Sign in/Sign up/OTP. الملف الشخصي غير المكتمل يذهب لشاشة Profile Setup؛ الملف الجاهز يذهب إلى `SupabaseHomeScreen` مؤقتة مستقلة عن HomeLayout.
- تسجيل DI يتم بعد shared Dio/storage/token infrastructure، ثم Supabase Session Management وUser Profile، ثم Account Access. لا يُسجل Service Role في التطبيق.
- لا تُحقن `SupabaseSession` أو `SupabaseUserProfile` في AppCubit أو Firebase repositories. لا يستخدم المسار الجديد `AppConstants.user` أو Firebase presence.
- خريطة اختيار الموقع الحالية يمكن إعادة استخدامها فقط كمنتقي إحداثيات محلي، من دون حفظ Firebase أو PIN. تُمرر `latitude` و`longitude` إلى RPC إنشاء الملف؛ اسم الموقع الثابت في هذه المرحلة هو Home.
- بدء التطبيق يتجه إلى Supabase Auth Gate. التدفقات الحالية الخاصة بـ Firebase لا تُشغّل لتقرير حالة Supabase ولا تُستخدم بعد Auth/Profile الجديد.

## 14. قرارات التنفيذ المؤكدة والمفاضلات المؤجلة

- أكد محمد أن التنفيذ الحالي Auth/Profile فقط، وباقي مزايا Firebase لاحقًا؛ لا نقل لحسابات أو بيانات. لا حاجة لتوسيع هذه المرحلة إلى ملفات Firebase الـ57.
- يعتمد OAuth عبر متصفح النظام وPKCE كخيار التنفيذ الافتراضي لتدفق REST. يضيف callback قيمة `state` في query؛ لذلك تحتوي قائمة redirect في Supabase على النمط `com.example.shopping.auth://callback?state=*`، كما أن Site URL مضبوط على callback التطبيق. إعداد Google/Apple في Supabase ولوحات المزود ما زال مؤجلًا حتى توفر بيانات الاعتماد، لذلك لم يحدث اختبار دخول حي.
- إعداد البريد وSMS مطبق: Edge Functions تستخدم EmailJS وYCloud، وAuth Hooks مفعّلة ومربوطة بها، وأسرار المزود والتوقيع محفوظة في Supabase. إعداد Twilio المباشر لا يُستخدم لأن Send SMS Hook يحل محله. لم يُختبر إرسال OTP حيًا، لذلك ما زال يلزم التحقق من قالب EmailJS وقبول YCloud لقيمة senderId ووصول الرسالة عند اختبار مصرح به.
- تُؤجل سياسة عرض الاسم بين مستخدمين إلى إعادة بناء المحادثات؛ في هذه المرحلة لا توجد قراءة عامة لملفات المستخدمين ولا وصول لمواقع الآخرين. الصورة وحدها عامة كما طلب محمد.
- الصورة اختيارية؛ عند اختيارها تُرفع إلى bucket `avatars` عام، ويُحفظ رابطها في `image_link`. الإحداثيات وباقي حقول الملف تظل خلف RLS.
- لا نستخدم Supabase URL أو publishable key افتراضيًا غير موثق في الكود. يُحقنان من إعداد التطبيق عند توفير بيانات المشروع، بينما يظل service_role خارج التطبيق تمامًا.

## 15. مراجع Supabase الرسمية

- [Supabase Auth REST API OpenAPI](https://github.com/supabase/auth/blob/master/openapi.yaml)
- [Password-based Auth](https://supabase.com/docs/guides/auth/passwords)
- [Phone Auth وREST OTP examples](https://supabase.com/docs/guides/auth/phone-login)
- [Auth rate limits](https://supabase.com/docs/guides/auth/rate-limits)
- [Phone and password security note](https://supabase.com/docs/guides/auth/passwords#with-phone)
- [PKCE flow](https://supabase.com/docs/guides/auth/sessions/pkce-flow)
- [Sessions وrefresh tokens](https://supabase.com/docs/guides/auth/sessions)
- [Sign-out scopes](https://supabase.com/docs/guides/auth/signout)
- [Identity linking وحالته Beta](https://supabase.com/docs/guides/auth/auth-identity-linking)
- [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Database functions وRPC](https://supabase.com/docs/guides/database/functions)
- [Storage access control](https://supabase.com/docs/guides/storage/security/access-control)
- [Auth Hooks](https://supabase.com/docs/guides/auth/auth-hooks)
- [Supabase Send SMS Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-sms-hook)
- [Supabase Send Email Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-email-hook)
