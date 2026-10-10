import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';
import '../entities/conversation_entity.dart';
import '../entities/message_entity.dart';
import '../entities/page_cursor.dart';

abstract class ConversationsRepositoryAbstraction {
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> listenConversations({required String userId, required CancelToken cancelToken});

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> listenMessages({required String conversationId, required CancelToken cancelToken});

  Future<Either<Failure, ChatPage>> getOlderConversations({required String userId, required ChatPaginationCursor cursor, required CancelToken cancelToken});

  Future<Either<Failure, ChatPage>> getOlderMessages({required String conversationId, required ChatPaginationCursor cursor, required CancelToken cancelToken});

  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String content,
    required MessageType type,
    required String senderId,
    String? otherUserId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, ConversationEntity>> getConversationDetails({
    required String conversationId,
    required CancelToken cancelToken,
  });
}
