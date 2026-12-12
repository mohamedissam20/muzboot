import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('offline to online transition reconnects both chat streams', () async {
    final previousUser = AppConstants.user;
    AppConstants.user = _user('current-user');
    final repository = _ConnectivityRepository();
    MockStreamHandlerEventSink? events;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, sink) => events = sink),
        );
    final cubit = _createCubit(repository);

    try {
      cubit.emit(cubit.state.copyWith(messages: [_message()]));
      await _waitUntil(() => events != null);

      events!.success(['none']);
      await _waitUntil(() => cubit.chatHandler.isNetworkAvailable == false);
      expect(repository.listenMessageCalls, 0);

      events!.success(['wifi']);
      await _waitUntil(() => repository.listenMessageCalls == 2);

      expect(cubit.chatHandler.isNetworkAvailable, isTrue);
      expect(cubit.state.connectionStatus, ChatConnectionStatus.connecting);
    } finally {
      await cubit.close();
      AppConstants.user = previousUser;
    }
  });
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Condition was not reached in time.');
}

UserEntity _user(String id) => UserEntity(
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

MessageEntity _message() => MessageEntity(
  id: 'cached',
  deliveredAt: null,
  content: 'cached message',
  type: MessageType.text,
  createdAt: DateTime.fromMillisecondsSinceEpoch(1),
  postedAt: DateTime.fromMillisecondsSinceEpoch(1),
  senderId: 'current-user',
  isSeen: false,
);

ChatCubit _createCubit(_ConnectivityRepository repository) => ChatCubit(
  conversationId: 'conversation',
  otherUserId: 'other-user',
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
  pendingMessagesLocalDataSource: _PendingMessages(),
  conversationClock: ConversationClock(
    synchronizeConversationClockUseCase: SynchronizeConversationClockUseCase(
      repository: repository,
    ),
  ),
);

class _ConnectivityRepository implements ConversationsRepositoryAbstraction {
  int listenMessageCalls = 0;

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) async {
    listenMessageCalls++;
    return Right(Stream<Either<Failure, Map<String, dynamic>>>.empty());
  }

  @override
  Future<Either<Failure, DateTime>> synchronizeConversationClock({
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(DateTime.now().toUtc());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PendingMessages implements PendingMessagesLocalDataSource {
  @override
  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
