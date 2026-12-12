import 'dart:convert';

import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';

class FirebaseStreamEvent {
  final String event;
  final String? path;
  final dynamic data;

  const FirebaseStreamEvent({
    required this.event,
    required this.path,
    required this.data,
  });
}

class FirebaseStreamingMapper {
  static Stream<FirebaseStreamEvent> fromSseEvent(
    Stream<SseEventModel> stream,
  ) {
    return stream.where((event) => event.event != 'keep-alive').map((event) {
      final decoded = jsonDecode(event.data);

      if (decoded is! Map<String, dynamic>) {
        throw FormatException('Invalid Firebase event data: ${event.data}');
      }

      final Object? pathValue = decoded['path'];
      if (pathValue != null && pathValue is! String) {
        throw const FormatException(
          'Firebase event path must be a string or null.',
        );
      }

      return FirebaseStreamEvent(
        event: event.event,
        path: pathValue as String?,
        data: decoded['data'],
      );
    });
  }

  /// Converts Firebase's `put` and `patch` events into complete snapshots.
  ///
  /// Firebase streams send path-relative updates, so this mapper owns the
  /// Firebase-specific logic for applying those updates to a local snapshot.
  static Stream<Map<String, dynamic>> toSnapshots(
    Stream<SseEventModel> stream,
  ) async* {
    var snapshot = <String, dynamic>{};

    await for (final event in fromSseEvent(stream)) {
      if (event.event == 'cancel' || event.event == 'auth_revoked') {
        throw StateError(
          'Firebase SSE terminated: ${event.event}; data: ${event.data}',
        );
      }

      if (event.event != 'put' && event.event != 'patch') {
        continue;
      }

      // Keep previous values already emitted to callers immutable.
      final nextSnapshot = _deepCopy(snapshot) as Map<String, dynamic>;

      if (event.event == 'put') {
        _applyPut(snapshot: nextSnapshot, path: event.path, data: event.data);
      } else {
        _applyPatch(snapshot: nextSnapshot, path: event.path, data: event.data);
      }

      snapshot = nextSnapshot;
      yield _deepCopy(snapshot) as Map<String, dynamic>;
    }
  }

  static void _applyPut({
    required Map<String, dynamic> snapshot,
    required String? path,
    required dynamic data,
  }) {
    final segments = _pathSegments(path);

    // An empty path means the entire queried snapshot is replaced.
    if (segments.isEmpty) {
      snapshot.clear();

      if (data == null) {
        return;
      }

      if (data is! Map) {
        throw const FormatException(
          'Expected a JSON object for the Firebase root snapshot.',
        );
      }

      snapshot.addAll(_toStringKeyedMap(data));
      return;
    }

    _setAtPath(snapshot: snapshot, segments: segments, value: data);
  }

  static void _applyPatch({
    required Map<String, dynamic> snapshot,
    required String? path,
    required dynamic data,
  }) {
    if (data is! Map) {
      throw const FormatException(
        'Expected a JSON object for a Firebase patch event.',
      );
    }

    final baseSegments = _pathSegments(path);

    for (final entry in data.entries) {
      final relativeSegments = _pathSegments(entry.key.toString());

      if (relativeSegments.isEmpty) {
        continue;
      }

      _setAtPath(
        snapshot: snapshot,
        segments: [...baseSegments, ...relativeSegments],
        value: entry.value,
      );
    }
  }

  static void _setAtPath({
    required Map<String, dynamic> snapshot,
    required List<String> segments,
    required dynamic value,
  }) {
    if (segments.isEmpty) {
      throw const FormatException(
        'Cannot update a Firebase value without a path.',
      );
    }

    var current = snapshot;

    for (var i = 0; i < segments.length - 1; i++) {
      final key = segments[i];
      final existing = current[key];

      if (existing is Map<String, dynamic>) {
        current = existing;
      } else if (existing is Map) {
        final child = _toStringKeyedMap(existing);
        current[key] = child;
        current = child;
      } else {
        final child = <String, dynamic>{};
        current[key] = child;
        current = child;
      }
    }

    final lastKey = segments.last;

    // In Firebase RTDB, null removes the value at that path.
    if (value == null) {
      current.remove(lastKey);
    } else {
      current[lastKey] = _deepCopy(value);
    }
  }

  static List<String> _pathSegments(String? path) {
    if (path == null || path.isEmpty || path == '/') {
      return const [];
    }

    return path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
  }

  static Map<String, dynamic> _toStringKeyedMap(Map source) {
    return {
      for (final entry in source.entries)
        entry.key.toString(): _deepCopy(entry.value),
    };
  }

  static dynamic _deepCopy(dynamic value) {
    if (value is Map) {
      return _toStringKeyedMap(value);
    }

    if (value is List) {
      return value.map(_deepCopy).toList();
    }

    return value;
  }
}
