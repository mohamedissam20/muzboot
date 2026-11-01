import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_implementation.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';

void main() {
  late Dio dio;
  late ConversationsRemoteDataSourceImplementation dataSource;
  late List<RequestOptions> requests;

  setUp(() {
    requests = [];
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final dynamic responseData =
              options.responseType == ResponseType.stream
              ? ResponseBody.fromString('', 200)
              : <String, dynamic>{};
          handler.resolve(
            Response<dynamic>(requestOptions: options, data: responseData),
          );
        },
      ),
    );
    dataSource = ConversationsRemoteDataSourceImplementation(
      dioHelper: DioHelper(dio: dio),
    );
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('Realtime streams', () {
    test(
      'conversation and message streams use the indexed latest pages',
      () async {
        final cancelToken = CancelToken();

        final conversations = await dataSource.listenConversations(
          userId: 'viewer',
          cancelToken: cancelToken,
        );
        final messages = await dataSource.listenMessages(
          viewerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          cancelToken: cancelToken,
        );

        expect(conversations.isRight(), isTrue);
        expect(messages.isRight(), isTrue);
        expect(requests, hasLength(2));
        expect(requests[0].uri.path, '/chats/conversationsByUser/viewer.json');
        expect(requests[0].queryParameters, {
          'orderBy': '"lastActivityAt"',
          'limitToLast': '50',
        });
        expect(
          requests[0].headers[HttpHeaders.acceptHeader],
          'text/event-stream',
        );
        expect(requests[0].responseType, ResponseType.stream);
        expect(
          requests[1].uri.path,
          '/chats/userChats/viewer/conversation/messages/sender.json',
        );
        expect(requests[1].queryParameters, {
          'orderBy': '"submittedAt"',
          'limitToLast': '50',
        });
        expect(
          requests[1].headers[HttpHeaders.acceptHeader],
          'text/event-stream',
        );
        expect(requests[1].responseType, ResponseType.stream);
      },
    );

    test('typing and presence streams use their exact records', () async {
      await dataSource.listenTyping(
        conversationId: 'conversation',
        cancelToken: CancelToken(),
      );
      await dataSource.listenPresence(
        userId: 'participant',
        cancelToken: CancelToken(),
      );

      expect(requests.map((request) => request.uri.path), [
        '/chats/conversations/conversation/typing.json',
        '/chats/presence/participant.json',
      ]);
      expect(
        requests.every(
          (request) => request.responseType == ResponseType.stream,
        ),
        isTrue,
      );
      expect(
        requests.every(
          (request) =>
              request.headers[HttpHeaders.acceptHeader] == 'text/event-stream',
        ),
        isTrue,
      );
    });
  });

  group('History queries', () {
    test(
      'single reads target the exact conversation and sender paths',
      () async {
        await dataSource.getConversationSummary(
          userId: 'viewer',
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );
        await dataSource.getConversationSummariesForUser(
          userId: 'viewer',
          cancelToken: CancelToken(),
        );
        await dataSource.getMessage(
          messageOwnerId: 'owner',
          conversationId: 'conversation',
          senderId: 'sender',
          messageId: 'message',
          cancelToken: CancelToken(),
        );

        expect(requests.map((request) => request.uri.path), [
          '/chats/conversationsByUser/viewer/conversation.json',
          '/chats/conversationsByUser/viewer.json',
          '/chats/userChats/owner/conversation/messages/sender/message.json',
        ]);
      },
    );

    test(
      'older conversation and message pages retain inclusive cursors',
      () async {
        const cursor = ChatPaginationCursor(timestamp: 123, key: 'row-key');

        await dataSource.getOlderConversations(
          userId: 'viewer',
          cursor: cursor,
          pageSize: 50,
          cancelToken: CancelToken(),
        );
        await dataSource.getMessagesPage(
          messageOwnerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          orderBy: 'createdAt',
          cursor: cursor,
          pageSize: 50,
          cancelToken: CancelToken(),
        );
        await dataSource.getMessagesPage(
          messageOwnerId: 'recipient',
          conversationId: 'conversation',
          senderId: 'sender',
          orderBy: 'deliveredAt',
          pageSize: 50,
          cancelToken: CancelToken(),
        );

        expect(requests[0].queryParameters, {
          'orderBy': '"lastActivityAt"',
          'endAt': '123,"row-key"',
          'limitToLast': '52',
        });
        expect(requests[1].queryParameters, {
          'orderBy': '"createdAt"',
          'endAt': '123,"row-key"',
          'limitToLast': '52',
        });
        expect(requests[2].queryParameters, {
          'orderBy': '"deliveredAt"',
          'startAt': '1',
          'limitToLast': '51',
        });
      },
    );

    test('newer pages start at the cursor and request one extra row', () async {
      await dataSource.getNewerMessagesPage(
        messageOwnerId: 'viewer',
        conversationId: 'conversation',
        senderId: 'sender',
        cursor: const ChatPaginationCursor(timestamp: 456, key: 'cursor'),
        pageSize: 40,
        cancelToken: CancelToken(),
      );

      expect(requests.single.queryParameters, {
        'orderBy': '"submittedAt"',
        'startAt': '456,"cursor"',
        'limitToFirst': '42',
      });
    });
  });

  group('Writes and name search', () {
    test('writes use PATCH and JSON PUT with no user auth token', () async {
      await dataSource.patchChatData(
        data: {'chats/path/value': 1},
        cancelToken: CancelToken(),
      );
      await dataSource.putChatData(
        path: 'chats/path',
        data: {'value': 2},
        cancelToken: CancelToken(),
      );

      expect(requests[0].method, 'PATCH');
      expect(requests[0].uri.path, '/chats.json');
      expect(requests[0].data, {'chats/path/value': 1});
      expect(requests[0].headers['Authorization'], isNull);
      expect(requests[1].method, 'PUT');
      expect(requests[1].uri.path, '/chats/path.json');
      expect(requests[1].data, {'value': 2});
      expect(requests[1].contentType, 'application/json');
      expect(requests[1].headers['Authorization'], isNull);
    });

    test(
      'name search uses authenticated Firestore prefix-query requests',
      () async {
        final previousAccessToken = AppConstants.accessToken;
        AppConstants.accessToken = 'test-id-token';
        addTearDown(() => AppConstants.accessToken = previousAccessToken);

        await dataSource.searchUsersByName(
          searchText: 'sam',
          fieldPath: 'user_firstname',
          cancelToken: CancelToken(),
        );

        expect(requests.single.method, 'POST');
        expect(requests.single.uri.host, 'firestore.googleapis.com');
        expect(
          requests.single.headers['Authorization'],
          'Bearer test-id-token',
        );
        expect(requests.single.data['structuredQuery']['where'], isNotNull);
        expect(requests.single.data['structuredQuery']['limit'], 20);
      },
    );
  });
}
