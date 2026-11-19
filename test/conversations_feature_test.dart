import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_implementation.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/repository_implementation/conversations_repository_implementation.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/local_message_timeline_clock.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_timeline_order.dart';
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
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/handlers/chat_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    ScreenUtil.configure(
      data: const MediaQueryData(size: Size(390, 844)),
      designSize: const Size(390, 844),
      minTextAdapt: false,
      splitScreenMode: false,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (_) async => true,
        );
  });

  group('LocalMessageTimelineClock', () {
    test(
      'keeps offline sends before later receipts when the wall clock moves back',
      () {
        final clock = LocalMessageTimelineClock();
        final offlineCreatedAt = DateTime(2026, 10, 25, 10, 5);
        final delayedIncomingDeliveredAt = DateTime(2026, 10, 25, 10, 2);

        final sentAt = clock.next(now: offlineCreatedAt);
        final deliveredAt = clock.next(now: delayedIncomingDeliveredAt);
        final nextSentAt = clock.next(
          now: DateTime(2026, 10, 25, 10, 1),
          lowerBounds: [sentAt, deliveredAt],
        );

        expect(deliveredAt, greaterThan(sentAt));
        expect(nextSentAt, greaterThan(deliveredAt));
      },
    );

    test('uses a loaded local timeline value as a lower bound', () {
      final clock = LocalMessageTimelineClock();
      final lowerBound = DateTime(2026, 10, 25, 10).millisecondsSinceEpoch;

      expect(
        clock.next(now: DateTime(2026, 10, 25, 9), lowerBounds: [lowerBound]),
        lowerBound + 1,
      );
    });
  });

  test('orders offline outgoing messages before later received messages', () {
    final ownMessage = MessageEntity(
      id: 'offline',
      content: 'written offline',
      type: MessageType.text,
      senderId: 'me',
      createdAt: DateTime(2026, 10, 25, 10, 5),
      submittedAt: DateTime(2026, 10, 25, 10, 5),
      deliveredAt: null,
      isSeen: false,
    );
    final receivedMessage = MessageEntity(
      id: 'received-after-reconnect',
      content: 'arrived after reconnect',
      type: MessageType.text,
      senderId: 'them',
      createdAt: DateTime(2026, 10, 25, 9, 50),
      submittedAt: DateTime(2026, 10, 25, 9, 51),
      deliveredAt: DateTime(2026, 10, 25, 10, 5, 0, 1),
      isSeen: false,
    );

    expect(
      MessageTimelineOrder.timestampFor(ownMessage, 'me'),
      lessThan(MessageTimelineOrder.timestampFor(receivedMessage, 'me')),
    );
  });

  group('ConversationsRepositoryImplementation', () {
    late _FakeConversationsRemoteDataSource remote;
    late ConversationsRepositoryImplementation repository;

    setUp(() {
      remote = _FakeConversationsRemoteDataSource();
      repository = ConversationsRepositoryImplementation(
        remoteDataSource: remote,
      );
    });

    test('writes recipient device deliveredAt as an epoch timestamp', () async {
      final deliveredAt = DateTime(2026, 10, 25, 12, 30, 15, 123);

      final result = await repository.updateMessageReceipt(
        viewerId: 'recipient',
        conversationId: 'conversation',
        senderId: 'sender',
        messageId: 'message',
        markDeliveredAt: true,
        deliveredAt: deliveredAt,
        markSeen: true,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(
        remote
            .lastPatchData!['userChats/recipient/conversation/messages/sender/message/deliveredAt'],
        deliveredAt.millisecondsSinceEpoch,
      );
      expect(
        remote
            .lastPatchData!['userChats/recipient/conversation/messages/sender/message/isSeen'],
        isTrue,
      );
      expect(
        remote
            .lastPatchData!['userChats/recipient/conversation/messages/sender/message/deliveredAt'],
        isA<int>(),
      );
    });

    test('rejects delivered receipt without a timestamp', () async {
      final result = await repository.updateMessageReceipt(
        viewerId: 'recipient',
        conversationId: 'conversation',
        senderId: 'sender',
        messageId: 'message',
        markDeliveredAt: true,
        deliveredAt: null,
        markSeen: false,
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(remote.lastPatchData, isNull);
    });

    test('sorts page items and removes the inclusive cursor row', () async {
      remote.pageData = {
        'same-time-z': {'deliveredAt': 200},
        'cursor': {'deliveredAt': 200},
        'newest': {'deliveredAt': 300},
        'older': {'deliveredAt': 100},
      };

      final result = await repository.getMessagesPage(
        messageOwnerId: 'recipient',
        conversationId: 'conversation',
        senderId: 'sender',
        orderBy: 'deliveredAt',
        cursor: const ChatPaginationCursor(timestamp: 200, key: 'cursor'),
        cancelToken: CancelToken(),
      );

      final page = result.getOrElse(() => throw StateError('Expected page'));
      expect(page.items.map((item) => item.id), [
        'newest',
        'same-time-z',
        'older',
      ]);
      expect(page.items.any((item) => item.id == 'cursor'), isFalse);
      expect(remote.lastOrderBy, 'deliveredAt');
    });

    test('rejects unsupported message pagination fields', () async {
      final result = await repository.getMessagesPage(
        messageOwnerId: 'recipient',
        conversationId: 'conversation',
        senderId: 'sender',
        orderBy: 'untrustedField',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(remote.lastOrderBy, isNull);
    });
  });

  test('incoming history query excludes rows without deliveredAt', () async {
    final dio = Dio();
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(Response(requestOptions: options, data: {}));
        },
      ),
    );
    final dataSource = ConversationsRemoteDataSourceImplementation(
      dioHelper: DioHelper(dio: dio),
    );

    final result = await dataSource.getMessagesPage(
      messageOwnerId: 'recipient',
      conversationId: 'conversation',
      senderId: 'sender',
      orderBy: 'deliveredAt',
      pageSize: 50,
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(capturedRequest?.queryParameters['orderBy'], '"deliveredAt"');
    expect(capturedRequest?.queryParameters['startAt'], '1');
  });

  test(
    'failed sends require manual retry and rapid taps send only once',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final pendingMessages = _FakePendingMessagesLocalDataSource();
      final cubit = ChatCubit(
        conversationId: 'conversation',
        otherUserId: 'them',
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
        getNewerMessagesUseCase: GetNewerMessagesUseCase(
          repository: repository,
        ),
        sendMessageUseCase: SendMessageUseCase(
          repositoryAbstraction: repository,
        ),
        updateMessageReceiptUseCase: UpdateMessageReceiptUseCase(
          repository: repository,
        ),
        pendingMessagesLocalDataSource: pendingMessages,
      );

      try {
        await cubit.sendMessage(content: 'offline draft');
        await _waitUntil(() => repository.sendCount == 1);
        await _waitUntil(
          () => cubit.state.messages.any((message) => message.isFailed),
        );
        expect(
          pendingMessages.savedMessages.map((message) => message.id).toSet(),
          hasLength(1),
        );

        await cubit.reconnect();
        expect(repository.sendCount, 1);

        pendingMessages.saveError = StateError('local write failed');
        cubit.retryMessage(cubit.state.messages.single);
        await _waitUntil(() => cubit.chatHandler.sendInFlightKeys.isEmpty);
        expect(repository.sendCount, 1);
        expect(cubit.state.messages.single.isFailed, isTrue);

        pendingMessages.saveError = null;
        cubit.retryMessage(cubit.state.messages.single);
        await _waitUntil(() => repository.sendCount == 2);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await _waitUntil(
          () => cubit.state.messages.any(
            (message) => !message.isFailed && !message.isPending,
          ),
        );
        expect(repository.sendCount, 2);

        pendingMessages.saveError = StateError('local write failed');
        await cubit.sendMessage(content: 'cannot be saved locally');
        expect(cubit.state.messages, hasLength(2));
        expect(cubit.state.messages.last.isFailed, isTrue);
        expect(cubit.state.messages.last.isPending, isFalse);
        expect(repository.sendCount, 2);
      } finally {
        await cubit.close();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'start loads offline messages before stamping receipts for new arrivals',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final pendingMessages = _FakePendingMessagesLocalDataSource();
      final offlineMessage = MessageEntity(
        id: 'offline-before-reconnect',
        content: 'written while offline',
        type: MessageType.text,
        senderId: 'me',
        createdAt: DateTime.now().add(const Duration(days: 1)),
        submittedAt: DateTime.now().add(const Duration(days: 1)),
        deliveredAt: null,
        isSeen: false,
        isFailed: true,
      );
      pendingMessages.pendingRows.add(
        PendingLocalMessage(message: offlineMessage, recipientId: 'them'),
      );
      repository.incomingPageMessage = MessageEntity(
        id: 'sent-before-reconnect',
        content: 'arrived after reconnect',
        type: MessageType.text,
        senderId: 'them',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        submittedAt: DateTime.now().subtract(const Duration(hours: 1)),
        deliveredAt: null,
        isSeen: false,
      );
      final cubit = _createChatCubit(repository, pendingMessages);

      try {
        await cubit.start();
        await _waitUntil(() => repository.lastDeliveredAt != null);
        final receiptTime = repository.lastDeliveredAt!;
        expect(
          receiptTime.millisecondsSinceEpoch,
          greaterThan(offlineMessage.createdAt.millisecondsSinceEpoch),
        );

        final incoming = repository.incomingPageMessage!;
        repository.incomingStream.add(
          Right({
            incoming.id: {
              'id': incoming.id,
              'senderId': incoming.senderId,
              'content': incoming.content,
              'type': incoming.type.name,
              'createdAt': incoming.createdAt.millisecondsSinceEpoch,
              'submittedAt': incoming.submittedAt.millisecondsSinceEpoch,
              'deliveredAt': receiptTime.millisecondsSinceEpoch,
              'isSeen': false,
            },
          }),
        );
        await _waitUntil(() => cubit.state.messages.length == 2);

        expect(cubit.state.messages.map((message) => message.id), [
          'offline-before-reconnect',
          'sent-before-reconnect',
        ]);
        expect(repository.clearUnreadCount, 1);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'incoming messages stay hidden until deliveredAt and merge once',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      final createdAt = DateTime(2026, 10, 25, 12);
      final submittedAt = createdAt.add(const Duration(seconds: 1));

      Map<String, dynamic> snapshot({int? deliveredAt}) => {
        'incoming-1': {
          'senderId': 'them',
          'content': 'hello',
          'type': 'text',
          'createdAt': createdAt.millisecondsSinceEpoch,
          'submittedAt': submittedAt.millisecondsSinceEpoch,
          if (deliveredAt != null) 'deliveredAt': deliveredAt,
          'isSeen': false,
        },
      };

      try {
        await cubit.start();
        expect(repository.clearUnreadCount, 1);

        repository.incomingStream.add(Right(snapshot()));
        await _waitUntil(() => repository.lastDeliveredAt != null);
        expect(cubit.state.messages, isEmpty);

        final deliveredAt = repository.lastDeliveredAt!.millisecondsSinceEpoch;
        repository.incomingStream.add(
          Right(snapshot(deliveredAt: deliveredAt)),
        );
        await _waitUntil(() => cubit.state.messages.length == 1);
        repository.incomingStream.add(
          Right(snapshot(deliveredAt: deliveredAt)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.messages, hasLength(1));
        expect(cubit.state.messages.single.id, 'incoming-1');
        expect(cubit.state.messages.single.deliveredAt, isNotNull);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'pagination converts an unexpected page exception into a settled failure state',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );

      try {
        await cubit.start();
        cubit.chatHandler
          ..hasMoreOwn = true
          ..ownCursor = const ChatPaginationCursor(timestamp: 1, key: 'old');
        repository.getMessagesPageError = StateError('page request exploded');

        await cubit.loadOlderMessages();

        expect(cubit.state.loadingState, isA<FailureLoading>());
        expect(cubit.state.isLoadingOlder, isFalse);
        expect(cubit.state.messages, isEmpty);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test('a failed read receipt retries with bounded backoff', () async {
    final previousUser = AppConstants.user;
    AppConstants.user = _testUser('me');
    final repository = _FakeConversationRepository()
      ..receiptFailuresRemaining = 3;
    final cubit = _createChatCubit(
      repository,
      _FakePendingMessagesLocalDataSource(),
    );
    final message = MessageEntity(
      id: 'receipt-retry',
      content: 'incoming',
      type: MessageType.text,
      senderId: 'them',
      createdAt: DateTime.fromMillisecondsSinceEpoch(100),
      submittedAt: DateTime.fromMillisecondsSinceEpoch(100),
      deliveredAt: DateTime.fromMillisecondsSinceEpoch(101),
      isSeen: false,
    );
    cubit.emit(cubit.state.copyWith(messages: [message]));

    try {
      cubit.chatHandler.markReceipt(message: message, markSeen: true);
      await Future<void>.delayed(const Duration(milliseconds: 3200));
      await _waitUntil(() => cubit.chatHandler.receiptTokens.isEmpty);

      expect(repository.receiptAttemptCount, 3);
      expect(cubit.state.messages.single.isSeen, isFalse);
      expect(cubit.chatHandler.receiptTokens, isEmpty);
    } finally {
      await cubit.close();
      await repository.dispose();
      AppConstants.user = previousUser;
    }
  });

  test('canceling active chat work releases every tracked request', () async {
    final previousUser = AppConstants.user;
    AppConstants.user = _testUser('me');
    final repository = _FakeConversationRepository();
    final cubit = _createChatCubit(
      repository,
      _FakePendingMessagesLocalDataSource(),
    );
    final handler = cubit.chatHandler;
    final sendToken = CancelToken();
    final receiptToken = CancelToken();
    final failureTimer = Timer(const Duration(days: 1), () {});
    final catchUp = Completer<void>();
    final incomingReady = Completer<void>();
    final ownStatusReady = Completer<void>();
    handler
      ..sendCancelTokens['me/pending'] = sendToken
      ..sendFailureTimers['me/pending'] = failureTimer
      ..receiptTokens['them/incoming/seen'] = receiptToken
      ..incomingCatchUpCompleter = catchUp
      ..initialIncomingSnapshotReady = incomingReady
      ..initialOwnStatusSnapshotReady = ownStatusReady;

    try {
      await handler.cancelActiveWork();

      expect(sendToken.isCancelled, isTrue);
      expect(receiptToken.isCancelled, isTrue);
      expect(failureTimer.isActive, isFalse);
      expect(handler.sendCancelTokens, isEmpty);
      expect(handler.sendFailureTimers, isEmpty);
      expect(handler.receiptTokens, isEmpty);
      expect(catchUp.isCompleted, isTrue);
      expect(incomingReady.isCompleted, isTrue);
      expect(ownStatusReady.isCompleted, isTrue);
      expect(handler.incomingCatchUpCompleter, isNull);
      expect(handler.initialIncomingSnapshotReady, isNull);
      expect(handler.initialOwnStatusSnapshotReady, isNull);
    } finally {
      failureTimer.cancel();
      await cubit.close();
      await repository.dispose();
      AppConstants.user = previousUser;
    }
  });

  test('a thrown send failure leaves the message retryable', () async {
    final previousUser = AppConstants.user;
    AppConstants.user = _testUser('me');
    final repository = _FakeConversationRepository()
      ..sendError = StateError('transport threw');
    final pendingMessages = _FakePendingMessagesLocalDataSource();
    final cubit = _createChatCubit(repository, pendingMessages);

    try {
      await cubit.sendMessage(content: 'keep this for retry');
      await _waitUntil(
        () => cubit.state.messages.any(
          (message) =>
              message.content == 'keep this for retry' && message.isFailed,
        ),
      );

      final failed = cubit.state.messages.firstWhere(
        (message) => message.content == 'keep this for retry',
      );
      expect(failed.content, 'keep this for retry');
      expect(failed.isPending, isFalse);
      expect(failed.isFailed, isTrue);
      expect(repository.sendCount, 1);
      expect(
        pendingMessages.savedMessages.any((message) => message.id == failed.id),
        isTrue,
      );
      expect(cubit.chatHandler.sendCancelTokens, isEmpty);
      expect(cubit.chatHandler.sendFailureTimers, isEmpty);
    } finally {
      await cubit.close();
      await repository.dispose();
      AppConstants.user = previousUser;
    }
  });

  test(
    'incoming stream snapshots sort messages before marking receipts',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );

      try {
        await cubit.start();
        repository.incomingStream.add(
          const Right({
            'later': {
              'content': 'later',
              'type': 'text',
              'createdAt': 2000,
              'submittedAt': 2000,
              'deliveredAt': 2000,
              'isSeen': false,
            },
            'earlier': {
              'content': 'earlier',
              'type': 'text',
              'createdAt': 1000,
              'submittedAt': 1000,
              'deliveredAt': 1000,
              'isSeen': false,
            },
          }),
        );
        await _waitUntil(() => cubit.state.messages.length == 2);

        expect(cubit.state.messages.map((message) => message.id), [
          'earlier',
          'later',
        ]);
        expect(repository.receiptMessageIds, ['earlier', 'later']);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'page merge updates known rows without exposing retained history',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final pendingMessages = _FakePendingMessagesLocalDataSource();
      final cubit = _createChatCubit(repository, pendingMessages);
      final time = DateTime.fromMillisecondsSinceEpoch(1000);
      MessageEntity message(
        String id,
        String senderId, {
        String content = 'old',
        bool isPending = false,
      }) => MessageEntity(
        id: id,
        content: content,
        type: MessageType.text,
        senderId: senderId,
        createdAt: time,
        submittedAt: time,
        deliveredAt: time,
        isSeen: false,
        isPending: isPending,
      );

      ChatPageItem row(
        String id,
        int timestamp, {
        required String content,
        bool delivered = true,
        bool malformedSeen = false,
      }) => ChatPageItem(
        id: id,
        data: {
          'content': content,
          'type': 'text',
          'createdAt': timestamp,
          'submittedAt': timestamp,
          if (delivered) 'deliveredAt': timestamp,
          'isSeen': malformedSeen ? 'invalid' : false,
        },
      );

      final pendingOwnMessage = message('pending-own', 'me', isPending: true);
      final visibleIncoming = message('visible', 'them');
      final bufferedIncoming = message('buffered', 'them');
      final candidates = <MessageEntity>[pendingOwnMessage];
      final presentationMessages = <MessageEntity>[visibleIncoming];
      cubit.chatHandler
        ..paginationBuffer['them/buffered'] = bufferedIncoming
        ..sendFailureTimers['me/pending-own'] = Timer(
          const Duration(days: 1),
          () {},
        )
        ..sendCancelTokens['me/pending-own'] = CancelToken();

      try {
        final ownAdded = cubit.chatHandler.mergePage(
          ChatPage(
            items: [
              row('pending-own', 2000, content: 'server confirmed'),
              row('new-own', 3000, content: 'new outgoing'),
              row('bad-own', 4000, content: 'bad row', malformedSeen: true),
            ],
            nextCursor: null,
            hasMore: false,
          ),
          senderId: 'me',
          candidates: candidates,
          presentationMessages: presentationMessages,
          showNewMessagesInPresentation: true,
        );

        expect(ownAdded, 0);
        expect(candidates.single.content, 'server confirmed');
        expect(candidates.single.isPending, isFalse);
        expect(cubit.chatHandler.sendFailureTimers, isEmpty);
        expect(cubit.chatHandler.sendCancelTokens, isEmpty);
        expect(pendingMessages.deletedMessageIds, ['pending-own', 'new-own']);

        final incomingAdded = cubit.chatHandler.mergePage(
          ChatPage(
            items: [
              row('visible', 5000, content: 'updated visible'),
              row('buffered', 6000, content: 'updated hidden'),
              row(
                'not-delivered',
                7000,
                content: 'wait for receipt',
                delivered: false,
              ),
              row(
                'bad-incoming',
                8000,
                content: 'bad row',
                malformedSeen: true,
              ),
              row('new-incoming', 9000, content: 'new incoming'),
            ],
            nextCursor: null,
            hasMore: false,
          ),
          senderId: 'them',
          candidates: candidates,
          presentationMessages: presentationMessages,
          showNewMessagesInPresentation: true,
        );

        expect(incomingAdded, 1);
        expect(presentationMessages.map((message) => message.id).toSet(), {
          'visible',
          'new-own',
          'new-incoming',
        });
        expect(
          presentationMessages
              .singleWhere((message) => message.id == 'visible')
              .content,
          'updated visible',
        );
        expect(cubit.chatHandler.paginationBuffer, contains('them/buffered'));
        expect(
          cubit.chatHandler.paginationBuffer['them/buffered']?.content,
          'updated hidden',
        );
        expect(
          presentationMessages.any((message) => message.id == 'buffered'),
          isFalse,
        );
        expect(
          presentationMessages.any((message) => message.id == 'not-delivered'),
          isFalse,
        );
        expect(
          presentationMessages.any((message) => message.id.startsWith('bad-')),
          isFalse,
        );
        expect(cubit.state.messages, isEmpty);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'incoming stream refreshes a buffered message without exposing it',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      final before = DateTime.fromMillisecondsSinceEpoch(1000);
      final hidden = MessageEntity(
        id: 'hidden-stream-message',
        content: 'old content',
        type: MessageType.text,
        senderId: 'them',
        createdAt: before,
        submittedAt: before,
        deliveredAt: before,
        isSeen: true,
      );
      cubit.chatHandler.paginationBuffer['them/${hidden.id}'] = hidden;

      try {
        cubit.chatHandler.handleIncomingSnapshot({
          hidden.id: {
            'content': 'updated content',
            'type': 'text',
            'createdAt': 1000,
            'submittedAt': 2000,
            'deliveredAt': 2000,
            'isSeen': true,
          },
        });

        expect(
          cubit.chatHandler.paginationBuffer['them/${hidden.id}']?.content,
          'updated content',
        );
        expect(cubit.state.messages, isEmpty);
        expect(cubit.state.loadingState, isA<SuccessfulLoading>());
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'an older reader still marks a newly received message delivered',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      final timestamp = DateTime.fromMillisecondsSinceEpoch(1000);
      final message = MessageEntity(
        id: 'delivered-while-reading-history',
        content: 'new incoming',
        type: MessageType.text,
        senderId: 'them',
        createdAt: timestamp,
        submittedAt: timestamp,
        deliveredAt: null,
        isSeen: false,
      );
      cubit.chatHandler.isViewingLatest = false;

      try {
        cubit.chatHandler.updateIncomingReceipt(message);
        await _waitUntil(() => repository.receiptAttemptCount == 1);

        expect(repository.receiptMessageIds, [message.id]);
        expect(repository.lastDeliveredAt, isNotNull);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'message store updates visible and buffered rows without leaking history',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      final time = DateTime.fromMillisecondsSinceEpoch(1000);
      MessageEntity message(String id, String senderId, String content) =>
          MessageEntity(
            id: id,
            content: content,
            type: MessageType.text,
            senderId: senderId,
            createdAt: time,
            submittedAt: time,
            deliveredAt: time,
            isSeen: false,
          );
      final visible = message('visible', 'them', 'visible original');
      final hidden = message('hidden', 'them', 'hidden original');
      final unknown = message('unknown', 'them', 'unknown message');
      cubit.emit(cubit.state.copyWith(messages: [visible]));
      cubit.chatHandler.paginationBuffer['them/hidden'] = hidden;

      try {
        final presentation = cubit.state.messages.toList();
        final changed = cubit.chatHandler
            .mergeMessagesIntoPresentation(presentation, [
              message('visible', 'them', 'visible updated'),
              message('hidden', 'them', 'hidden updated'),
              unknown,
            ], showUnknownMessages: false);

        expect(changed, isTrue);
        expect(presentation.single.content, 'visible updated');
        expect(
          cubit.chatHandler.paginationBuffer['them/hidden']?.content,
          'hidden updated',
        );
        expect(presentation.any((item) => item.id == 'hidden'), isFalse);
        expect(presentation.any((item) => item.id == 'unknown'), isFalse);
        expect(
          cubit.chatHandler.mergeMessagesIntoPresentation(presentation, [
            unknown,
          ]),
          isTrue,
        );
        expect(presentation.any((item) => item.id == 'unknown'), isTrue);
        expect(
          cubit.chatHandler.mergeMessagesIntoPresentation(presentation, [
            unknown,
          ]),
          isFalse,
        );

        cubit.chatHandler.storeMessage(
          message('visible', 'them', 'state update'),
        );
        expect(cubit.state.messages.single.content, 'state update');
        cubit.chatHandler.storeMessage(
          message('hidden', 'them', 'buffer update'),
        );
        expect(
          cubit.chatHandler.paginationBuffer['them/hidden']?.content,
          'buffer update',
        );
        cubit.chatHandler.storeMessage(unknown);
        expect(cubit.state.messages, hasLength(1));
        cubit.chatHandler.storeMessage(unknown, showIfUnknown: true);
        expect(cubit.state.messages.map((item) => item.id), [
          'unknown',
          'visible',
        ]);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'own message status updates presentation and buffer, confirms pending sends, and ignores old rows',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final pendingMessages = _FakePendingMessagesLocalDataSource();
      final cubit = _createChatCubit(repository, pendingMessages);
      MessageEntity ownMessage(
        String id,
        int timestamp, {
        bool isPending = false,
        bool isSeen = false,
      }) => MessageEntity(
        id: id,
        content: id,
        type: MessageType.text,
        senderId: 'me',
        createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
        submittedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
        deliveredAt: null,
        isSeen: isSeen,
        isPending: isPending,
      );

      Map<String, dynamic> statusRow(int timestamp, {bool isSeen = false}) => {
        'content': 'server status',
        'type': 'text',
        'createdAt': timestamp,
        'submittedAt': timestamp,
        'deliveredAt': timestamp + 1,
        'isSeen': isSeen,
      };

      final pending = ownMessage('pending', 1000, isPending: true);
      final buffered = ownMessage('buffered', 1500);
      cubit.emit(cubit.state.copyWith(messages: [pending]));
      cubit.chatHandler.paginationBuffer['me/buffered'] = buffered;
      final timer = Timer(const Duration(days: 1), () {});
      final token = CancelToken();
      cubit.chatHandler
        ..sendFailureTimers['me/pending'] = timer
        ..sendCancelTokens['me/pending'] = token;

      try {
        cubit.chatHandler.handleOwnMessageStatusSnapshot({
          'pending': statusRow(1200, isSeen: true),
          'buffered': statusRow(1600),
          'old-unretained': statusRow(900),
          'new-own': statusRow(2000),
          'malformed': 'not a message map',
        });

        final visibleById = {
          for (final message in cubit.state.messages) message.id: message,
        };
        expect(visibleById['pending']?.isPending, isFalse);
        expect(visibleById['pending']?.isSeen, isTrue);
        expect(visibleById['pending']?.deliveredAt, isNotNull);
        expect(visibleById['new-own']?.isPending, isFalse);
        expect(visibleById.containsKey('old-unretained'), isFalse);
        expect(visibleById.containsKey('malformed'), isFalse);
        expect(
          cubit.chatHandler.paginationBuffer['me/buffered']?.isPending,
          isFalse,
        );
        expect(
          cubit.chatHandler.paginationBuffer['me/buffered']?.deliveredAt,
          isNotNull,
        );
        expect(timer.isActive, isFalse);
        expect(token.isCancelled, isTrue);
        expect(cubit.chatHandler.sendFailureTimers, isEmpty);
        expect(cubit.chatHandler.sendCancelTokens, isEmpty);
        expect(pendingMessages.deletedMessageIds, [
          'pending',
          'buffered',
          'old-unretained',
          'new-own',
        ]);

        final unchangedMessages = cubit.state.messages;
        cubit.chatHandler.handleOwnMessageStatusSnapshot({
          'pending': {
            ...statusRow(1200, isSeen: true),
            'deliveredAt':
                visibleById['pending']!.deliveredAt!.millisecondsSinceEpoch,
          },
        });
        expect(cubit.state.messages, same(unchangedMessages));
      } finally {
        timer.cancel();
        token.cancel();
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'incoming stream gaps are filled in order before catch-up completes',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      const initialCursor = ChatPaginationCursor(
        timestamp: 1100,
        key: 'old-incoming',
      );
      const middleCursor = ChatPaginationCursor(
        timestamp: 1200,
        key: 'middle-incoming',
      );
      repository.messagePagesByRequest['me/them/deliveredAt'] = [
        ChatPage(
          items: [
            ChatPageItem(
              id: 'old-incoming',
              data: {
                'content': 'old',
                'type': 'text',
                'createdAt': 1100,
                'submittedAt': 1100,
                'deliveredAt': 1100,
                'isSeen': false,
              },
            ),
          ],
          nextCursor: initialCursor,
          hasMore: true,
        ),
      ];
      repository.newerMessagePages.addAll([
        ChatPage(
          items: [
            ChatPageItem(
              id: 'middle-incoming',
              data: {
                'content': 'middle',
                'type': 'text',
                'createdAt': 1200,
                'submittedAt': 1200,
                'deliveredAt': 1200,
                'isSeen': false,
              },
            ),
          ],
          nextCursor: middleCursor,
          hasMore: true,
        ),
        const ChatPage(items: [], nextCursor: null, hasMore: false),
      ]);

      try {
        await cubit.start();
        repository.incomingStream.add(
          const Right({
            'latest-incoming': {
              'content': 'latest',
              'type': 'text',
              'createdAt': 1400,
              'submittedAt': 1400,
              'deliveredAt': 1400,
              'isSeen': false,
            },
          }),
        );
        await _waitUntil(
          () =>
              repository.newerMessageCursors.length == 2 &&
              !cubit.chatHandler.isCatchingUpIncoming,
        );

        expect(
          repository.newerMessageCursors
              .map((cursor) => (cursor.timestamp, cursor.key))
              .toList(),
          [
            (initialCursor.timestamp, initialCursor.key),
            (middleCursor.timestamp, middleCursor.key),
          ],
        );
        expect(cubit.state.messages.map((message) => message.id), [
          'old-incoming',
          'middle-incoming',
          'latest-incoming',
        ]);
        expect(
          cubit.state.messages.map((message) => message.id).toSet(),
          hasLength(3),
        );
        expect(cubit.chatHandler.incomingCatchUpTarget, isNull);
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'pagination keeps hidden messages out of state and fetches only each sender remainder',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      const ownRequestKey = 'them/me/createdAt';
      const incomingRequestKey = 'me/them/deliveredAt';

      ChatPage pageFor(
        List<ChatPageItem> items, {
        required ChatPaginationCursor cursor,
        required bool hasMore,
      }) => ChatPage(items: items, nextCursor: cursor, hasMore: hasMore);

      final ownInitialItems = List.generate(50, (index) {
        final timestamp = 1000 + index;
        return ChatPageItem(
          id: 'own-$index',
          data: {
            'content': 'own-$index',
            'type': 'text',
            'createdAt': timestamp,
            'submittedAt': timestamp,
            'isSeen': false,
          },
        );
      });
      final incomingInitialItems = List.generate(50, (index) {
        final timestamp = 1030 + index;
        return ChatPageItem(
          id: 'incoming-$index',
          data: {
            'content': 'incoming-$index',
            'type': 'text',
            'createdAt': timestamp,
            'submittedAt': timestamp,
            'deliveredAt': timestamp,
            'isSeen': false,
          },
        );
      });
      final ownOlderItems = List.generate(10, (index) {
        final timestamp = 990 + index;
        return ChatPageItem(
          id: 'own-older-$index',
          data: {
            'content': 'own-older-$index',
            'type': 'text',
            'createdAt': timestamp,
            'submittedAt': timestamp,
            'isSeen': false,
          },
        );
      });
      final incomingOlderItems = List.generate(40, (index) {
        final timestamp = 990 + index;
        return ChatPageItem(
          id: 'incoming-older-$index',
          data: {
            'content': 'incoming-older-$index',
            'type': 'text',
            'createdAt': timestamp,
            'submittedAt': timestamp,
            'deliveredAt': timestamp,
            'isSeen': false,
          },
        );
      });

      repository.messagePagesByRequest[ownRequestKey] = [
        pageFor(
          ownInitialItems,
          cursor: const ChatPaginationCursor(timestamp: 1000, key: 'own-0'),
          hasMore: true,
        ),
        pageFor(
          ownOlderItems,
          cursor: const ChatPaginationCursor(
            timestamp: 990,
            key: 'own-older-0',
          ),
          hasMore: false,
        ),
      ];
      repository.messagePagesByRequest[incomingRequestKey] = [
        pageFor(
          incomingInitialItems,
          cursor: const ChatPaginationCursor(
            timestamp: 1030,
            key: 'incoming-0',
          ),
          hasMore: true,
        ),
        pageFor(
          incomingOlderItems,
          cursor: const ChatPaginationCursor(
            timestamp: 990,
            key: 'incoming-older-0',
          ),
          hasMore: false,
        ),
      ];

      try {
        await cubit.start();

        expect(cubit.state.messages, hasLength(50));
        expect(
          cubit.state.messages.where((message) => message.senderId == 'me'),
          hasLength(10),
        );
        expect(
          cubit.state.messages.where((message) => message.senderId == 'them'),
          hasLength(40),
        );
        expect(
          cubit.state.messages.any(
            (message) => message.id == 'own-0' || message.id == 'incoming-0',
          ),
          isFalse,
        );
        expect(cubit.chatHandler.paginationBuffer.values, hasLength(50));
        expect(
          cubit.chatHandler.paginationBuffer.values.where(
            (message) => message.senderId == 'me',
          ),
          hasLength(40),
        );
        expect(
          cubit.chatHandler.paginationBuffer.values.where(
            (message) => message.senderId == 'them',
          ),
          hasLength(10),
        );

        repository.emitOwnStatusSnapshot({
          'own-30': {
            'content': 'own-30',
            'type': 'text',
            'createdAt': 1030,
            'submittedAt': 1030,
            'deliveredAt': 1040,
            'isSeen': true,
          },
        });
        await _waitUntil(
          () => cubit.chatHandler.paginationBuffer['me/own-30']?.isSeen == true,
        );

        expect(cubit.state.messages, hasLength(50));
        expect(
          cubit.state.messages.any((message) => message.id == 'own-30'),
          isFalse,
        );
        expect(
          cubit.chatHandler.paginationBuffer['me/own-30']?.deliveredAt,
          DateTime.fromMillisecondsSinceEpoch(1040),
        );

        await cubit.loadOlderMessages();

        final olderRequests = repository.messagePageRequests
            .where((request) => request.cursor != null)
            .toList();
        expect(olderRequests, hasLength(2));
        expect(
          olderRequests
              .singleWhere((request) => request.senderId == 'me')
              .pageSize,
          10,
        );
        expect(
          olderRequests
              .singleWhere((request) => request.senderId == 'them')
              .pageSize,
          40,
        );
        expect(cubit.state.messages, hasLength(100));
        expect(cubit.chatHandler.paginationBuffer.values, hasLength(50));
        expect(
          cubit.state.messages
              .map((message) => '${message.senderId}/${message.id}')
              .toSet(),
          hasLength(100),
        );

        final requestCountBeforeCachedPage =
            repository.messagePageRequests.length;
        await cubit.loadOlderMessages();

        expect(cubit.state.messages, hasLength(150));
        expect(cubit.chatHandler.paginationBuffer, isEmpty);
        expect(
          repository.messagePageRequests,
          hasLength(requestCountBeforeCachedPage),
        );
        expect(
          cubit.state.messages
              .map((message) => '${message.senderId}/${message.id}')
              .toSet(),
          hasLength(150),
        );
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'pagination preserves visibility and page-size invariants across sender splits',
    () async {
      final previousUser = AppConstants.user;

      try {
        for (final visibleOwnCount in [0, 1, 7, 25, 49, 50]) {
          AppConstants.user = _testUser('me');
          final repository = _FakeConversationRepository();
          final cubit = _createChatCubit(
            repository,
            _FakePendingMessagesLocalDataSource(),
          );

          ChatPage pageFor(List<ChatPageItem> items, {required bool hasMore}) {
            final first = items.isEmpty ? null : items.first;
            final timestamp = first?.data['createdAt'] as int?;
            return ChatPage(
              items: items,
              nextCursor: first == null || timestamp == null
                  ? null
                  : ChatPaginationCursor(timestamp: timestamp, key: first.id),
              hasMore: hasMore,
            );
          }

          List<ChatPageItem> makeItems({
            required String prefix,
            required int count,
            required int firstTimestamp,
            required bool incoming,
          }) => List.generate(count, (index) {
            final timestamp = firstTimestamp + index;
            return ChatPageItem(
              id: '$prefix-$index',
              data: {
                'content': '$prefix-$index',
                'type': 'text',
                'createdAt': timestamp,
                'submittedAt': timestamp,
                if (incoming) 'deliveredAt': timestamp,
                'isSeen': false,
              },
            );
          });

          final oldestHalf = <String>[
            ...List.filled(50 - visibleOwnCount, 'own'),
            ...List.filled(visibleOwnCount, 'incoming'),
          ];
          final newestHalf = <String>[
            ...List.filled(visibleOwnCount, 'own'),
            ...List.filled(50 - visibleOwnCount, 'incoming'),
          ];
          final initialOwn = <ChatPageItem>[];
          final initialIncoming = <ChatPageItem>[];
          final olderOwn = <ChatPageItem>[];
          final olderIncoming = <ChatPageItem>[];
          var timestamp = 1000;
          var ownIndex = 0;
          var incomingIndex = 0;

          for (final sender in [...oldestHalf, ...newestHalf]) {
            final index = sender == 'own' ? ownIndex++ : incomingIndex++;
            final item = ChatPageItem(
              id: '$sender-$index',
              data: {
                'content': '$sender-$index-at-$timestamp',
                'type': 'text',
                'createdAt': timestamp,
                'submittedAt': timestamp,
                if (sender == 'incoming') 'deliveredAt': timestamp,
                'isSeen': false,
              },
            );
            if (sender == 'own') {
              initialOwn.add(item);
            } else {
              initialIncoming.add(item);
            }
            timestamp++;
          }

          olderOwn.addAll(
            makeItems(
              prefix: 'older-own',
              count: visibleOwnCount,
              firstTimestamp: 0,
              incoming: false,
            ),
          );
          olderIncoming.addAll(
            makeItems(
              prefix: 'older-incoming',
              count: 50 - visibleOwnCount,
              firstTimestamp: 0,
              incoming: true,
            ),
          );

          repository.messagePagesByRequest['them/me/createdAt'] = [
            pageFor(initialOwn, hasMore: true),
            pageFor(olderOwn, hasMore: false),
          ];
          repository.messagePagesByRequest['me/them/deliveredAt'] = [
            pageFor(initialIncoming, hasMore: true),
            pageFor(olderIncoming, hasMore: false),
          ];

          try {
            await cubit.start();

            expect(cubit.state.messages, hasLength(50));
            expect(
              cubit.state.messages.where((message) => message.senderId == 'me'),
              hasLength(visibleOwnCount),
            );
            expect(
              cubit.chatHandler.paginationBuffer,
              hasLength(50),
              reason: 'sender split: $visibleOwnCount own messages visible',
            );
            expect(
              cubit.chatHandler.paginationBuffer.values.where(
                (message) => message.senderId == 'me',
              ),
              hasLength(50 - visibleOwnCount),
            );
            expect(
              cubit.chatHandler.paginationBuffer.values.where(
                (message) => message.senderId == 'them',
              ),
              hasLength(visibleOwnCount),
            );

            await cubit.loadOlderMessages();

            final pageRequests = repository.messagePageRequests
                .where((request) => request.cursor != null)
                .toList();
            expect(
              pageRequests
                  .where((request) => request.senderId == 'me')
                  .map((request) => request.pageSize),
              visibleOwnCount == 0 ? isEmpty : [visibleOwnCount],
            );
            expect(
              pageRequests
                  .where((request) => request.senderId == 'them')
                  .map((request) => request.pageSize),
              visibleOwnCount == 50 ? isEmpty : [50 - visibleOwnCount],
            );
            expect(cubit.state.messages, hasLength(100));

            final presentationKeys = cubit.state.messages
                .map((message) => '${message.senderId}/${message.id}')
                .toSet();
            final bufferedKeys = cubit.chatHandler.paginationBuffer.values
                .map((message) => '${message.senderId}/${message.id}')
                .toSet();
            expect(presentationKeys.intersection(bufferedKeys), isEmpty);
            expect(presentationKeys, hasLength(100));
            expect(
              cubit.state.messages
                  .map(
                    (message) =>
                        MessageTimelineOrder.timestampFor(message, 'me'),
                  )
                  .toList(),
              orderedEquals(
                cubit.state.messages
                    .map(
                      (message) =>
                          MessageTimelineOrder.timestampFor(message, 'me'),
                    )
                    .toList()
                  ..sort(),
              ),
            );
          } finally {
            await cubit.close();
            await repository.dispose();
          }
        }
      } finally {
        AppConstants.user = previousUser;
      }
    },
  );

  test(
    'walks all 400 messages in order without exposing the next pagination buffer',
    () async {
      final previousUser = AppConstants.user;
      AppConstants.user = _testUser('me');
      final repository = _FakeConversationRepository();
      final cubit = _createChatCubit(
        repository,
        _FakePendingMessagesLocalDataSource(),
      );
      const ownRequestKey = 'them/me/createdAt';
      const incomingRequestKey = 'me/them/deliveredAt';

      List<ChatPageItem> makeItems({
        required String prefix,
        required int firstIndex,
        required int count,
        required bool incoming,
      }) => List.generate(count, (offset) {
        final index = firstIndex + offset;
        final timestamp = 1800000000000 + (index * 2) + (incoming ? 1 : 0);
        return ChatPageItem(
          id: '$prefix-$index',
          data: {
            'content': '$prefix-$index',
            'type': 'text',
            'createdAt': timestamp,
            'submittedAt': timestamp,
            if (incoming) 'deliveredAt': timestamp,
            'isSeen': false,
          },
        );
      });

      ChatPage pageFor({
        required String prefix,
        required int firstIndex,
        required int count,
        required bool incoming,
        required bool hasMore,
      }) {
        final items = makeItems(
          prefix: prefix,
          firstIndex: firstIndex,
          count: count,
          incoming: incoming,
        );
        final firstTimestamp =
            1800000000000 + (firstIndex * 2) + (incoming ? 1 : 0);
        return ChatPage(
          items: items,
          nextCursor: ChatPaginationCursor(
            timestamp: firstTimestamp,
            key: items.first.id,
          ),
          hasMore: hasMore,
        );
      }

      repository.messagePagesByRequest[ownRequestKey] = [
        pageFor(
          prefix: 'own',
          firstIndex: 150,
          count: 50,
          incoming: false,
          hasMore: true,
        ),
        for (var firstIndex = 125; firstIndex >= 0; firstIndex -= 25)
          pageFor(
            prefix: 'own',
            firstIndex: firstIndex,
            count: 25,
            incoming: false,
            hasMore: firstIndex > 0,
          ),
      ];
      repository.messagePagesByRequest[incomingRequestKey] = [
        pageFor(
          prefix: 'incoming',
          firstIndex: 150,
          count: 50,
          incoming: true,
          hasMore: true,
        ),
        for (var firstIndex = 125; firstIndex >= 0; firstIndex -= 25)
          pageFor(
            prefix: 'incoming',
            firstIndex: firstIndex,
            count: 25,
            incoming: true,
            hasMore: firstIndex > 0,
          ),
      ];

      try {
        await cubit.start();
        cubit.updateViewingLatest(false);
        expect(cubit.state.messages, hasLength(50));
        expect(cubit.chatHandler.paginationBuffer.values, hasLength(50));

        final paginationStopwatch = Stopwatch()..start();
        for (var page = 1; page <= 7; page++) {
          final previousLength = cubit.state.messages.length;
          await cubit.loadOlderMessages();

          expect(cubit.state.messages, hasLength(previousLength + 50));
          expect(cubit.state.isLoadingOlder, isFalse);
          expect(
            cubit.chatHandler.paginationBuffer.values.any(
              (message) => cubit.state.messages.any(
                (visible) =>
                    visible.senderId == message.senderId &&
                    visible.id == message.id,
              ),
            ),
            isFalse,
          );
          expect(cubit.chatHandler.paginationBuffer.length, page == 7 ? 0 : 50);
        }
        paginationStopwatch.stop();

        expect(cubit.state.messages, hasLength(400));
        expect(
          paginationStopwatch.elapsed,
          lessThan(const Duration(seconds: 5)),
        );
        expect(
          cubit.state.messages
              .map((message) => '${message.senderId}/${message.id}')
              .toSet(),
          hasLength(400),
        );
        expect(
          cubit.state.messages
              .map(
                (message) => MessageTimelineOrder.timestampFor(message, 'me'),
              )
              .toList(),
          orderedEquals(
            cubit.state.messages
                .map(
                  (message) => MessageTimelineOrder.timestampFor(message, 'me'),
                )
                .toList()
              ..sort(),
          ),
        );
        final olderRequests = repository.messagePageRequests
            .where((request) => request.cursor != null)
            .toList();
        expect(olderRequests, hasLength(12));
        expect(
          olderRequests.every((request) => request.pageSize == 25),
          isTrue,
        );
      } finally {
        await cubit.close();
        await repository.dispose();
        AppConstants.user = previousUser;
      }
    },
  );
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

ChatCubit _createChatCubit(
  _FakeConversationRepository repository,
  _FakePendingMessagesLocalDataSource pendingMessages,
) => ChatCubit(
  conversationId: 'conversation',
  otherUserId: 'them',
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
  pendingMessagesLocalDataSource: pendingMessages,
);

class _FakeConversationsRemoteDataSource
    implements ConversationsRemoteDataSourceAbstraction {
  Map<String, dynamic>? lastPatchData;
  Map<String, dynamic> pageData = const {};
  String? lastOrderBy;

  Response<T> _response<T>(T data) => Response<T>(
    requestOptions: RequestOptions(path: '/test'),
    data: data,
  );

  @override
  Future<Either<Failure, Response<dynamic>>> patchChatData({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    lastPatchData = data;
    return Right(_response<dynamic>(<String, dynamic>{}));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    required int pageSize,
    required CancelToken cancelToken,
  }) async {
    lastOrderBy = orderBy;
    return Right(_response<dynamic>(pageData));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConversationRepository
    implements ConversationsRepositoryAbstraction {
  int sendCount = 0;
  Object? sendError;
  int receiptAttemptCount = 0;
  int receiptFailuresRemaining = 0;
  int clearUnreadCount = 0;
  DateTime? lastDeliveredAt;
  final List<String> receiptMessageIds = [];
  MessageEntity? incomingPageMessage;
  Object? getMessagesPageError;
  final List<ChatPage> newerMessagePages = [];
  final List<ChatPaginationCursor> newerMessageCursors = [];
  final Map<String, List<ChatPage>> messagePagesByRequest = {};
  final List<_MessagePageRequest> messagePageRequests = [];
  final StreamController<Either<Failure, Map<String, dynamic>>> incomingStream =
      StreamController.broadcast();
  final StreamController<Either<Failure, Map<String, dynamic>>>
  ownMessageStatusStream = StreamController.broadcast();

  Future<void> dispose() async {
    await incomingStream.close();
    await ownMessageStatusStream.close();
  }

  void emitOwnStatusSnapshot(Map<String, dynamic> snapshot) {
    ownMessageStatusStream.add(Right(snapshot));
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) async {
    sendCount++;
    if (sendError != null) throw sendError!;
    if (sendCount == 1) return const Left(UnknownFailure());
    return Right(message.copyWith(isPending: false, isFailed: false));
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) async {
    if (viewerId == 'them' && senderId == 'me') {
      return Right(
        Stream<Either<Failure, Map<String, dynamic>>>.multi((controller) {
          controller.add(const Right(<String, dynamic>{}));
          final subscription = ownMessageStatusStream.stream.listen(
            controller.add,
            onError: controller.addError,
            onDone: controller.close,
          );
          controller.onCancel = subscription.cancel;
        }),
      );
    }

    if (viewerId != 'me' || senderId != 'them') {
      return Right(Stream.value(const Right(<String, dynamic>{})));
    }

    return Right(
      Stream<Either<Failure, Map<String, dynamic>>>.multi((controller) {
        // Firebase emits the current value immediately after a listener connects.
        controller.add(const Right(<String, dynamic>{}));
        final subscription = incomingStream.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        controller.onCancel = subscription.cancel;
      }),
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) async => Right(Stream.empty());

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(Stream.empty());

  @override
  Future<Either<Failure, ChatPage>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    int pageSize = 50,
    required CancelToken cancelToken,
  }) async {
    final error = getMessagesPageError;
    if (error != null) throw error;
    messagePageRequests.add(
      _MessagePageRequest(
        messageOwnerId: messageOwnerId,
        senderId: senderId,
        orderBy: orderBy,
        cursor: cursor,
        pageSize: pageSize,
      ),
    );
    final requestKey = '$messageOwnerId/$senderId/$orderBy';
    final queuedPages = messagePagesByRequest[requestKey];
    if (queuedPages != null) {
      if (queuedPages.isEmpty) {
        return const Right(
          ChatPage(items: [], nextCursor: null, hasMore: false),
        );
      }
      return Right(queuedPages.removeAt(0));
    }

    final message = incomingPageMessage;
    if (senderId != 'them' || message == null) {
      return const Right(ChatPage(items: [], nextCursor: null, hasMore: false));
    }
    return Right(
      ChatPage(
        items: [
          ChatPageItem(
            id: message.id,
            data: {
              'id': message.id,
              'senderId': message.senderId,
              'content': message.content,
              'type': message.type.name,
              'createdAt': message.createdAt.millisecondsSinceEpoch,
              'submittedAt': message.submittedAt.millisecondsSinceEpoch,
              'isSeen': message.isSeen,
            },
          ),
        ],
        nextCursor: null,
        hasMore: false,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatPage>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) async => _getNewerMessagesPage(cursor);

  Either<Failure, ChatPage> _getNewerMessagesPage(ChatPaginationCursor cursor) {
    newerMessageCursors.add(cursor);
    if (newerMessagePages.isEmpty) {
      return const Right(ChatPage(items: [], nextCursor: null, hasMore: false));
    }
    return Right(newerMessagePages.removeAt(0));
  }

  @override
  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required CancelToken cancelToken,
  }) async => const Right(true);

  @override
  Future<Either<Failure, bool>> clearConversationUnreadCount({
    required String viewerId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    clearUnreadCount++;
    return const Right(true);
  }

  @override
  Future<Either<Failure, bool>> updateMessageReceipt({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  }) async {
    receiptAttemptCount++;
    receiptMessageIds.add(messageId);
    if (receiptFailuresRemaining > 0) {
      receiptFailuresRemaining--;
      return const Left(UnknownFailure(message: 'temporary receipt failure'));
    }
    if (markDeliveredAt) lastDeliveredAt = deliveredAt;
    return const Right(true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MessagePageRequest {
  final String messageOwnerId;
  final String senderId;
  final String orderBy;
  final ChatPaginationCursor? cursor;
  final int pageSize;

  const _MessagePageRequest({
    required this.messageOwnerId,
    required this.senderId,
    required this.orderBy,
    required this.cursor,
    required this.pageSize,
  });
}

class _FakePendingMessagesLocalDataSource
    implements PendingMessagesLocalDataSource {
  final List<MessageEntity> savedMessages = [];
  final List<PendingLocalMessage> pendingRows = [];
  List<String> deletedMessageIds = [];
  Object? saveError;

  @override
  Future<void> save({
    required String accountId,
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
  }) async {
    final error = saveError;
    if (error != null) throw error;
    savedMessages.add(message);
  }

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
  }) async => pendingRows;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
