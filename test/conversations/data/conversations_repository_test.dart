import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_implementation.dart';
import 'package:shopping/user/features/conversations/data/models/conversation_summary_model.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/data/repository_implementation/conversations_repository_implementation.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
  });

  group('MessageModel', () {
    test('keeps legacy messages readable when submittedAt is missing', () {
      final createdAt = DateTime(2026, 10, 31, 12);

      final message = MessageModel.fromJson({
        'id': 'legacy',
        'content': 'hello',
        'type': 'text',
        'senderId': 'sender',
        'createdAt': createdAt.millisecondsSinceEpoch,
        'isSeen': false,
      });

      expect(message.submittedAt, createdAt);
      expect(message.deliveredAt, isNull);
    });

    test('round trips every supported message type and receipt state', () {
      final timestamp = DateTime(2026, 10, 31, 12, 30);

      for (final type in MessageType.values) {
        final original = MessageModel(
          id: 'message-${type.name}',
          content: 'payload-${type.name}',
          type: type,
          senderId: 'sender',
          createdAt: timestamp,
          submittedAt: timestamp.add(const Duration(milliseconds: 12)),
          deliveredAt: timestamp.add(const Duration(milliseconds: 20)),
          isSeen: true,
        );

        final decoded = MessageModel.fromJson({
          'id': original.id,
          ...original.toMap(),
        });

        expect(decoded.id, original.id);
        expect(decoded.type, type);
        expect(decoded.content, original.content);
        expect(decoded.senderId, original.senderId);
        expect(decoded.createdAt, original.createdAt);
        expect(decoded.submittedAt, original.submittedAt);
        expect(decoded.deliveredAt, original.deliveredAt);
        expect(decoded.isSeen, isTrue);
      }
    });

    test('uses safe defaults for unknown type and malformed timestamps', () {
      final message = MessageModel.fromJson({
        'id': 'malformed',
        'type': 'unsupported',
        'createdAt': true,
        'submittedAt': 'also-not-a-date',
        'deliveredAt': <String, Object>{'unexpected': true},
      });

      expect(message.type, MessageType.text);
      expect(message.createdAt.millisecondsSinceEpoch, 0);
      expect(message.submittedAt.millisecondsSinceEpoch, 0);
      expect(message.deliveredAt, isNull);
      expect(message.isSeen, isFalse);
    });
  });

  group('ConversationSummaryModel', () {
    test(
      'parses mixed numeric values and tolerates an absent last message',
      () {
        final summary = ConversationSummaryModel.fromJson(
          id: 'conversation',
          json: {
            'otherUserId': 'participant',
            'lastActivityAt': '1234',
            'unreadCount': 3.9,
          },
        );

        expect(summary.id, 'conversation');
        expect(summary.otherUserId, 'participant');
        expect(summary.lastActivityAt, 1234);
        expect(summary.unreadCount, 3);
        expect(summary.lastMessageContent, isNull);
      },
    );
  });

  group('ConversationsRepositoryImplementation', () {
    late _FakeRemoteDataSource remote;
    late ConversationsRepositoryImplementation repository;

    setUp(() {
      remote = _FakeRemoteDataSource();
      repository = ConversationsRepositoryImplementation(
        remoteDataSource: remote,
      );
    });

    test(
      'each realtime listener forwards its request and surfaces failures',
      () async {
        const streamFailure = UnknownFailure(message: 'stream unavailable');
        remote.listenFailure = streamFailure;

        Future<void> expectListenerFailure(
          Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
          resultFuture,
          CancelToken cancelToken,
          String requestName,
        ) async {
          final stream = (await resultFuture).getOrElse(
            () => throw StateError('Expected a stream wrapper'),
          );
          final firstEvent = Completer<Either<Failure, Map<String, dynamic>>>();
          final subscription = stream.listen((event) {
            if (!firstEvent.isCompleted) firstEvent.complete(event);
          });
          final event = await firstEvent.future.timeout(
            const Duration(seconds: 3),
          );
          expect(
            event,
            const Left<Failure, Map<String, dynamic>>(streamFailure),
          );
          cancelToken.cancel('test complete');
          await subscription.cancel();
          expect(remote.listenRequests.last, requestName);
        }

        final conversationsToken = CancelToken();
        await expectListenerFailure(
          repository.listenConversations(
            userId: 'viewer',
            cancelToken: conversationsToken,
          ),
          conversationsToken,
          'conversations:viewer',
        );

        final messagesToken = CancelToken();
        await expectListenerFailure(
          repository.listenMessages(
            viewerId: 'viewer',
            conversationId: 'conversation',
            senderId: 'sender',
            cancelToken: messagesToken,
          ),
          messagesToken,
          'messages:viewer:conversation:sender',
        );

        final typingToken = CancelToken();
        await expectListenerFailure(
          repository.listenTyping(
            conversationId: 'conversation',
            cancelToken: typingToken,
          ),
          typingToken,
          'typing:conversation',
        );

        final presenceToken = CancelToken();
        await expectListenerFailure(
          repository.listenPresence(
            userId: 'viewer',
            cancelToken: presenceToken,
          ),
          presenceToken,
          'presence:viewer',
        );
      },
    );

    test(
      'loads newer pages in chronological order and advances the cursor',
      () async {
        remote.pageData = {
          'later': {'submittedAt': 300},
          'cursor': {'submittedAt': 100},
          'between': {'submittedAt': 200},
        };

        final result = await repository.getNewerMessagesPage(
          messageOwnerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          cursor: const ChatPaginationCursor(timestamp: 100, key: 'cursor'),
          cancelToken: CancelToken(),
        );

        final page = result.getOrElse(() => throw StateError('Expected page'));
        expect(page.items.map((item) => item.id), ['between', 'later']);
        expect(page.nextCursor?.key, 'later');
        expect(page.hasMore, isFalse);
        expect(remote.newerPageRequestCount, 1);
        expect(remote.lastRequestedPageSize, 50);
      },
    );

    test(
      'rejects an entire page when an item has no valid sort timestamp',
      () async {
        remote.pageData = {
          'valid': {'createdAt': 100},
          'invalid': {'content': 'missing createdAt'},
        };

        final result = await repository.getMessagesPage(
          messageOwnerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          orderBy: MessageModel.createdAtEndPoint,
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
      },
    );

    test('rejects malformed non-object rows in Firebase pages', () async {
      remote.pageData = {
        'valid': {MessageModel.createdAtEndPoint: 100},
        'invalid': 'not-an-object',
      };

      final result = await repository.getMessagesPage(
        messageOwnerId: 'viewer',
        conversationId: 'conversation',
        senderId: 'sender',
        orderBy: MessageModel.createdAtEndPoint,
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
    });

    test(
      'page ordering removes its inclusive cursor and exposes the next page',
      () async {
        remote.pageData = {
          'b': {'createdAt': 100},
          'same-time-z': {'createdAt': 200},
          'same-time-a': {'createdAt': 200},
          'c': {'createdAt': 300},
        };

        final result = await repository.getMessagesPage(
          messageOwnerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          orderBy: MessageModel.createdAtEndPoint,
          cursor: const ChatPaginationCursor(
            timestamp: 200,
            key: 'same-time-a',
          ),
          pageSize: 2,
          cancelToken: CancelToken(),
        );
        final page = result.getOrElse(() => throw StateError('Expected page'));

        expect(page.items.map((item) => item.id), ['c', 'same-time-z']);
        expect(page.hasMore, isTrue);
        expect(page.nextCursor?.key, 'same-time-z');
      },
    );

    test(
      'multi-page ordering preserves every row once across tied timestamps',
      () async {
        const pageSize = 19;
        const orderFields = [
          MessageModel.createdAtEndPoint,
          MessageModel.deliveredAtEndPoint,
          MessageModel.submittedAtEndPoint,
        ];

        for (final orderField in orderFields) {
          final allRows = List.generate(
            137,
            (index) => MapEntry('message-${index.toString().padLeft(3, '0')}', {
              MessageModel.createdAtEndPoint: (index * 17) % 23,
              MessageModel.deliveredAtEndPoint: (index * 11) % 19,
              MessageModel.submittedAtEndPoint: (index * 7) % 13,
            }),
          );
          final expected = allRows.toList()
            ..sort((a, b) {
              final timeComparison = (a.value[orderField] as int).compareTo(
                b.value[orderField] as int,
              );
              return timeComparison == 0
                  ? b.key.compareTo(a.key)
                  : -timeComparison;
            });

          final actualIds = <String>[];
          ChatPaginationCursor? cursor;
          do {
            final cursorIndex = cursor == null
                ? 0
                : expected.indexWhere((row) => row.key == cursor!.key);
            remote.pageData = Map.fromEntries(
              expected
                  .skip(cursorIndex)
                  .map((row) => MapEntry(row.key, row.value)),
            );

            final result = await repository.getMessagesPage(
              messageOwnerId: 'viewer',
              conversationId: 'conversation',
              senderId: 'sender',
              orderBy: orderField,
              cursor: cursor,
              pageSize: pageSize,
              cancelToken: CancelToken(),
            );
            final page = result.getOrElse(
              () => throw StateError('Expected page for $orderField'),
            );

            expect(page.items.length, lessThanOrEqualTo(pageSize));
            actualIds.addAll(page.items.map((item) => item.id));
            cursor = page.nextCursor;
            if (!page.hasMore) break;
          } while (true);

          expect(actualIds, expected.map((row) => row.key).toList());
          expect(actualIds.toSet(), hasLength(137));
        }
      },
    );

    test(
      'rejects unsupported message page ordering fields before requesting',
      () async {
        final result = await repository.getMessagesPage(
          messageOwnerId: 'viewer',
          conversationId: 'conversation',
          senderId: 'sender',
          orderBy: 'untrustedField',
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(remote.pageRequestCount, 0);
      },
    );

    test('returns an empty page for an absent Firebase node', () async {
      remote.pageData = null;

      final result = await repository.getMessagesPage(
        messageOwnerId: 'viewer',
        conversationId: 'conversation',
        senderId: 'sender',
        orderBy: MessageModel.createdAtEndPoint,
        cancelToken: CancelToken(),
      );

      final page = result.getOrElse(() => throw StateError('Expected page'));
      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
      expect(page.nextCursor, isNull);
    });

    test(
      'conversation summary rejects malformed data and maps valid data',
      () async {
        remote.conversationSummaryData = {
          'otherUserId': 'other',
          'lastActivityAt': 25,
          'unreadCount': 2,
        };
        final valid = await repository.getConversationSummary(
          userId: 'viewer',
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );
        expect(
          valid
              .getOrElse(() => throw StateError('Expected summary'))
              .otherUserId,
          'other',
        );

        remote.conversationSummaryData = 'malformed';
        final invalid = await repository.getConversationSummary(
          userId: 'viewer',
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );
        expect(invalid.isLeft(), isTrue);
      },
    );

    test(
      'older inbox pages use last activity and keep the requested page size',
      () async {
        remote.olderConversationData = {
          for (var index = 0; index < 51; index++)
            'conversation-${index.toString().padLeft(2, '0')}': {
              'lastActivityAt': index,
              'otherUserId': 'user-$index',
            },
        };

        final result = await repository.getOlderConversations(
          userId: 'viewer',
          cursor: const ChatPaginationCursor(timestamp: 100, key: 'cursor'),
          cancelToken: CancelToken(),
        );
        final page = result.getOrElse(() => throw StateError('Expected page'));

        expect(page.items, hasLength(50));
        expect(page.items.first.id, 'conversation-50');
        expect(page.items.last.id, 'conversation-01');
        expect(page.nextCursor?.key, 'conversation-01');
        expect(page.hasMore, isTrue);
        expect(remote.olderConversationRequestCount, 1);
      },
    );

    test(
      'sends one atomic multi-location update after checking for duplicates',
      () async {
        final message = _message(id: 'message-1', senderId: 'sender');

        final result = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: message,
          cancelToken: CancelToken(),
        );

        expect(result.isRight(), isTrue);
        expect(remote.getMessageCallCount, 1);
        expect(remote.patchCalls, hasLength(1));
        final updates = remote.patchCalls.single;
        expect(
          updates['userChats/recipient/conversation/messages/sender/message-1'],
          containsPair('content', message.content),
        );
        expect(
          updates['userChats/sender/conversation/messages/sender/message-1'],
          isNull,
        );
        expect(
          updates['conversationsByUser/sender/conversation/otherUserId'],
          'recipient',
        );
        expect(
          updates['conversationsByUser/recipient/conversation/otherUserId'],
          'sender',
        );
        expect(
          updates['conversationsByUser/recipient/conversation/unreadCount'],
          {
            '.sv': {'increment': 1},
          },
        );
      },
    );

    test(
      'two accounts can exchange messages with one recipient-owned copy per send',
      () async {
        final firstMessage = _message(id: 'a-to-b', senderId: 'account-a');
        final secondMessage = _message(id: 'b-to-a', senderId: 'account-b');

        final firstSend = await repository.sendMessage(
          conversationId: 'shared-conversation',
          senderId: 'account-a',
          recipientId: 'account-b',
          message: firstMessage,
          cancelToken: CancelToken(),
        );
        final secondSend = await repository.sendMessage(
          conversationId: 'shared-conversation',
          senderId: 'account-b',
          recipientId: 'account-a',
          message: secondMessage,
          cancelToken: CancelToken(),
        );

        expect(firstSend.isRight(), isTrue);
        expect(secondSend.isRight(), isTrue);
        expect(remote.patchCalls, hasLength(2));
        expect(
          remote.patchCalls[0].keys,
          contains(
            'userChats/account-b/shared-conversation/messages/account-a/a-to-b',
          ),
        );
        expect(
          remote.patchCalls[0].keys,
          isNot(
            contains(
              'userChats/account-a/shared-conversation/messages/account-a/a-to-b',
            ),
          ),
        );
        expect(
          remote.patchCalls[1].keys,
          contains(
            'userChats/account-a/shared-conversation/messages/account-b/b-to-a',
          ),
        );
        expect(
          remote.patchCalls[1].keys,
          isNot(
            contains(
              'userChats/account-b/shared-conversation/messages/account-b/b-to-a',
            ),
          ),
        );
        expect(
          remote
              .patchCalls[0]['conversationsByUser/account-a/shared-conversation/otherUserId'],
          'account-b',
        );
        expect(
          remote
              .patchCalls[1]['conversationsByUser/account-b/shared-conversation/otherUserId'],
          'account-a',
        );
      },
    );

    test(
      'treats a matching server message as an idempotent successful retry',
      () async {
        final message = _message(id: 'retry-id', senderId: 'sender');
        remote.existingMessage = {
          'content': message.content,
          'type': message.type.name,
          'senderId': message.senderId,
          'createdAt': message.createdAt.millisecondsSinceEpoch,
          'submittedAt': message.submittedAt.millisecondsSinceEpoch,
          'isSeen': false,
        };

        final result = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: message,
          cancelToken: CancelToken(),
        );

        expect(result.isRight(), isTrue);
        expect(remote.patchCalls, isEmpty);
      },
    );

    test(
      'rejects reused message ids with different content without writing',
      () async {
        final message = _message(id: 'collision', senderId: 'sender');
        remote.existingMessage = {
          'content': 'different content',
          'type': message.type.name,
          'senderId': message.senderId,
          'createdAt': message.createdAt.millisecondsSinceEpoch,
        };

        final result = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: message,
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(remote.patchCalls, isEmpty);
      },
    );

    test(
      'rejects invalid Firebase keys and sender mismatches before network calls',
      () async {
        final invalidKeyResult = await repository.sendMessage(
          conversationId: 'conversation/child',
          senderId: 'sender',
          recipientId: 'recipient',
          message: _message(id: 'message', senderId: 'sender'),
          cancelToken: CancelToken(),
        );
        final senderMismatchResult = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: _message(id: 'message', senderId: 'someone-else'),
          cancelToken: CancelToken(),
        );

        expect(invalidKeyResult.isLeft(), isTrue);
        expect(senderMismatchResult.isLeft(), isTrue);
        expect(remote.getMessageCallCount, 0);
        expect(remote.patchCalls, isEmpty);
      },
    );

    test('marks delivered and seen with the correct recipient paths', () async {
      final deliveredAt = DateTime(2026, 10, 31, 12, 30);

      final result = await repository.updateMessageReceipt(
        viewerId: 'recipient',
        conversationId: 'conversation',
        senderId: 'sender',
        messageId: 'message',
        markDeliveredAt: true,
        deliveredAt: deliveredAt,
        markSeen: true,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(remote.patchCalls.single, {
        'userChats/recipient/conversation/messages/sender/message/deliveredAt':
            deliveredAt.millisecondsSinceEpoch,
        'userChats/recipient/conversation/messages/sender/message/isSeen': true,
        'conversationsByUser/recipient/conversation/unreadCount': 0,
      });
    });

    test(
      'typing, presence, and unread writes target their owner paths',
      () async {
        final typing = await repository.setTyping(
          conversationId: 'conversation',
          userId: 'sender',
          cancelToken: CancelToken(),
        );
        final presence = await repository.updatePresence(
          userId: 'sender',
          cancelToken: CancelToken(),
        );
        final unread = await repository.clearConversationUnreadCount(
          viewerId: 'recipient',
          conversationId: 'conversation',
          cancelToken: CancelToken(),
        );

        expect(typing.isRight(), isTrue);
        expect(presence.isRight(), isTrue);
        expect(unread.isRight(), isTrue);
        expect(remote.putCalls.map((call) => call.$1), [
          'chats/conversations/conversation/typing/sender',
          'chats/presence/sender',
        ]);
        expect(
          (remote.putCalls[0].$2 as Map)['lastTypingAt']['.sv'],
          'timestamp',
        );
        expect((remote.putCalls[1].$2 as Map)['lastSeen']['.sv'], 'timestamp');
        expect(remote.patchCalls.single, {
          'conversationsByUser/recipient/conversation/unreadCount': 0,
        });
      },
    );

    test(
      'send stops on lookup errors and exposes atomic write failures',
      () async {
        remote.getMessageFailure = const UnknownFailure(
          message: 'lookup unavailable',
        );
        final lookupResult = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: _message(id: 'message', senderId: 'sender'),
          cancelToken: CancelToken(),
        );

        expect(
          lookupResult,
          const Left<Failure, MessageEntity>(
            UnknownFailure(message: 'lookup unavailable'),
          ),
        );
        expect(remote.patchCalls, isEmpty);

        remote.getMessageFailure = null;
        remote.patchFailure = const UnknownFailure(message: 'write rejected');
        final writeResult = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: _message(id: 'message', senderId: 'sender'),
          cancelToken: CancelToken(),
        );

        expect(writeResult.isLeft(), isTrue);
        expect(remote.patchCalls, hasLength(1));
        expect(remote.patchCalls.single.keys, hasLength(8));
      },
    );

    test(
      'receipt updates validate delivery time and avoid empty writes',
      () async {
        final missingDeliveryTime = await repository.updateMessageReceipt(
          viewerId: 'recipient',
          conversationId: 'conversation',
          senderId: 'sender',
          messageId: 'message',
          markDeliveredAt: true,
          deliveredAt: null,
          markSeen: false,
          cancelToken: CancelToken(),
        );
        final noChanges = await repository.updateMessageReceipt(
          viewerId: 'recipient',
          conversationId: 'conversation',
          senderId: 'sender',
          messageId: 'message',
          markDeliveredAt: false,
          deliveredAt: null,
          markSeen: false,
          cancelToken: CancelToken(),
        );

        expect(missingDeliveryTime.isLeft(), isTrue);
        expect(noChanges, const Right<Failure, bool>(true));
        expect(remote.patchCalls, isEmpty);
      },
    );

    test(
      'online name search matches Firestore users to RTDB conversation summaries once',
      () async {
        remote.userRowsByField[UserModel.firstnameEndPoint] = [
          _firestoreUser('participant-1', 'Amina', 'Nabil', 'photo-url'),
          _firestoreUser('participant-2', 'Amina', 'Other', null),
        ];
        remote.userRowsByField[UserModel.lastnameEndPoint] = [
          _firestoreUser('participant-1', 'Amina', 'Nabil', 'photo-url'),
        ];
        remote.conversationSummaries = {
          'conversation-1': {
            'otherUserId': 'participant-1',
            'lastActivityAt': 300,
            'lastMessage': {
              'content': 'hello',
              'senderId': 'me',
              'createdAt': 250,
            },
          },
          'conversation-2': {
            'otherUserId': 'unmatched-user',
            'lastActivityAt': 500,
          },
        };

        final result = await repository.searchConversationsByName(
          userId: 'me',
          searchText: 'Ami Nabil',
          cancelToken: CancelToken(),
        );

        final searchResults = result.getOrElse(
          () => throw StateError('Expected search results'),
        );
        expect(searchResults, hasLength(1));
        expect(searchResults.single, isA<ConversationSearchResultEntity>());
        expect(searchResults.single.summary.id, 'conversation-1');
        expect(searchResults.single.participant.id, 'participant-1');
        expect(searchResults.single.participant.firstname, 'Amina');
        expect(searchResults.single.participant.image, 'photo-url');
        expect(remote.summaryRequestCount, 1);
        expect(remote.userSearchCalls, [
          (UserModel.firstnameEndPoint, 'Ami'),
          (UserModel.lastnameEndPoint, 'Nabil'),
        ]);
      },
    );

    test(
      'does not download summaries when the remote name search has no users',
      () async {
        final result = await repository.searchConversationsByName(
          userId: 'me',
          searchText: 'Nobody',
          cancelToken: CancelToken(),
        );

        expect(
          result.getOrElse(() => throw StateError('Expected empty result')),
          isEmpty,
        );
        expect(remote.summaryRequestCount, 0);
      },
    );

    test(
      'online name search converts thrown transport errors to failures',
      () async {
        remote.userSearchError = StateError('search transport crashed');

        final result = await repository.searchConversationsByName(
          userId: 'me',
          searchText: 'Alice',
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(remote.summaryRequestCount, 0);
      },
    );

    test('online name search returns a user lookup failure', () async {
      remote.userSearchResult = const Left(
        UnknownFailure(message: 'user lookup failed'),
      );

      final result = await repository.searchConversationsByName(
        userId: 'me',
        searchText: 'Alice',
        cancelToken: CancelToken(),
      );

      expect(
        result
            .swap()
            .getOrElse(() => throw StateError('Expected failure'))
            .message,
        'user lookup failed',
      );
      expect(remote.summaryRequestCount, 0);
    });

    test('online name search returns a conversation lookup failure', () async {
      remote.userRowsByField[UserModel.firstnameEndPoint] = [
        _firestoreUser('participant', 'Alice', 'Example', null),
      ];
      remote.conversationSummariesResult = const Left(
        UnknownFailure(message: 'conversation lookup failed'),
      );

      final result = await repository.searchConversationsByName(
        userId: 'me',
        searchText: 'Alice',
        cancelToken: CancelToken(),
      );

      expect(
        result
            .swap()
            .getOrElse(() => throw StateError('Expected failure'))
            .message,
        'conversation lookup failed',
      );
      expect(remote.summaryRequestCount, 1);
    });

    test(
      'single-name search combines both indexed fields and sorts summaries',
      () async {
        remote.userRowsByField[UserModel.firstnameEndPoint] = [
          _firestoreUser('first-match', 'Amina', 'Zaki', null),
          _firestoreUser('self', 'Amina', 'Self', null),
          'malformed-row',
          {
            'document': {'fields': 'malformed'},
          },
        ];
        remote.userRowsByField[UserModel.lastnameEndPoint] = [
          _firestoreUser('last-match', 'Nora', 'Amina', null),
          _firestoreUser('first-match', 'Amina', 'Zaki', null),
        ];
        remote.conversationSummaries = {
          'older': {'otherUserId': 'last-match', 'lastActivityAt': 10},
          'newer': {'otherUserId': 'first-match', 'lastActivityAt': 30},
          'unmatched': {'otherUserId': 'self', 'lastActivityAt': 100},
        };

        final result = await repository.searchConversationsByName(
          userId: 'self',
          searchText: 'Amina',
          cancelToken: CancelToken(),
        );
        final matches = result.getOrElse(
          () => throw StateError('Expected matches'),
        );

        expect(matches.map((match) => match.summary.id), ['newer', 'older']);
        expect(remote.userSearchCalls, [
          (UserModel.firstnameEndPoint, 'Amina'),
          (UserModel.lastnameEndPoint, 'Amina'),
        ]);
      },
    );

    test(
      'send treats malformed existing server data as a safe failure',
      () async {
        remote.existingMessage = 'not-a-message-map';

        final result = await repository.sendMessage(
          conversationId: 'conversation',
          senderId: 'sender',
          recipientId: 'recipient',
          message: _message(id: 'malformed-existing', senderId: 'sender'),
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(remote.patchCalls, isEmpty);
      },
    );
  });

  test(
    'RTDB conversation lookup is a plain GET with no otherUserId query/index',
    () async {
      final adapter = _RecordingAdapter();
      final dataSource = ConversationsRemoteDataSourceImplementation(
        dioHelper: DioHelper(dio: Dio()..httpClientAdapter = adapter),
      );

      final result = await dataSource.getConversationSummariesForUser(
        userId: 'current-user',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.request?.method, 'GET');
      expect(
        adapter.request?.path,
        'https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversationsByUser/current-user.json',
      );
      expect(adapter.request?.queryParameters, isEmpty);
    },
  );

  test(
    'Firestore name search uses indexed prefix bounds and a small projection',
    () async {
      final adapter = _RecordingAdapter();
      final dataSource = ConversationsRemoteDataSourceImplementation(
        dioHelper: DioHelper(dio: Dio()..httpClientAdapter = adapter),
      );

      final result = await dataSource.searchUsersByName(
        searchText: 'Ami',
        fieldPath: UserModel.firstnameEndPoint,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.request?.method, 'POST');
      final body = adapter.request?.data as Map<String, dynamic>;
      final structuredQuery = body['structuredQuery'] as Map<String, dynamic>;
      expect(structuredQuery['limit'], 20);
      expect(
        (structuredQuery['orderBy'] as List).single['field']['fieldPath'],
        UserModel.firstnameEndPoint,
      );
      final filters =
          (structuredQuery['where'] as Map)['compositeFilter']['filters']
              as List;
      expect(filters, hasLength(2));
      expect(filters[0]['fieldFilter']['value']['stringValue'], 'Ami');
      expect(filters[1]['fieldFilter']['value']['stringValue'], 'Ami\uf8ff');
      expect((structuredQuery['select'] as Map)['fields'], hasLength(4));
    },
  );
}

