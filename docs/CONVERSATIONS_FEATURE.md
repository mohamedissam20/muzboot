# محادثات التطبيق

هذا الدليل يشرح تنفيذ المحادثات المباشرة في المشروع: مكان تخزين البيانات، كيف تُرسل وتُحمّل الرسائل، كيف تعمل مؤشرات الاستلام والقراءة والكتابة والحضور، وأين يوجد كل جزء في الكود.

النطاق الحالي هو محادثة نصية بين مستخدمين. تحفظ الرسائل الصادرة محليًا في SQLite إلى أن يؤكد الخادم استلامها؛ لذلك تبقى الرسالة الفاشلة قابلة لإعادة المحاولة يدويًا بعد إغلاق الشاشة أو التطبيق. لا يعيد التطبيق إرسال الرسائل الفاشلة تلقائيًا.

## 1. الصورة العامة

عندما يرسل A رسالة إلى B:

1. تظهر الرسالة فورًا عند A مع مؤشر إرسال.
2. تُكتب نسخة الرسالة مرة واحدة في صندوق B داخل Realtime Database.
3. يتحدث ملخص المحادثة عند الطرفين، ويزيد عدد غير المقروء عند B.
4. عندما يستقبل B الرسالة، يكتب التطبيق وقت الاستلام.
5. عندما يفتح B المحادثة عند آخرها، يكتب التطبيق أنها قُرئت.
6. يستقبل A تحديثات الاستلام والقراءة من نفس سجل الرسالة.

    A يرسل
      └─> chats/userChats/B/CONVERSATION/messages/A/MESSAGE
           ├─> B يستقبل عبر stream
           ├─> B يحدّث deliveredAt و isSeen
           └─> A يتابع تحديثات حالتها من هذا السجل

## 2. شكل البيانات في Firebase

### ملخصات المحادثات

لكل مستخدم قائمة مستقلة بملخصات محادثاته:

    chats/conversationsByUser/USER_ID/CONVERSATION_ID

مثال:

    {
      "type": "direct",
      "lastActivityAt": 1791650000000,
      "otherUserId": "OTHER_USER_ID",
      "lastMessage": {
        "content": "Hello 👋",
        "senderId": "USER_ID",
        "createdAt": 1791650000000
      },
      "unreadCount": 0
    }

هذه البيانات تكفي لعرض قائمة المحادثات من غير تحميل سجل الرسائل كله. يستخدم التطبيق اسم وصورة الطرف الآخر من بيانات المستخدمين، ويحمّلها عند الحاجة.

### بيانات المحادثة العامة

    chats/conversations/CONVERSATION_ID

تحتوي على نوع المحادثة، منشئها، أعضائها، وحالة الكتابة:

    {
      "type": "direct",
      "createdAt": 1791650000000,
      "createdBy": "USER_A",
      "members": {
        "USER_A": { "role": "member", "joinedAt": 1791650000000 },
        "USER_B": { "role": "member", "joinedAt": 1791650000000 }
      },
      "typing": {
        "USER_A": { "lastTypingAt": 1791650000000 },
        "USER_B": { "lastTypingAt": 0 }
      }
    }

### سجل الرسائل: نسخة واحدة

الرسالة تُخزّن عند المستلم، تحت مجلد مرسلها:

    chats/userChats/RECIPIENT_ID/CONVERSATION_ID/messages/SENDER_ID/MESSAGE_ID

إذا أرسل A إلى B، يكون المسار:

    chats/userChats/B/CONVERSATION_ID/messages/A/MESSAGE_ID

مثال سجل الرسالة:

    {
      "content": "Hello 👋",
      "type": "text",
      "senderId": "USER_A",
      "createdAt": 1791650000000,
      "submittedAt": 1791650000100,
      "deliveredAt": 1791650000200,
      "isSeen": false
    }

