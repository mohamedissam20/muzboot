import 'package:path/path.dart' as path;
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class PendingMessagesLocalDataSource {
  Future<void> save({
    required String accountId,
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
  });

  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  });

  Future<void> delete({
    required String accountId,
    required String conversationId,
    required String messageId,
  });

  Future<void> deleteMany({
    required String accountId,
    required String conversationId,
    required List<String> messageIds,
  });
}

class PendingLocalMessage {
  final MessageEntity message;
  final String recipientId;

  const PendingLocalMessage({required this.message, required this.recipientId});
}

/// Persists outgoing messages until the server confirms that they were stored.
class PendingMessagesLocalDataSourceImpl
    implements PendingMessagesLocalDataSource {
  static const String _databaseName = 'pending_messages.db';
  static const String _tableName = 'pending_messages';

  Future<Database>? _databaseFuture;

  Future<Database> get _database async {
    final pendingOpen = _databaseFuture ??= _openDatabase();
    try {
      return await pendingOpen;
    } catch (_) {
      if (identical(_databaseFuture, pendingOpen)) _databaseFuture = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath = path.join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, _) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            account_id TEXT NOT NULL,
            conversation_id TEXT NOT NULL,
            recipient_id TEXT NOT NULL,
            message_id TEXT NOT NULL,
            sender_id TEXT NOT NULL,
            content TEXT NOT NULL,
            type TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            submitted_at INTEGER NOT NULL,
            delivered_at INTEGER,
            is_seen INTEGER NOT NULL,
            status TEXT NOT NULL CHECK (status IN ('pending', 'failed')),
            PRIMARY KEY (account_id, conversation_id, message_id)
          )
        ''');
        await database.execute('''
          CREATE INDEX pending_messages_by_time
          ON $_tableName (account_id, conversation_id, created_at)
        ''');
      },
    );
  }

  @override
  Future<void> save({
    required String accountId,
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
  }) async {
    final database = await _database;
    await database.insert(_tableName, {
      'account_id': accountId,
      'conversation_id': conversationId,
      'recipient_id': recipientId,
      'message_id': message.id,
      'sender_id': message.senderId,
      'content': message.content,
      'type': message.type.name,
      'created_at': message.createdAt.toUtc().millisecondsSinceEpoch,
      'submitted_at': message.postedAt.toUtc().millisecondsSinceEpoch,
      'delivered_at': message.deliveredAt?.toUtc().millisecondsSinceEpoch,
      'is_seen': message.isSeen ? 1 : 0,
      'status': message.isFailed ? 'failed' : 'pending',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<PendingLocalMessage>> getAfter({
    required String accountId,
    required String conversationId,
    int? createdAtInclusive,
  }) async {
    final database = await _database;
    final rows = await database.query(
      _tableName,
      where: createdAtInclusive == null
          ? 'account_id = ? AND conversation_id = ?'
          : 'account_id = ? AND conversation_id = ? AND created_at >= ?',
      whereArgs: createdAtInclusive == null
          ? [accountId, conversationId]
          : [accountId, conversationId, createdAtInclusive],
      orderBy: 'created_at ASC, message_id ASC',
    );

    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<void> delete({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {
    final database = await _database;
    await database.delete(
      _tableName,
      where: 'account_id = ? AND conversation_id = ? AND message_id = ?',
      whereArgs: [accountId, conversationId, messageId],
    );
  }

  @override
  Future<void> deleteMany({
    required String accountId,
    required String conversationId,
    required List<String> messageIds,
  }) async {
    if (messageIds.isEmpty) return;

    final database = await _database;
    final batch = database.batch();
    final placeholders = List.filled(messageIds.length, '?').join(', ');
    batch.delete(
      _tableName,
      where:
          'account_id = ? AND conversation_id = ? AND message_id IN ($placeholders)',
      whereArgs: [accountId, conversationId, ...messageIds],
    );
    await batch.commit(noResult: true);
  }

  PendingLocalMessage _fromRow(Map<String, Object?> row) {
    final typeName = row['type'] as String?;
    final type = MessageType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => MessageType.text,
    );
    final message = MessageEntity(
      id: row['message_id'] as String,
      deliveredAt: _dateTime(row['delivered_at']),
      content: row['content'] as String,
      type: type,
      createdAt: _dateTime(row['created_at'])!,
      postedAt: _dateTime(row['submitted_at'])!,
      senderId: row['sender_id'] as String,
      isSeen: row['is_seen'] == 1,
      // After a restart there is no active request, so expose the row as
      // retryable instead of showing an endless sending spinner.
      isPending: false,
      isFailed: true,
    );
    return PendingLocalMessage(
      message: message,
      recipientId: row['recipient_id'] as String,
    );
  }

  DateTime? _dateTime(Object? value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return null;
  }
}
