import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_newer_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/synchronize_conversation_clock_use_case.dart';
import 'package:shopping/user/features/conversations/services/conversation_clock.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';
import 'package:shopping/user/features/conversations/presentation/controller/handlers/chat_handler.dart';
import 'package:shopping/user/features/conversations/presentation/controller/handlers/chat_status_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
  });

  group('ChatStatusHandler typing timing', () {
    late UserEntity? previousUser;
    late _StatusRepository repository;
    late _PendingMessagesDataSource pendingDataSource;
    late ChatCubit cubit;

    setUp(() {
      previousUser = AppConstants.user;
      AppConstants.user = _testUser('current-user');
      repository = _StatusRepository();
      pendingDataSource = _PendingMessagesDataSource();
      cubit = _createCubit(repository, pendingDataSource: pendingDataSource);
    });

    tearDown(() async {
      await cubit.close();
      AppConstants.user = previousUser;
    });

    test('typing timings are configured for two seconds', () {
      expect(ChatStatusHandler.typingFreshness, const Duration(seconds: 2));
      expect(
        ChatStatusHandler.typingAfterMessageDelay,
        const Duration(seconds: 2),
      );
      expect(
        ChatStatusHandler.typingHeartbeatInterval,
        const Duration(seconds: 2),
      );
      expect(ChatStatusHandler.typingIdleDelay, const Duration(seconds: 2));
    });

    test(
      'typing pulse expires after two seconds without a heartbeat',
      () async {
        final handler = cubit.chatHandler.statusHandler;
        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 2050));

        expect(cubit.state.isOtherUserTyping, isFalse);
        expect(handler.typingExpiryTimer, isNull);
      },
    );

    test(
      'presence snapshots update online state and clear malformed last seen',
      () {
        final handler = cubit.chatHandler.statusHandler;
        final now = DateTime.now().millisecondsSinceEpoch;

        handler.applyPresenceSnapshot({'lastSeen': now});
        expect(cubit.state.isOtherUserOnline, isTrue);
        expect(cubit.state.isPresenceStreamConnected, isTrue);
        expect(cubit.state.otherUserLastSeenAt, now);

        handler.applyPresenceSnapshot({'lastSeen': now - 26000});
        expect(cubit.state.isOtherUserOnline, isFalse);
        expect(cubit.state.otherUserLastSeenAt, now - 26000);

        handler.applyPresenceSnapshot({'lastSeen': 'invalid'});
        expect(cubit.state.isOtherUserOnline, isFalse);
        expect(cubit.state.otherUserLastSeenAt, isNull);
        expect(cubit.state.isPresenceStreamConnected, isTrue);
      },
    );

    test('online status expires after its freshness window', () async {
      final handler = cubit.chatHandler.statusHandler;
      final lastSeenAt = DateTime.now()
          .subtract(
            ChatStatusHandler.presenceFreshness -
                const Duration(milliseconds: 500),
          )
          .millisecondsSinceEpoch;

      handler.applyPresenceSnapshot({'lastSeen': lastSeenAt});
      expect(cubit.state.isOtherUserOnline, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 550));

      expect(cubit.state.isOtherUserOnline, isFalse);
      expect(cubit.state.otherUserLastSeenAt, lastSeenAt);
    });

    test(
      'typing and presence streams apply snapshots and react to failures',
      () async {
        final typingStream =
            StreamController<Either<Failure, Map<String, dynamic>>>();
        final presenceStream =
            StreamController<Either<Failure, Map<String, dynamic>>>();
        repository.typingStreamResult = Right(typingStream.stream);
        repository.presenceStreamResult = Right(presenceStream.stream);
        final handler = cubit.chatHandler.statusHandler;
        handler.otherUserId = 'other-user';

        await handler.listenForTyping('test-conversation', handler.requestId);
        await handler.listenForPresence('other-user', handler.requestId);
        typingStream.add(
          Right({
            'other-user': {
              'lastTypingAt': DateTime.now().millisecondsSinceEpoch,
            },
          }),
        );
        presenceStream.add(
          Right({'lastSeen': DateTime.now().millisecondsSinceEpoch}),
        );
        await _waitUntil(
          () => cubit.state.isOtherUserTyping && cubit.state.isOtherUserOnline,
        );

        typingStream.addError(StateError('typing socket failed'));
        presenceStream.addError(StateError('presence socket failed'));
        await _waitUntil(
          () =>
              !cubit.state.isOtherUserTyping &&
              !cubit.state.isPresenceStreamConnected,
        );

        typingStream.add(const Left(UnknownFailure()));
        presenceStream.add(const Left(UnknownFailure()));
        await _waitUntil(
          () =>
              !cubit.state.isOtherUserTyping &&
              !cubit.state.isPresenceStreamConnected,
        );

        await typingStream.close();
        await presenceStream.close();
      },
    );

    test(
      'a received message hides typing for two seconds and accepts a fresh pulse afterwards',
      () async {
        final handler = cubit.chatHandler.statusHandler;
        final firstPulse = DateTime.now()
            .subtract(const Duration(milliseconds: 100))
            .millisecondsSinceEpoch;

        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': firstPulse},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isTrue);

        handler.onIncomingMessageReceived();
        expect(cubit.state.isOtherUserTyping, isFalse);

        await Future<void>.delayed(const Duration(milliseconds: 1000));
        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isFalse);

        await Future<void>.delayed(const Duration(milliseconds: 1050));
        expect(cubit.state.isOtherUserTyping, isTrue);

        handler.onIncomingMessageReceived();
        expect(cubit.state.isOtherUserTyping, isFalse);

        await Future<void>.delayed(const Duration(milliseconds: 2050));
        expect(cubit.state.isOtherUserTyping, isFalse);

        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': DateTime.now().millisecondsSinceEpoch},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isTrue);
      },
    );

    test(
      'local typing publishes immediately and stops after two idle seconds',
      () async {
        cubit.updateTyping('hello');

        await _waitUntil(() => repository.typingWrites == 1);
        expect(cubit.chatHandler.statusHandler.isTyping, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 2100));

        expect(cubit.chatHandler.statusHandler.isTyping, isFalse);
        expect(repository.typingWrites, greaterThanOrEqualTo(1));
      },
    );

    test(
      'invalid and stale remote typing snapshots never show the indicator',
      () {
        final handler = cubit.chatHandler.statusHandler;

        handler.applyTypingSnapshot({'other-user': 'yes'}, 'other-user');
        expect(cubit.state.isOtherUserTyping, isFalse);

        final stalePulse = DateTime.now()
            .subtract(const Duration(seconds: 3))
            .millisecondsSinceEpoch;
        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': stalePulse},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isFalse);
      },
    );

    test(
      'a fresh future typing timestamp tolerates device clock skew',
      () async {
        final handler = cubit.chatHandler.statusHandler;
        final futureTimestamp = DateTime.now()
            .add(const Duration(minutes: 1))
            .millisecondsSinceEpoch;

        handler.applyTypingSnapshot({
          'other-user': {'lastTypingAt': futureTimestamp},
        }, 'other-user');
        expect(cubit.state.isOtherUserTyping, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 2050));

        expect(cubit.state.isOtherUserTyping, isFalse);
      },
    );

    test('typing older than the post-message delay stays hidden', () async {
      final handler = cubit.chatHandler.statusHandler;
      handler.onIncomingMessageReceived();
      await Future<void>.delayed(const Duration(milliseconds: 2050));
      final staleTimestamp = DateTime.now()
          .subtract(const Duration(seconds: 3))
          .millisecondsSinceEpoch;

      handler.applyTypingSnapshot({
        'other-user': {'lastTypingAt': staleTimestamp},
      }, 'other-user');

      expect(cubit.state.isOtherUserTyping, isFalse);
      expect(handler.requireFreshTypingAfterIncomingMessage, isTrue);
    });

    test(
      'network failure detection handles codes and common message forms',
      () {
        final handler = cubit.chatHandler;

        expect(
          handler.isNetworkFailure(const UnknownFailure(code: 'network')),
          isTrue,
        );
        for (final message in [
          'Network is unavailable',
          'Connection timed out',
          'Socket was closed',
          'No internet access',
          'Device is offline',
        ]) {
          expect(
            handler.isNetworkFailure(UnknownFailure(message: message)),
            isTrue,
          );
        }
        expect(
          handler.isNetworkFailure(
            const UnknownFailure(message: 'Bad request'),
          ),
          isFalse,
        );
      },
    );

    test(
      'summary lookup returns the other member and rejects stale requests',
      () async {
        final handler = cubit.chatHandler;
        repository.summaryResult = Right(_summary('other-user'));

        final result = await handler.otherUserIdGetter(
          myId: 'current-user',
          currentRequestId: handler.startRequestId,
          otherUserIdGetterCancelToken: CancelToken(),
        );
        expect(result, const Right<Failure, String>('other-user'));
        expect(repository.summaryCalls, 1);

        final stale = await handler.otherUserIdGetter(
          myId: 'current-user',
          currentRequestId: handler.startRequestId + 1,
          otherUserIdGetterCancelToken: CancelToken(),
        );
        expect(stale, isA<Left<Failure, String>>());
        expect(repository.summaryCalls, 2);

        final token = CancelToken()..cancel();
        final cancelled = await handler.otherUserIdGetter(
          myId: 'current-user',
          currentRequestId: handler.startRequestId,
          otherUserIdGetterCancelToken: token,
        );
        expect(cancelled, isA<Left<Failure, String>>());
      },
    );

    test(
      'start surfaces summary lookup failure when the partner id is unknown',
      () async {
        repository.summaryResult = const Left(
          UnknownFailure(message: 'conversation summary unavailable'),
        );
        final cubitWithoutPartner = _createCubit(repository, otherUserId: null);
        addTearDown(cubitWithoutPartner.close);

        await cubitWithoutPartner.start();

        final state = cubitWithoutPartner.state.loadingState;
        expect(state, isA<FailureLoading>());
        expect(
          (state as FailureLoading).message,
          'conversation summary unavailable',
        );
        expect(repository.summaryCalls, 1);
      },
    );

    test(
      'failed catch-up retries three times and preserves retained messages',
      () async {
        final handler = cubit.chatHandler;
        final message = _testMessage();
        cubit.emit(
          cubit.state.copyWith(
            messages: [message],
            connectionStatus: ChatConnectionStatus.connected,
          ),
        );
        handler.incomingStreamCursor = const ChatPaginationCursor(
          timestamp: 100,
          key: 'cursor',
        );
        handler.incomingCatchUpTarget = const ChatPaginationCursor(
          timestamp: 200,
          key: 'target',
        );

        await handler.catchUpIncomingMessages();

        expect(repository.newerPageCalls, 3);
        expect(handler.isCatchingUpIncoming, isFalse);
        expect(cubit.state.messages, [message]);
        expect(cubit.state.loadingState, isA<Loading>());
        expect(cubit.state.connectionStatus, ChatConnectionStatus.disconnected);
        expect(handler.incomingCatchUpRetryTimer, isNotNull);
      },
    );

    test(
      'failed catch-up without retained messages reports a load failure',
      () async {
        final handler = cubit.chatHandler;
        handler.incomingStreamCursor = const ChatPaginationCursor(
          timestamp: 100,
          key: 'cursor',
        );
        handler.incomingCatchUpTarget = const ChatPaginationCursor(
          timestamp: 200,
          key: 'target',
        );

        await handler.catchUpIncomingMessages();

        expect(repository.newerPageCalls, 3);
        expect(cubit.state.messages, isEmpty);
        expect(cubit.state.loadingState, isA<FailureLoading>());
        expect(cubit.state.connectionStatus, ChatConnectionStatus.disconnected);
        expect(handler.incomingCatchUpRetryTimer, isNotNull);
      },
    );

    test(
      'reconnect starts a fresh load when no messages are retained',
      () async {
        AppConstants.user = null;
        await cubit.chatHandler.reconnect();

        expect(repository.summaryCalls, 0);
        expect(cubit.state.loadingState, isA<FailureLoading>());
      },
    );

    test(
      'reconnect starts a fresh load when the partner id is unavailable',
      () async {
        final noPartnerCubit = _createCubit(repository, otherUserId: null);
        noPartnerCubit.emit(
          noPartnerCubit.state.copyWith(messages: [_testMessage()]),
        );

        await noPartnerCubit.chatHandler.reconnect();

        expect(repository.summaryCalls, 1);
        expect(noPartnerCubit.state.loadingState, isA<FailureLoading>());
        await noPartnerCubit.close();
      },
    );

    test(
      'pagination wait starts a pending catch-up until its cursor settles',
      () async {
        final handler = cubit.chatHandler;
        handler.incomingStreamCursor = const ChatPaginationCursor(
          timestamp: 100,
          key: 'current',
        );
        handler.incomingCatchUpTarget = const ChatPaginationCursor(
          timestamp: 200,
          key: 'target',
        );
        repository.newerPageResult = const Right(
          ChatPage(
            items: [],
            nextCursor: ChatPaginationCursor(timestamp: 200, key: 'target'),
            hasMore: false,
          ),
        );

        final settled = await handler.waitForIncomingCatchUpToSettle();

        expect(settled, isTrue);
        expect(repository.newerPageCalls, 1);
        expect(handler.incomingStreamCursor?.timestamp, 200);
        expect(handler.incomingCatchUpTarget, isNull);
        expect(handler.isCatchingUpIncoming, isFalse);
      },
    );

    test(
      'pagination wait waits for an active catch-up and honors its retry timer',
      () async {
        final handler = cubit.chatHandler;
        final activeCatchUp = Completer<void>();
        handler.incomingCatchUpCompleter = activeCatchUp;

        final waiting = handler.waitForIncomingCatchUpToSettle();
        handler.incomingCatchUpCompleter = null;
        activeCatchUp.complete();
        expect(await waiting, isTrue);

        final failedCatchUp = Completer<void>();
        handler.incomingCatchUpCompleter = failedCatchUp;
        handler.incomingCatchUpRetryTimer = Timer(
          const Duration(days: 1),
          () {},
        );

        final waitingAfterFailure = handler.waitForIncomingCatchUpToSettle();
        handler.incomingCatchUpCompleter = null;
        failedCatchUp.complete();
        expect(await waitingAfterFailure, isFalse);

        handler.incomingCatchUpRetryTimer?.cancel();
        handler.incomingCatchUpRetryTimer = null;
      },
    );

    test(
      'incoming stream failures preserve retained messages and set offline state',
      () async {
        final message = _testMessage();
        cubit.emit(cubit.state.copyWith(messages: [message]));
        repository.messageStreamResult = const Left(
          UnknownFailure(message: 'Connection lost', code: 'network'),
        );

        await cubit.chatHandler.connectIncomingMessageStream(
          'other-user',
          cubit.chatHandler.startRequestId,
        );

        expect(cubit.state.messages, [message]);
        expect(cubit.state.loadingState, isA<Loading>());
        expect(cubit.state.connectionStatus, ChatConnectionStatus.disconnected);
      },
    );

    test(
      'replacing the incoming stream cancels its prior listener and token',
      () async {
        var previousListenerCancelled = false;
        final previousStream =
            StreamController<Either<Failure, Map<String, dynamic>>>(
              onCancel: () => previousListenerCancelled = true,
            );
        final previousToken = CancelToken();
        final handler = cubit.chatHandler
          ..messageListenCancelToken = previousToken
          ..messageSubscription = previousStream.stream.listen((_) {});

        await handler.connectIncomingMessageStream(
          'other-user',
          handler.startRequestId,
        );

        expect(previousToken.isCancelled, isTrue);
        expect(previousListenerCancelled, isTrue);
        expect(handler.messageListenCancelToken, isNot(same(previousToken)));
        expect(handler.messageListenCancelToken?.isCancelled, isFalse);

        await previousStream.close();
        await handler.cancelActiveWork();
      },
    );

    test(
      'incoming stream snapshots route failures to connection state',
      () async {
        final stream =
            StreamController<Either<Failure, Map<String, dynamic>>>();
        repository.messageStreamResult = Right(stream.stream);
        await cubit.chatHandler.connectIncomingMessageStream(
          'other-user',
          cubit.chatHandler.startRequestId,
        );

        stream.add(
          const Left(UnknownFailure(message: 'offline', code: 'network')),
        );
        await _waitUntil(
          () =>
              cubit.state.connectionStatus == ChatConnectionStatus.disconnected,
        );
        expect(cubit.state.loadingState, isA<FailureLoading>());

        stream.addError(Exception('unexpected stream failure'));
        await _waitUntil(
          () => cubit.state.connectionStatus == ChatConnectionStatus.connecting,
        );

        await stream.close();
      },
    );

    test(
      'own status stream handles Left snapshots and stream errors',
      () async {
        final stream =
            StreamController<Either<Failure, Map<String, dynamic>>>();
        final readiness = Completer<void>();
        repository.messageStreamResult = Right(stream.stream);
        cubit.chatHandler.initialOwnStatusSnapshotReady = readiness;

        await cubit.chatHandler.connectOwnMessageStatusStream(
          'other-user',
          'current-user',
          cubit.chatHandler.startRequestId,
        );
        stream.add(
          const Left(UnknownFailure(message: 'status snapshot failed')),
        );
        await readiness.future.timeout(const Duration(seconds: 1));
        stream.addError(StateError('status stream crashed'));
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.messages, isEmpty);
        await stream.close();

        final failedOpenReadiness = Completer<void>();
        repository.messageStreamResult = const Left(
          UnknownFailure(message: 'status stream could not open'),
        );
        cubit.chatHandler.initialOwnStatusSnapshotReady = failedOpenReadiness;
        await cubit.chatHandler.connectOwnMessageStatusStream(
          'other-user',
          'current-user',
          cubit.chatHandler.startRequestId,
        );

        expect(failedOpenReadiness.isCompleted, isTrue);
      },
    );

    test(
      'unauthenticated start clears stale chat state without a remote lookup',
      () async {
        final message = _testMessage();
        cubit.emit(
          cubit.state.copyWith(
            loadingState: SuccessfulLoading(),
            connectionStatus: ChatConnectionStatus.connected,
            messages: [message],
            isLoadingOlder: true,
            isOtherUserOnline: true,
            isOtherUserTyping: true,
            otherUserLastSeenAt: 123,
            isPresenceStreamConnected: true,
          ),
        );
        cubit.chatHandler.paginationBuffer['hidden'] = message;
        AppConstants.user = null;

        await cubit.start();

        expect(cubit.state.loadingState, isA<FailureLoading>());
        expect(cubit.state.connectionStatus, ChatConnectionStatus.disconnected);
        expect(cubit.state.messages, isEmpty);
        expect(cubit.state.isLoadingOlder, isFalse);
        expect(cubit.state.isOtherUserOnline, isFalse);
        expect(cubit.state.isOtherUserTyping, isFalse);
        expect(cubit.state.otherUserLastSeenAt, isNull);
        expect(cubit.state.isPresenceStreamConnected, isFalse);
        expect(cubit.chatHandler.paginationBuffer, isEmpty);
        expect(repository.summaryCalls, 0);
      },
    );

    test(
      'pending history restores retryable rows but preserves active sends',
      () async {
        final confirmed = _testMessage(id: 'confirmed');
        final active = _testMessage(id: 'active', isPending: true);
        final retry = _testMessage(id: 'retry', isFailed: true);
        final buffered = _testMessage(id: 'buffered', isFailed: true);
        cubit.emit(cubit.state.copyWith(messages: [confirmed, active]));
        cubit.chatHandler.paginationBuffer['current-user/buffered'] = buffered;
        pendingDataSource.pendingRows.addAll([
          PendingLocalMessage(
            message: confirmed.copyWith(isFailed: true),
            recipientId: 'other-user',
          ),
          PendingLocalMessage(message: active, recipientId: 'other-user'),
          PendingLocalMessage(message: retry, recipientId: 'other-user'),
          PendingLocalMessage(
            message: buffered.copyWith(content: 'new content'),
            recipientId: 'other-user',
          ),
        ]);

        final failure = await cubit.chatHandler.loadPendingMessages(
          createdAtInclusive: 50,
        );

        expect(failure, isNull);
        expect(pendingDataSource.requestedCreatedAtInclusive, 50);
        expect(cubit.state.messages.map((message) => message.id), [
          'active',
          'confirmed',
          'retry',
        ]);
        expect(
          cubit.state.messages
              .firstWhere((message) => message.id == 'active')
              .isPending,
          isTrue,
        );
        expect(
          cubit.state.messages
              .firstWhere((message) => message.id == 'retry')
              .isFailed,
          isTrue,
        );
        expect(
          cubit.chatHandler.paginationBuffer['current-user/buffered']?.content,
          'new content',
        );
        expect(pendingDataSource.deletedMessageIds, ['confirmed']);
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

UserEntity _testUser(String id) => UserEntity(
  firstname: 'Test',
  lastname: 'User',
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

MessageEntity _testMessage({
  String id = 'cached-message',
  bool isPending = false,
  bool isFailed = false,
}) => MessageEntity(
  id: id,
  deliveredAt: null,
  content: 'cached',
  type: MessageType.text,
  createdAt: DateTime.fromMillisecondsSinceEpoch(1),
  postedAt: DateTime.fromMillisecondsSinceEpoch(1),
  senderId: 'current-user',
  isSeen: false,
  isPending: isPending,
  isFailed: isFailed,
);

ConversationSummaryEntity _summary(String otherUserId) =>
    ConversationSummaryEntity(
      id: 'test-conversation',
      otherUserId: otherUserId,
      lastActivityAt: 1,
      lastMessageContent: null,
      lastMessageSenderId: null,
      lastMessageCreatedAt: null,
      unreadCount: 0,
    );

ChatCubit _createCubit(
  _StatusRepository repository, {
  String? otherUserId = 'other-user',
  _PendingMessagesDataSource? pendingDataSource,
}) => ChatCubit(
  conversationId: 'test-conversation',
  otherUserId: otherUserId,
  listenMessagesUseCase: ListenMessagesUseCase(
    repositoryAbstraction: repository,
  ),
  getConversationSummaryUseCase: GetConversationSummaryUseCase(
    repository: repository,
  ),
  listenTypingUseCase: ListenTypingUseCase(repository: repository),
  listenPresenceUseCase: ListenPresenceUseCase(repository: repository),
  setTypingUseCase: SetTypingUseCase(repository: repository),
  getOlderMessagesUseCase: GetOlderMessagesUseCase(
    repositoryAbstraction: repository,
  ),
  getNewerMessagesUseCase: GetNewerMessagesUseCase(repository: repository),
  sendMessageUseCase: SendMessageUseCase(repositoryAbstraction: repository),
  updateMessageReceiptUseCase: UpdateMessageReceiptUseCase(
    repository: repository,
  ),
  pendingMessagesLocalDataSource:
      pendingDataSource ?? _PendingMessagesDataSource(),
  conversationClock: ConversationClock(
    synchronizeConversationClockUseCase:
        SynchronizeConversationClockUseCase(repository: repository),
  ),
);

class _StatusRepository implements ConversationsRepositoryAbstraction {
  int typingWrites = 0;
  int summaryCalls = 0;
  int newerPageCalls = 0;
  Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>
  messageStreamResult = Right(Stream.empty());
  Either<Failure, ConversationSummaryEntity> summaryResult = Left(
    const UnknownFailure(),
  );
  Either<Failure, ChatPage> newerPageResult = const Left(
    UnknownFailure(message: 'network unavailable', code: 'network'),
  );
  Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>
  typingStreamResult = Right(Stream.empty());
  Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>
  presenceStreamResult = Right(Stream.empty());

  @override
  Future<Either<Failure, ConversationSummaryEntity>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    summaryCalls++;
    return summaryResult;
  }

  @override
  Future<Either<Failure, ChatPage>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) async {
    newerPageCalls++;
    return newerPageResult;
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) async => typingStreamResult;

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({
    required String userId,
    required CancelToken cancelToken,
  }) async => presenceStreamResult;

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) async => messageStreamResult;

  @override
  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    typingWrites++;
    return const Right(true);
  }

  @override
  Future<Either<Failure, DateTime>> synchronizeConversationClock({
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(DateTime.now().toUtc());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PendingMessagesDataSource implements PendingMessagesLocalDataSource {
  final List<PendingLocalMessage> pendingRows = [];
  List<String> deletedMessageIds = [];
  int? requestedCreatedAtInclusive;

  @override
  Future<void> deleteMany({
    required String accountId,
    required String conversationId,
    required List<String> messageIds,
  }) async {
    deletedMessageIds = messageIds;
  }

  @override
  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  }) async {
    requestedCreatedAtInclusive = createdAtInclusive;
    return pendingRows;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
