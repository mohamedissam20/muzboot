import 'dart:async';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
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
  final GetUserUseCase getUserUseCase;

  ConversationsHandler(
    this._cubit, {
    required this.listenConversationsUseCase,
    required this.getOlderConversationsUseCase,
    required this.getUserUseCase,
  });

  CancelToken? _listenCancelToken;
  CancelToken? _paginationCancelToken;
  StreamSubscription? _subscription;
  bool _hasMore = false;
  ChatPaginationCursor? _nextCursor;
  final Map<String, CancelToken> _participantRequests = {};
  final Set<String> _failedParticipantIds = {};

  Future<void> start() async {
    if (_cubit.isClosed) return;

    _failedParticipantIds.clear();
    _ensureParticipantProfiles(_cubit.state.summariesById.values);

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
          _cubit.state.copyWith(loadingState: FailureLoading(failure.message)),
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
    final oldest = sortedSummaries.isEmpty ? null : sortedSummaries.last;
    _hasMore = hadExistingSummaries ? _hasMore : snapshotSummaries.length >= 50;
    _nextCursor = oldest == null
        ? null
        : ChatPaginationCursor(
            timestamp: oldest.lastActivityAt,
            key: oldest.id,
          );

    _cubit.emit(
      _cubit.state.copyWith(
        summariesById: summaries,
        loadingState: SuccessfulLoading(),
      ),
    );
    _ensureParticipantProfiles(summaries.values);
  }

  Future<void> loadOlderConversations() async {
    if (_cubit.isClosed || _cubit.state.isLoadingMore || !_hasMore) {
      return;
    }

    final userId = AppConstants.user?.id;
    final cursor = _nextCursor;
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
        _hasMore = chatPage.hasMore;
        _nextCursor = chatPage.nextCursor;
        _cubit.emit(
          _cubit.state.copyWith(
            summariesById: updatedSummaries,
            isLoadingMore: false,
          ),
        );
        _ensureParticipantProfiles(updatedSummaries.values);
      },
    );
  }

  void _ensureParticipantProfiles(
    Iterable<ConversationSummaryEntity> summaries,
  ) {
    final accessToken = AppConstants.accessToken;
    if (accessToken == null || accessToken.isEmpty || _cubit.isClosed) return;

    final participantIds = summaries
        .map((summary) => summary.otherUserId)
        .where(
          (id) =>
              id.isNotEmpty &&
              !_cubit.state.participantsById.containsKey(id) &&
              !_participantRequests.containsKey(id) &&
              !_failedParticipantIds.contains(id),
        )
        .toSet();
    if (participantIds.isEmpty) return;

    _cubit.emit(
      _cubit.state.copyWith(
        loadingParticipantIds: {
          ..._cubit.state.loadingParticipantIds,
          ...participantIds,
        },
      ),
    );

    for (final participantId in participantIds) {
      _participantRequests[participantId] = CancelToken();
    }
    unawaited(
      _loadParticipantProfiles(
        participantIds: participantIds.toList(),
        accessToken: accessToken,
      ),
    );
  }

  Future<void> _loadParticipantProfiles({
    required List<String> participantIds,
    required String accessToken,
  }) async {
    const batchSize = 5;
    for (var start = 0; start < participantIds.length; start += batchSize) {
      final batch = participantIds.skip(start).take(batchSize);
      await Future.wait(
        batch.map((participantId) {
          final cancelToken = _participantRequests[participantId];
          if (cancelToken == null) return Future<void>.value();
          return _loadParticipantProfile(
            participantId: participantId,
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
        }),
      );
    }
  }

  Future<void> _loadParticipantProfile({
    required String participantId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    UserEntity? participant;
    try {
      final result = await getUserUseCase.call(
        accessToken: accessToken,
        userId: participantId,
        cancelToken: cancelToken,
      );
      if (result.isRight()) {
        participant = result.getOrElse(() => throw StateError('Missing user'));
      } else {
        _failedParticipantIds.add(participantId);
      }
    } catch (_) {
      _failedParticipantIds.add(participantId);
    } finally {
      _participantRequests.remove(participantId);
      if (!_cubit.isClosed) {
        final participants = Map<String, UserEntity>.from(
          _cubit.state.participantsById,
        );
        if (participant != null) participants[participantId] = participant;

        final loadingIds = Set<String>.from(_cubit.state.loadingParticipantIds)
          ..remove(participantId);

        _cubit.emit(
          _cubit.state.copyWith(
            participantsById: participants,
            loadingParticipantIds: loadingIds,
          ),
        );
      }
    }
  }

  void updateSearch(String query) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(searchQuery: query));
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _listenCancelToken?.cancel();
    _paginationCancelToken?.cancel();
    for (final cancelToken in _participantRequests.values) {
      cancelToken.cancel();
    }
    _participantRequests.clear();
  }
}
