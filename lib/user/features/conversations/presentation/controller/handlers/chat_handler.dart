import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/local_message_timeline_clock.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_timeline_order.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_newer_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';

import '../chat_cubit.dart';
import '../chat_states.dart';
import 'chat_status_handler.dart';

part 'chat_handler/_watchConnectivity/_watchConnectivity.dart';
part 'chat_handler/_hasNetwork/_hasNetwork.dart';
part 'chat_handler/_handleNetworkRestored/_handleNetworkRestored.dart';
part 'chat_handler/start/start.dart';
part 'chat_handler/loadOlderMessages/_finishOlderPageLoad.dart';
part 'chat_handler/markReceipt/_tryReceiptUpdateOnce.dart';
part 'chat_handler/start/_requestInitialStartPages.dart';
part 'chat_handler/loadOlderMessages/_fetchOlderIncomingPage.dart';
part 'chat_handler/loadOlderMessages/_fetchOlderOwnPage.dart';
part 'chat_handler/loadOlderMessages/_getOlderPageSizes.dart';
part 'chat_handler/catchUpIncomingMessages/_catchUpIncomingUntilTarget.dart';
part 'chat_handler/cancelActiveWork/_cancelReceiptWork.dart';
part 'chat_handler/cancelActiveWork/_cancelSendWork.dart';
part 'chat_handler/cancelActiveWork/_cancelMessageWorkTokens.dart';
part 'chat_handler/handleOwnMessageStatusSnapshot/_mergeOwnMessageStatusEntry.dart';
part 'chat_handler/mergePage/_sortAndMarkPageIncoming.dart';
part 'chat_handler/mergePage/_mergePageItem.dart';
part 'chat_handler/_attemptMessageSend/_sendPreparedMessage.dart';
part 'chat_handler/_attemptMessageSend/_persistMessageBeforeSend.dart';
part 'chat_handler/_attemptMessageSend/_prepareMessageForSend.dart';
part 'chat_handler/sendMessage/_persistOptimisticMessage.dart';
part 'chat_handler/sendMessage/_storeOptimisticMessage.dart';
part 'chat_handler/sendMessage/_createOptimisticMessage.dart';
part 'chat_handler/handleIncomingSnapshot/_sortAndMarkIncomingSnapshot.dart';
part 'chat_handler/handleIncomingSnapshot/_mergeIncomingSnapshotEntry.dart';
part 'chat_handler/connectIncomingMessageStream/_listenToIncomingSnapshots.dart';
part 'chat_handler/connectIncomingMessageStream/_emitIncomingStreamFailure.dart';
part 'chat_handler/connectIncomingMessageStream/_cancelPreviousIncomingStream.dart';
part 'chat_handler/loadOlderMessages/_mergeOlderMessageResults.dart';
part 'chat_handler/loadOlderMessages/_fetchOlderMessagePages.dart';
part 'chat_handler/loadOlderMessages/_countHiddenMessagesBySender.dart';
part 'chat_handler/catchUpIncomingMessages/_finishIncomingCatchUp.dart';
part 'chat_handler/catchUpIncomingMessages/_processIncomingCatchUpPage.dart';
part 'chat_handler/catchUpIncomingMessages/_emitIncomingCatchUpFailure.dart';
part 'chat_handler/catchUpIncomingMessages/_fetchIncomingCatchUpPage.dart';
part 'chat_handler/catchUpIncomingMessages/_waitForIncomingCatchUp.dart';
part 'chat_handler/start/_isStartRequestCurrent.dart';
part 'chat_handler/start/_failStartWithoutUser.dart';
part 'chat_handler/start/_resetStartState.dart';
part 'chat_handler/start/_showStartLoading.dart';
part 'chat_handler/start/_resolveStartPartner.dart';
part 'chat_handler/start/_clearStartUnreadCount.dart';
part 'chat_handler/start/_startPresenceAndTyping.dart';
part 'chat_handler/start/_createStartLoadToken.dart';
part 'chat_handler/start/_loadInitialStartPages.dart';
part 'chat_handler/start/_connectStartStreams.dart';
part 'chat_handler/start/_completeStartStreamReadiness.dart';
part 'chat_handler/otherUserIdGetter/otherUserIdGetter.dart';
part 'chat_handler/connectIncomingMessageStream/connectIncomingMessageStream.dart';
part 'chat_handler/connectOwnMessageStatusStream/connectOwnMessageStatusStream.dart';
part 'chat_handler/handleOwnMessageStatusSnapshot/handleOwnMessageStatusSnapshot.dart';
part 'chat_handler/handleIncomingSnapshot/handleIncomingSnapshot.dart';
part 'chat_handler/latestIncomingSubmittedCursor/latestIncomingSubmittedCursor.dart';
part 'chat_handler/latestSubmittedCursor/latestSubmittedCursor.dart';
part 'chat_handler/compareCursors/compareCursors.dart';
part 'chat_handler/queueIncomingCatchUp/queueIncomingCatchUp.dart';
part 'chat_handler/catchUpIncomingMessages/catchUpIncomingMessages.dart';
part 'chat_handler/updateViewingLatest/updateViewingLatest.dart';
part 'chat_handler/updateIncomingReceipt/updateIncomingReceipt.dart';
part 'chat_handler/markReceipt/markReceipt.dart';
part 'chat_handler/markReceipt/_retryReceiptUpdate.dart';
part 'chat_handler/markMessageLocallySeen/markMessageLocallySeen.dart';
part 'chat_handler/loadOlderMessages/loadOlderMessages.dart';
part 'chat_handler/mergePage/mergePage.dart';
part 'chat_handler/loadPendingMessages/loadPendingMessages.dart';
part 'chat_handler/discardPendingMessages/discardPendingMessages.dart';
part 'chat_handler/messageStore/messageStore.dart';
part 'chat_handler/displayOrder/displayOrder.dart';
part 'chat_handler/_nextLocalTimelineTimestamp/_nextLocalTimelineTimestamp.dart';
part 'chat_handler/mergeMessage/mergeMessage.dart';
part 'chat_handler/cacheKey/cacheKey.dart';
part 'chat_handler/emitMessages/emitMessages.dart';
part 'chat_handler/sendMessage/sendMessage.dart';
part 'chat_handler/createMessageId/createMessageId.dart';
part 'chat_handler/retryMessage/retryMessage.dart';
part 'chat_handler/attemptMessageSend/attemptMessageSend.dart';
part 'chat_handler/_attemptMessageSend/_attemptMessageSend.dart';
part 'chat_handler/markMessageSendFailed/markMessageSendFailed.dart';
part 'chat_handler/markMessageSendSucceeded/markMessageSendSucceeded.dart';
part 'chat_handler/persistPendingMessage/persistPendingMessage.dart';
part 'chat_handler/cancelActiveWork/cancelActiveWork.dart';
part 'chat_handler/updateTyping/updateTyping.dart';
part 'chat_handler/reconnect/reconnect.dart';
part 'chat_handler/isNetworkFailure/isNetworkFailure.dart';
part 'chat_handler/dispose/dispose.dart';

