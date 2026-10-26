import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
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

        cubit.retryMessage(cubit.state.messages.single);
        cubit.retryMessage(cubit.state.messages.single);
        await _waitUntil(() => repository.sendCount == 2);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await _waitUntil(
          () => cubit.state.messages.any(
            (message) => !message.isFailed && !message.isPending,
          ),
        );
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
  int clearUnreadCount = 0;
  DateTime? lastDeliveredAt;
  MessageEntity? incomingPageMessage;
  final StreamController<Either<Failure, Map<String, dynamic>>> incomingStream =
      StreamController.broadcast();

  Future<void> dispose() => incomingStream.close();

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) async {
    sendCount++;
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
  }) async => Right(
    viewerId == 'me' && senderId == 'them'
        ? incomingStream.stream
        : Stream.empty(),
  );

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
  }) async =>
      const Right(ChatPage(items: [], nextCursor: null, hasMore: false));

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
    if (markDeliveredAt) lastDeliveredAt = deliveredAt;
    return const Right(true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePendingMessagesLocalDataSource
    implements PendingMessagesLocalDataSource {
  final List<MessageEntity> savedMessages = [];
  final List<PendingLocalMessage> pendingRows = [];

  @override
  Future<void> save({
    required String accountId,
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
  }) async {
    savedMessages.add(message);
  }

  @override
  Future<void> deleteMany({
    required String accountId,
    required String conversationId,
    required List<String> messageIds,
  }) async {}

  @override
  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  }) async => pendingRows;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
