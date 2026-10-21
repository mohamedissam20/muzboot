import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_pending_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/save_pending_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/mark_pending_message_failed_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/delete_pending_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';

import '../chat_cubit.dart';

class ChatHandler {
  static const int _pageSize = 50;
  static const int _presenceFreshnessMs = 25000;
  static const int _typingFreshnessMs = 5000;
  static const Duration _typingHeartbeatInterval = Duration(seconds: 2);
  static const Duration _typingIdleDelay = Duration(seconds: 2);
  static const Duration _sendFailureDelay = Duration(seconds: 15);
  static const Uuid _uuid = Uuid();

  final ChatCubit _cubit;
  final GetConversationSummaryUseCase getConversationSummaryUseCase;
  final ListenMessagesUseCase listenMessagesUseCase;
  final ListenTypingUseCase listenTypingUseCase;
  final ListenPresenceUseCase listenPresenceUseCase;
  final SetTypingUseCase setTypingUseCase;
  final GetOlderMessagesUseCase getOlderMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final UpdateMessageReceiptUseCase updateMessageReceiptUseCase;
  final GetPendingMessagesUseCase getPendingMessagesUseCase;
  final SavePendingMessageUseCase savePendingMessageUseCase;
  final MarkPendingMessageFailedUseCase markPendingMessageFailedUseCase;
  final DeletePendingMessageUseCase deletePendingMessageUseCase;

  ChatHandler(
    this._cubit, {
    required this.getConversationSummaryUseCase,
    required this.listenMessagesUseCase,
    required this.listenTypingUseCase,
    required this.listenPresenceUseCase,
    required this.setTypingUseCase,
    required this.getOlderMessagesUseCase,
    required this.sendMessageUseCase,
    required this.updateMessageReceiptUseCase,
    required this.getPendingMessagesUseCase,
    required this.savePendingMessageUseCase,
    required this.markPendingMessageFailedUseCase,
    required this.deletePendingMessageUseCase,
  });

  CancelToken? _summaryCancelToken;
  CancelToken? _messageListenCancelToken;
  CancelToken? _ownStatusListenCancelToken;
  CancelToken? _typingCancelToken;
  CancelToken? _presenceCancelToken;
  CancelToken? _loadCancelToken;
  CancelToken? _olderCancelToken;
  CancelToken? _typingWriteCancelToken;

  StreamSubscription? _messageSubscription;
  StreamSubscription? _ownStatusSubscription;
  StreamSubscription? _typingSubscription;
  StreamSubscription? _presenceSubscription;
  Timer? _typingTimer;
  Timer? _typingHeartbeatTimer;
  Timer? _typingExpiryTimer;
  Timer? _presenceExpiryTimer;

  final Map<String, CancelToken> _deliveryTokens = {};
  final Map<String, CancelToken> _seenTokens = {};
  final Map<String, CancelToken> _sendCancelTokens = {};
  final Map<String, Timer> _sendFailureTimers = {};
  final Map<String, int> _sendAttemptByMessage = {};
  final Map<String, MessageEntity> _loadedMessages = {};
  Map<String, dynamic>? _latestTypingSnapshot;

  int _visibleCount = _pageSize;
  bool _messageStreamReceivedInitialSnapshot = false;
  bool _hasMoreOwn = false;
  bool _hasMoreIncoming = false;
  bool _isTypingActive = false;
  bool _isTypingWriteInFlight = false;
  bool _typingRefreshPending = false;
  bool _isViewingLatest = true;
  int? _lastOutgoingCreatedAtMs;
  ChatPaginationCursor? _ownCursor;
  ChatPaginationCursor? _incomingCursor;

  String get _currentUserId => AppConstants.user?.id ?? '';
  String? get _otherUserId => _cubit.state.otherUserId ?? _cubit.otherUserId;

