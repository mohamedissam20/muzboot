import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';
import '../../domain/entities/page_cursor.dart';

abstract class ConversationsRemoteDataSourceAbstraction {
  Future<Either<Failure, Response<ResponseBody>>> listenConversations({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<ResponseBody>>> listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<ResponseBody>>> listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<ResponseBody>>> listenPresence({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    required int pageSize,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required String messageId,
    required Map<String, dynamic> messageData,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> markMessageDelivered({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> setTyping({
    required String conversationId,
    required String userId,
    required bool isTyping,
    required CancelToken cancelToken,
  });
}