يُكتب سجل الرسالة أولًا من دون deliveredAt. صفحات الرسائل الواردة تستبعد هذه السجلات حتى يسجل تطبيق المستلم deliveredAt؛ والرسالة الواردة عبر stream لا تظهر في سجل المحادثة قبل وصول تحديث deliveredAt. يقرأ المرسل تحديث الحالة من السجل نفسه. لا يوجد مجلد رسائل مكرر تحت conversations.

### الحضور

    chats/presence/USER_ID/lastSeen

يُخزّن وقت آخر نبضة فقط؛ لا توجد قيمة online ثابتة.

## 3. معنى الأوقات وترتيب الرسائل

| الحقل | معناه | استخدامه |
|---|---|---|
| createdAt | وقت كتابة المرسل للرسالة على جهازه | ترتيب الرسائل وسجل الصفحات التاريخية |
| submittedAt | وقت قبول قاعدة البيانات للرسالة | التقاط الرسائل الجديدة واستعادة ما فات بعد الانقطاع |
| deliveredAt | وقت تسجيل تطبيق المستلم لوصول الرسالة، بتوقيت جهازه | ترتيب وصفحات الرسائل الواردة، وحالة الاستلام |
| lastActivityAt | وقت آخر نشاط للمحادثة من الخادم | ترتيب قائمة المحادثات |

ترتب الشاشة رسائل المستخدم حسب createdAt والرسائل الواردة حسب deliveredAt. يكتب جهاز المستلم deliveredAt بتوقيته المحلي، ويجعل التطبيق التوقيتات المحلية الجديدة متزايدة عن أحدث رسالة محلية ظاهرة. بذلك تقارن الشاشة توقيتين سجلهما الجهاز نفسه؛ وتظل submittedAt بتوقيت Firebase مخصصة للاستريم واستدراك الرسائل بعد الانقطاع.

## 4. فتح المحادثة وتحميل الرسائل

تظهر قائمة المحادثات كفرع في التنقل الرئيسي. عند الضغط على محادثة، يمرّر التطبيق معرّف المحادثة والطرف الآخر واسمه وصورته إلى شاشة الشات؛ لذلك لا تحتاج الشاشة لطلب هذه البيانات مرة ثانية. تعريف المسارات وإنشاء الـCubits موجودان في [routes.dart](../lib/user/core/router/routes.dart)، وربط الاعتماديات موجود في [injection_container.dart](../lib/user/core/dependency_injection/injection_container.dart).

عند فتح الشاشة، يقوم ChatHandler.start() بالآتي:

1. يلغي أعمال الشاشة السابقة ويبدأ طلبًا جديدًا.
2. يأخذ otherUserId من بيانات فتح الشاشة، أو يقرأ ملخص المحادثة إذا لم يكن موجودًا.
3. يبدأ متابعة الكتابة والحضور عبر ChatStatusHandler.
4. يطلب بالتوازي آخر 50 رسالة أرسلها المستخدم، وآخر 50 رسالة استلمها.
5. يدمج الرسائل ويرتبها، ثم يعرض أحدث 50 رسالة من المحادثة.
6. يفتح stream للرسائل الواردة، وstream لمتابعة حالة رسائل المستخدم المرسلة.

رسائل المستخدم المرسلة تُقرأ من صندوق الطرف الآخر؛ لأنها مخزنة مرة واحدة عند المستلم. أما الرسائل الواردة فتُقرأ من صندوق المستخدم الحالي.

## 5. إرسال الرسالة ومؤشراتها

ينشئ التطبيق معرّفًا ثابتًا للرسالة ووقت createdAt متزايدًا لرسائل المستخدم. يضيفها إلى الشاشة مباشرة، ثم يرسل طلب REST.

يكتب الطلب في تحديث واحد متعدد المسارات:

- سجل الرسالة في صندوق المستلم.
- ملخص المحادثة عند الطرفين.
- وقت نشاط المحادثة.
- زيادة unreadCount عند المستلم.