/// المعالج الرئيسي لمنطق المحادثة الفردية (1vs1 Chat):
/// 1. التحميل المبدئي للرسائل الصادرة والواردة بـ Dual Cursor Pagination.
/// 2. الاستماع الحي للرسائل الواردة وحالات رسائل المستخدم (Delivered / Seen) عبر SSE.
/// 3. إرسال الرسائل بتفاؤل (Optimistic UI) وإعادة المحاولة عند الفشل.
/// 4. تحديث إشعارات القراءة والاستلام تلقائياً عند رؤية الرسائل.
/// 5. معالجة انقطاع الاتصال والاستدراك الذكي (Catch-Up) دون تكرار الرسائل.
class ChatHandler {
  static const int pageSize = 50;
  static const Duration sendFailureDelay = Duration(seconds: 15);
  static final Random random = Random.secure();

  final ChatCubit cubit;
  final GetConversationSummaryUseCase getConversationSummaryUseCase;
  final ListenMessagesUseCase listenMessagesUseCase;
  final GetOlderMessagesUseCase getOlderMessagesUseCase;
  final GetNewerMessagesUseCase getNewerMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final UpdateMessageReceiptUseCase updateMessageReceiptUseCase;
  final PendingMessagesLocalDataSource pendingMessagesLocalDataSource;

  late final ChatStatusHandler statusHandler;

  ChatHandler(
    this.cubit, {
    required this.getConversationSummaryUseCase,
    required this.listenMessagesUseCase,
    required ListenTypingUseCase listenTypingUseCase,
    required ListenPresenceUseCase listenPresenceUseCase,
    required SetTypingUseCase setTypingUseCase,
    required this.getOlderMessagesUseCase,
    required this.getNewerMessagesUseCase,
    required this.sendMessageUseCase,
    required this.updateMessageReceiptUseCase,
    required this.pendingMessagesLocalDataSource,
  }) {
    statusHandler = ChatStatusHandler(
      cubit,
      listenPresenceUseCase: listenPresenceUseCase,
      listenTypingUseCase: listenTypingUseCase,
      setTypingUseCase: setTypingUseCase,
    );
    unawaited(_watchConnectivity());
  }

  // رموز الإلغاء للعمليات النشطة
  CancelToken? summaryCancelToken;
  CancelToken? messageListenCancelToken;
  CancelToken? ownStatusListenCancelToken;
  CancelToken? loadCancelToken;
  CancelToken? olderCancelToken;
  CancelToken? incomingCatchUpCancelToken;

