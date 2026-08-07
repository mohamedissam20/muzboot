import 'dart:convert';

import 'package:shopping/user/core/services/remote/sse_service/sse_model.dart';

import 'firebase_streaming_mapper.dart';

class FirebaseParser {
  static Stream<FirebaseStreamEvent> parse(Stream<SseEventModel> stream) {
    return stream.map((event) {
      final json = jsonDecode(event.data);

      return FirebaseStreamEvent(event: event.event, path: json["path"], data: json["data"]);
    });
  }
}