قبل الكتابة، يبحث التطبيق عن معرّف الرسالة نفسه. يساعد ذلك على تجنب تكرار الآثار عند إعادة المحاولة بالتتابع بعد استجابة غير واضحة، ويكشف استخدام المعرّف نفسه لمحتوى مختلف. هذا الفحص من جهة التطبيق وليس ضمانًا ذريًا ضد طلبات الإرسال المتزامنة.

حالات الرسالة المرسلة:

- **مؤشر تحميل:** الطلب ما زال قيد الإرسال.
- **صح واحدة:** وصلت إلى قاعدة البيانات، ولم يُسجّل استلامها بعد.
- **صحان:** سُجّل deliveredAt.
- **صحان باللون الأزرق:** سُجّل isSeen.
- **Retry:** فشل الطلب أو انتهت مهلة الإرسال البالغة 15 ثانية من دون تأكيد. يعيد المستخدم إرسالها يدويًا من زر Retry؛ رجوع الشبكة لا يعيد إرسالها.

يحفظ التطبيق كل رسالة قبل بدء الإرسال في SQLite. عند فشلها تظهر كرسالة قابلة للإعادة وتظل محفوظة بعد إغلاق الشاشة أو التطبيق. فتح المحادثة أو عودة الشبكة لا يبدآن إرسالها؛ يبدأ الإرسال فقط عندما يضغط المستخدم Retry. يحذف التطبيق السجل المحلي بعد تأكيد الخادم.

## 6. الاستلام والقراءة وعدد غير المقروء

عندما تصل رسالة واردة إلى stream أو صفحة محمّلة:

- إذا كان المستخدم عند أحدث الرسائل، يحدّث التطبيق deliveredAt و isSeen.
- إذا كان يتصفح الرسائل الأقدم، يحدّث deliveredAt فقط.
- عند عودته إلى أحدث الرسائل، يعلّم الرسائل الواردة المعروضة كمقروءة.
- عند فتح المحادثة، يحدّث التطبيق unreadCount إلى صفر في ملخص هذا المستخدم، حتى لو بقيت رسائل لم تُقرأ فعليًا.

كتابة الاستلام والقراءة تُعاد تلقائيًا عند الفشل، مع عدد محدود من المحاولات. ويمنع التطبيق إرسال أكثر من تحديث متزامن للحالة نفسها للرسالة نفسها.

## 7. Pagination والانقطاع عن الشبكة

يوجد مؤشّران منفصلان للصفحات الأقدم: واحد لرسائل المستخدم المرسلة حسب createdAt، وآخر للرسائل المستلمة حسب deliveredAt. يحتفظ كل مؤشر بآخر timestamp خاص بترتيبه حتى لا تختلط صفحات الرسائل الصادرة والواردة.

الاستعلامات الأساسية:

| المطلوب | الحقل | شكل الاستعلام |
|---|---|---|
| أحدث ملخصات المحادثات | lastActivityAt | orderBy + limitToLast 50 |
| محادثات أقدم | lastActivityAt | endAt بالمؤشر الحالي + limitToLast |
| رسائل أرسلها المستخدم | createdAt | orderBy + limitToLast، ثم endAt للصفحات الأقدم |
| رسائل استلمها المستخدم | deliveredAt | startAt من 1 لاستبعاد null + orderBy + limitToLast، ثم endAt للصفحات الأقدم |
| الرسائل الواردة المباشرة | submittedAt | SSE مع limitToLast 50 |
| رسائل فاتت أثناء الانقطاع | submittedAt | startAt من آخر مؤشر تم استلامه |

مؤشر الصفحة ليس وقتًا فقط؛ يتكوّن من الوقت ومفتاح الرسالة، حتى لا تتكرر الرسائل عندما تتساوى الأوقات.

عند التمرير للأعلى:

