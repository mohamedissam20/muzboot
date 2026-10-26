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
  bool? isNetworkAvailable;

  // خرائط تتبع العمليات قيد التنفيذ
  final Map<String, CancelToken> receiptTokens = {};
  final Map<String, CancelToken> sendCancelTokens = {};
  // Reserve a message before the first await in attemptMessageSend. The
  // CancelToken map is populated only after local persistence completes, so it
  // cannot by itself prevent two rapid retry taps from racing each other.
  final Set<String> sendInFlightKeys = {};
  final Map<String, Timer> sendFailureTimers = {};
  final Map<String, MessageEntity> loadedMessages = {};
  final LocalMessageTimelineClock localTimelineClock =
      LocalMessageTimelineClock();

  // مؤشرات التصفح وعرض الرسائل
  int visibleCount = pageSize;
  bool messageStreamReceivedInitialSnapshot = false;
  bool ownStatusStreamReceivedInitialSnapshot = false;
  bool isCatchingUpIncoming = false;
  bool countIncomingCatchUpAsLive = false;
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

  Future<void> _watchConnectivity() async {
    final connectivity = Connectivity();
    try {
      isNetworkAvailable = _hasNetwork(await connectivity.checkConnectivity());
    } catch (_) {
      // The SSE retry loop still works if the platform connectivity check fails.
    }

    if (cubit.isClosed) return;
    connectivitySubscription = connectivity.onConnectivityChanged.listen((
      results,
    ) {
      final isAvailable = _hasNetwork(results);
      final networkWasRestored = isNetworkAvailable == false && isAvailable;
      isNetworkAvailable = isAvailable;
      if (networkWasRestored) unawaited(_handleNetworkRestored());
    });
  }

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<void> _handleNetworkRestored() async {
    if (cubit.isClosed) return;

    // Reopen the chat subscriptions and catch up messages missed while offline.
    await reconnect();
  }

  /// بدء جلسة المحادثة: تحميل أحدث صفحة من الرسائل وفتح التدفقات الحية
  Future<void> start() async {
    if (cubit.isClosed) return;

    // because of retry method
    final currentRequestId = ++startRequestId;
    await cancelActiveWork();
    if (cubit.isClosed || currentRequestId != startRequestId) return;
    final userId = currentUserId;

    if (userId.isEmpty) {
      loadedMessages.clear();
      cubit.emit(
        cubit.state.copyWith(
          loadingState: const FailureLoading('User is not authenticated'),
          connectionStatus: ChatConnectionStatus.disconnected,
          messages: const [],
          isLoadingOlder: false,
          isOtherUserOnline: false,
          isOtherUserTyping: false,
          isPresenceStreamConnected: false,
          clearOtherUserLastSeenAt: true,
        ),
      );
      return;
    }

    loadedMessages.clear();
    visibleCount = pageSize;
    messageStreamReceivedInitialSnapshot = false;
    ownStatusStreamReceivedInitialSnapshot = false;
    hasMoreOwn = false;
    hasMoreIncoming = false;
    isViewingLatest = true;
    ownCursor = null;
    incomingCursor = null;
    incomingStreamCursor = null;
    incomingCatchUpTarget = null;
    countIncomingCatchUpAsLive = false;

    cubit.emit(
      cubit.state.copyWith(
        loadingState: Loading(),
        connectionStatus: ChatConnectionStatus.connecting,
        messages: const [],
        isPresenceStreamConnected: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        clearOtherUserLastSeenAt: true,
        isLoadingOlder: false,
      ),
    );

    // إذا لم يكن معرّف الطرف الآخر ممرراً مسبقاً، نجلبه من ملخص المحادثة
    String? partnerId = cubit.otherUserId;
    String? summaryFailure;
    final otherUserIdGetterCancelToken = CancelToken();
    summaryCancelToken = otherUserIdGetterCancelToken;
    if (partnerId == null || partnerId.isEmpty) {
      final Either<Failure, String> summaryResult = await otherUserIdGetter(
        myId: userId,
        currentRequestId: currentRequestId,
        otherUserIdGetterCancelToken: otherUserIdGetterCancelToken,
      );

      summaryResult.fold(
        (failure) => summaryFailure = failure.message,
        (value) => partnerId = value,
      );
    }

    final resolvedPartnerId = partnerId;
    if (resolvedPartnerId == null || resolvedPartnerId.isEmpty) {
      cubit.emit(
        cubit.state.copyWith(
          loadingState: FailureLoading(
            summaryFailure ?? 'The other conversation member is missing.',
          ),
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      return;
    }

    cubit.emit(cubit.state.copyWith(otherUserId: resolvedPartnerId));

    // Opening the conversation clears its list badge, even when no unread
    // messages are present in the currently loaded page.
    final clearUnreadToken = CancelToken();
    summaryCancelToken = clearUnreadToken;
    final clearUnreadResult = await updateMessageReceiptUseCase
        .clearConversationUnreadCount(
          viewerId: userId,
          conversationId: cubit.conversationId,
          cancelToken: clearUnreadToken,
        );
    if (cubit.isClosed ||
        clearUnreadToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }
    clearUnreadResult.fold(
      (failure) => showToast(text: failure.message, state: ToastStates.error),
      (_) {},
    );

    statusHandler.start(
      conversationId: cubit.conversationId,
      otherUserId: resolvedPartnerId,
    );

    // تحميل أحدث 50 رسالة صادرة من المستخدم و 50 رسالة واردة من الطرف الآخر بالتوازي
    loadCancelToken = CancelToken();
    final loadToken = loadCancelToken!;
    final pendingLoadFailure = await loadPendingMessages();
    if (pendingLoadFailure != null) {
      showToast(text: pendingLoadFailure, state: ToastStates.error);
    }
    if (cubit.isClosed ||
        loadToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    final results = await Future.wait([
      getOlderMessagesUseCase.call(
        messageOwnerId: resolvedPartnerId,
        conversationId: cubit.conversationId,
        senderId: userId,
        orderBy: MessageModel.createdAtEndPoint,
        cancelToken: loadToken,
      ),
      getOlderMessagesUseCase.call(
        messageOwnerId: userId,
        conversationId: cubit.conversationId,
        senderId: resolvedPartnerId,
        orderBy: MessageModel.deliveredAtEndPoint,
        cancelToken: loadToken,
      ),
    ]);

    if (cubit.isClosed ||
        loadToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    String? loadFailure;
    results[0].fold((failure) => loadFailure ??= failure.message, (page) {
      mergePage(page, senderId: userId);
      ownCursor = page.nextCursor;
      hasMoreOwn = page.hasMore;
    });
    results[1].fold((failure) => loadFailure ??= failure.message, (page) {
      mergePage(page, senderId: resolvedPartnerId);
      incomingCursor = page.nextCursor;
      hasMoreIncoming = page.hasMore;
    });
    if (cubit.isClosed ||
        loadToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }
    incomingStreamCursor = latestIncomingSubmittedCursor();

    emitMessages(
      loadingState: loadFailure == null
          ? SuccessfulLoading()
          : FailureLoading(loadFailure!),
      connectionStatus: loadFailure == null
          ? ChatConnectionStatus.connected
          : ChatConnectionStatus.disconnected,
    );

    // فتح استريم الرسائل الواردة واستريم تحديث حالة رسائل المستخدم
    await connectIncomingMessageStream(resolvedPartnerId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;
    await connectOwnMessageStatusStream(
      resolvedPartnerId,
      userId,
      currentRequestId,
    );
  }

  Future<Either<Failure, String>> otherUserIdGetter({required String myId,required int currentRequestId,required CancelToken otherUserIdGetterCancelToken})async{
    final summaryResult = await getConversationSummaryUseCase.call(
      userId: myId,
      conversationId: cubit.conversationId,
      cancelToken: otherUserIdGetterCancelToken,
    );
    if (cubit.isClosed || otherUserIdGetterCancelToken.isCancelled || currentRequestId != startRequestId) {
      return Left(UnknownFailure(message: 'Failed to get other user ID'));
    }

    return summaryResult.fold(
          (failure) => Left(failure),
          (summary) => Right(summary.otherUserId),
    );
  }

  /// الاستماع الحي للرسائل الواردة من الطرف الآخر عبر SSE
  Future<void> connectIncomingMessageStream(
    String partnerId,
    int currentRequestId,
  ) async {
    final previousToken = messageListenCancelToken;
    final previousSubscription = messageSubscription;
    messageListenCancelToken = null;
    messageSubscription = null;
    previousToken?.cancel('Replacing incoming message stream');
    await previousSubscription?.cancel();
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final cancelToken = CancelToken();
    messageListenCancelToken = cancelToken;
    final result = await listenMessagesUseCase.call(
      viewerId: currentUserId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      cancelToken: cancelToken,
    );
    if (cubit.isClosed ||
        cancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    result.fold(
      (failure) => cubit.emit(
        cubit.state.copyWith(
          loadingState: loadedMessages.isEmpty
              ? FailureLoading(failure.message)
              : cubit.state.loadingState,
          connectionStatus: isNetworkFailure(failure)
              ? ChatConnectionStatus.disconnected
              : ChatConnectionStatus.connecting,
        ),
      ),
      (stream) {
        messageSubscription = stream.listen(
          (snapshotResult) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            snapshotResult.fold(
              (failure) => cubit.emit(
                cubit.state.copyWith(
                  loadingState: loadedMessages.isEmpty
                      ? FailureLoading(failure.message)
                      : cubit.state.loadingState,
                  connectionStatus: isNetworkFailure(failure)
                      ? ChatConnectionStatus.disconnected
                      : ChatConnectionStatus.connecting,
                ),
              ),
              handleIncomingSnapshot,
            );
          },
          onError: (Object error, StackTrace stackTrace) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            final failure = FailureMapper.fromObject(error, stackTrace);
            cubit.emit(
              cubit.state.copyWith(
                loadingState: loadedMessages.isEmpty
                    ? FailureLoading(failure.message)
                    : cubit.state.loadingState,
                connectionStatus: isNetworkFailure(failure)
                    ? ChatConnectionStatus.disconnected
                    : ChatConnectionStatus.connecting,
              ),
            );
          },
        );
      },
    );
  }

  /// الاستماع لتحديثات حالة رسائل المستخدم (تغيّر Delivered و Seen) من جانب الطرف الآخر
  Future<void> connectOwnMessageStatusStream(
    String messageOwnerId,
    String senderId,
    int currentRequestId,
  ) async {
    ownStatusListenCancelToken?.cancel();
    await ownStatusSubscription?.cancel();
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final cancelToken = CancelToken();
    ownStatusListenCancelToken = cancelToken;
    final result = await listenMessagesUseCase.call(
      viewerId: messageOwnerId,
      conversationId: cubit.conversationId,
      senderId: senderId,
      cancelToken: cancelToken,
    );
    if (cubit.isClosed ||
        cancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    result.fold((_) {}, (stream) {
      ownStatusSubscription = stream.listen((snapshotResult) {
        if (cubit.isClosed ||
            cancelToken.isCancelled ||
            currentRequestId != startRequestId) {
          return;
        }
        snapshotResult.fold((_) {}, handleOwnMessageStatusSnapshot);
      }, onError: (_) {});
    });
  }

  /// معالجة لقطة حالات رسائل المستخدم وتحديث علامات القراءة والاستلام
  void handleOwnMessageStatusSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;

    var hasUpdates = false;
    final confirmedIds = <String>[];
    for (final entry in snapshot.entries) {
      if (entry.value is! Map) continue;

      try {
        final data = Map<String, dynamic>.from(entry.value as Map)
          ..[MessageModel.idEndPoint] = entry.key
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => currentUserId);
        final serverMessage = MessageModel.fromJson(data);
        final key = cacheKey(serverMessage);
        confirmedIds.add(serverMessage.id);
        final currentMessage = loadedMessages[key];
        final mergedMessage = mergeMessage(serverMessage, currentMessage);
        final wasAwaitingSend =
            currentMessage?.isPending == true ||
            currentMessage?.isFailed == true;

        if (currentMessage != null &&
            mergedMessage.deliveredAt == currentMessage.deliveredAt &&
            mergedMessage.isSeen == currentMessage.isSeen &&
            !wasAwaitingSend) {
          continue;
        }

        loadedMessages[key] = mergedMessage.copyWith(
          isPending: false,
          isFailed: false,
        );
        sendFailureTimers.remove(key)?.cancel();
        sendCancelTokens.remove(key)?.cancel();

        if (currentMessage == null && !ownStatusStreamReceivedInitialSnapshot) {
          visibleCount++;
        }
        hasUpdates = true;
      } catch (_) {
        // تجاوز السجل غير الصالح للاستمرار
      }
    }

    discardPendingMessages(confirmedIds);
    ownStatusStreamReceivedInitialSnapshot = true;
    if (hasUpdates) {
      emitMessages(loadingState: SuccessfulLoading());
    }
  }

  /// معالجة لقطة الرسائل الواردة الجديدة من الطرف الآخر
  void handleIncomingSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;

    final partnerId = otherUserId;
    if (partnerId == null || partnerId.isEmpty) return;

    final incomingList = <MessageEntity>[];
    var newMessageCount = 0;

    for (final entry in snapshot.entries) {
      if (entry.value is! Map) continue;

      try {
        final data = Map<String, dynamic>.from(entry.value as Map)
          ..[MessageModel.idEndPoint] = entry.key
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => partnerId);
        final message = MessageModel.fromJson(data);
        final key = cacheKey(message);
        final previousMessage = loadedMessages[key];
        final mergedMessage = mergeMessage(message, previousMessage);

        if (mergedMessage.deliveredAt == null) {
          // Request delivery receipt, but don't surface the message until the
          // database echoes the recipient-device deliveredAt timestamp.
          updateIncomingReceipt(mergedMessage);
          continue;
        }

        if (previousMessage == null) {
          newMessageCount++;
        }
        loadedMessages[key] = mergedMessage;
        incomingList.add(mergedMessage);
      } catch (_) {
        // تجاوز السجل غير الصالح
      }
    }

    incomingList.sort((a, b) {
      final cmp = a.submittedAt.compareTo(b.submittedAt);
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

    for (final message in incomingList) {
      updateIncomingReceipt(message);
    }

    final isInitialStream = !messageStreamReceivedInitialSnapshot;
    messageStreamReceivedInitialSnapshot = true;
    if (!isInitialStream) {
      visibleCount += newMessageCount;
    }

    final latestSnapshotCursor = latestSubmittedCursor(incomingList);
    if (incomingStreamCursor == null && latestSnapshotCursor != null) {
      incomingStreamCursor = latestSnapshotCursor;
    } else if (latestSnapshotCursor != null) {
      queueIncomingCatchUp(latestSnapshotCursor, countAsLive: !isInitialStream);
    }

    emitMessages(
      loadingState: SuccessfulLoading(),
      connectionStatus: ChatConnectionStatus.connected,
    );
  }

  /// إيجاد أحدث مؤشر (Cursor) زمني للرسائل الواردة المخزنة محلياً
  ChatPaginationCursor? latestIncomingSubmittedCursor() {
    final messages = loadedMessages.values
        .where((msg) => msg.senderId != currentUserId)
        .toList(growable: false);
    return latestSubmittedCursor(messages);
  }

  /// إيجاد أحدث مؤشر زمني من بين مجموعة رسائل معينة
  ChatPaginationCursor? latestSubmittedCursor(
    Iterable<MessageEntity> messages,
  ) {
    ChatPaginationCursor? latest;
    for (final msg in messages) {
      final cursor = ChatPaginationCursor(
        timestamp: msg.submittedAt.millisecondsSinceEpoch,
        key: msg.id,
      );
      if (latest == null || compareCursors(cursor, latest) > 0) {
        latest = cursor;
      }
    }
    return latest;
  }

  int compareCursors(ChatPaginationCursor a, ChatPaginationCursor b) {
    final cmp = a.timestamp.compareTo(b.timestamp);
    return cmp != 0 ? cmp : a.key.compareTo(b.key);
  }

  /// جدولة عملية استدراك الرسائل الفائتة بعد انقطاع الاتصال
  void queueIncomingCatchUp(
    ChatPaginationCursor target, {
    required bool countAsLive,
  }) {
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    final current = incomingCatchUpTarget;
    if (current == null || compareCursors(target, current) > 0) {
      incomingCatchUpTarget = target;
    }
    countIncomingCatchUpAsLive |= countAsLive;
    if (!isCatchingUpIncoming) {
      unawaited(catchUpIncomingMessages());
    }
  }

  /// جلب الرسائل التي وصلت أثناء انقطاع الاتصال دون فقدان أي رسالة
  Future<void> catchUpIncomingMessages() async {
    final userId = currentUserId;
    final partnerId = otherUserId;
    final currentRequestId = startRequestId;
    if (cubit.isClosed ||
        userId.isEmpty ||
        partnerId == null ||
        partnerId.isEmpty ||
        incomingStreamCursor == null) {
      return;
    }

    isCatchingUpIncoming = true;
    var failed = false;
    final cancelToken = CancelToken();
    incomingCatchUpCancelToken = cancelToken;

    try {
      while (!cubit.isClosed &&
          !cancelToken.isCancelled &&
          currentRequestId == startRequestId) {
        final cursor = incomingStreamCursor;
        final target = incomingCatchUpTarget;
        if (cursor == null ||
            target == null ||
            compareCursors(cursor, target) >= 0) {
          incomingCatchUpTarget = null;
          countIncomingCatchUpAsLive = false;
          break;
        }

        late Either<Failure, ChatPage> pageResult;
        for (var attempt = 0; attempt < 3; attempt++) {
          if (cancelToken.isCancelled || cubit.isClosed) return;
          try {
            pageResult = await getNewerMessagesUseCase.call(
              messageOwnerId: userId,
              conversationId: cubit.conversationId,
              senderId: partnerId,
              cursor: cursor,
              cancelToken: cancelToken,
            );
          } catch (error, stackTrace) {
            pageResult = Left(FailureMapper.fromObject(error, stackTrace));
          }
          if (pageResult.isRight()) break;
          if (attempt < 2) {
            await Future.any<void>([
              Future<void>.delayed(Duration(seconds: 1 << attempt)),
              cancelToken.whenCancel.then<void>((_) {}),
            ]);
          }
        }

        if (cancelToken.isCancelled ||
            cubit.isClosed ||
            currentRequestId != startRequestId) {
          return;
        }

        if (pageResult.isLeft()) {
          failed = true;
          final failure = pageResult.fold(
            (f) => f,
            (_) => throw StateError(''),
          );
          cubit.emit(
            cubit.state.copyWith(
              loadingState: loadedMessages.isEmpty
                  ? FailureLoading(failure.message)
                  : cubit.state.loadingState,
              connectionStatus: isNetworkFailure(failure)
                  ? ChatConnectionStatus.disconnected
                  : ChatConnectionStatus.connecting,
            ),
          );
          break;
        }

        final page = pageResult.getOrElse(() => throw StateError(''));
        final countAsLive = countIncomingCatchUpAsLive;
        final addedCount = mergePage(
          page,
          senderId: partnerId,
          countAsLive: countAsLive,
        );

        if (page.nextCursor == null ||
            compareCursors(page.nextCursor!, cursor) <= 0) {
          incomingStreamCursor = target;
          incomingCatchUpTarget = null;
          countIncomingCatchUpAsLive = false;
          emitMessages(
            loadingState: SuccessfulLoading(),
            connectionStatus: ChatConnectionStatus.connected,
          );
          break;
        }

        incomingStreamCursor = page.nextCursor;
        if (addedCount > 0) {
          emitMessages(
            loadingState: SuccessfulLoading(),
            connectionStatus: ChatConnectionStatus.connected,
          );
        }

        if (!page.hasMore) {
          final latestTarget = incomingCatchUpTarget;
          if (latestTarget == null ||
              compareCursors(latestTarget, incomingStreamCursor!) <= 0) {
            incomingCatchUpTarget = null;
            countIncomingCatchUpAsLive = false;
            break;
          }
        }
      }
    } finally {
      if (identical(incomingCatchUpCancelToken, cancelToken)) {
        incomingCatchUpCancelToken = null;
      }
      if (currentRequestId == startRequestId) {
        isCatchingUpIncoming = false;
        final cursor = incomingStreamCursor;
        final target = incomingCatchUpTarget;
        if (!cubit.isClosed &&
            cursor != null &&
            target != null &&
            compareCursors(target, cursor) > 0) {
          if (failed) {
            incomingCatchUpRetryTimer?.cancel();
            incomingCatchUpRetryTimer = Timer(
              const Duration(seconds: 5),
              () => unawaited(catchUpIncomingMessages()),
            );
          } else {
            unawaited(catchUpIncomingMessages());
          }
        }
      }
    }
  }

  /// يُستدعى عند تمرير المستخدم لأسفل الشاشة؛ يقوم بوسم الرسائل غير المقروءة كمقروءة (Seen)
  void updateViewingLatest(bool isViewingLatestValue) {
    if (cubit.isClosed || isViewingLatest == isViewingLatestValue) return;
    isViewingLatest = isViewingLatestValue;
    if (!isViewingLatestValue) return;

    for (final message in cubit.state.messages) {
      if (message.senderId != currentUserId && !message.isSeen) {
        markReceipt(message: message, markSeen: true);
      }
    }
  }

  /// فحص حالة الرسالة الواردة وتحديث استلامها (Delivered) أو قراءتها (Seen) فوراً
  void updateIncomingReceipt(MessageEntity message) {
    if (message.senderId == currentUserId) return;
    if (isViewingLatest && !message.isSeen) {
      markReceipt(message: message, markSeen: true);
    } else if (message.deliveredAt == null) {
      markReceipt(message: message, markSeen: false);
    }
  }

  /// دالة موحدة نظيفة لتحديث إشعار الاستلام (Delivered) أو القراءة (Seen)
  /// تمنع التكرار وتدعم إعادة المحاولة التلقائية مع معالجة ذكية للإلغاء
  void markReceipt({required MessageEntity message, required bool markSeen}) {
    final viewerId = currentUserId;
    final senderId = message.senderId;
    if (viewerId.isEmpty || senderId.isEmpty || senderId == viewerId) return;

    final key = cacheKey(message);
    final actionKey = '$key/${markSeen ? 'seen' : 'delivered'}';
    if (receiptTokens.containsKey(actionKey)) return;

    final markDeliveredAt = markSeen ? message.deliveredAt == null : true;
    final deliveredAt = markDeliveredAt
        ? DateTime.fromMillisecondsSinceEpoch(_nextLocalTimelineTimestamp())
        : null;

    final token = CancelToken();
    receiptTokens[actionKey] = token;

    unawaited(() async {
      try {
        for (var attempt = 0; attempt < 3; attempt++) {
          if (cubit.isClosed || token.isCancelled) return;
          var succeeded = false;
          try {
            final result = await updateMessageReceiptUseCase.call(
              viewerId: viewerId,
              conversationId: cubit.conversationId,
              senderId: senderId,
              messageId: message.id,
              markDeliveredAt: markDeliveredAt,
              deliveredAt: deliveredAt,
              markSeen: markSeen,
              cancelToken: token,
            );
            succeeded = result.fold((_) => false, (val) => val);
          } catch (_) {
            // محاولة أخرى في الحلقة
          }

          if (succeeded) {
            if (markSeen) markMessageLocallySeen(key);
            return;
          }
          if (attempt == 2 || token.isCancelled) return;
          await Future<void>.delayed(Duration(seconds: 1 << attempt));
        }
      } finally {
        if (identical(receiptTokens[actionKey], token)) {
          receiptTokens.remove(actionKey);
        }
      }
    }());
  }

  /// تحديث حالة الرسالة في الذاكرة المحلية كمقروءة فور نجاح التحديث على الخادم
  void markMessageLocallySeen(String key) {
    if (cubit.isClosed) return;
    final message = loadedMessages[key];
    if (message == null || message.isSeen) return;

    loadedMessages[key] = message.copyWith(isSeen: true);
    emitMessages(loadingState: SuccessfulLoading());
  }

  /// تحميل دفعة سابقة من الرسائل القديمة (Pagination) عند السحب لأعلى
  Future<void> loadOlderMessages() async {
    final sortedLoaded = sortedLoadedMessages();
    final hiddenCount = (sortedLoaded.length - visibleCount)
        .clamp(0, sortedLoaded.length)
        .toInt();
    if (cubit.isClosed ||
        cubit.state.isLoadingOlder ||
        (hiddenCount == 0 && !hasMoreOwn && !hasMoreIncoming)) {
      return;
    }

    final userId = currentUserId;
    final partnerId = otherUserId;
    if (userId.isEmpty || partnerId == null || partnerId.isEmpty) return;

    final hiddenBySender = <String, int>{};
    for (final message in sortedLoaded.take(hiddenCount)) {
      hiddenBySender.update(
        message.senderId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final ownPageSize = (pageSize - (hiddenBySender[userId] ?? 0))
        .clamp(0, pageSize)
        .toInt();
    final incomingPageSize = (pageSize - (hiddenBySender[partnerId] ?? 0))
        .clamp(0, pageSize)
        .toInt();

    cubit.emit(cubit.state.copyWith(isLoadingOlder: true));
    olderCancelToken?.cancel();
    final cancelToken = CancelToken();
    olderCancelToken = cancelToken;

    var failureMessage = await loadPendingMessages();
    if (cubit.isClosed || cancelToken.isCancelled) return;

    final Future<Either<Failure, ChatPage>?> ownFuture =
        hasMoreOwn && ownCursor != null && ownPageSize > 0
        ? getOlderMessagesUseCase.call(
            messageOwnerId: partnerId,
            conversationId: cubit.conversationId,
            senderId: userId,
            orderBy: MessageModel.createdAtEndPoint,
            cursor: ownCursor,
            pageSize: ownPageSize,
            cancelToken: cancelToken,
          )
        : Future.value(null);

    final Future<Either<Failure, ChatPage>?> incomingFuture =
        hasMoreIncoming && incomingCursor != null && incomingPageSize > 0
        ? getOlderMessagesUseCase.call(
            messageOwnerId: userId,
            conversationId: cubit.conversationId,
            senderId: partnerId,
            orderBy: MessageModel.deliveredAtEndPoint,
            cursor: incomingCursor,
            pageSize: incomingPageSize,
            cancelToken: cancelToken,
          )
        : Future.value(null);

    late final List<Either<Failure, ChatPage>?> results;
    try {
      results = await Future.wait([ownFuture, incomingFuture]);
    } catch (error, stackTrace) {
      if (cubit.isClosed || cancelToken.isCancelled) return;
      final message = FailureMapper.fromObject(error, stackTrace).message;
      cubit.emit(
        cubit.state.copyWith(
          isLoadingOlder: false,
          loadingState: FailureLoading(message),
        ),
      );
      showToast(text: message, state: ToastStates.error);
      return;
    }

    if (cubit.isClosed || cancelToken.isCancelled) return;

    final ownResult = results[0];
    if (ownResult != null) {
      ownResult.fold((failure) => failureMessage = failure.message, (page) {
        mergePage(page, senderId: userId);
        ownCursor = page.nextCursor;
        hasMoreOwn = page.hasMore;
      });
    }

    final incomingResult = results[1];
    if (incomingResult != null) {
      incomingResult.fold((failure) => failureMessage ??= failure.message, (
        page,
      ) {
        mergePage(page, senderId: partnerId);
        incomingCursor = page.nextCursor;
        hasMoreIncoming = page.hasMore;
      });
    }

    if (cubit.isClosed || cancelToken.isCancelled) return;

    visibleCount += pageSize;
    emitMessages(
      isLoadingOlder: false,
      loadingState: failureMessage == null
          ? null
          : FailureLoading(failureMessage!),
    );

    if (failureMessage != null) {
      showToast(text: failureMessage!, state: ToastStates.error);
    }
  }

  /// دمج عناصر الصفحة المحملة في خريطة الرسائل المحلية
  int mergePage(
    ChatPage page, {
    required String senderId,
    bool countAsLive = false,
  }) {
    final incomingList = <MessageEntity>[];
    final confirmedOutgoingIds = <String>[];
    var addedCount = 0;

    for (final item in page.items) {
      try {
        final data = Map<String, dynamic>.from(item.data)
          ..[MessageModel.idEndPoint] = item.id
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => senderId);
        final message = MessageModel.fromJson(data);
        final key = cacheKey(message);
        final previousMessage = loadedMessages[key];
        final merged = mergeMessage(message, previousMessage);

        if (senderId != currentUserId && merged.deliveredAt == null) {
          // Catch-up can encounter records before their receipt is stored.
          // Keep them out of the visible history until the incoming stream
          // reports the deliveredAt update.
          updateIncomingReceipt(merged);
          continue;
        }

        if (previousMessage == null && senderId != currentUserId) {
          addedCount++;
        }
        loadedMessages[key] = merged;

        if (senderId == currentUserId) {
          confirmedOutgoingIds.add(message.id);
          if (previousMessage?.isPending == true ||
              previousMessage?.isFailed == true) {
            sendFailureTimers.remove(key)?.cancel();
            sendCancelTokens.remove(key)?.cancel();
          }
        } else {
          incomingList.add(merged);
        }
      } catch (_) {
        // تجاوز الرسالة غير الصالحة
      }
    }

    discardPendingMessages(confirmedOutgoingIds);

    incomingList.sort((a, b) {
      final cmp = a.submittedAt.compareTo(b.submittedAt);
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

    for (final msg in incomingList) {
      updateIncomingReceipt(msg);
    }

    if (countAsLive) visibleCount += addedCount;
    return addedCount;
  }

  /// Loads locally queued outgoing messages newer than the current server-page
  /// boundary. Older pending messages are picked up as pagination moves back.
  Future<String?> loadPendingMessages({int? createdAtInclusive}) async {
    try {
      final pendingMessages = await pendingMessagesLocalDataSource.getAfter(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        createdAtInclusive: createdAtInclusive,
      );
      final confirmedIds = <String>[];

      for (final localMessage in pendingMessages) {
        final message = localMessage.message;
        final key = cacheKey(message);
        final currentMessage = loadedMessages[key];

        // The page or live status stream already confirmed this message.
        if (currentMessage != null &&
            !currentMessage.isPending &&
            !currentMessage.isFailed) {
          confirmedIds.add(message.id);
          continue;
        }
        // Do not turn an active send in this chat into a retryable failure.
        if (currentMessage?.isPending == true) continue;

        if (currentMessage == null) visibleCount++;
        loadedMessages[key] = message;
      }

      await pendingMessagesLocalDataSource.deleteMany(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        messageIds: confirmedIds,
      );
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }

  void discardPendingMessages(Iterable<String> messageIds) {
    final ids = messageIds.toSet().toList(growable: false);
    if (ids.isEmpty || currentUserId.isEmpty) return;
    unawaited(
      pendingMessagesLocalDataSource
          .deleteMany(
            accountId: currentUserId,
            conversationId: cubit.conversationId,
            messageIds: ids,
          )
          .catchError((_) {}),
    );
  }

  /// ترتيب الرسائل المحملة زمنياً للعرض الصحيح في القائمة
  List<MessageEntity> sortedLoadedMessages() {
    final messages = loadedMessages.values.toList();
    messages.sort((a, b) {
      final timeCmp = displayOrder(a).compareTo(displayOrder(b));
      if (timeCmp != 0) return timeCmp;
      final senderCmp = a.senderId.compareTo(b.senderId);
      if (senderCmp != 0) return senderCmp;
      return a.id.compareTo(b.id);
    });
    return messages;
  }

  int displayOrder(MessageEntity message) {
    return MessageTimelineOrder.timestampFor(message, currentUserId);
  }

  int _nextLocalTimelineTimestamp() {
    final lowerBounds = loadedMessages.values.map((message) {
      // Both timestamps are recorded on this device for this user's view:
      // createdAt for outgoing messages, deliveredAt for incoming ones.
      return message.senderId == currentUserId
          ? message.createdAt.millisecondsSinceEpoch
          : message.deliveredAt?.millisecondsSinceEpoch ?? 0;
    });
    return localTimelineClock.next(
      now: DateTime.now(),
      lowerBounds: lowerBounds,
    );
  }

  /// دمج رسالة جديدة مع النسخة الموجودة في الذاكرة للحفاظ على أحدث الحالات
  MessageEntity mergeMessage(
    MessageEntity incomingMessage,
    MessageEntity? currentMessage,
  ) {
    if (currentMessage == null) return incomingMessage;

    final inDelivered = incomingMessage.deliveredAt;
    final curDelivered = currentMessage.deliveredAt;
    final deliveredAt = inDelivered == null
        ? curDelivered
        : (curDelivered == null || inDelivered.isAfter(curDelivered)
              ? inDelivered
              : curDelivered);

    final submittedAt =
        incomingMessage.submittedAt.isAfter(currentMessage.submittedAt)
        ? incomingMessage.submittedAt
        : currentMessage.submittedAt;

    return incomingMessage.copyWith(
      deliveredAt: deliveredAt,
      submittedAt: submittedAt,
      isSeen: incomingMessage.isSeen || currentMessage.isSeen,
      isPending: false,
      isFailed: false,
    );
  }

  String cacheKey(MessageEntity message) => '${message.senderId}/${message.id}';

  /// تحديث حالة الـ State بالرسائل المرئية الحالية
  void emitMessages({
    LoadingState? loadingState,
    bool? isLoadingOlder,
    ChatConnectionStatus? connectionStatus,
  }) {
    if (cubit.isClosed) return;
    final sorted = sortedLoadedMessages();
    final startIndex = (sorted.length - visibleCount)
        .clamp(0, sorted.length)
        .toInt();

    cubit.emit(
      cubit.state.copyWith(
        messages: sorted.sublist(startIndex),
        loadingState: loadingState,
        isLoadingOlder: isLoadingOlder,
        connectionStatus: connectionStatus ?? cubit.state.connectionStatus,
      ),
    );
  }

  /// إرسال رسالة جديدة بنمط Optimistic UI فوري
  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || cubit.isClosed) return;

    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (senderId.isEmpty || recipientId == null || recipientId.isEmpty) {
      showToast(
        text: 'Could not identify the conversation member',
        state: ToastStates.error,
      );
      return;
    }

    statusHandler.updateTyping('');

    final createdAtMs = _nextLocalTimelineTimestamp();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(createdAtMs);

    final optimisticMessage = MessageModel(
      id: createMessageId(createdAtMs),
      content: trimmed,
      type: type,
      senderId: senderId,
      createdAt: createdAt,
      submittedAt: createdAt,
      deliveredAt: null,
      isSeen: false,
      isPending: true,
    );

    final key = cacheKey(optimisticMessage);
    if (!loadedMessages.containsKey(key)) {
      visibleCount++;
    }
    loadedMessages[key] = optimisticMessage;
    emitMessages(loadingState: SuccessfulLoading());
    final persistenceFailure = await persistPendingMessage(
      optimisticMessage,
      recipientId,
    );
    if (persistenceFailure != null) {
      if (!cubit.isClosed) {
        loadedMessages[key] = optimisticMessage.copyWith(
          isPending: false,
          isFailed: true,
        );
        emitMessages(loadingState: SuccessfulLoading());
        showToast(
          text: 'Could not save the message locally: $persistenceFailure',
          state: ToastStates.error,
        );
      }
      return;
    }
    if (cubit.isClosed) return;
    unawaited(attemptMessageSend(optimisticMessage));
  }

  /// إنشاء معرّف عشوائي فريد للرسالة يجمع بين الوقت الزمني وسلسلة عشوائية
  String createMessageId(int createdAtMs) {
    final randomPart = List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    return '$createdAtMs-$randomPart';
  }

  /// إعادة إرسال رسالة فاشلة
  void retryMessage(MessageEntity message) {
    if (cubit.isClosed || !message.isFailed) return;
    final key = cacheKey(message);
    final loadedMessage = loadedMessages[key];
    if (loadedMessage == null || !loadedMessage.isFailed) return;
    unawaited(attemptMessageSend(loadedMessage));
  }

  /// تنفيذ إرسال الرسالة إلى السيرفر مع مراقبة النتيجة والمهلة
  Future<void> attemptMessageSend(MessageEntity message) async {
    final key = cacheKey(message);
    if (!sendInFlightKeys.add(key)) return;

    try {
      await _attemptMessageSend(message, key);
    } finally {
      sendInFlightKeys.remove(key);
    }
  }

  Future<void> _attemptMessageSend(MessageEntity message, String key) async {
    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (cubit.isClosed ||
        senderId.isEmpty ||
        recipientId == null ||
        recipientId.isEmpty) {
      return;
    }

    final latestMessage = loadedMessages[key];
    if (latestMessage == null || latestMessage.senderId != senderId) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();

    final pendingMessage = latestMessage.copyWith(
      isPending: true,
      isFailed: false,
    );
    loadedMessages[key] = pendingMessage;

    final persistenceFailure = await persistPendingMessage(
      pendingMessage,
      recipientId,
    );
    if (persistenceFailure != null) {
      final currentMessage = loadedMessages[key];
      if (currentMessage != null) {
        loadedMessages[key] = currentMessage.copyWith(
          isPending: false,
          isFailed: true,
        );
      }
      emitMessages(loadingState: SuccessfulLoading());
      showToast(
        text: 'Could not save the message locally: $persistenceFailure',
        state: ToastStates.error,
      );
      return;
    }
    if (cubit.isClosed) return;

    final cancelToken = CancelToken();
    sendCancelTokens[key] = cancelToken;
    emitMessages(loadingState: SuccessfulLoading());

    // مؤقت مهلة الإرسال (15 ثانية) لوضع علامة الفشل إذا علق الاتصال
    sendFailureTimers[key] = Timer(sendFailureDelay, () {
      markMessageSendFailed(key);
    });

    try {
      final result = await sendMessageUseCase.call(
        conversationId: cubit.conversationId,
        recipientId: recipientId,
        message: pendingMessage,
        cancelToken: cancelToken,
      );

      if (cubit.isClosed || cancelToken.isCancelled) return;

      result.fold(
        (failure) {
          // في حال رفض الخادم أو وجود خطأ فوري، نضع علامة الفشل فوراً
          markMessageSendFailed(key);
        },
        (sentMessage) {
          markMessageSendSucceeded(key: key, message: sentMessage);
        },
      );
    } catch (_) {
      if (!cubit.isClosed && !cancelToken.isCancelled) {
        markMessageSendFailed(key);
      }
    }
  }

  /// وضع علامة فشل الإرسال على الرسالة لتفعيل زر إعادة المحاولة
  void markMessageSendFailed(String key) {
    if (cubit.isClosed) return;
    final message = loadedMessages[key];
    if (message == null || !message.isPending) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    final failedMessage = message.copyWith(isPending: false, isFailed: true);
    loadedMessages[key] = failedMessage;
    final recipientId = otherUserId;
    if (recipientId != null && recipientId.isNotEmpty) {
      unawaited(() async {
        await persistPendingMessage(failedMessage, recipientId);
      }());
    }
    emitMessages(loadingState: SuccessfulLoading());
  }

  /// تأكيد نجاح الإرسال وتحديث الرسالة ببيانات السيرفر المؤكدة
  void markMessageSendSucceeded({
    required String key,
    required MessageEntity message,
  }) {
    final currentMessage = loadedMessages[key];
    if (currentMessage == null) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    loadedMessages[key] = mergeMessage(
      message,
      currentMessage,
    ).copyWith(isPending: false, isFailed: false);
    discardPendingMessages([message.id]);
    emitMessages(loadingState: SuccessfulLoading());
  }

  Future<String?> persistPendingMessage(
    MessageEntity message,
    String recipientId,
  ) async {
    try {
      await pendingMessagesLocalDataSource.save(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        recipientId: recipientId,
        message: message,
      );
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }

  /// إلغاء جميع العمليات النشطة وتنظيف الموارد
  Future<void> cancelActiveWork() async {
    await statusHandler.stop();
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;

    summaryCancelToken?.cancel();
    messageListenCancelToken?.cancel();
    ownStatusListenCancelToken?.cancel();
    loadCancelToken?.cancel();
    olderCancelToken?.cancel();
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    incomingCatchUpTarget = null;
    countIncomingCatchUpAsLive = false;
    isCatchingUpIncoming = false;

    for (final token in sendCancelTokens.values) {
      token.cancel();
    }
    sendCancelTokens.clear();
    // In-flight calls release their reservation in their finally block.

    for (final timer in sendFailureTimers.values) {
      timer.cancel();
    }
    sendFailureTimers.clear();

    for (final token in receiptTokens.values) {
      token.cancel();
    }
    receiptTokens.clear();

    final prevMsgSub = messageSubscription;
    final prevStatusSub = ownStatusSubscription;
    messageSubscription = null;
    ownStatusSubscription = null;

    await prevMsgSub?.cancel();
    await prevStatusSub?.cancel();
  }

  void updateTyping(String value) => statusHandler.updateTyping(value);

  /// إعادة الاتصال بالشبكة واستدراك الرسائل الفائتة
  Future<void> reconnect() async {
    if (cubit.isClosed) return;

    if (loadedMessages.isEmpty) {
      await start();
      return;
    }

    final currentRequestId = ++startRequestId;
    cubit.emit(
      cubit.state.copyWith(connectionStatus: ChatConnectionStatus.connecting),
    );

    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    isCatchingUpIncoming = false;

    final partnerId = otherUserId;
    final userId = currentUserId;
    if (partnerId == null || partnerId.isEmpty || userId.isEmpty) {
      await start();
      return;
    }

    await connectIncomingMessageStream(partnerId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;
    await connectOwnMessageStatusStream(partnerId, userId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final latestCursor = latestIncomingSubmittedCursor();
    if (latestCursor != null) {
      queueIncomingCatchUp(latestCursor, countAsLive: true);
    }
  }

  bool isNetworkFailure(Failure failure) {
    final msg = failure.message.toLowerCase();
    return failure.code == 'network' ||
        msg.contains('network') ||
        msg.contains('connection') ||
        msg.contains('socket') ||
        msg.contains('internet') ||
        msg.contains('offline');
  }

  Future<void> dispose() async {
    startRequestId++;
    await connectivitySubscription?.cancel();
    connectivitySubscription = null;
    await cancelActiveWork();
  }
}
