import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/models/conversation_summary_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import '../conversations_cubit.dart';

class ConversationsHandler {
  final ConversationsCubit _cubit;
  final ListenConversationsUseCase listenConversationsUseCase;
  final GetOlderConversationsUseCase getOlderConversationsUseCase;

  ConversationsHandler(
    this._cubit, {
    required this.listenConversationsUseCase,
    required this.getOlderConversationsUseCase,
  });

  CancelToken? _listenCancelToken;
  CancelToken? _paginationCancelToken;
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

    await _subscription?.cancel();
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

    final snapshotSummaries = <String, ConversationSummaryEntity>{};

    for (final entry in snapshot.entries) {
      final val = entry.value;
      if (val is Map) {
        final summary = ConversationSummaryModel.fromJson(
          id: entry.key,
          json: Map<String, dynamic>.from(val),
        );
        snapshotSummaries[entry.key] = summary;
      }
    }

    // Keep summaries fetched by older-page requests while refreshing the
    // realtime window, which only contains the latest 50 conversations.
    final hadExistingSummaries = _cubit.state.summariesById.isNotEmpty;
    final summaries = Map<String, ConversationSummaryEntity>.from(
      _cubit.state.summariesById,
    )..addAll(snapshotSummaries);

    final sortedSummaries = summaries.values.toList()
      ..sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
    final sortedIds = sortedSummaries.map((summary) => summary.id).toList();
    final oldest = sortedSummaries.isEmpty ? null : sortedSummaries.last;

    _cubit.emit(
      _cubit.state.copyWith(
        isIdsStreamConnected: true,
        conversationIds: sortedIds,
        summariesById: summaries,
        hasMore: hadExistingSummaries
            ? _cubit.state.hasMore
            : snapshotSummaries.length >= 50,
        nextCursor: oldest == null
            ? null
            : ChatPaginationCursor(
                timestamp: oldest.lastActivityAt,
                key: oldest.id,
              ),
        loadingState: SuccessfulLoading(),
      ),
    );
  }

  Future<void> loadOlderConversations() async {
    if (_cubit.isClosed ||
        _cubit.state.isLoadingMore ||
        !_cubit.state.hasMore) {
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
        final updatedSummaries = Map<String, ConversationSummaryEntity>.from(
          _cubit.state.summariesById,
        );
        for (final item in chatPage.items) {
          updatedSummaries[item.id] = ConversationSummaryModel.fromJson(
            id: item.id,
            json: item.data,
          );
        }
        final sorted = updatedSummaries.values.toList()
          ..sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
        _cubit.emit(
          _cubit.state.copyWith(
            summariesById: updatedSummaries,
            conversationIds: sorted.map((summary) => summary.id).toList(),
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

  Future<void> dispose() async {
    await _subscription?.cancel();
    _listenCancelToken?.cancel();
    _paginationCancelToken?.cancel();
  }
}