MessageEntity _message({required String id, required String senderId}) {
  final createdAt = DateTime(2026, 10, 31, 12);
  return MessageEntity(
    id: id,
    content: 'hello from $senderId',
    type: MessageType.text,
    senderId: senderId,
    createdAt: createdAt,
    submittedAt: createdAt.add(const Duration(milliseconds: 1)),
    deliveredAt: null,
    isSeen: false,
  );
}

Map<String, dynamic> _firestoreUser(
  String id,
  String firstname,
  String lastname,
  String? image,
) => {
  'document': {
    'name': 'projects/test/databases/(default)/documents/USERS/$id',
    'fields': {
      UserModel.idEndPoint: {'stringValue': id},
      UserModel.firstnameEndPoint: {'stringValue': firstname},
      UserModel.lastnameEndPoint: {'stringValue': lastname},
      if (image != null) UserModel.imageEndPoint: {'stringValue': image},
    },
  },
};

class _FakeRemoteDataSource
    implements ConversationsRemoteDataSourceAbstraction {
  dynamic existingMessage;
  dynamic pageData = <String, dynamic>{};
  dynamic olderConversationData = <String, dynamic>{};
  dynamic conversationSummaryData = <String, dynamic>{};
  Map<String, dynamic> conversationSummaries = {};
  Either<Failure, Response<dynamic>>? conversationSummariesResult;
  final Map<String, List<dynamic>> userRowsByField = {};
  Either<Failure, Response<dynamic>>? userSearchResult;
  Object? userSearchError;
  final List<(String, String)> userSearchCalls = [];
  final List<Map<String, dynamic>> patchCalls = [];
  final List<(String, Object)> putCalls = [];
  final List<String> listenRequests = [];
  Failure? getMessageFailure;
  Failure? patchFailure;
  Failure? listenFailure;
  int getMessageCallCount = 0;
  int pageRequestCount = 0;
  int olderConversationRequestCount = 0;
  int summaryRequestCount = 0;
  int newerPageRequestCount = 0;
  int? lastRequestedPageSize;

  Response<dynamic> _response(dynamic data) => Response<dynamic>(
    requestOptions: RequestOptions(path: '/test'),
    data: data,
  );

  Future<Either<Failure, Response<ResponseBody>>> _listen(
    String requestName,
  ) async {
    listenRequests.add(requestName);
    return Left(listenFailure ?? const UnknownFailure());
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) => _listen('conversations:$userId');

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) => _listen('messages:$viewerId:$conversationId:$senderId');

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) => _listen('typing:$conversationId');

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenPresence({
    required String userId,
    required CancelToken cancelToken,
  }) => _listen('presence:$userId');

  @override
  Future<Either<Failure, Response<dynamic>>> getMessage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  }) async {
    getMessageCallCount++;
    final failure = getMessageFailure;
    if (failure != null) return Left(failure);
    return Right(_response(existingMessage));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> patchChatData({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    patchCalls.add(Map<String, dynamic>.from(data));
    final failure = patchFailure;
    if (failure != null) return Left(failure);
    return Right(_response(<String, dynamic>{}));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  }) async {
    olderConversationRequestCount++;
    lastRequestedPageSize = pageSize;
    return Right(_response(olderConversationData));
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
  }) async {
    pageRequestCount++;
    lastRequestedPageSize = pageSize;
    return Right(_response(pageData));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async => Right(_response(conversationSummaryData));

  @override
  Future<Either<Failure, Response<dynamic>>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required int pageSize,
    required CancelToken cancelToken,
  }) async {
    newerPageRequestCount++;
    lastRequestedPageSize = pageSize;
    return Right(_response(pageData));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> getConversationSummariesForUser({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    summaryRequestCount++;
    final result = conversationSummariesResult;
    if (result != null) return result;
    return Right(_response(conversationSummaries));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> searchUsersByName({
    required String searchText,
    required String fieldPath,
    required CancelToken cancelToken,
  }) async {
    userSearchCalls.add((fieldPath, searchText));
    final result = userSearchResult;
    if (result != null) return result;
    final error = userSearchError;
    if (error != null) throw error;
    return Right(_response(userRowsByField[fieldPath] ?? const []));
  }

  @override
  Future<Either<Failure, Response<dynamic>>> putChatData({
    required String path,
    required Object data,
    required CancelToken cancelToken,
  }) async {
    putCalls.add((path, data));
    final failure = patchFailure;
    if (failure != null) return Left(failure);
    return Right(_response(null));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      options.method == 'POST' ? '[]' : '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
