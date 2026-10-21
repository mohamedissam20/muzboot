import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:shopping/user/features/conversations/data/local/chat_database.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';

import 'pending_messages_local_data_source_abstraction.dart';

class PendingMessagesLocalDataSourceImplementation
    implements PendingMessagesLocalDataSourceAbstraction {
  static const String _tableName = 'pending_messages';
  static const String _pendingState = 'pending';
  static const String _failedState = 'failed';

  final ChatDatabase chatDatabase;

  const PendingMessagesLocalDataSourceImplementation({
    required this.chatDatabase,
  });

  @override
  Future<List<MessageModel>> getPendingMessages({
    required String userId,
    required String conversationId,
  }) async {
    final database = await chatDatabase.database;

    // A process may have died during a send. Restore those records as failed
    // so none remains showing an endless spinner after the app is reopened.
    await database.update(
      _tableName,
      {'state': _failedState},
      where: 'user_id = ? AND conversation_id = ? AND state = ?',
      whereArgs: [userId, conversationId, _pendingState],
    );

    final rows = await database.query(
      _tableName,
      where: 'user_id = ? AND conversation_id = ?',
      whereArgs: [userId, conversationId],
      orderBy: 'created_at ASC, message_id ASC',
    );

    final messages = <MessageModel>[];
    for (final row in rows) {
      try {
        messages.add(_messageFromRow(row));
      } on FormatException {
        // A damaged local row must not hide the other recoverable messages.
      } on TypeError {
        // Ignore incompatible legacy payloads and keep restoring valid rows.
      }
    }
    return messages;
  }

  @override
  Future<void> savePendingMessage({
    required String userId,
    required String conversationId,
    required MessageModel message,
  }) async {
    final database = await chatDatabase.database;
    final payload = message.toMap()..[MessageModel.idEndPoint] = message.id;

    await database.insert(_tableName, {
      'user_id': userId,
      'conversation_id': conversationId,
      'message_id': message.id,
      'sender_id': message.senderId,
      'created_at': message.createdAt.millisecondsSinceEpoch,
      'state': message.isFailed ? _failedState : _pendingState,
      'payload': jsonEncode(payload),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> markPendingMessageFailed({
    required String userId,
    required String conversationId,
    required String messageId,
  }) async {
    final database = await chatDatabase.database;
    await database.update(
      _tableName,
      {'state': _failedState},
      where: 'user_id = ? AND conversation_id = ? AND message_id = ?',
      whereArgs: [userId, conversationId, messageId],
    );
  }

  @override
  Future<void> deletePendingMessage({
    required String userId,
    required String conversationId,
    required String messageId,
  }) async {
    final database = await chatDatabase.database;
    await database.delete(
      _tableName,
      where: 'user_id = ? AND conversation_id = ? AND message_id = ?',
      whereArgs: [userId, conversationId, messageId],
    );
  }

  MessageModel _messageFromRow(Map<String, Object?> row) {
    final decoded = jsonDecode(row['payload']! as String);
    if (decoded is! Map) {
      throw const FormatException('Invalid pending message payload.');
    }

    final data = Map<String, dynamic>.from(decoded);
    final message = MessageModel.fromJson(data);
    final state = row['state'];
    return MessageModel(
      id: message.id,
      content: message.content,
      type: message.type,
      senderId: message.senderId,
      createdAt: message.createdAt,
      submittedAt: message.submittedAt,
      deliveredAt: message.deliveredAt,
      isSeen: message.isSeen,
      isPending: state == _pendingState,
      isFailed: state == _failedState,
    );
  }
}
