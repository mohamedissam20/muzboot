import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

class ChatDatabase {
  static const String _databaseName = 'shopping_chat.db';
  static const int _databaseVersion = 1;

  Future<sqflite.Database>? _opening;

  Future<sqflite.Database> get database async {
    final existing = _opening;
    if (existing != null) return existing;

    final opening = _openDatabase();
    _opening = opening;
    try {
      return await opening;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<sqflite.Database> _openDatabase() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final databaseDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}databases',
    );
    await databaseDirectory.create(recursive: true);
    final path =
        '${databaseDirectory.path}${Platform.pathSeparator}$_databaseName';

    final sqflite.DatabaseFactory factory;
    if (Platform.isWindows || Platform.isLinux) {
      ffi.sqfliteFfiInit();
      factory = ffi.databaseFactoryFfi;
    } else {
      factory = sqflite.databaseFactory;
    }

    return factory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: _databaseVersion,
        onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
        onCreate: (database, version) async {
          await database.execute('''
          CREATE TABLE pending_messages (
            user_id TEXT NOT NULL,
            conversation_id TEXT NOT NULL,
            message_id TEXT NOT NULL,
            sender_id TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            state TEXT NOT NULL CHECK (state IN ('pending', 'failed')),
            payload TEXT NOT NULL,
            PRIMARY KEY (user_id, conversation_id, message_id)
          )
        ''');
          await database.execute('''
          CREATE INDEX pending_messages_conversation_order
          ON pending_messages (user_id, conversation_id, created_at, message_id)
        ''');
        },
      ),
    );
  }
}
