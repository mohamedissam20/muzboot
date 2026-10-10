import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_details_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import '../conversations_cubit.dart';

class ConversationsHandler {
  final ConversationsCubit _cubit;
  final ListenConversationsUseCase listenConversationsUseCase;
  final GetOlderConversationsUseCase getOlderConversationsUseCase;
  final GetConversationDetailsUseCase getConversationDetailsUseCase;

  ConversationsHandler(
    this._cubit, {
    required this.listenConversationsUseCase,
    required this.getOlderConversationsUseCase,
    required this.getConversationDetailsUseCase,
  });

  CancelToken? _listenCancelToken;
  CancelToken? _paginationCancelToken;
  final Map<String, CancelToken> _detailsCancelTokens = {};
  StreamSubscription? _subscription;

  Future<void> start() async {
    if (_cubit.isClosed) return;

    final userId = AppConstants.user?.id;
    if (userId == null || userId.isEmpty) {
      _cubit.emit(
        _cubit.state.copyWith(
          loadingState: const FailureLoading('User is not authenticated'),
        ),
      );
      return;
    }

    _cubit.emit(_cubit.state.copyWith(loadingState: Loading()));

    _subscription?.cancel();
    _listenCancelToken?.cancel();
    _listenCancelToken = CancelToken();

    final result = await listenConversationsUseCase.call(
      userId: userId,
      cancelToken: _listenCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        if (_cubit.isClosed) return;
        _cubit.emit(
          _cubit.state.copyWith(
            loadingState: FailureLoading(failure.message),
            isIdsStreamConnected: false,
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
                _handleConversationsSnapshot(snapshot);
              },
            );
          },
          onError: (error) {
            if (_cubit.isClosed) return;
            _cubit.emit(
              _cubit.state.copyWith(
                loadingState: FailureLoading(error.toString()),
                isIdsStreamConnected: false,
              ),
            );
          },
        );
      },
    );
  }

  void _handleConversationsSnapshot(Map<String, dynamic> snapshot) {
    if (_cubit.isClosed) return;

    final entries = <MapEntry<String, int>>[];

    for (final entry in snapshot.entries) {
      final val = entry.value;
      int timestamp = 0;
      if (val is Map) {
        final rawTs = val['lastActivityAt'];
        if (rawTs is num) {
          timestamp = rawTs.toInt();
        }
      }
      entries.add(MapEntry(entry.key, timestamp));
    }

    // Sort newest activity first
    entries.sort((a, b) => b.value.compareTo(a.value));
    final sortedIds = entries.map((e) => e.key).toList();

    _cubit.emit(
      _cubit.state.copyWith(
        isIdsStreamConnected: true,
        conversationIds: sortedIds,
        loadingState: SuccessfulLoading(),
      ),
    );

    // Fetch conversation details for conversations not yet cached
    for (final convId in sortedIds) {
      if (!_cubit.state.chatScreensById.containsKey(convId)) {
        loadConversationDetails(convId);
      }
    }
  }

  Future<void> loadConversationDetails(String conversationId) async {
    if (_cubit.isClosed) return;

    _detailsCancelTokens[conversationId]?.cancel();
    final cancelToken = CancelToken();
    _detailsCancelTokens[conversationId] = cancelToken;

    final result = await getConversationDetailsUseCase.call(
      conversationId: conversationId,
      cancelToken: cancelToken,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        // Ignored or logged; will retry on next snapshot
      },
      (conversationEntity) {
        if (_cubit.isClosed) return;
        final updatedMap = Map<String, ChatScreenEntity>.from(
          _cubit.state.chatScreensById,
        );
        updatedMap[conversationId] = ChatScreenEntity(
          conversation: conversationEntity,
        );
        _cubit.emit(_cubit.state.copyWith(chatScreensById: updatedMap));
      },
    );
  }

  Future<void> loadOlderConversations() async {
    if (_cubit.isClosed || _cubit.state.isLoadingMore || !_cubit.state.hasMore) {
      return;
    }

    final userId = AppConstants.user?.id;
    final cursor = _cubit.state.nextCursor;
    if (userId == null || cursor == null) return;

    _cubit.emit(_cubit.state.copyWith(isLoadingMore: true));

    _paginationCancelToken?.cancel();
    _paginationCancelToken = CancelToken();

    final result = await getOlderConversationsUseCase.call(
      userId: userId,
      cursor: cursor,
      cancelToken: _paginationCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (failure) {
        if (_cubit.isClosed) return;
        _cubit.emit(_cubit.state.copyWith(isLoadingMore: false));
      },
      (chatPage) {
        if (_cubit.isClosed) return;
        final currentIds = List<String>.from(_cubit.state.conversationIds);
        for (final item in chatPage.items) {
          if (!currentIds.contains(item.id)) {
            currentIds.add(item.id);
            loadConversationDetails(item.id);
          }
        }
        _cubit.emit(
          _cubit.state.copyWith(
            conversationIds: currentIds,
            hasMore: chatPage.hasMore,
            nextCursor: chatPage.nextCursor,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  void updateSearch(String query) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(searchQuery: query));
  }

  void dispose() {
    _subscription?.cancel();
    _listenCancelToken?.cancel();
    _paginationCancelToken?.cancel();
    for (final token in _detailsCancelTokens.values) {
      token.cancel();
    }
    _detailsCancelTokens.clear();
  }
}
