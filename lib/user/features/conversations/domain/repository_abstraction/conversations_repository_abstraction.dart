import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';
import '../entities/conversation_summary_entity.dart';
import '../entities/conversation_search_result_entity.dart';
import '../entities/message_entity.dart';
import '../entities/page_cursor.dart';

abstract class ConversationsRepositoryAbstraction {
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenConversations({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({required String userId, required CancelToken cancelToken});

  Future<Either<Failure, ConversationSummaryEntity>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, List<ConversationSearchResultEntity>>>
  searchConversationsByName({
    required String userId,
    required String searchText,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, ChatPage>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, ChatPage>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    int pageSize = 50,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, ChatPage>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, bool>> updatePresence({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, DateTime>> synchronizeConversationClock({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, bool>> updateMessageReceipt({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, bool>> clearConversationUnreadCount({
    required String viewerId,
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  });
}
