# مخطط تدفق Authentication

المخطط يوضح التدفق المعتمد على مستوى التطبيق. تفاصيل الحالات والأخطاء موجودة في [كتالوج السيناريوهات](authentication_use_case_scenarios.md).

```mermaid
flowchart TD
    A([فتح التطبيق]) --> B{Onboarding مكتمل؟}
    B -- لا --> ONB[Onboarding]
    B -- نعم --> C{علامة الدخول true والتوكنان الحاليان موجودان؟}
    C -- نعم --> HOME[Home بعد قرار استعادة الجلسة]
    C -- لا --> CLEAN[تنظيف الجلسة المؤقتة أو غير المكتملة]
    CLEAN --> D{يوجد حساب Remember Me؟}
    D -- نعم --> REM[صفحة الحساب المحفوظ]
    D -- لا --> AUTH[Login / Create Account]
    REM --> E{اختيار المستخدم}
    E -- Continue --> RF[تحديث Refresh Token المحفوظ]
    RF -- صالح --> ACT[تفعيل الحساب كجلسة حالية]
    ACT --> HOME
    RF -- مؤقتًا فشل --> RETRY[إبقاء الحساب المحفوظ وإتاحة المحاولة]
    RF -- منتهي/مرفوض --> DROP[حذف الحساب المحفوظ غير الصالح]
    DROP --> AUTH
    E -- Use another account --> AUTH
    E -- Remove saved account --> DEL[حذف Remember Me ثم تنظيف الحالية؛ تستخدم من شاشة الحساب المحفوظ]
    DEL --> AUTH

    AUTH --> F{اختيار المستخدم}
    F -- Create Account --> SIGNUP[إدخال البريد وكلمة المرور]
    SIGNUP --> VALID1{المدخلات صالحة؟}
    VALID1 -- لا --> ERR1[أخطاء حقول دون طلب]
    ERR1 --> SIGNUP
    VALID1 -- نعم --> SIGNUPREQ[REST: POST /auth/v1/signup]
    SIGNUPREQ -- خطأ صريح: البريد مستخدم --> DUPLICATE[عرض أن البريد مستخدم؛ Login مع حفظ البريد]
    SIGNUPREQ -- بيانات User، حقيقية أو مخفية --> OTPMAIL[شاشة Verification؛ نص إنجليزي ثابت لا يعتمد على البيانات]
    OTPMAIL --> SIGNUPOTP{OTP صحيح وساري؟}
    SIGNUPOTP -- لا --> OTPERR[خطأ OTP / إعادة الإرسال حسب الحدود]
    OTPERR --> OTPMAIL
    SIGNUPOTP -- نعم --> SAVEVERIFY[حفظ الجلسة وعلامة الدخول وقاعدة Remember Me]
    SAVEVERIFY --> HOME

    F -- Login --> LOGIN[إدخال البريد وكلمة المرور]
    LOGIN --> VALID2{المدخلات صالحة؟}
    VALID2 -- لا --> ERR2[أخطاء حقول دون طلب]
    ERR2 --> LOGIN
    VALID2 -- نعم --> LOGINREQ[REST: POST /auth/v1/token?grant_type=password]
    LOGINREQ -- بريد غير مؤكد --> RESEND[إعادة إرسال تأكيد التسجيل]
    RESEND --> LOGIN
    LOGINREQ -- بيانات غير صحيحة --> ERRLOGIN[رسالة موحدة لبيانات الدخول]
    ERRLOGIN --> LOGIN
    LOGINREQ -- نجاح --> SAVEL[حفظ الجلسة الحالية]
    SAVEL --> RM{Remember Me مفعّل؟}
    RM -- نعم --> SAVEBOTH[استبدال الجلسة الحالية والمحفوظة]
    RM -- لا --> SAVEACTIVE[حفظ الحالية فقط والحفاظ على المحفوظة]
    SAVEBOTH --> HOME
    SAVEACTIVE --> HOME

    F -- نسيت كلمة المرور --> REC[إدخال البريد]
    REC --> VALID3{البريد صالح؟}
    VALID3 -- لا --> ERR3[خطأ حقل دون طلب]
    ERR3 --> REC
    VALID3 -- نعم --> RECREQ[REST: POST /auth/v1/recover]
    RECREQ -- خطأ إرسال/حد خدمة --> ERRREC[عرض خطأ إرسال واضح]
    ERRREC --> REC
    RECREQ -- نجاح عام --> RECOTP[شاشة Recovery Verification؛ النص الإنجليزي الثابت نفسه]
    RECOTP --> VALIDOTP{OTP صحيح وساري؟}
    VALIDOTP -- لا --> OTPERR2[خطأ الرمز / طلب كود جديد]
    OTPERR2 --> RECOTP
    VALIDOTP -- نعم --> TEMP[جلسة Recovery مؤقتة؛ لا تعتبر Login]
    TEMP --> NEWPASS[إدخال كلمة مرور جديدة وتأكيدها]
    NEWPASS --> MATCH{كلمتا المرور متطابقتان والسياسة مقبولة؟}
    MATCH -- لا --> NEWPASS
    MATCH -- نعم --> RESET[REST: PUT /auth/v1/user باستخدام Recovery Access Token]
    RESET -- فشل --> RESETERR[عرض فشل دون ادعاء تغيير كلمة المرور]
    RESETERR --> NEWPASS
    RESET -- نجاح --> CLEARREC[مسح التوكنات المؤقتة والإبقاء على المستخدم خارج الحساب]
    CLEARREC --> LOGIN

    F -- Continue as a Guest --> GUESTREQ[REST: Anonymous Signup]
    GUESTREQ -- فشل --> GUESTERR[خطأ واضح والبقاء في Authentication]
    GUESTREQ -- نجاح --> GUEST[جلسة مؤقتة للقراءة المسموحة]
    GUEST --> GHOME[استكشاف Home دون isLoggedIn أو Remember Me]
    GHOME --> RESTART[إغلاق التطبيق وإعادة فتحه]
    RESTART --> A

    HOME --> LOGOUT[Logout]
    GHOME --> LOGOUT
    LOGOUT --> LOCALCLEAN[تنظيف الجلسة النشطة محليًا؛ الحفاظ على Remember Me]
    LOCALCLEAN --> AUTH
```

## ملاحظات قراءة المخطط

- `/recover` لا يكشف هل البريد موجود؛ فرع «نجاح عام» قد يعني إرسالًا حقيقيًا أو لا إرسال. لهذا لا نعرض تأكيدًا قاطعًا لوصول الرسالة.
- الحساب غير المؤكد يمكنه تلقي Recovery OTP؛ تأكيد Recovery قد يؤكد البريد ويمسح كلمة المرور السابقة غير المؤكدة قبل أن يضع المستخدم كلمة مرور جديدة.
- `Home` في الرسم نقطة ما بعد نجاح Authentication فقط. جلب بيانات Home وإكمال Profile خارج حدود هذا المخطط.
- صلاحية Guest للقراءة فقط يجب فرضها في RLS/الخادم، وليس في الواجهة وحدها.