1. يعرض التطبيق أولًا الرسائل الأقدم الموجودة بالفعل ضمن آخر 50 من كل مجموعة.
2. عندما تنفد الرسائل المحمّلة، يطلب صفحة أقدم من كل مجموعة باستخدام الوقت ومفتاح الرسالة كمؤشر.
3. يدمج الصفحة الجديدة ويحافظ على موضع التمرير.

الـstream الوارد مرتب حسب submittedAt. إذا انقطع الاتصال ثم عاد، يعيد التطبيق فتح الـstreams ويقارن أحدث submittedAt بما استلمه التطبيق، ثم يطلب الرسائل الواقعة بينهما حتى لا تضيع الرسائل التي فاتته أثناء الانقطاع. استعادة الاتصال تخص استقبال البيانات؛ لا تؤدي إلى إعادة إرسال الرسائل الفاشلة.

يستخدم [SseStreamingMethod](../lib/user/core/services/remote/sse_service/sse_streaming_method.dart) إعادة اتصال بتأخير تصاعدي يصل إلى 30 ثانية، ويبدأ المحاولة فور رصد رجوع الشبكة عبر connectivity_plus. ويحوّل [FirebaseStreamingMapper](../lib/user/core/services/remote/sse_service/firebase_streaming_mapper.dart) أحداث Firebase الجزئية إلى snapshots كاملة. عند إغلاق المحادثة، تُلغى الطلبات والـstreams والمؤقتات التابعة لها.

عند فشل تحميل أولي بلا رسائل، تعرض الشاشة زر إعادة المحاولة ويعيد تشغيل start(). فشل تحميل صفحة أقدم يظهر كتنبيه مع الاحتفاظ بالرسائل الموجودة. فشل stream لا يوقف آلية إعادة الاتصال؛ وعند رجوع الاتصال تصل snapshot جديدة ثم يعمل catch-up للرسائل الفائتة.

## 8. الكتابة والحضور

### مؤشر «يكتب الآن»

أثناء وجود نص في حقل الكتابة، يرسل التطبيق lastTypingAt كل ثانيتين. عند توقف الكتابة، يتوقف الإرسال بعد ثانيتين. يعتبر الطرف الآخر المستخدم كاتبًا إذا كان آخر تحديث خلال خمس ثوانٍ؛ وبذلك تختفي الحالة تلقائيًا حتى لو انقطع الإنترنت فجأة.

### متصل وآخر ظهور

يرسل [UserPresenceHandler](../lib/user/core/app_cubit/controller/handlers/user_presence_handler.dart) نبضة lastSeen كل 15 ثانية أثناء عمل التطبيق في المقدمة. يعتبره الطرف الآخر متصلًا إذا كان التحديث أحدث من 25 ثانية؛ بعدها يعرض آخر ظهور. عند عودة التطبيق للمقدمة، يرسل تحديثًا فورًا. فشل التحديث له محاولات إعادة محدودة.

## 9. أين يوجد كل جزء؟