  // الاشتراكات والمؤقتات
  StreamSubscription? messageSubscription;
  StreamSubscription? ownStatusSubscription;
  StreamSubscription<List<ConnectivityResult>>? connectivitySubscription;
  Timer? incomingCatchUpRetryTimer;
  Completer<void>? incomingCatchUpCompleter;
  Completer<void>? initialIncomingSnapshotReady;
  Completer<void>? initialOwnStatusSnapshotReady;
  bool? isNetworkAvailable;

  // خرائط تتبع العمليات قيد التنفيذ
  final Map<String, CancelToken> receiptTokens = {};
  final Map<String, CancelToken> sendCancelTokens = {};
  // Reserve a message before the first await in attemptMessageSend. The
  // CancelToken map is populated only after local persistence completes, so it
  // cannot by itself prevent two rapid retry taps from racing each other.
  final Set<String> sendInFlightKeys = {};
  final Map<String, Timer> sendFailureTimers = {};
  final Map<String, MessageEntity> paginationBuffer = {};
  final LocalMessageTimelineClock localTimelineClock =
      LocalMessageTimelineClock();

  // مؤشرات التصفح وعرض الرسائل
  bool isCatchingUpIncoming = false;
  bool isInitialStartSyncing = false;
  String? initialPageFailureMessage;
  String? olderPageFailureMessage;
  bool hasMoreOwn = false;
  bool hasMoreIncoming = false;
  bool isViewingLatest = true;
  int startRequestId = 0;
  ChatPaginationCursor? ownCursor;
  ChatPaginationCursor? incomingCursor;
  ChatPaginationCursor? incomingStreamCursor;
  ChatPaginationCursor? incomingCatchUpTarget;

  String get currentUserId => AppConstants.user?.id ?? '';
  String? get otherUserId => cubit.state.otherUserId ?? cubit.otherUserId;

  /// بدء جلسة المحادثة: تحميل أحدث صفحة من الرسائل وفتح التدفقات الحية

  /// الاستماع الحي للرسائل الواردة من الطرف الآخر عبر SSE

  /// الاستماع لتحديثات حالة رسائل المستخدم (تغيّر Delivered و Seen) من جانب الطرف الآخر

  /// معالجة لقطة حالات رسائل المستخدم وتحديث علامات القراءة والاستلام

  /// معالجة لقطة الرسائل الواردة الجديدة من الطرف الآخر

  /// إيجاد أحدث مؤشر (Cursor) زمني للرسائل الواردة المخزنة محلياً

  /// إيجاد أحدث مؤشر زمني من بين مجموعة رسائل معينة

  /// جدولة عملية استدراك الرسائل الفائتة بعد انقطاع الاتصال

  /// جلب الرسائل التي وصلت أثناء انقطاع الاتصال دون فقدان أي رسالة

  /// يُستدعى عند تمرير المستخدم لأسفل الشاشة؛ يقوم بوسم الرسائل غير المقروءة كمقروءة (Seen)

  /// فحص حالة الرسالة الواردة وتحديث استلامها (Delivered) أو قراءتها (Seen) فوراً

  /// دالة موحدة نظيفة لتحديث إشعار الاستلام (Delivered) أو القراءة (Seen)
  /// تمنع التكرار وتدعم إعادة المحاولة التلقائية مع معالجة ذكية للإلغاء

  /// تحديث حالة الرسالة في الذاكرة المحلية كمقروءة فور نجاح التحديث على الخادم

  /// تحميل دفعة سابقة من الرسائل القديمة (Pagination) عند السحب لأعلى

  /// دمج الصفحة المحملة في قائمة المرشحين ثم عرض أحدث 50 والاحتفاظ بالدفعة التالية.

  /// Loads locally queued outgoing messages newer than the current server-page
  /// boundary. Older pending messages are picked up as pagination moves back.

  /// ترتيب رسائل العرض والدفعة المخفية حسب ترتيب كل طرف.

  /// دمج رسالة جديدة مع النسخة الموجودة في الذاكرة للحفاظ على أحدث الحالات

  /// تحديث state.messages بقائمة العرض كاملة من دون قصّها بعدد إضافي.

  /// إرسال رسالة جديدة بنمط Optimistic UI فوري

  /// إنشاء معرّف عشوائي فريد للرسالة يجمع بين الوقت الزمني وسلسلة عشوائية

  /// إعادة إرسال رسالة فاشلة

  /// تنفيذ إرسال الرسالة إلى السيرفر مع مراقبة النتيجة والمهلة

  /// وضع علامة فشل الإرسال على الرسالة لتفعيل زر إعادة المحاولة

  /// تأكيد نجاح الإرسال وتحديث الرسالة ببيانات السيرفر المؤكدة

  /// إلغاء جميع العمليات النشطة وتنظيف الموارد

  /// إعادة الاتصال بالشبكة واستدراك الرسائل الفائتة
}
