import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.tekartik.sqflite');
  final calls = <MethodCall>[];
  var failNextOpen = true;

  setUpAll(() {
    databaseFactory = databaseFactorySqflitePlugin;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          switch (call.method) {
            case 'getDatabasesPath':
              return '/mock/pending-database-recovery';
            case 'openDatabase':
              if (failNextOpen) {
                failNextOpen = false;
                throw StateError('temporary database open failure');
              }
              return 1;
            case 'insert':
              return 1;
            case 'query':
              return <Map<String, Object?>>[];
            case 'execute':
            case 'closeDatabase':
              return null;
            default:
              return null;
          }
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('database open failure is cleared so the next save retries', () async {
    const timestamp = 1761904800000;
    final dataSource = PendingMessagesLocalDataSourceImpl();
    final message = MessageEntity(
      id: 'retry-open',
      content: 'retry body',
      type: MessageType.text,
      deliveredAt: null,
      senderId: 'account-a',
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      submittedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      isSeen: false,
      isPending: true,
    );

    await expectLater(
      dataSource.save(
        accountId: 'account-a',
        conversationId: 'chat-a',
        recipientId: 'account-b',
        message: message,
      ),
      throwsA(isA<PlatformException>()),
    );
    await dataSource.save(
      accountId: 'account-a',
      conversationId: 'chat-a',
      recipientId: 'account-b',
      message: message,
    );

    expect(calls.where((call) => call.method == 'openDatabase'), hasLength(2));
    expect(calls.where((call) => call.method == 'insert'), hasLength(1));
  });
}
