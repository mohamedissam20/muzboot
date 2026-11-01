import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_parameters.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_timeline_order.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_presence_use_case.dart';

void main() {
  group('Conversation domain values', () {
    test(
      'ChatParameters equality includes every optional participant field',
      () {
        const original = ChatParameters(
          conversationId: 'conversation',
          otherUserId: 'participant',
          otherUserName: 'Alice',
          otherUserImage: 'avatar.png',
        );

        expect(
          original,
          const ChatParameters(
            conversationId: 'conversation',
            otherUserId: 'participant',
            otherUserName: 'Alice',
            otherUserImage: 'avatar.png',
          ),
        );
        expect(
          original,
          isNot(
            const ChatParameters(
              conversationId: 'conversation',
              otherUserId: 'participant',
              otherUserName: 'Alice',
            ),
          ),
        );
      },
    );

    test('search result equality includes summary and participant', () {
      final summary = _summary();
      final participant = _user('participant');
      final result = ConversationSearchResultEntity(
        summary: summary,
        participant: participant,
      );

      expect(
        result,
        ConversationSearchResultEntity(
          summary: summary,
          participant: participant,
        ),
      );
      expect(
        result,
        isNot(
          ConversationSearchResultEntity(
            summary: summary,
            participant: _user('another-participant'),
          ),
        ),
      );
    });

    test(
      'timeline uses sender created time and recipient delivery fallback',
      () {
        final createdAt = DateTime.fromMillisecondsSinceEpoch(100);
        final submittedAt = DateTime.fromMillisecondsSinceEpoch(200);
        final deliveredAt = DateTime.fromMillisecondsSinceEpoch(300);

        expect(
          MessageTimelineOrder.timestampFor(
            _message(
              senderId: 'me',
              createdAt: createdAt,
              submittedAt: submittedAt,
            ),
            'me',
          ),
          100,
        );
        expect(
          MessageTimelineOrder.timestampFor(
            _message(
              senderId: 'other',
              createdAt: createdAt,
              submittedAt: submittedAt,
            ),
            'me',
          ),
          200,
        );
        expect(
          MessageTimelineOrder.timestampFor(
            _message(
              senderId: 'other',
              createdAt: createdAt,
              submittedAt: submittedAt,
              deliveredAt: deliveredAt,
            ),
            'me',
          ),
          300,
        );
      },
    );
  });

  group('Conversation use cases', () {
    test(
      'presence use case forwards the user and cancellation token',
      () async {
        final repository = _Repository();
        final useCase = UpdatePresenceUseCase(repository: repository);
        final token = CancelToken();

        final result = await useCase.call(userId: 'user', cancelToken: token);

        expect(result, const Right<Failure, bool>(true));
        expect(repository.presenceUserId, 'user');
        expect(repository.presenceCancelToken, same(token));
      },
    );

    test(
      'summary use case forwards identifiers and returns repository result',
      () async {
        final repository = _Repository();
        final expected = _summary();
        repository.summaryResult = Right(expected);
        final useCase = GetConversationSummaryUseCase(repository: repository);
        final token = CancelToken();

        final result = await useCase.call(
          userId: 'viewer',
          conversationId: 'conversation',
          cancelToken: token,
        );

        expect(result, Right<Failure, ConversationSummaryEntity>(expected));
        expect(repository.summaryUserId, 'viewer');
        expect(repository.summaryConversationId, 'conversation');
        expect(repository.summaryCancelToken, same(token));
      },
    );
  });
}

ConversationSummaryEntity _summary() => const ConversationSummaryEntity(
  id: 'conversation',
  otherUserId: 'participant',
  lastActivityAt: 100,
  lastMessageContent: 'hello',
  lastMessageSenderId: 'participant',
  lastMessageCreatedAt: 90,
  unreadCount: 0,
);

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

MessageEntity _message({
  required String senderId,
  required DateTime createdAt,
  required DateTime submittedAt,
  DateTime? deliveredAt,
}) => MessageEntity(
  id: 'message',
  deliveredAt: deliveredAt,
  content: 'body',
  type: MessageType.text,
  createdAt: createdAt,
  submittedAt: submittedAt,
  senderId: senderId,
  isSeen: false,
);

class _Repository implements ConversationsRepositoryAbstraction {
  String? presenceUserId;
  CancelToken? presenceCancelToken;
  String? summaryUserId;
  String? summaryConversationId;
  CancelToken? summaryCancelToken;
  Either<Failure, ConversationSummaryEntity> summaryResult = Right(_summary());

  @override
  Future<Either<Failure, bool>> updatePresence({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    presenceUserId = userId;
    presenceCancelToken = cancelToken;
    return const Right(true);
  }

  @override
  Future<Either<Failure, ConversationSummaryEntity>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    summaryUserId = userId;
    summaryConversationId = conversationId;
    summaryCancelToken = cancelToken;
    return summaryResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
