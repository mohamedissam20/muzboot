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
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getOlderMessages({
    required String conversationId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> sendMessage({
    required String conversationId,
    required Map<String, dynamic> messageData,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> getConversationDetails({
    required String conversationId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response<dynamic>>> updateLastActivity({
    required String userId,
    required String conversationId,
    required int timestamp,
    required CancelToken cancelToken,
  });
}