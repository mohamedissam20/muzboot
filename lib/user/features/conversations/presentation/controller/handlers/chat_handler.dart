import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import '../chat_cubit.dart';

class ChatHandler {
  final ChatCubit _cubit;
  final ListenMessagesUseCase listenMessagesUseCase;
  final GetOlderMessagesUseCase getOlderMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;

  ChatHandler(
    this._cubit, {
    required this.listenMessagesUseCase,
    required this.getOlderMessagesUseCase,
    required this.sendMessageUseCase,
  });

  CancelToken? _listenCancelToken;
  CancelToken? _olderCancelToken;
  CancelToken? _sendCancelToken;
  StreamSubscription? _subscription;

  Future<void> start() async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(loadingState: Loading()));

    _subscription?.cancel();
    _listenCancelToken?.cancel();
    _listenCancelToken = CancelToken();

    final result = await listenMessagesUseCase.call(
      conversationId: _cubit.conversationId,
      cancelToken: _listenCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        if (_cubit.isClosed) return;
        _cubit.emit(
          _cubit.state.copyWith(
            loadingState: FailureLoading(failure.message),
            isStreamConnected: false,
          ),
        );
      },
      (stream) {
        if (_cubit.isClosed) return;
        _subscription = stream.listen(
          (eitherSnapshot) {
            if (_cubit.isClosed) return;
            eitherSnapshot.fold(
              (failure) {
                if (_cubit.isClosed) return;
                _cubit.emit(
                  _cubit.state.copyWith(
                    loadingState: FailureLoading(failure.message),
                  ),
                );
              },
              (snapshot) {
                if (_cubit.isClosed) return;
                _handleMessagesSnapshot(snapshot);
              },
            );
          },
          onError: (error) {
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

  void _handleMessagesSnapshot(Map<String, dynamic> snapshot) {
    if (_cubit.isClosed) return;

    final List<MessageEntity> parsedMessages = [];

    for (final entry in snapshot.entries) {
      if (entry.value is Map) {
        try {
          final data = Map<String, dynamic>.from(entry.value as Map);
          data['id'] = entry.key;
          final model = MessageModel.fromJson(data);
          parsedMessages.add(model);
        } catch (_) {}
      }
    }

    // Sort chronologically: oldest first
    parsedMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    ChatPaginationCursor? nextCursor;
    if (parsedMessages.isNotEmpty) {
      final oldest = parsedMessages.first;
      nextCursor = ChatPaginationCursor(
        timestamp: oldest.createdAt.millisecondsSinceEpoch,
        key: oldest.id,
      );
    }

    _cubit.emit(
      _cubit.state.copyWith(
        messages: parsedMessages,
        isStreamConnected: true,
        loadingState: SuccessfulLoading(),
        hasMore: parsedMessages.length >= 50,
        nextCursor: nextCursor,
      ),
    );
  }

  Future<void> loadOlderMessages() async {
    if (_cubit.isClosed || _cubit.state.isLoadingOlder || !_cubit.state.hasMore) {
      return;
    }

    final cursor = _cubit.state.nextCursor;
    if (cursor == null) return;

    _cubit.emit(_cubit.state.copyWith(isLoadingOlder: true));

    _olderCancelToken?.cancel();
    _olderCancelToken = CancelToken();

    final result = await getOlderMessagesUseCase.call(
      conversationId: _cubit.conversationId,
      cursor: cursor,
      cancelToken: _olderCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        if (_cubit.isClosed) return;
        _cubit.emit(_cubit.state.copyWith(isLoadingOlder: false));
      },
      (chatPage) {
        if (_cubit.isClosed) return;
        final olderMessages = <MessageEntity>[];
        for (final item in chatPage.items) {
          try {
            final data = Map<String, dynamic>.from(item.data);
            data['id'] = item.id;
            olderMessages.add(MessageModel.fromJson(data));
          } catch (_) {}
        }

        // Older messages come sorted desc; reverse so they are chronological
        olderMessages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

        final existingIds = _cubit.state.messages.map((m) => m.id).toSet();
        final combined = [
          ...olderMessages.where((m) => !existingIds.contains(m.id)),
          ..._cubit.state.messages,
        ];

        _cubit.emit(
          _cubit.state.copyWith(
            messages: combined,
            hasMore: chatPage.hasMore,
            nextCursor: chatPage.nextCursor,
            isLoadingOlder: false,
          ),
        );
      },
    );
  }

  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
    String? otherUserId,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || _cubit.isClosed) return;

    final senderId = AppConstants.user?.id;
    if (senderId == null || senderId.isEmpty) {
      showToast(text: 'Please log in to send messages', state: ToastStates.error);
      return;
    }

    _cubit.emit(_cubit.state.copyWith(isSending: true));

    _sendCancelToken?.cancel();
    _sendCancelToken = CancelToken();

    final result = await sendMessageUseCase.call(
      conversationId: _cubit.conversationId,
      content: trimmed,
      type: type,
      senderId: senderId,
      otherUserId: otherUserId,
      cancelToken: _sendCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        if (_cubit.isClosed) return;
        _cubit.emit(_cubit.state.copyWith(isSending: false));
        showToast(text: failure.message, state: ToastStates.error);
      },
      (sentMessage) {
        if (_cubit.isClosed) return;
        // If not already in messages list, optimistically append it
        final existing = _cubit.state.messages.any((m) => m.id == sentMessage.id);
        if (!existing) {
          final updated = List<MessageEntity>.from(_cubit.state.messages)..add(sentMessage);
          _cubit.emit(_cubit.state.copyWith(messages: updated, isSending: false));
        } else {
          _cubit.emit(_cubit.state.copyWith(isSending: false));
        }
      },
    );
  }

  void dispose() {
    _subscription?.cancel();
    _listenCancelToken?.cancel();
    _olderCancelToken?.cancel();
    _sendCancelToken?.cancel();
  }
}
