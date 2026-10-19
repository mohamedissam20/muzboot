import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';

import '../../domain/entities/page_cursor.dart';

class ConversationsRemoteDataSourceImplementation
    implements ConversationsRemoteDataSourceAbstraction {
  static const String _baseUrl =
      'https://furniture-1a005-default-rtdb.firebaseio.com';
  static const int defaultPageSize = 50;

  final DioHelper dioHelper;

  ConversationsRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.stream(
      url: '$_baseUrl/chats/conversationsByUser/$userId.json',
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.acceptHeader: 'text/event-stream'},
      ),
      queryParameters: {
        'orderBy': '"lastActivityAt"',
        'limitToLast': '$defaultPageSize',
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.stream(
      url:
          '$_baseUrl/chats/userChats/$viewerId/$conversationId/messages/$senderId.json',
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.acceptHeader: 'text/event-stream'},
      ),
      // createdAt lets the receiver discover messages before deliveredAt is set.
      queryParameters: {
        'orderBy': '"createdAt"',
        'limitToLast': '$defaultPageSize',
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.stream(
      url: '$_baseUrl/chats/conversations/$conversationId/typing.json',
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.acceptHeader: 'text/event-stream'},
      ),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenPresence({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.stream(
      url: '$_baseUrl/chats/presence/$userId.json',
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.acceptHeader: 'text/event-stream'},
      ),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url: '$_baseUrl/chats/conversationsByUser/$userId/$conversationId.json',
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    int pageSize = defaultPageSize,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url: '$_baseUrl/chats/conversationsByUser/$userId.json',
      accessToken: NoAccessToken(),
      queryParameters: {
        'orderBy': '"lastActivityAt"',
        'endAt': '${cursor.timestamp},"${cursor.key}"',
        'limitToLast': '${pageSize + 2}',
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getMessagesPage({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    int pageSize = defaultPageSize,
    required CancelToken cancelToken,
  }) {
    final queryParameters = <String, dynamic>{
      'orderBy': '"$orderBy"',
      'limitToLast': '${pageSize + (cursor == null ? 1 : 2)}',
    };
    if (cursor != null) {
      queryParameters['endAt'] = '${cursor.timestamp},"${cursor.key}"';
    }

    return dioHelper.get(
      url:
          '$_baseUrl/chats/userChats/$viewerId/$conversationId/messages/$senderId.json',
      accessToken: NoAccessToken(),
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required Map<String, dynamic> messageData,
    required CancelToken cancelToken,
  }) {
    final messageId = messageData['id'].toString();
    final timestamp = {'.sv': 'timestamp'};
    final lastMessage = {
      'content': messageData['content'],
      'senderId': senderId,
      'createdAt': timestamp,
    };

    // A single root PATCH writes both per-user message copies and both inbox
    // summaries atomically.
    final updates = <String, dynamic>{
      'userChats/$senderId/$conversationId/otherUserId': recipientId,
      'userChats/$recipientId/$conversationId/otherUserId': senderId,
      'userChats/$senderId/$conversationId/messages/$senderId/$messageId':
          messageData,
      'userChats/$recipientId/$conversationId/messages/$senderId/$messageId':
          messageData,
      'conversationsByUser/$senderId/$conversationId/lastActivityAt': timestamp,
      'conversationsByUser/$senderId/$conversationId/otherUserId': recipientId,
      'conversationsByUser/$senderId/$conversationId/lastMessage': lastMessage,
      'conversationsByUser/$recipientId/$conversationId/lastActivityAt':
          timestamp,
      'conversationsByUser/$recipientId/$conversationId/otherUserId': senderId,
      'conversationsByUser/$recipientId/$conversationId/lastMessage':
          lastMessage,
      'conversationsByUser/$recipientId/$conversationId/unreadCount': {
        '.sv': {'increment': 1},
      },
    };

    return dioHelper.patch(
      url: '$_baseUrl/chats.json',
      data: updates,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> markMessageDelivered({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  }) {
    final timestamp = {'.sv': 'timestamp'};
    return dioHelper.patch(
      url: '$_baseUrl/chats.json',
      data: {
        'userChats/$viewerId/$conversationId/messages/$senderId/$messageId/deliveredAt':
            timestamp,
        'userChats/$senderId/$conversationId/messages/$senderId/$messageId/deliveredAt':
            timestamp,
        'conversationsByUser/$viewerId/$conversationId/lastActivityAt':
            timestamp,
      },
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> setTyping({
    required String conversationId,
    required String userId,
    required bool isTyping,
    required CancelToken cancelToken,
  }) {
    return dioHelper.put(
      url: '$_baseUrl/chats/conversations/$conversationId/typing/$userId.json',
      data: isTyping,
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      ),
      cancelToken: cancelToken,
    );
  }
}
