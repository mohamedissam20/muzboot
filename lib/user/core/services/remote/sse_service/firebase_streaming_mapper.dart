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
    return stream
        .where((event) => event.event != 'keep-alive')
        .map((event) {
      final decoded = jsonDecode(event.data);

      if (decoded is! Map<String, dynamic>) {
        throw FormatException(
          'Invalid Firebase event data: ${event.data}',
        );
      }

      return FirebaseStreamEvent(
        event: event.event,
        path: decoded['path'] as String?,
        data: decoded['data'],
      );
    });
  }
}
