import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.tekartik.sqflite');
  final calls = <MethodCall>[];
  const restoredTimestamp = 1761904800000;
  late List<Map<String, Object?>> queryRows;

  setUpAll(() {
    databaseFactory = databaseFactorySqflitePlugin;
  });

  setUp(() {
    calls.clear();
    queryRows = [
      {
        'account_id': 'account-a',
        'conversation_id': 'chat-a',
        'recipient_id': 'account-b',
        'message_id': 'message-a',
        'sender_id': 'account-a',
        'content': 'restored body',
        'type': 'image',
        'created_at': restoredTimestamp,
        'submitted_at': restoredTimestamp + 1000,
        'delivered_at': restoredTimestamp + 2000,
        'is_seen': 1,
        'status': 'failed',
      },
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          switch (call.method) {
            case 'getDatabasesPath':
              return '/mock/databases';
            case 'openDatabase':
              return 1;
            case 'query':
              final arguments = call.arguments as Map<dynamic, dynamic>;
              final sql = arguments['sql'] as String;
              if (sql.contains('FROM pending_messages')) {
                return queryRows;
              }
              return <Map<String, Object?>>[];
            case 'insert':
              return 1;
            case 'delete':
              return 1;
            case 'update':
              return 1;
            case 'batch':
              return <Object?>[];
            case 'execute':
            case 'closeDatabase':
              return null;
            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'writes, restores, filters, and deletes pending chat messages',
    () async {
      final dataSource = PendingMessagesLocalDataSourceImpl();
      final createdAt = DateTime.fromMillisecondsSinceEpoch(restoredTimestamp);
      final sentMessage = _message(
        id: 'outgoing-a',
        createdAt: createdAt,
        isPending: true,
      );

      await dataSource.save(
        accountId: 'account-a',
        conversationId: 'chat-a',
        recipientId: 'account-b',
        message: sentMessage,
      );
      final restored = await dataSource.getAfter(
        accountId: 'account-a',
        conversationId: 'chat-a',
        createdAtInclusive: restoredTimestamp,
      );
      await dataSource.deleteMany(
        accountId: 'account-a',
        conversationId: 'chat-a',
        messageIds: ['message-a'],
      );
      final callsBeforeEmptyDelete = calls.length;
      await dataSource.deleteMany(
        accountId: 'account-a',
        conversationId: 'chat-a',
        messageIds: const [],
      );
      await dataSource.delete(
        accountId: 'account-a',
        conversationId: 'chat-a',
        messageId: 'message-a',
      );

      expect(restored, hasLength(1));
      expect(restored.single.recipientId, 'account-b');
      expect(restored.single.message.content, 'restored body');
      expect(restored.single.message.type, MessageType.image);
      expect(
        restored.single.message.createdAt,
        DateTime.fromMillisecondsSinceEpoch(restoredTimestamp),
      );
      expect(restored.single.message.isSeen, isTrue);
      expect(restored.single.message.isPending, isFalse);
      expect(restored.single.message.isFailed, isTrue);

      final createTableCall = calls.firstWhere(
        (call) =>
            call.method == 'execute' &&
            (call.arguments as Map)['sql'].toString().contains(
              'CREATE TABLE pending_messages',
            ),
      );
      final schema = (createTableCall.arguments as Map)['sql'] as String;
      expect(
        schema,
        contains('PRIMARY KEY (account_id, conversation_id, message_id)'),
      );
      expect(schema, contains("CHECK (status IN ('pending', 'failed'))"));

      final insertCall = calls.singleWhere((call) => call.method == 'insert');
      final insertArguments = insertCall.arguments as Map<dynamic, dynamic>;
      expect(
        insertArguments['sql'],
        contains('INSERT OR REPLACE INTO pending_messages'),
      );
      expect(insertArguments['arguments'], contains('outgoing-a'));

      final selectCall = calls.firstWhere(
        (call) =>
            call.method == 'query' &&
            (call.arguments as Map)['sql'].toString().contains(
              'FROM pending_messages',
            ),
      );
      final selectArguments = selectCall.arguments as Map<dynamic, dynamic>;
      expect(selectArguments['arguments'], [
        'account-a',
        'chat-a',
        restoredTimestamp,
      ]);
      expect(
        selectArguments['sql'],
        contains('created_at >= ? ORDER BY created_at ASC, message_id ASC'),
      );
      expect(calls.where((call) => call.method == 'insert'), hasLength(1));
      expect(calls.where((call) => call.method == 'batch'), hasLength(1));
      expect(calls.length, callsBeforeEmptyDelete + 1);
      expect(calls.where((call) => call.method == 'update'), hasLength(1));
    },
  );

  test(
    'reads all rows and tolerates legacy numeric and unknown values',
    () async {
      const fractionalTimestamp = 1761904800123.5;
      queryRows = [
        {
          'account_id': 'account-a',
          'conversation_id': 'chat-a',
          'recipient_id': 'account-b',
          'message_id': 'legacy-message',
          'sender_id': 'account-a',
          'content': 'legacy body',
          'type': 'future-message-type',
          'created_at': fractionalTimestamp,
          'submitted_at': fractionalTimestamp + 1,
          'delivered_at': fractionalTimestamp + 2,
          'is_seen': 0,
          'status': 'pending',
        },
      ];
      final dataSource = PendingMessagesLocalDataSourceImpl();

      final restored = await dataSource.getAfter(
        accountId: 'account-a',
        conversationId: 'chat-a',
      );

      expect(restored, hasLength(1));
      expect(restored.single.message.type, MessageType.text);
      expect(
        restored.single.message.createdAt,
        DateTime.fromMillisecondsSinceEpoch(fractionalTimestamp.toInt()),
      );
      expect(restored.single.message.isSeen, isFalse);
      final queryCall = calls.singleWhere(
        (call) =>
            call.method == 'query' &&
            (call.arguments as Map)['sql'].toString().contains(
              'FROM pending_messages',
            ),
      );
      final queryArguments = queryCall.arguments as Map<dynamic, dynamic>;
      expect(queryArguments['arguments'], ['account-a', 'chat-a']);
      expect(
        queryArguments['sql'],
        contains('account_id = ? AND conversation_id = ? ORDER BY'),
      );
    },
  );
}

MessageEntity _message({
  required String id,
  required DateTime createdAt,
  required bool isPending,
}) => MessageEntity(
  id: id,
  content: 'outgoing body',
  type: MessageType.text,
  senderId: 'account-a',
  createdAt: createdAt,
  submittedAt: createdAt,
  deliveredAt: null,
  isSeen: false,
  isPending: isPending,
);
