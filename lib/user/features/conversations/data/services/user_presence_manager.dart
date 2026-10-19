import 'dart:async';

import 'package:shopping/user/core/services/remote/dio_helper.dart';

class UserPresenceManager {
  static const heartbeatInterval = Duration(seconds: 25);

  final DioHelper dioHelper;

  UserPresenceManager({required this.dioHelper});

  static const String _baseUrl =
      'https://furniture-1a005-default-rtdb.firebaseio.com';

  Timer? _heartbeat;
  String? _userId;
  bool _isForeground = true;
  Future<void> _writeQueue = Future<void>.value();

  Future<void> setUserId(String? userId) async {
    if (_userId == userId) return;

    final previousUserId = _userId;
    _heartbeat?.cancel();
    _userId = userId;

    if (previousUserId != null && previousUserId.isNotEmpty) {
      _enqueueStatus(previousUserId, isOnline: false);
    }

    if (userId != null && userId.isNotEmpty && _isForeground) {
      _enqueueStatus(userId, isOnline: true);
      _startHeartbeat(userId);
    }

    await _writeQueue;
  }

  Future<void> setForeground(bool isForeground) async {
    if (_isForeground == isForeground) return;
    _isForeground = isForeground;

    final userId = _userId;
    if (userId == null || userId.isEmpty) return;

    _heartbeat?.cancel();
    if (isForeground) {
      _enqueueStatus(userId, isOnline: true);
      _startHeartbeat(userId);
    } else {
      _enqueueStatus(userId, isOnline: false);
    }

    await _writeQueue;
  }

  void _startHeartbeat(String userId) {
    _heartbeat = Timer.periodic(heartbeatInterval, (_) {
      if (_isForeground && _userId == userId) {
        _enqueueStatus(userId, isOnline: true);
      }
    });
  }

  void _enqueueStatus(String userId, {required bool isOnline}) {
    _writeQueue = _writeQueue.then((_) async {
      if (isOnline && (!_isForeground || _userId != userId)) return;

      try {
        await dioHelper.put(
          url: '$_baseUrl/chats/presence/$userId.json',
          data: {
            'state': isOnline ? 'online' : 'offline',
            'lastSeen': {'.sv': 'timestamp'},
          },
          accessToken: NoAccessToken(),
        );
      } catch (_) {
        // Presence is best-effort and will be refreshed by the next heartbeat.
      }
    });
  }

  Future<void> dispose() async {
    _heartbeat?.cancel();
    _isForeground = false;
    final userId = _userId;
    _userId = null;
    if (userId != null && userId.isNotEmpty) {
      _enqueueStatus(userId, isOnline: false);
    }
    await _writeQueue;
  }
}