| الجزء | الملف | مسؤوليته |
|---|---|---|
| واجهة القائمة والشات | [ConversationsScreen](../lib/user/features/conversations/presentation/screen/conversations_screen.dart)، [ChatScreen](../lib/user/features/conversations/presentation/screen/chat_screen.dart)، [MessageBubbleWidget](../lib/user/features/conversations/presentation/screen/widgets/message_bubble_widget.dart) | البحث، التمرير، فتح المحادثة، عرض الرسائل وحالاتها |
| قائمة المحادثات وحالتها | [ConversationsCubit](../lib/user/features/conversations/presentation/controller/conversations_cubit.dart) و[ConversationsHandler](../lib/user/features/conversations/presentation/controller/handlers/conversations_handler.dart) | متابعة الملخصات، صفحات أقدم، البحث، وتحميل ملفات المستخدمين |
| شاشة المحادثة وحالتها | [ChatCubit](../lib/user/features/conversations/presentation/controller/chat_cubit.dart) و[ChatHandler](../lib/user/features/conversations/presentation/controller/handlers/chat_handler.dart) | تحميل الرسائل، pagination، الإرسال، receipts، والـcatch-up |
| الكتابة والحضور داخل الشاشة | [ChatStatusHandler](../lib/user/features/conversations/presentation/controller/handlers/chat_status_handler.dart) | streams الكتابة والحضور، وإرسال نبضات الكتابة |
| كيانات وعمليات الدومين | [MessageEntity](../lib/user/features/conversations/domain/entities/message_entity.dart)، [ChatPaginationCursor](../lib/user/features/conversations/domain/entities/page_cursor.dart)، [GetNewerMessagesUseCase](../lib/user/features/conversations/domain/use_cases/get_newer_messages_use_case.dart) | تمثيل الرسالة ومؤشر الصفحة، وتمرير أوامر الشاشة إلى repository |
| شكل بيانات Firebase | [MessageModel](../lib/user/features/conversations/data/models/message_model.dart) و[ConversationSummaryModel](../lib/user/features/conversations/data/models/conversation_summary_model.dart) | تحويل JSON إلى كيانات التطبيق والعكس |
| طلبات REST وSSE | [ConversationsRemoteDataSourceImplementation](../lib/user/features/conversations/data/data_source/conversations_remote_data_source_implementation.dart) | عناوين Firebase وطلبات GET وPATCH وPUT |
| منطق البيانات والصفحات | [ConversationsRepositoryImplementation](../lib/user/features/conversations/data/repository_implementation/conversations_repository_implementation.dart) | ترتيب الصفحات، تفسير الاستجابات، الإرسال، وتحديث الحالات |
| مراقبة حضور المستخدم الحالي | [AppCubit](../lib/user/core/app_cubit/controller/app_cubit.dart) و[المراقب العام](../lib/user/muzboot_app.dart) | تشغيل وإيقاف نبضات lastSeen حسب المستخدم وحالة التطبيق |

تسلسل الطبقات في الطلب العادي:

    Screen → Cubit → Handler → Use Case → Repository → Remote Data Source → Dio → Firebase

الـRemote Data Source يعرف عناوين HTTP وFirebase فقط. تحويل الاستجابات وترتيب الصفحات وتحديث قواعد الرسائل موجود في Repository، والـHandler يربط النتيجة بحالة الشاشة.

## 10. إعداد Firebase وبيانات التجربة

يحتاج RTDB فهارس للحقول المستخدمة في الترتيب. الفهرسة المطلوبة موجودة في [chat_rtdb_indexes.json](chat_rtdb_indexes.json). أضفها إلى قواعد مشروعك مع الإبقاء على قواعد الصلاحيات الحالية؛ هذا الملف لا يحدد سياسة القراءة والكتابة.

لإنشاء بيانات تجريبية، استخدم [chat_rtdb_initializer.dart](chat_rtdb_initializer.dart). هذه دالة تطوير تُجري PATCH على chats.json بمعرّفات ثابتة للمحادثات التجريبية. لا تستدعها تلقائيًا عند تشغيل التطبيق؛ إعادة تشغيلها تعيد كتابة فروع بيانات التجربة نفسها.

طلبات الـRemote DataSource تستخدم NoAccessToken() حاليًا؛ الوصول الفعلي تحدده قواعد Realtime Database في مشروع Firebase.

## 11. حدود التنفيذ الحالي

التنفيذ الحالي لمحادثات مباشرة ورسائل نصية. لا توجد حاليًا دورة إرسال للمرفقات، أو ردود وتفاعلات وتعديل وحذف للرسائل. أنواع الصور والفيديو والصوت والملفات في MessageType وحدها لا تعني أن واجهات رفعها جاهزة. المحادثات الجماعية والقنوات ليست مدعومة؛ وجود type وmembers في البيانات لا يكفي وحده، لأن منطق الشاشة الحالي يفترض طرفًا واحدًا آخر.
