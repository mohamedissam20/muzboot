import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';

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
      // submittedAt بوقت قبول الرسالة على الخادم، لذلك يكشف كل الجديد بعد الانقطاع.
      queryParameters: {
        'orderBy': '"submittedAt"',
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
  Future<Either<Failure, Response<dynamic>>> searchUsersByName({
    required String searchText,
    required String fieldPath,
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url:
          'https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery',
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
      data: {
        'structuredQuery': {
          'from': [
            {'collectionId': ServerEndPoints.usersCollection},
          ],
          'where': {
            'compositeFilter': {
              'op': 'AND',
              'filters': [
                {
                  'fieldFilter': {
                    'field': {'fieldPath': fieldPath},
                    'op': 'GREATER_THAN_OR_EQUAL',
                    'value': {'stringValue': searchText},
                  },
                },
                {
                  'fieldFilter': {
                    'field': {'fieldPath': fieldPath},
                    'op': 'LESS_THAN_OR_EQUAL',
                    'value': {'stringValue': '$searchText\uf8ff'},
                  },
                },
              ],
            },
          },
          'orderBy': [
            {
              'field': {'fieldPath': fieldPath},
              'direction': 'ASCENDING',
            },
          ],
          'limit': 20,
          'select': {
            'fields': [
              {'fieldPath': UserModel.idEndPoint},
              {'fieldPath': UserModel.firstnameEndPoint},
              {'fieldPath': UserModel.lastnameEndPoint},
              {'fieldPath': UserModel.imageEndPoint},
            ],
          },
        },
      },
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getConversationSummariesForUser({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url: '$_baseUrl/chats/conversationsByUser/$userId.json',
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getMessage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url:
          '$_baseUrl/chats/userChats/$messageOwnerId/$conversationId/messages/$senderId/$messageId.json',
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required int pageSize,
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
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    required int pageSize,
    required CancelToken cancelToken,
  }) {
    final queryParameters = <String, dynamic>{
      'orderBy': '"$orderBy"',
      'limitToLast': '${pageSize + (cursor == null ? 1 : 2)}',
    };
    if (orderBy == MessageModel.deliveredAtEndPoint) {
      // Exclude records whose deliveredAt has not been written yet.
      queryParameters['startAt'] = '1';
    }
    if (cursor != null) {
      queryParameters['endAt'] = '${cursor.timestamp},"${cursor.key}"';
    }

    return dioHelper.get(
      url:
          '$_baseUrl/chats/userChats/$messageOwnerId/$conversationId/messages/$senderId.json',
      accessToken: NoAccessToken(),
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  }) {
    return dioHelper.get(
      url:
          '$_baseUrl/chats/userChats/$messageOwnerId/$conversationId/messages/$senderId.json',
      accessToken: NoAccessToken(),
      queryParameters: {
        'orderBy': '"submittedAt"',
        'startAt': '${cursor.timestamp},"${cursor.key}"',
        'limitToFirst': '${pageSize + 2}',
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> patchChatData({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) {
    return dioHelper.patch(
      url: '$_baseUrl/chats.json',
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<dynamic>>> putChatData({
    required String path,
    required Object data,
    required CancelToken cancelToken,
  }) {
    return dioHelper.put(
      url: '$_baseUrl/$path.json',
      data: data,
      accessToken: NoAccessToken(),
      options: Options(
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      ),
      cancelToken: cancelToken,
    );
  }
}
