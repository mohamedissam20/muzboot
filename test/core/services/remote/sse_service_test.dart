import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';

void main() {
  group('SseParser', () {
    test(
      'parses event fields, multiline data, comments, and retry values',
      () async {
        final List<Uint8List> chunks =
            <String>[
                  'id: event-1\r\n',
                  'event: update\r\n',
                  ': keep-alive\r\n',
                  'retry: 1500\r\n',
                  'data: first\r\n',
                  'data: second\r\n\r\n',
                ]
                .map((String chunk) => Uint8List.fromList(utf8.encode(chunk)))
                .toList();
        final List<Duration> retryDelays = <Duration>[];

        final List<SseEventModel> events = await SseParser.parse(
          Stream<Uint8List>.fromIterable(chunks),
          onRetry: (Duration delay) => retryDelays.add(delay),
        ).toList();

        expect(events, hasLength(1));
        expect(events.single.event, 'update');
        expect(events.single.id, 'event-1');
        expect(events.single.data, 'first\nsecond');
        expect(events.single.retry, const Duration(milliseconds: 1500));
        expect(retryDelays, <Duration>[const Duration(milliseconds: 1500)]);
      },
    );

    test('does not emit a comment-only keepalive record', () async {
      final List<SseEventModel> events = await SseParser.parse(
        Stream<Uint8List>.value(
          Uint8List.fromList(utf8.encode(': heartbeat\n\n')),
        ),
      ).toList();

      expect(events, isEmpty);
    });
  });

  group('FirebaseStreamingMapper', () {
    test(
      'keeps Firebase event mapping separate from generic SSE parsing',
      () async {
        final List<FirebaseStreamEvent> events =
            await FirebaseStreamingMapper.fromSseEvent(
              Stream<SseEventModel>.fromIterable(<SseEventModel>[
                const SseEventModel(event: 'keep-alive', data: '{}'),
                const SseEventModel(
                  event: 'put',
                  data: '{"path":"/items/1","data":{"name":"Chair"}}',
                ),
              ]),
            ).toList();

        expect(events, hasLength(1));
        expect(events.single.path, '/items/1');
        expect(events.single.data, <String, String>{'name': 'Chair'});
      },
    );

    test('rejects a non-string Firebase path as malformed data', () async {
      await expectLater(
        FirebaseStreamingMapper.fromSseEvent(
          Stream<SseEventModel>.value(
            const SseEventModel(event: 'put', data: '{"path":42,"data":null}'),
          ),
        ),
        emitsError(isA<FormatException>()),
      );
    });
  });
}
