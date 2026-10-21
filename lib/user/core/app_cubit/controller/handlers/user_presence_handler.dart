import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_presence_use_case.dart';

class UserPresenceHandler {
  // Refresh before the 25-second stale-presence cutoff used by the chat UI.
  static const Duration heartbeatInterval = Duration(seconds: 15);
  static const int _maxLastSeenRetries = 3;

  final UpdatePresenceUseCase updatePresenceUseCase;

  UserPresenceHandler({required this.updatePresenceUseCase});

  Timer? _heartbeat;
  String? _userId;
  bool _isForeground = true;
  bool _heartbeatWritePending = false;
  Future<void> _writeQueue = Future<void>.value();

  Future<void> setUserId(String? userId) async {
    if (_userId == userId) return;

    final previousUserId = _userId;
    _heartbeat?.cancel();
    _userId = userId;

    if (previousUserId != null && previousUserId.isNotEmpty) {
      _enqueueLastSeen(previousUserId);
    }

    if (userId != null && userId.isNotEmpty && _isForeground) {
      _enqueueLastSeen(userId);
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
      _enqueueLastSeen(userId);
      _startHeartbeat(userId);
    } else {
      _enqueueLastSeen(userId);
    }

    await _writeQueue;
  }

  void _startHeartbeat(String userId) {
    _heartbeat = Timer.periodic(heartbeatInterval, (_) {
      if (_isForeground && _userId == userId) {
        _enqueueLastSeen(userId, fromHeartbeat: true);
      }
    });
  }

  void _enqueueLastSeen(String userId, {bool fromHeartbeat = false}) {
    if (fromHeartbeat) {
      if (_heartbeatWritePending) return;
      _heartbeatWritePending = true;
    }

    _writeQueue = _writeQueue.then((_) async {
      try {
        if (fromHeartbeat && (!_isForeground || _userId != userId)) return;

        await _updateLastSeenWithRetries(userId);
      } finally {
        if (fromHeartbeat) _heartbeatWritePending = false;
      }
    });
  }

  Future<void> _updateLastSeenWithRetries(String userId) async {
    for (var attempt = 0; attempt <= _maxLastSeenRetries; attempt++) {
      var succeeded = false;
      try {
        final result = await updatePresenceUseCase.call(
          userId: userId,
          cancelToken: CancelToken(),
        );
        succeeded = result.fold((_) => false, (updated) => updated);
      } catch (_) {
        // A later retry or heartbeat can recover from transient failures.
      }

      if (succeeded || attempt == _maxLastSeenRetries) return;
      await Future<void>.delayed(Duration(seconds: 1 << attempt));
    }
  }

  Future<void> dispose() async {
    _heartbeat?.cancel();
    _isForeground = false;
    final userId = _userId;
    _userId = null;
    if (userId != null && userId.isNotEmpty) {
      _enqueueLastSeen(userId);
    }
    await _writeQueue;
  }
}
