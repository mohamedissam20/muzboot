import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';

import '../../domain/entities/page_cursor.dart';

class ConversationsRemoteDataSourceImplementation implements ConversationsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  ConversationsRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenConversations({required String userId, required CancelToken cancelToken}) {
    return dioHelper.stream(
      url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversationsByUser/$userId.json',
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: 'text/event-stream'}),
      queryParameters: {'orderBy': '"lastActivityAt"', 'limitToLast': '50'},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenMessages({required String conversationId, required CancelToken cancelToken}) {
    return dioHelper.stream(
      url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversations/$conversationId/messages.json',
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: 'text/event-stream'}),
      queryParameters: {'orderBy': '"createdAt"', 'limitToLast': '50'},
      cancelToken: cancelToken,
    );
  }

  static const int defaultPageSize = 50;

  @override
  Future<Either<Failure, Response<dynamic>>> getOlderConversations({required String userId, required ChatPaginationCursor cursor, int pageSize = defaultPageSize, required CancelToken cancelToken}) {
    return dioHelper.get(url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversationsByUser/$userId.json', accessToken: NoAccessToken(), queryParameters: {'orderBy': '"lastActivityAt"', 'endAt': '${cursor.timestamp},"${cursor.key}"', 'limitToLast': pageSize + 2}, cancelToken: cancelToken);
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getOlderMessages({required String conversationId, required ChatPaginationCursor cursor, int pageSize = defaultPageSize, required CancelToken cancelToken}) {
    return dioHelper.get(url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversations/$conversationId/messages.json', accessToken: NoAccessToken(), queryParameters: {'orderBy': '"createdAt"', 'endAt': '${cursor.timestamp},"${cursor.key}"', 'limitToLast': pageSize + 2}, cancelToken: cancelToken);
  }

  @override
  Future<Either<Failure, Response<dynamic>>> sendMessage({
    required String conversationId,
    required Map<String, dynamic> messageData,
    required CancelToken cancelToken,
  }) {
    final messageId = messageData['id'];
    return dioHelper.put(
      url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversations/$conversationId/messages/$messageId.json',
      data: messageData,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getConversationDetails({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversations/$conversationId.json',
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> updateLastActivity({
    required String userId,
    required String conversationId,
    required int timestamp,
    required CancelToken cancelToken,
  }) {
    return dioHelper.patch(
      url: 'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversationsByUser/$userId/$conversationId.json',
      data: {'lastActivityAt': timestamp},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
