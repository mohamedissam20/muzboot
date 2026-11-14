import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/models/conversation_summary_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_user_profile_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/search_conversations_by_name_use_case.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_cubit.dart';

void main() {
  group('ConversationsCubit', () {
    late UserEntity? previousUser;
    late String? previousAccessToken;
    late _FakeConversationsRepository repository;
    late _FakeUserRepository userRepository;
    late ConversationsCubit cubit;

    setUp(() {
      previousUser = AppConstants.user;
      previousAccessToken = AppConstants.accessToken;
      AppConstants.user = _testUser('current-user');
      AppConstants.accessToken = null;
      repository = _FakeConversationsRepository();
      userRepository = _FakeUserRepository();
      cubit = _createCubit(repository, userRepository);
    });

    tearDown(() async {
      await cubit.close();
      await repository.close();
      AppConstants.user = previousUser;
      AppConstants.accessToken = previousAccessToken;
    });

    test('guest start completes without opening a remote stream', () async {
      AppConstants.user = null;

      await cubit.start();

      expect(repository.listenCalls, 0);
      expect(cubit.state.loadingState, isA<SuccessfulLoading>());
      expect(cubit.state.summariesById, isEmpty);
    });

    test(
      'authenticated user without an id fails before opening a stream',
      () async {
        AppConstants.user = _testUser('');

        await cubit.start();

        expect(repository.listenCalls, 0);
        expect(cubit.state.loadingState, isA<FailureLoading>());
      },
    );

    test(
      'live snapshots parse valid summaries, skip malformed rows, and merge updates',
      () async {
        await cubit.start();
        repository.emitSnapshot({
          'older': _summaryJson('other-1', 100),
          'newer': _summaryJson('other-2', 200),
          'broken': 'not a summary map',
        });
        await _waitUntil(() => cubit.state.summariesById.length == 2);

        expect(cubit.state.loadingState, isA<SuccessfulLoading>());
        expect(cubit.state.summariesById.keys, {'older', 'newer'});
        expect(
          cubit.state.summariesById['newer']?.lastActivityAt,
          greaterThan(cubit.state.summariesById['older']!.lastActivityAt),
        );

        repository.emitSnapshot({'newer': _summaryJson('other-2', 300)});
        await _waitUntil(
          () => cubit.state.summariesById['newer']?.lastActivityAt == 300,
        );

        expect(cubit.state.summariesById, hasLength(2));
        expect(cubit.state.summariesById['newer']?.lastActivityAt, 300);
      },
    );

    test(
      'stream failures become visible and a later snapshot recovers',
      () async {
        await cubit.start();
        repository.emitFailure(const UnknownFailure(message: 'stream failed'));
        await _waitUntil(() => cubit.state.loadingState is FailureLoading);

        repository.emitSnapshot({'recovered': _summaryJson('other', 10)});
        await _waitUntil(
          () => cubit.state.summariesById.containsKey('recovered'),
        );

        expect(cubit.state.loadingState, isA<SuccessfulLoading>());
      },
    );

    test(
      'a raw stream error is visible and later data recovers the inbox',
      () async {
        await cubit.start();

        repository.emitStreamError(StateError('socket failed'));
        await _waitUntil(() => cubit.state.loadingState is FailureLoading);
        expect(cubit.state.loadingState, isA<FailureLoading>());

        repository.emitSnapshot({'recovered': _summaryJson('other', 10)});
        await _waitUntil(
          () => cubit.state.summariesById.containsKey('recovered'),
        );
        expect(cubit.state.loadingState, isA<SuccessfulLoading>());
      },
    );

    test(
      'a late start response cannot replace the stream from a refresh',
      () async {
        final staleResponse =
            Completer<
              Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>
            >();
        final staleSnapshots =
            StreamController<Either<Failure, Map<String, dynamic>>>.broadcast();
        repository.pendingListenResponses[1] = staleResponse;

        final firstStart = cubit.start();
        await _waitUntil(() => repository.listenCalls == 1);
        final refreshedStart = cubit.start();
        await refreshedStart;
        expect(repository.listenCalls, 2);
        expect(repository.listenCancelTokens.first.isCancelled, isTrue);

        staleResponse.complete(Right(staleSnapshots.stream));
        await firstStart;
        staleSnapshots.add(Right({'stale': _summaryJson('old-user', 100)}));
        repository.emitSnapshot({'fresh': _summaryJson('new-user', 200)});
        await _waitUntil(() => cubit.state.summariesById.containsKey('fresh'));

        expect(cubit.state.summariesById.keys, {'fresh'});
        await staleSnapshots.close();
      },
    );

    test(
      'participant profile requests deduplicate and retain successful profiles',
      () async {
        AppConstants.accessToken = 'access-token';
        userRepository.results['profile-user'] = Right(
          _testUser('profile-user'),
        );
        userRepository.results['failed-user'] = const Left(
          UnknownFailure(message: 'profile unavailable'),
        );
        await cubit.start();
        final snapshot = {
          'one': _summaryJson('profile-user', 20),
          'two': _summaryJson('failed-user', 10),
        };
        repository.emitSnapshot(snapshot);
        await _waitUntil(
          () =>
              cubit.state.participantsById.containsKey('profile-user') &&
              cubit.state.loadingParticipantIds.isEmpty,
        );

        repository.emitSnapshot(snapshot);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(
          cubit.state.participantsById['profile-user']?.id,
          'profile-user',
        );
        expect(cubit.handler.failedParticipantIds, contains('failed-user'));
        expect(userRepository.requests, hasLength(2));
        expect(
          userRepository.requests.every(
            (request) => request.$1 == 'access-token',
          ),
          isTrue,
        );
        expect(userRepository.requests.map((request) => request.$2).toSet(), {
          'profile-user',
          'failed-user',
        });
      },
    );

    test(
      'a profile lookup exception is recorded and releases its loading id',
      () async {
        AppConstants.accessToken = 'access-token';
        userRepository.errors.add('crashed-user');
        await cubit.start();
        repository.emitSnapshot({'chat': _summaryJson('crashed-user', 10)});

        await _waitUntil(
          () => cubit.handler.failedParticipantIds.contains('crashed-user'),
        );
        await _waitUntil(() => cubit.state.loadingParticipantIds.isEmpty);

        expect(cubit.handler.failedParticipantIds, contains('crashed-user'));
        expect(cubit.state.participantsById, isEmpty);
      },
    );

    test(
      'cancelled participant requests are skipped before network access',
      () async {
        AppConstants.accessToken = 'access-token';
        cubit.handler.participantRequests['cancelled-user'] = CancelToken()
          ..cancel();

        await cubit.handler.loadParticipantProfiles(
          participantIds: ['cancelled-user'],
          accessToken: 'access-token',
        );

        expect(userRepository.requests, isEmpty);
      },
    );

    test(
      'search is debounced, trims the remote query, and stays separate from the inbox',
      () async {
        await cubit.start();
        repository.emitSnapshot({
          'existing': _summaryJson('existing-user', 50),
        });
        await _waitUntil(
          () => cubit.state.summariesById.containsKey('existing'),
        );
        cubit.searchState();
        cubit.updateSearch('  Alice Smith  ');

        expect(cubit.state.isSearchState, isTrue);
        expect(cubit.state.searchLoadingState, isA<Loading>());
        expect(cubit.state.searchQuery, '  Alice Smith  ');
        expect(cubit.state.summariesById.keys, {'existing'});

        await Future<void>.delayed(const Duration(milliseconds: 280));

        expect(repository.searchRequests, hasLength(1));
        expect(repository.searchRequests.single.searchText, 'Alice Smith');
        final result = _searchResult('searched-user', 'searched-conversation');
        repository.searchRequests.single.completer.complete(Right([result]));
        await _waitUntil(() => cubit.state.searchedConversations.isNotEmpty);

        expect(cubit.state.searchedConversations, [result]);
        expect(cubit.state.summariesById.keys, {'existing'});
        expect(cubit.state.searchLoadingState, isA<SuccessfulLoading>());
      },
    );

    test(
      'a cancelled stale search cannot replace the current query results',
      () async {
        cubit.updateSearch('first');
        await Future<void>.delayed(const Duration(milliseconds: 280));
        expect(repository.searchRequests, hasLength(1));
        final oldRequest = repository.searchRequests[0];

        cubit.updateSearch('second');
        expect(oldRequest.cancelToken.isCancelled, isTrue);
        await Future<void>.delayed(const Duration(milliseconds: 280));
        expect(repository.searchRequests, hasLength(2));

        final staleResult = _searchResult('first-user', 'first-conversation');
        final currentResult = _searchResult(
          'second-user',
          'second-conversation',
        );
        oldRequest.completer.complete(Right([staleResult]));
        repository.searchRequests[1].completer.complete(Right([currentResult]));
        await _waitUntil(() => cubit.state.searchedConversations.isNotEmpty);

        expect(cubit.state.searchQuery, 'second');
        expect(cubit.state.searchedConversations, [currentResult]);
      },
    );

    test(
      'clearing search cancels pending work and removes search-only state',
      () async {
        cubit.updateSearch('pending');
        await Future<void>.delayed(const Duration(milliseconds: 280));
        final request = repository.searchRequests.single;

        cubit.updateSearch('   ');

        expect(request.cancelToken.isCancelled, isTrue);
        expect(cubit.state.searchQuery, '   ');
        expect(cubit.state.searchedConversations, isEmpty);
        expect(cubit.state.searchLoadingState, isA<SuccessfulLoading>());
      },
    );

    test(
      'refresh resets pagination, inbox data, and search state before listening again',
      () async {
        await cubit.start();
        repository.emitSnapshot({'old': _summaryJson('old-user', 10)});
        cubit.updateSearch('Alice');
        await Future<void>.delayed(const Duration(milliseconds: 280));
        repository.searchRequests.single.completer.complete(
          Right([_searchResult('alice', 'alice-chat')]),
        );
        await _waitUntil(() => cubit.state.searchedConversations.isNotEmpty);

        await cubit.start();

        expect(repository.listenCalls, 2);
        expect(cubit.state.isSearchState, isFalse);
        expect(cubit.state.searchQuery, isEmpty);
        expect(cubit.state.searchedConversations, isEmpty);
        expect(cubit.state.summariesById, isEmpty);
        expect(cubit.state.isLoadingMore, isFalse);
        expect(cubit.state.loadingState, isA<Loading>());
      },
    );

    test(
      'older-page requests are guarded against duplicate scroll events',
      () async {
        await cubit.start();
        repository.emitSnapshot({
          for (var index = 0; index < 50; index++)
            'conversation-$index': _summaryJson('user-$index', index),
        });
        await _waitUntil(() => cubit.state.summariesById.length == 50);
        final olderPage = Completer<Either<Failure, ChatPage>>();
        repository.olderPageCompleter = olderPage;

        final firstLoad = cubit.loadOlderConversations();
        await _waitUntil(() => cubit.state.isLoadingMore);
        final duplicateLoad = cubit.loadOlderConversations();

        expect(repository.olderPageRequestCount, 1);
        olderPage.complete(
          const Right(
            ChatPage(
              items: [
                ChatPageItem(
                  id: 'older-page-item',
                  data: {
                    'otherUserId': 'older-user',
                    'lastActivityAt': 0,
                    'unreadCount': 0,
                  },
                ),
              ],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );
        await Future.wait([firstLoad, duplicateLoad]);

        expect(cubit.state.isLoadingMore, isFalse);
        expect(cubit.state.summariesById, contains('older-page-item'));
        expect(repository.olderPageRequestCount, 1);
      },
    );

    test('search failures become a visible failure state', () async {
      cubit.updateSearch('Alice');
      await Future<void>.delayed(const Duration(milliseconds: 280));
      repository.searchRequests.single.completer.complete(
        const Left(UnknownFailure()),
      );
      await _waitUntil(() => cubit.state.searchLoadingState is FailureLoading);

      expect(cubit.state.searchedConversations, isEmpty);
      expect(cubit.state.searchLoadingState, isA<FailureLoading>());
    });

    test('search refuses to query when the current user is unavailable', () {
      AppConstants.user = null;

      cubit.updateSearch('Alice');

      expect(cubit.state.searchLoadingState, isA<FailureLoading>());
      expect(
        (cubit.state.searchLoadingState as FailureLoading).message,
        'User is not authenticated',
      );
      expect(repository.searchRequests, isEmpty);
    });

    test(
      'cancelSearchState clears query and cancels an in-flight request',
      () async {
        cubit.updateSearch('alice');
        await Future<void>.delayed(const Duration(milliseconds: 280));
        final request = repository.searchRequests.single;

        cubit.cancelSearchState();

        expect(request.cancelToken.isCancelled, isTrue);
        expect(cubit.state.isSearchState, isFalse);
        expect(cubit.state.searchQuery, isEmpty);
        expect(cubit.state.searchedConversations, isEmpty);
        expect(cubit.state.searchLoadingState, isA<SuccessfulLoading>());
      },
    );

    test(
      'typing snapshot adapter forwards data and maps stream failures to empty snapshots',
      () async {
        final snapshot = <String, dynamic>{'other-user': true};
        final result = await cubit.listenTypingSnapshots(
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );
        expect(result, isNotNull);

        final values = <Map<String, dynamic>>[];
        final subscription = result!.listen(values.add);
        repository.emitTypingSnapshot(snapshot);
        repository.emitTypingFailure(const UnknownFailure());
        await _waitUntil(() => values.length == 2);
        await subscription.cancel();

        expect(values.first, snapshot);
        expect(values.last, isEmpty);
      },
    );

    test(
      'typing adapter returns null when its listener cannot connect',
      () async {
        repository.typingListenFailure = const UnknownFailure(
          message: 'typing listener unavailable',
        );

        final snapshots = await cubit.listenTypingSnapshots(
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );

        expect(snapshots, isNull);
      },
    );
  });
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Condition was not reached in time.');
}

Map<String, dynamic> _summaryJson(String otherUserId, int lastActivityAt) => {
  'otherUserId': otherUserId,
  'lastActivityAt': lastActivityAt,
  'lastMessage': {
    'content': 'last message',
    'senderId': otherUserId,
    'createdAt': lastActivityAt,
  },
  'unreadCount': 0,
};

ConversationSearchResultEntity _searchResult(String userId, String chatId) {
  final participant = _testUser(userId);
  return ConversationSearchResultEntity(
    summary: ConversationSummaryModel.fromJson(
      id: chatId,
      json: _summaryJson(userId, 10),
    ),
    participant: participant,
  );
}

UserEntity _testUser(String id) => UserEntity(
  firstname: id,
  lastname: 'Test',
  phone: '',
  email: '',
  lat: null,
  lng: null,
  id: id,
  writtenLocation: '',
  image: null,
  pin: null,
  countryKey: '',
  countryCode: '',
);

ConversationsCubit _createCubit(
  _FakeConversationsRepository repository,
  _FakeUserRepository userRepository,
) => ConversationsCubit(
  listenConversationsUseCase: ListenConversationsUseCase(
    repositoryAbstraction: repository,
  ),
  listenTypingUseCase: ListenTypingUseCase(repository: repository),
  getOlderConversationsUseCase: GetOlderConversationsUseCase(
    repositoryAbstraction: repository,
  ),
  searchConversationsByNameUseCase: SearchConversationsByNameUseCase(
    repository: repository,
  ),
  getUserProfileUseCase: GetUserProfileUseCase(
    repositoryAbstraction: userRepository,
  ),
);

class _SearchRequest {
  final String searchText;
  final CancelToken cancelToken;
  final Completer<Either<Failure, List<ConversationSearchResultEntity>>>
  completer;

  _SearchRequest(this.searchText, this.cancelToken, this.completer);
}

class _FakeConversationsRepository
    implements ConversationsRepositoryAbstraction {
  final StreamController<Either<Failure, Map<String, dynamic>>>
  _snapshotController = StreamController.broadcast();
  final StreamController<Either<Failure, Map<String, dynamic>>>
  _typingController = StreamController.broadcast();
  final List<_SearchRequest> searchRequests = [];
  final Map<
    int,
    Completer<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  >
  pendingListenResponses = {};
  final List<CancelToken> listenCancelTokens = [];
  int listenCalls = 0;
  int olderPageRequestCount = 0;
  Failure? typingListenFailure;
  Completer<Either<Failure, ChatPage>>? olderPageCompleter;

  void emitSnapshot(Map<String, dynamic> snapshot) {
    _snapshotController.add(Right(snapshot));
  }

  void emitFailure(Failure failure) {
    _snapshotController.add(Left(failure));
  }

  void emitStreamError(Object error) {
    _snapshotController.addError(error, StackTrace.current);
  }

  void emitTypingSnapshot(Map<String, dynamic> snapshot) {
    _typingController.add(Right(snapshot));
  }

  void emitTypingFailure(Failure failure) {
    _typingController.add(Left(failure));
  }

  Future<void> close() async {
    await _snapshotController.close();
    await _typingController.close();
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    listenCalls++;
    listenCancelTokens.add(cancelToken);
    final pendingResponse = pendingListenResponses.remove(listenCalls);
    if (pendingResponse != null) return pendingResponse.future;
    return Right(_snapshotController.stream);
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    final failure = typingListenFailure;
    if (failure != null) return Left(failure);
    return Right(_typingController.stream);
  }

  @override
  Future<Either<Failure, List<ConversationSearchResultEntity>>>
  searchConversationsByName({
    required String userId,
    required String searchText,
    required CancelToken cancelToken,
  }) {
    final completer =
        Completer<Either<Failure, List<ConversationSearchResultEntity>>>();
    searchRequests.add(_SearchRequest(searchText, cancelToken, completer));
    return completer.future;
  }

  @override
  Future<Either<Failure, ChatPage>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    olderPageRequestCount++;
    final completer = olderPageCompleter;
    if (completer != null) return completer.future;
    return Future.value(
      const Right(ChatPage(items: [], nextCursor: null, hasMore: false)),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserRepository implements GetUserDataRepositoryAbstraction {
  final Map<String, Either<Failure, UserEntity>> results = {};
  final List<(String, String)> requests = [];
  final Set<String> errors = {};

  @override
  Future<Either<Failure, UserEntity>> getUserProfile({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    requests.add((accessToken, userId));
    if (errors.contains(userId)) throw StateError('profile lookup crashed');
    return results[userId] ?? const Left(UnknownFailure());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
