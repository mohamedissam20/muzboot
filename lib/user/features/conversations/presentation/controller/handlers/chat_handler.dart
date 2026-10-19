import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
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
import 'package:shopping/user/features/conversations/domain/use_cases/mark_message_delivered_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';

import '../chat_cubit.dart';

class ChatHandler {
  static const int _pageSize = 50;
  static const int _presenceFreshnessMs = 65000;

  final ChatCubit _cubit;
  final GetConversationSummaryUseCase getConversationSummaryUseCase;
  final ListenMessagesUseCase listenMessagesUseCase;
  final ListenTypingUseCase listenTypingUseCase;
  final ListenPresenceUseCase listenPresenceUseCase;
  final SetTypingUseCase setTypingUseCase;
  final GetOlderMessagesUseCase getOlderMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final MarkMessageDeliveredUseCase markMessageDeliveredUseCase;

  ChatHandler(
    this._cubit, {
    required this.getConversationSummaryUseCase,
    required this.listenMessagesUseCase,
    required this.listenTypingUseCase,
    required this.listenPresenceUseCase,
    required this.setTypingUseCase,
    required this.getOlderMessagesUseCase,
    required this.sendMessageUseCase,
    required this.markMessageDeliveredUseCase,
  });

  CancelToken? _summaryCancelToken;
  CancelToken? _messageListenCancelToken;
  CancelToken? _typingCancelToken;
  CancelToken? _presenceCancelToken;
  CancelToken? _loadCancelToken;
  CancelToken? _olderCancelToken;
  CancelToken? _sendCancelToken;
  CancelToken? _typingWriteCancelToken;

  StreamSubscription? _messageSubscription;
  StreamSubscription? _typingSubscription;
  StreamSubscription? _presenceSubscription;
  Timer? _typingTimer;
  Timer? _presenceExpiryTimer;

  final Set<String> _markingDelivered = {};
  final Map<String, CancelToken> _deliveryTokens = {};
  final Map<String, MessageEntity> _loadedMessages = {};
  Map<String, dynamic>? _latestTypingSnapshot;

  String? _resolvedOtherUserId;
  int _visibleCount = _pageSize;
  bool _initialLoadComplete = false;
  bool _messageStreamReceivedInitialSnapshot = false;
  bool _hasMoreOwn = false;
  bool _hasMoreIncoming = false;
  bool _isTypingSent = false;
  ChatPaginationCursor? _ownCursor;
  ChatPaginationCursor? _incomingCursor;

  String get _currentUserId => AppConstants.user?.id ?? '';
  String? get _otherUserId => _resolvedOtherUserId ?? _cubit.otherUserId;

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
    _resolvedOtherUserId = _cubit.otherUserId;
    _loadedMessages.clear();
    _markingDelivered.clear();
    _visibleCount = _pageSize;
    _initialLoadComplete = false;
    _messageStreamReceivedInitialSnapshot = false;
    _latestTypingSnapshot = null;
    _hasMoreOwn = false;
    _hasMoreIncoming = false;
    _ownCursor = null;
    _incomingCursor = null;

    _cubit.emit(
      _cubit.state.copyWith(
        loadingState: Loading(),
        messages: const [],
        isStreamConnected: false,
        isTypingStreamConnected: false,
        isPresenceStreamConnected: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        clearOtherUserLastSeenAt: true,
        isLoadingOlder: false,
        hasMore: false,
        hasMoreOwn: false,
        hasMoreIncoming: false,
        clearCursors: true,
      ),
    );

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
    summaryResult.fold((failure) => summaryFailure = failure.message, (
      summary,
    ) {
      if (summary.otherUserId.isNotEmpty) {
        _resolvedOtherUserId = summary.otherUserId;
      }
    });

