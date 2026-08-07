import 'dart:convert';

import 'package:shopping/user/core/services/remote/sse_service/sse_model.dart';

class FirebaseStreamEvent {
  final String event;
  final String path;
  final dynamic data;

  const FirebaseStreamEvent({
    required this.event,
    required this.path,
    required this.data,
  });
}

class FirebaseStreamingMapper {
  static Stream<FirebaseStreamEvent> fromSseEvent(Stream<SseEventModel> stream) {
    return stream.map((event) {
      final json = jsonDecode(event.data);

      return FirebaseStreamEvent(event: event.event, path: json["path"], data: json["data"]);
    });
  }
}