  Future<void> start() async {
    if (_cubit.isClosed) return;

    final currentUserId = _currentUserId;
    if (currentUserId.isEmpty) {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: const FailureLoading('User is not authenticated'),
        ),
      );
      return;
    }

    await _cancelActiveWork();
    _loadedMessages.clear();
    _visibleCount = _pageSize;
    _messageStreamReceivedInitialSnapshot = false;
    _latestTypingSnapshot = null;
    _hasMoreOwn = false;
    _hasMoreIncoming = false;
    _isViewingLatest = true;
    _ownCursor = null;
    _incomingCursor = null;

    _cubit.emit(
      _cubit.state.copyWith(
        loadingState: Loading(),
        messages: const [],
        isPresenceStreamConnected: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        clearOtherUserLastSeenAt: true,
        isLoadingOlder: false,
        isSending: false,
      ),
    );

    final pendingMessagesResult = await getPendingMessagesUseCase.call(
      userId: currentUserId,
      conversationId: _cubit.conversationId,
    );
    if (_cubit.isClosed) return;
    pendingMessagesResult.fold(
      (_) => showToast(
        text: 'Could not restore saved unsent messages on this device.',
        state: ToastStates.error,
      ),
      (pendingMessages) {
        for (final message in pendingMessages) {
          _loadedMessages[_cacheKey(message)] = message;
        }
      },
    );
    if (_loadedMessages.isNotEmpty) {
      _emitMessages(loadingState: Loading());
    }

    // Start status listeners while the conversation summary is being fetched.
    // The conversation list normally supplies otherUserId; the summary below
    // remains the authoritative fallback when the route does not.
    unawaited(_connectTypingStream());
    final routeOtherUserId = _cubit.otherUserId;
    if (routeOtherUserId != null && routeOtherUserId.isNotEmpty) {
      unawaited(_connectPresenceStream(routeOtherUserId));
    }

    _summaryCancelToken = CancelToken();
    final summaryResult = await getConversationSummaryUseCase.call(
      userId: currentUserId,
      conversationId: _cubit.conversationId,
      cancelToken: _summaryCancelToken!,
    );
    if (_cubit.isClosed || _summaryCancelToken!.isCancelled) return;

    String? summaryFailure;
    final summaryOtherUserId = summaryResult.fold(
      (failure) {
        summaryFailure = failure.message;
        return null;
      },
      (summary) {
        return summary.otherUserId.isEmpty ? null : summary.otherUserId;
      },
    );
    final otherUserId = summaryOtherUserId ?? _cubit.otherUserId;

    if (otherUserId == null || otherUserId.isEmpty) {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: FailureLoading(
            summaryFailure ?? 'The other conversation member is missing.',
          ),
        ),
      );
      return;
    }

    _cubit.emit(_cubit.state.copyWith(otherUserId: otherUserId));
    final typingSnapshot = _latestTypingSnapshot;
    if (typingSnapshot != null) {
      _applyTypingSnapshot(typingSnapshot, otherUserId);
    }

    // The route usually supplies this ID so presence starts alongside the
    // summary request. Start it here only when it was not available earlier.
    if (routeOtherUserId != otherUserId) {
      unawaited(_connectPresenceStream(otherUserId));
    }

    _loadCancelToken = CancelToken();
    final loadToken = _loadCancelToken!;
    final results = await Future.wait([
      getOlderMessagesUseCase.call(
        messageOwnerId: otherUserId,
        conversationId: _cubit.conversationId,
        senderId: currentUserId,
        orderBy: MessageModel.createdAtEndPoint,
        cancelToken: loadToken,
      ),
      getOlderMessagesUseCase.call(
        messageOwnerId: currentUserId,
        conversationId: _cubit.conversationId,
        senderId: otherUserId,
        orderBy: MessageModel.deliveredAtEndPoint,
        cancelToken: loadToken,
      ),
    ]);

    if (_cubit.isClosed || loadToken.isCancelled) return;

    String? loadFailure = summaryFailure;
    results[0].fold((failure) => loadFailure ??= failure.message, (page) {
      _mergePage(page, senderId: currentUserId);
      _ownCursor = page.nextCursor;
      _hasMoreOwn = page.hasMore;
    });
    results[1].fold((failure) => loadFailure ??= failure.message, (page) {
      _mergePage(page, senderId: otherUserId);
      _incomingCursor = page.nextCursor;
      _hasMoreIncoming = page.hasMore;
    });

    _emitMessages(
      loadingState: loadFailure == null
          ? SuccessfulLoading()
          : FailureLoading(loadFailure!),
    );

    // Start the incoming-message stream after the two initial pages are read.
    // Its first snapshot is merged without being counted as live new messages.
    await _connectIncomingMessageStream(otherUserId);
    await _connectOwnMessageStatusStream(otherUserId, currentUserId);
  }

  Future<void> _connectIncomingMessageStream(String otherUserId) async {
    _messageListenCancelToken = CancelToken();
    final result = await listenMessagesUseCase.call(
      viewerId: _currentUserId,
      conversationId: _cubit.conversationId,
      senderId: otherUserId,
      cancelToken: _messageListenCancelToken!,
    );
    if (_cubit.isClosed || _messageListenCancelToken!.isCancelled) return;

    result.fold(
      (failure) => _cubit.emit(
        _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
      ),
      (stream) {
        _messageSubscription = stream.listen(
          (snapshotResult) {
            if (_cubit.isClosed) return;
            snapshotResult.fold(
              (failure) => _cubit.emit(
                _cubit.state.copyWith(
                  loadingState: FailureLoading(failure.message),
                ),
              ),
              _handleIncomingSnapshot,
            );
          },
          onError: (Object error) {
            if (_cubit.isClosed) return;
            _cubit.emit(
              _cubit.state.copyWith(
                loadingState: FailureLoading(error.toString()),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _connectOwnMessageStatusStream(
    String messageOwnerId,
    String senderId,
  ) async {
    _ownStatusListenCancelToken?.cancel();
    await _ownStatusSubscription?.cancel();
    if (_cubit.isClosed) return;

    final cancelToken = CancelToken();
    _ownStatusListenCancelToken = cancelToken;
    final result = await listenMessagesUseCase.call(
      viewerId: messageOwnerId,
      conversationId: _cubit.conversationId,
      senderId: senderId,
      cancelToken: cancelToken,
    );
    if (_cubit.isClosed || cancelToken.isCancelled) return;

    result.fold((_) {}, (stream) {
      _ownStatusSubscription = stream.listen((snapshotResult) {
        if (_cubit.isClosed || cancelToken.isCancelled) return;
        snapshotResult.fold((_) {}, _handleOwnMessageStatusSnapshot);
      }, onError: (_) {});
    });
  }

  void _handleOwnMessageStatusSnapshot(Map<String, dynamic> snapshot) {
    if (_cubit.isClosed) return;

    var hasUpdates = false;
    for (final entry in snapshot.entries) {
      if (entry.value is! Map) continue;

      try {
        final data = Map<String, dynamic>.from(entry.value as Map)
          ..[MessageModel.idEndPoint] = entry.key
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => _currentUserId);
        final serverMessage = MessageModel.fromJson(data);
        final key = _cacheKey(serverMessage);
        final currentMessage = _loadedMessages[key];
        if (currentMessage == null) continue;

        final deliveredAt =
            serverMessage.deliveredAt ?? currentMessage.deliveredAt;
        final isSeen = currentMessage.isSeen || serverMessage.isSeen;
        final wasAwaitingSend =
            currentMessage.isPending || currentMessage.isFailed;
        if (deliveredAt == currentMessage.deliveredAt &&
            isSeen == currentMessage.isSeen &&
            !wasAwaitingSend) {
          continue;
        }

        _loadedMessages[key] = MessageModel(
          id: currentMessage.id,
          content: currentMessage.content,
          type: currentMessage.type,
          senderId: currentMessage.senderId,
          createdAt: currentMessage.createdAt,
          submittedAt: currentMessage.submittedAt,
          deliveredAt: deliveredAt,
          isSeen: isSeen,
          isPending: false,
          isFailed: false,
        ).toEntity();
        _sendFailureTimers.remove(key)?.cancel();
        _sendCancelTokens.remove(key)?.cancel();
        _sendAttemptByMessage.remove(key);
        _removePendingMessage(serverMessage.id);
        hasUpdates = true;
      } catch (_) {
        // Ignore malformed status records without interrupting the stream.
      }
    }

    if (hasUpdates) {
      _emitMessages(
        isSending: _sendCancelTokens.isNotEmpty,
        loadingState: SuccessfulLoading(),
      );
    }
  }

  Future<void> _connectTypingStream() async {
    _typingCancelToken?.cancel();
    await _typingSubscription?.cancel();
    final cancelToken = CancelToken();
    _typingCancelToken = cancelToken;
    final result = await listenTypingUseCase.call(
      conversationId: _cubit.conversationId,
      cancelToken: cancelToken,
    );
    if (_cubit.isClosed || cancelToken.isCancelled) return;

    result.fold((_) => _clearOtherUserTyping(), (stream) {
      _typingSubscription = stream.listen((snapshotResult) {
        if (_cubit.isClosed) return;
        snapshotResult.fold((_) => _clearOtherUserTyping(), (snapshot) {
          _latestTypingSnapshot = snapshot;
          final otherUserId = _otherUserId;
          if (otherUserId != null) {
            _applyTypingSnapshot(snapshot, otherUserId);
          }
        });
      }, onError: (_) => _clearOtherUserTyping());
    });
  }

  void _applyTypingSnapshot(Map<String, dynamic> snapshot, String userId) {
    final userTyping = snapshot[userId];
    final rawTimestamp = userTyping is Map ? userTyping['lastTypingAt'] : null;
    final lastTypingAt = rawTimestamp is num ? rawTimestamp.toInt() : null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final isTyping =
        lastTypingAt != null && now - lastTypingAt <= _typingFreshnessMs;

    _typingExpiryTimer?.cancel();
    if (isTyping) {
      // Allow a short grace beyond the 2-second heartbeat for network jitter.
      final remainingMs = lastTypingAt + _typingFreshnessMs - now + 1;
      _typingExpiryTimer = Timer(
        Duration(milliseconds: remainingMs > 0 ? remainingMs : 1),
        _clearOtherUserTyping,
      );
    }

    _cubit.emit(_cubit.state.copyWith(isOtherUserTyping: isTyping));
  }

  void _clearOtherUserTyping() {
    _typingExpiryTimer?.cancel();
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(isOtherUserTyping: false));
  }

  Future<void> _connectPresenceStream(String userId) async {
    if (_cubit.isClosed) return;

    _presenceCancelToken?.cancel();
    await _presenceSubscription?.cancel();
    if (_cubit.isClosed) return;

    final cancelToken = CancelToken();
    _presenceCancelToken = cancelToken;
    final result = await listenPresenceUseCase.call(
      userId: userId,
      cancelToken: cancelToken,
    );
    if (_cubit.isClosed || cancelToken.isCancelled) return;

    result.fold(
      (_) =>
          _cubit.emit(_cubit.state.copyWith(isPresenceStreamConnected: false)),
      (stream) {
        _presenceSubscription = stream.listen(
          (snapshotResult) {
            if (_cubit.isClosed || cancelToken.isCancelled) return;
            snapshotResult.fold(
              (_) => _cubit.emit(
                _cubit.state.copyWith(isPresenceStreamConnected: false),
              ),
              (snapshot) {
                final lastSeen = snapshot['lastSeen'];
                final lastSeenAt = lastSeen is num ? lastSeen.toInt() : null;
                final now = DateTime.now().millisecondsSinceEpoch;
                final isOnline =
                    lastSeenAt != null &&
                    now - lastSeenAt <= _presenceFreshnessMs;
                _presenceExpiryTimer?.cancel();
                if (isOnline) {
                  // The status becomes stale only after it is older than 25s.
                  final remainingMs =
                      lastSeenAt + _presenceFreshnessMs - now + 1;
                  _presenceExpiryTimer = Timer(
                    Duration(milliseconds: remainingMs > 0 ? remainingMs : 1),
                    () {
                      if (_cubit.isClosed) return;
                      _cubit.emit(
                        _cubit.state.copyWith(isOtherUserOnline: false),
                      );
                    },
                  );
                }
                _cubit.emit(
                  _cubit.state.copyWith(
                    isPresenceStreamConnected: true,
                    isOtherUserOnline: isOnline,
                    otherUserLastSeenAt: lastSeenAt,
                    clearOtherUserLastSeenAt: lastSeenAt == null,
                  ),
                );
              },
            );
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_cubit.isClosed || cancelToken.isCancelled) return;
            _cubit.emit(
              _cubit.state.copyWith(isPresenceStreamConnected: false),
            );
          },
        );
      },
    );
  }

  void _handleIncomingSnapshot(Map<String, dynamic> snapshot) {
    if (_cubit.isClosed) return;

    final otherUserId = _otherUserId;
    if (otherUserId == null || otherUserId.isEmpty) return;

    var newMessageCount = 0;
    for (final entry in snapshot.entries) {
      if (entry.value is! Map) continue;

      try {
        final data = Map<String, dynamic>.from(entry.value as Map)
          ..[MessageModel.idEndPoint] = entry.key
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => otherUserId);
        final message = MessageModel.fromJson(data);
        final cacheKey = _cacheKey(message);
        if (!_loadedMessages.containsKey(cacheKey)) {
          newMessageCount++;
        }
        _loadedMessages[cacheKey] = message;

        _updateIncomingReceipt(message);
      } catch (_) {
        // Ignore malformed records without interrupting the live stream.
      }
    }

    final isInitialStreamSnapshot = !_messageStreamReceivedInitialSnapshot;
    _messageStreamReceivedInitialSnapshot = true;
    if (!isInitialStreamSnapshot) {
      _visibleCount += newMessageCount;
    }

    _emitMessages(loadingState: SuccessfulLoading());
  }

  void updateViewingLatest(bool isViewingLatest) {
    if (_cubit.isClosed || _isViewingLatest == isViewingLatest) return;
    _isViewingLatest = isViewingLatest;
    if (!isViewingLatest) return;

    for (final message in _cubit.state.messages) {
      if (message.senderId != _currentUserId && !message.isSeen) {
        _markAsSeen(message);
      }
    }
  }

  void _updateIncomingReceipt(MessageEntity message) {
    if (message.senderId == _currentUserId) return;
    if (_isViewingLatest && !message.isSeen) {
      _markAsSeen(message);
    } else if (message.deliveredAt == null) {
      _markAsDelivered(message);
    }
  }

  void _markAsDelivered(MessageEntity message) {
    final viewerId = _currentUserId;
    final senderId = message.senderId;
    if (viewerId.isEmpty || senderId.isEmpty || senderId == viewerId) return;

    final cacheKey = _cacheKey(message);
    if (_deliveryTokens.containsKey(cacheKey)) return;

    final token = CancelToken();
    _deliveryTokens[cacheKey] = token;
    unawaited(() async {
      try {
        for (var attempt = 0; attempt < 3; attempt++) {
          if (_cubit.isClosed || token.isCancelled) return;
          var succeeded = false;
          try {
            final result = await updateMessageReceiptUseCase.call(
              viewerId: viewerId,
              conversationId: _cubit.conversationId,
              senderId: senderId,
              messageId: message.id,
              markDeliveredAt: true,
              markSeen: false,
              cancelToken: token,
            );
            succeeded = result.fold((_) => false, (value) => value);
          } catch (_) {
            // Retry transient delivery-receipt failures below.
          }
          if (succeeded || attempt == 2 || token.isCancelled) return;
          await Future<void>.delayed(Duration(seconds: 1 << attempt));
        }
      } finally {
        if (identical(_deliveryTokens[cacheKey], token)) {
          _deliveryTokens.remove(cacheKey);
        }
      }
    }());
  }

  void _markAsSeen(MessageEntity message) {
    final viewerId = _currentUserId;
    final senderId = message.senderId;
    if (viewerId.isEmpty || senderId.isEmpty || senderId == viewerId) return;

    final cacheKey = _cacheKey(message);
    if (_seenTokens.containsKey(cacheKey)) return;

    final token = CancelToken();
    _seenTokens[cacheKey] = token;
    unawaited(() async {
      try {
        for (var attempt = 0; attempt < 3; attempt++) {
          if (_cubit.isClosed || token.isCancelled) return;
          var succeeded = false;
          try {
            final result = await updateMessageReceiptUseCase.call(
              viewerId: viewerId,
              conversationId: _cubit.conversationId,
              senderId: senderId,
              messageId: message.id,
              markDeliveredAt: message.deliveredAt == null,
              markSeen: true,
              cancelToken: token,
            );
            succeeded = result.fold((_) => false, (value) => value);
          } catch (_) {
            // Retry transient read-receipt failures below.
          }
          if (succeeded) {
            _markMessageLocallySeen(cacheKey);
            return;
          }
          if (attempt == 2 || token.isCancelled) return;
          await Future<void>.delayed(Duration(seconds: 1 << attempt));
        }
      } finally {
        if (identical(_seenTokens[cacheKey], token)) {
          _seenTokens.remove(cacheKey);
        }
      }
    }());
  }

  void _markMessageLocallySeen(String key) {
    if (_cubit.isClosed) return;
    final message = _loadedMessages[key];
    if (message == null || message.isSeen) return;

    _loadedMessages[key] = MessageModel(
      id: message.id,
      content: message.content,
      type: message.type,
      senderId: message.senderId,
      createdAt: message.createdAt,
      submittedAt: message.submittedAt,
      deliveredAt: message.deliveredAt,
      isSeen: true,
      isPending: message.isPending,
      isFailed: message.isFailed,
    ).toEntity();
    _emitMessages(loadingState: SuccessfulLoading());
  }

  Future<void> loadOlderMessages() async {
    final sortedLoaded = _sortedLoadedMessages();
    if (_cubit.isClosed ||
        _cubit.state.isLoadingOlder ||
        (sortedLoaded.length <= _visibleCount &&
            !_hasMoreOwn &&
            !_hasMoreIncoming)) {
      return;
    }

    if (sortedLoaded.length > _visibleCount) {
      _visibleCount = (_visibleCount + _pageSize)
          .clamp(0, sortedLoaded.length)
          .toInt();
      _emitMessages(isLoadingOlder: false);
      return;
    }

    final currentUserId = _currentUserId;
    final otherUserId = _otherUserId;
    if (currentUserId.isEmpty || otherUserId == null || otherUserId.isEmpty) {
      return;
    }

    _cubit.emit(_cubit.state.copyWith(isLoadingOlder: true));
    _olderCancelToken?.cancel();
    _olderCancelToken = CancelToken();
    final cancelToken = _olderCancelToken!;

    final Future<Either<Failure, ChatPage>?> ownFuture =
        _hasMoreOwn && _ownCursor != null
        ? getOlderMessagesUseCase.call(
            messageOwnerId: otherUserId,
            conversationId: _cubit.conversationId,
            senderId: currentUserId,
            orderBy: MessageModel.createdAtEndPoint,
            cursor: _ownCursor,
            cancelToken: cancelToken,
          )
        : Future.value(null);
    final Future<Either<Failure, ChatPage>?> incomingFuture =
        _hasMoreIncoming && _incomingCursor != null
        ? getOlderMessagesUseCase.call(
            messageOwnerId: currentUserId,
            conversationId: _cubit.conversationId,
            senderId: otherUserId,
            orderBy: MessageModel.deliveredAtEndPoint,
            cursor: _incomingCursor,
            cancelToken: cancelToken,
          )
        : Future.value(null);

    final results = await Future.wait([ownFuture, incomingFuture]);
    if (_cubit.isClosed || cancelToken.isCancelled) return;

    String? failureMessage;
    final ownResult = results[0];
    if (ownResult != null) {
      ownResult.fold((failure) => failureMessage = failure.message, (page) {
        _mergePage(page, senderId: currentUserId);
        _ownCursor = page.nextCursor;
        _hasMoreOwn = page.hasMore;
      });
    }

    final incomingResult = results[1];
    if (incomingResult != null) {
      incomingResult.fold((failure) => failureMessage ??= failure.message, (
        page,
      ) {
        _mergePage(page, senderId: otherUserId);
        _incomingCursor = page.nextCursor;
        _hasMoreIncoming = page.hasMore;
      });
    }

    _visibleCount += _pageSize;
    _emitMessages(
      isLoadingOlder: false,
      loadingState: failureMessage == null
          ? null
          : FailureLoading(failureMessage!),
    );
  }

  void _mergePage(ChatPage page, {required String senderId}) {
    for (final item in page.items) {
      try {
        final data = Map<String, dynamic>.from(item.data)
          ..[MessageModel.idEndPoint] = item.id
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => senderId);
        final message = MessageModel.fromJson(data);
        final key = _cacheKey(message);
        final previousMessage = _loadedMessages[key];
        _loadedMessages[key] = message;
        if (senderId == _currentUserId) {
          _removePendingMessage(message.id);
          if (previousMessage?.isPending == true ||
              previousMessage?.isFailed == true) {
            _sendFailureTimers.remove(key)?.cancel();
            _sendCancelTokens.remove(key)?.cancel();
            _sendAttemptByMessage.remove(key);
          }
        } else {
          _updateIncomingReceipt(message);
        }
      } catch (_) {
        // Ignore malformed records while keeping valid messages available.
      }
    }
  }

  List<MessageEntity> _sortedLoadedMessages() {
    final messages = _loadedMessages.values.toList();
    messages.sort((a, b) {
      final timestampComparison = _displayOrder(a).compareTo(_displayOrder(b));
      if (timestampComparison != 0) return timestampComparison;
      final senderComparison = a.senderId.compareTo(b.senderId);
      if (senderComparison != 0) return senderComparison;
      return a.id.compareTo(b.id);
    });
    return messages;
  }

  int _displayOrder(MessageEntity message) {
    if (message.senderId == _currentUserId) {
      return message.createdAt.millisecondsSinceEpoch;
    }
    return (message.deliveredAt ?? message.createdAt).millisecondsSinceEpoch;
  }

  String _cacheKey(MessageEntity message) =>
      '${message.senderId}/${message.id}';

  void _emitMessages({
    LoadingState? loadingState,
    bool? isLoadingOlder,
    bool? isSending,
  }) {
    if (_cubit.isClosed) return;
    final sorted = _sortedLoadedMessages();
    final startIndex = (sorted.length - _visibleCount)
        .clamp(0, sorted.length)
        .toInt();
    _cubit.emit(
      _cubit.state.copyWith(
        messages: sorted.sublist(startIndex),
        loadingState: loadingState,
        isLoadingOlder: isLoadingOlder,
        isSending: isSending ?? _sendCancelTokens.isNotEmpty,
      ),
    );
  }

  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || _cubit.isClosed) return;

    final senderId = _currentUserId;
    final recipientId = _otherUserId;
    if (senderId.isEmpty || recipientId == null || recipientId.isEmpty) {
      showToast(
        text: 'Could not identify the conversation member',
        state: ToastStates.error,
      );
      return;
    }

    _stopLocalTyping();

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final latestLoadedOutgoingMs = _loadedMessages.values
        .where((message) => message.senderId == senderId)
        .fold<int?>(
          null,
          (latest, message) =>
              latest == null ||
                  message.createdAt.millisecondsSinceEpoch > latest
              ? message.createdAt.millisecondsSinceEpoch
              : latest,
        );
    final previousOutgoingMs =
        [
          _lastOutgoingCreatedAtMs,
          latestLoadedOutgoingMs,
        ].whereType<int>().fold<int?>(
          null,
          (latest, value) => latest == null || value > latest ? value : latest,
        );
    final createdAtMs = previousOutgoingMs == null
        ? nowMs
        : (nowMs > previousOutgoingMs ? nowMs : previousOutgoingMs + 1);
    _lastOutgoingCreatedAtMs = createdAtMs;
    final createdAt = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
    final optimisticMessage = MessageModel(
      id: _uuid.v4(),
      content: trimmed,
      type: type,
      senderId: senderId,
      createdAt: createdAt,
      submittedAt: createdAt,
      deliveredAt: null,
      isSeen: false,
      isPending: true,
    );
    final optimisticKey = _cacheKey(optimisticMessage);
    if (!_loadedMessages.containsKey(optimisticKey)) {
      _visibleCount++;
    }
    _loadedMessages[optimisticKey] = optimisticMessage;
    _emitMessages(isSending: true, loadingState: SuccessfulLoading());
    unawaited(_attemptMessageSend(optimisticMessage));
  }

  void retryMessage(MessageEntity message) {
    if (_cubit.isClosed || !message.isFailed) return;
    final key = _cacheKey(message);
    final loadedMessage = _loadedMessages[key];
    if (loadedMessage == null || !loadedMessage.isFailed) return;
    unawaited(_attemptMessageSend(loadedMessage));
  }

  Future<void> _attemptMessageSend(MessageEntity message) async {
    final key = _cacheKey(message);
    if (_sendCancelTokens.containsKey(key)) return;

    final senderId = _currentUserId;
    final recipientId = _otherUserId;
    if (_cubit.isClosed ||
        senderId.isEmpty ||
        recipientId == null ||
        recipientId.isEmpty) {
      return;
    }

    final latestMessage = _loadedMessages[key];
    if (latestMessage == null || latestMessage.senderId != senderId) return;

    final attempt = (_sendAttemptByMessage[key] ?? 0) + 1;
    _sendAttemptByMessage[key] = attempt;
    _sendFailureTimers.remove(key)?.cancel();
    _sendCancelTokens.remove(key)?.cancel();

    final pendingMessage = _withSendState(
      latestMessage,
      isPending: true,
      isFailed: false,
    );
    _loadedMessages[key] = pendingMessage;

    final cancelToken = CancelToken();
    _sendCancelTokens[key] = cancelToken;
    _emitMessages(isSending: true, loadingState: SuccessfulLoading());

    final savedLocally = await _savePendingMessage(pendingMessage);
    if (_cubit.isClosed || _sendAttemptByMessage[key] != attempt) return;

    if (!savedLocally) {
      showToast(
        text:
            'Could not save a local copy. If sending fails, keep this chat open to retry.',
        state: ToastStates.error,
      );
    }

    _sendFailureTimers[key] = Timer(_sendFailureDelay, () {
      _markMessageSendFailed(key: key, attempt: attempt);
    });

    MessageEntity? sentMessage;
    try {
      final result = await sendMessageUseCase.call(
        conversationId: _cubit.conversationId,
        recipientId: recipientId,
        message: pendingMessage,
        cancelToken: cancelToken,
      );
      result.fold((_) {}, (sent) => sentMessage = sent);
    } catch (_) {
      // Keep the optimistic message pending until its retry timer expires.
    }

    if (_cubit.isClosed) return;

    if (sentMessage != null) {
      // A request may finish after its timeout or while a retry is in flight.
      // The stable message ID makes accepting that acknowledgement safe.
      _markMessageSendSucceeded(key: key, message: sentMessage!);
      return;
    }

    if (_sendAttemptByMessage[key] != attempt) return;
    if (identical(_sendCancelTokens[key], cancelToken)) {
      _sendCancelTokens.remove(key);
    }
    _emitMessages(
      isSending: _sendCancelTokens.isNotEmpty,
      loadingState: SuccessfulLoading(),
    );
  }

  void _markMessageSendFailed({required String key, required int attempt}) {
    if (_cubit.isClosed || _sendAttemptByMessage[key] != attempt) return;
    final message = _loadedMessages[key];
    if (message == null || !message.isPending) return;

    _sendFailureTimers.remove(key)?.cancel();
    _sendCancelTokens.remove(key)?.cancel();
    _loadedMessages[key] = _withSendState(
      message,
      isPending: false,
      isFailed: true,
    );
    unawaited(
      markPendingMessageFailedUseCase.call(
        userId: _currentUserId,
        conversationId: _cubit.conversationId,
        messageId: message.id,
      ),
    );
    _emitMessages(
      isSending: _sendCancelTokens.isNotEmpty,
      loadingState: SuccessfulLoading(),
    );
  }

  void _markMessageSendSucceeded({
    required String key,
    required MessageEntity message,
  }) {
    final currentMessage = _loadedMessages[key];
    _sendFailureTimers.remove(key)?.cancel();
    _sendCancelTokens.remove(key)?.cancel();
    _sendAttemptByMessage.remove(key);
    _loadedMessages[key] = _withSendState(
      MessageModel(
        id: message.id,
        content: message.content,
        type: message.type,
        senderId: message.senderId,
        createdAt: message.createdAt,
        submittedAt: message.submittedAt,
        deliveredAt: message.deliveredAt ?? currentMessage?.deliveredAt,
        isSeen: message.isSeen || (currentMessage?.isSeen ?? false),
      ).toEntity(),
      isPending: false,
      isFailed: false,
    );
    _removePendingMessage(message.id);
    _emitMessages(
      isSending: _sendCancelTokens.isNotEmpty,
      loadingState: SuccessfulLoading(),
    );
  }

  MessageEntity _withSendState(
    MessageEntity message, {
    required bool isPending,
    required bool isFailed,
  }) {
    return MessageModel(
      id: message.id,
      content: message.content,
      type: message.type,
      senderId: message.senderId,
      createdAt: message.createdAt,
      submittedAt: message.submittedAt,
      deliveredAt: message.deliveredAt,
      isSeen: message.isSeen,
      isPending: isPending,
      isFailed: isFailed,
    ).toEntity();
  }

  Future<bool> _savePendingMessage(MessageEntity message) async {
    try {
      final result = await savePendingMessageUseCase.call(
        userId: _currentUserId,
        conversationId: _cubit.conversationId,
        message: message,
      );
      return result.fold((_) => false, (_) => true);
    } catch (_) {
      return false;
    }
  }

  void _removePendingMessage(String messageId) {
    unawaited(
      deletePendingMessageUseCase.call(
        userId: _currentUserId,
        conversationId: _cubit.conversationId,
        messageId: messageId,
      ),
    );
  }

  void updateTyping(String value) {
    if (_cubit.isClosed) return;
    final shouldBeTyping = value.trim().isNotEmpty;
    _typingTimer?.cancel();

    if (!shouldBeTyping) {
      _stopLocalTyping();
      return;
    }

    if (!_isTypingActive) {
      _isTypingActive = true;
      unawaited(_writeTypingTimestamp());
      _typingHeartbeatTimer = Timer.periodic(
        _typingHeartbeatInterval,
        (_) => unawaited(_writeTypingTimestamp()),
      );
    }
    _typingTimer = Timer(_typingIdleDelay, _stopLocalTyping);
  }

  void _stopLocalTyping() {
    _typingTimer?.cancel();
    _typingHeartbeatTimer?.cancel();
    _typingTimer = null;
    _typingHeartbeatTimer = null;
    _isTypingActive = false;
    _typingRefreshPending = false;
  }

  Future<void> _writeTypingTimestamp() async {
    final userId = _currentUserId;
    if (userId.isEmpty || _cubit.isClosed || !_isTypingActive) return;
    if (_isTypingWriteInFlight) {
      _typingRefreshPending = true;
      return;
    }

    _isTypingWriteInFlight = true;
    try {
      do {
        _typingRefreshPending = false;
        if (!_isTypingActive || _cubit.isClosed) break;

        final token = CancelToken();
        _typingWriteCancelToken = token;
        try {
          await setTypingUseCase.call(
            conversationId: _cubit.conversationId,
            userId: userId,
            cancelToken: token,
          );
        } catch (_) {
          // The next heartbeat retries; typing is best-effort.
        }
      } while (_typingRefreshPending && _isTypingActive && !_cubit.isClosed);
    } finally {
      _typingWriteCancelToken = null;
      _isTypingWriteInFlight = false;
    }
  }

  Future<void> _cancelActiveWork() async {
    _stopLocalTyping();
    _typingExpiryTimer?.cancel();
    _presenceExpiryTimer?.cancel();
    _typingWriteCancelToken?.cancel();

    await _messageSubscription?.cancel();
    await _ownStatusSubscription?.cancel();
    await _typingSubscription?.cancel();
    await _presenceSubscription?.cancel();
    _summaryCancelToken?.cancel();
    _messageListenCancelToken?.cancel();
    _ownStatusListenCancelToken?.cancel();
    _typingCancelToken?.cancel();
    _presenceCancelToken?.cancel();
    _loadCancelToken?.cancel();
    _olderCancelToken?.cancel();
    for (final token in _sendCancelTokens.values) {
      token.cancel();
    }
    _sendCancelTokens.clear();
    for (final timer in _sendFailureTimers.values) {
      timer.cancel();
    }
    _sendFailureTimers.clear();
    _sendAttemptByMessage.clear();
    _typingWriteCancelToken?.cancel();
    for (final token in _seenTokens.values) {
      token.cancel();
    }
    _seenTokens.clear();
    for (final token in _deliveryTokens.values) {
      token.cancel();
    }
    _deliveryTokens.clear();
  }

  Future<void> dispose() => _cancelActiveWork();
}