    final otherUserId = _otherUserId;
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
      _cubit.emit(
        _cubit.state.copyWith(
          isOtherUserTyping: typingSnapshot[otherUserId] == true,
        ),
      );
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
        viewerId: currentUserId,
        conversationId: _cubit.conversationId,
        senderId: currentUserId,
        orderBy: MessageModel.createdAtEndPoint,
        cancelToken: loadToken,
      ),
      getOlderMessagesUseCase.call(
        viewerId: currentUserId,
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

    _initialLoadComplete = true;
    _emitMessages(
      loadingState: loadFailure == null
          ? SuccessfulLoading()
          : FailureLoading(loadFailure!),
      isStreamConnected: false,
    );

    // Start the incoming-message stream after the two initial pages are read.
    // Its first snapshot is merged without being counted as live new messages.
    await _connectIncomingMessageStream(otherUserId);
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
        _cubit.state.copyWith(
          loadingState: FailureLoading(failure.message),
          isStreamConnected: false,
        ),
      ),
      (stream) {
        _messageSubscription = stream.listen(
          (snapshotResult) {
            if (_cubit.isClosed) return;
            snapshotResult.fold(
              (failure) => _cubit.emit(
                _cubit.state.copyWith(
                  loadingState: FailureLoading(failure.message),
                  isStreamConnected: false,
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
                isStreamConnected: false,
              ),
            );
          },
        );
      },
    );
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

    result.fold(
      (_) => _cubit.emit(_cubit.state.copyWith(isTypingStreamConnected: false)),
      (stream) {
        _typingSubscription = stream.listen(
          (snapshotResult) {
            if (_cubit.isClosed) return;
            snapshotResult.fold(
              (_) => _cubit.emit(
                _cubit.state.copyWith(isTypingStreamConnected: false),
              ),
              (snapshot) {
                _latestTypingSnapshot = snapshot;
                final otherUserId = _otherUserId;
                _cubit.emit(
                  _cubit.state.copyWith(
                    isTypingStreamConnected: true,
                    isOtherUserTyping:
                        otherUserId != null && snapshot[otherUserId] == true,
                  ),
                );
              },
            );
          },
          onError: (_) => _cubit.emit(
            _cubit.state.copyWith(isTypingStreamConnected: false),
          ),
        );
      },
    );
  }

  Future<void> _connectPresenceStream(String userId) async {
    _presenceCancelToken?.cancel();
    await _presenceSubscription?.cancel();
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
            if (_cubit.isClosed) return;
            snapshotResult.fold(
              (_) => _cubit.emit(
                _cubit.state.copyWith(isPresenceStreamConnected: false),
              ),
              (snapshot) {
                final state = snapshot['state']?.toString();
                final lastSeen = snapshot['lastSeen'];
                final lastSeenAt = lastSeen is num ? lastSeen.toInt() : null;
                final now = DateTime.now().millisecondsSinceEpoch;
                final isFresh =
                    lastSeenAt == null ||
                    now - lastSeenAt <= _presenceFreshnessMs;
                final isOnline = state == 'online' && isFresh;
                _presenceExpiryTimer?.cancel();
                if (isOnline && lastSeenAt != null) {
                  final remainingMs = lastSeenAt + _presenceFreshnessMs - now;
                  _presenceExpiryTimer = Timer(
                    Duration(
                      milliseconds: remainingMs
                          .clamp(1, _presenceFreshnessMs)
                          .toInt(),
                    ),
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
                    clearOtherUserLastSeenAt: lastSeen == null,
                  ),
                );
              },
            );
          },
          onError: (_) => _cubit.emit(
            _cubit.state.copyWith(isPresenceStreamConnected: false),
          ),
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

        if (message.deliveredAt == null) {
          _markAsDelivered(message);
        } else {
          _markingDelivered.remove(cacheKey);
        }
      } catch (_) {
        // Ignore malformed records without interrupting the live stream.
      }
    }

    final isInitialStreamSnapshot = !_messageStreamReceivedInitialSnapshot;
    _messageStreamReceivedInitialSnapshot = true;
    if (_initialLoadComplete && !isInitialStreamSnapshot) {
      _visibleCount += newMessageCount;
    }

    _emitMessages(loadingState: SuccessfulLoading(), isStreamConnected: true);
  }

  void _markAsDelivered(MessageEntity message) {
    final viewerId = _currentUserId;
    final senderId = _otherUserId;
    if (viewerId.isEmpty || senderId == null || senderId.isEmpty) return;

    final cacheKey = _cacheKey(message);
    if (_markingDelivered.contains(cacheKey)) return;
    _markingDelivered.add(cacheKey);

    final token = CancelToken();
    _deliveryTokens[cacheKey] = token;
    unawaited(() async {
      try {
        final result = await markMessageDeliveredUseCase.call(
          viewerId: viewerId,
          conversationId: _cubit.conversationId,
          senderId: senderId,
          messageId: message.id,
          cancelToken: token,
        );
        if (_cubit.isClosed) return;
        result.fold((_) {
          _markingDelivered.remove(cacheKey);
          _deliveryTokens.remove(cacheKey);
        }, (_) => _deliveryTokens.remove(cacheKey));
      } catch (_) {
        _markingDelivered.remove(cacheKey);
        _deliveryTokens.remove(cacheKey);
      }
    }());
  }

  Future<void> loadOlderMessages() async {
    if (_cubit.isClosed ||
        _cubit.state.isLoadingOlder ||
        !_cubit.state.hasMore) {
      return;
    }

    final sortedLoaded = _sortedLoadedMessages();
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
            viewerId: currentUserId,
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
            viewerId: currentUserId,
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
        _loadedMessages[_cacheKey(message)] = message;
        if (senderId != _currentUserId && message.deliveredAt == null) {
          _markAsDelivered(message);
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
    bool? isStreamConnected,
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
        isStreamConnected: isStreamConnected,
        isLoadingOlder: isLoadingOlder,
        isSending: isSending,
        ownCursor: _ownCursor,
        incomingCursor: _incomingCursor,
        hasMoreOwn: _hasMoreOwn,
        hasMoreIncoming: _hasMoreIncoming,
        hasMore:
            sorted.length > _visibleCount || _hasMoreOwn || _hasMoreIncoming,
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

    _typingTimer?.cancel();
    await _writeTyping(false);

    final now = DateTime.now();
    final optimisticMessage = MessageModel(
      id: '${senderId}_${now.microsecondsSinceEpoch}',
      content: trimmed,
      type: type,
      senderId: senderId,
      createdAt: now,
      submittedAt: now,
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

    _sendCancelToken?.cancel();
    _sendCancelToken = CancelToken();

    final result = await sendMessageUseCase.call(
      conversationId: _cubit.conversationId,
      recipientId: recipientId,
      message: optimisticMessage,
      cancelToken: _sendCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        _cubit.emit(_cubit.state.copyWith(isSending: false));
        showToast(text: failure.message, state: ToastStates.error);
      },
      (sentMessage) {
        _loadedMessages[_cacheKey(sentMessage)] = sentMessage;
        _emitMessages(isSending: false, loadingState: SuccessfulLoading());
      },
    );
  }

  void updateTyping(String value) {
    if (_cubit.isClosed) return;
    final shouldBeTyping = value.trim().isNotEmpty;
    _typingTimer?.cancel();

    if (!shouldBeTyping) {
      unawaited(_writeTyping(false));
      return;
    }

    if (!_isTypingSent) {
      unawaited(_writeTyping(true));
    }
    _typingTimer = Timer(const Duration(seconds: 2), () {
      unawaited(_writeTyping(false));
    });
  }

  Future<void> _writeTyping(bool isTyping) async {
    final userId = _currentUserId;
    if (userId.isEmpty || _cubit.isClosed) return;
    if (_isTypingSent == isTyping) return;

    _isTypingSent = isTyping;
    _typingWriteCancelToken?.cancel();
    _typingWriteCancelToken = CancelToken();
    try {
      await setTypingUseCase.call(
        conversationId: _cubit.conversationId,
        userId: userId,
        isTyping: isTyping,
        cancelToken: _typingWriteCancelToken!,
      );
    } catch (_) {
      // Typing is best-effort; a failed write should not break the chat UI.
    }
  }

  Future<void> _cancelActiveWork() async {
    _typingTimer?.cancel();
    _presenceExpiryTimer?.cancel();
    if (_isTypingSent) {
      // This write must be independent from the stream cancellation tokens.
      final token = CancelToken();
      await setTypingUseCase.call(
        conversationId: _cubit.conversationId,
        userId: _currentUserId,
        isTyping: false,
        cancelToken: token,
      );
    }
    _isTypingSent = false;

    await _messageSubscription?.cancel();
    await _typingSubscription?.cancel();
    await _presenceSubscription?.cancel();
    _summaryCancelToken?.cancel();
    _messageListenCancelToken?.cancel();
    _typingCancelToken?.cancel();
    _presenceCancelToken?.cancel();
    _loadCancelToken?.cancel();
    _olderCancelToken?.cancel();
    _sendCancelToken?.cancel();
    _typingWriteCancelToken?.cancel();
    for (final token in _deliveryTokens.values) {
      token.cancel();
    }
    _deliveryTokens.clear();
  }

  Future<void> dispose() => _cancelActiveWork();
}
