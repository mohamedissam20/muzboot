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

  Future<Either<Failure, Response<dynamic>>> searchUsersByName({
    required String searchText,
    required String fieldPath,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getConversationSummariesForUser({
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getMessage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String messageId,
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

  Future<Either<Failure, Response<dynamic>>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> patchChatData({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> putChatData({
    required String path,
    required Object data,
    required CancelToken cancelToken,
  });
}
