import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_streaming_method.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
  });

  group('SseParser', () {
    test(
      'parses split chunks, comments, ids, retry values, and multiline data',
      () async {
        final chunks = [
          'id: 17\r\n',
          'event: put\r\n',
          ': heartbeat\r\n',
          'retry: 2500\r\n',
          'data: {"path":"/"},\r\n',
          'data: {"data":{"m1":1}}\r\n\r\n',
          'data: final-without-newline',
        ].map((chunk) => Uint8List.fromList(utf8.encode(chunk)));

        final events = await SseParser.parse(
          Stream.fromIterable(chunks),
        ).toList();

        expect(events, hasLength(2));
        expect(events.first.event, 'put');
        expect(events.first.id, '17');
        expect(events.first.retry, const Duration(milliseconds: 2500));
        expect(events.first.data, '{"path":"/"},\n{"data":{"m1":1}}');
        expect(events.last.event, 'message');
        expect(events.last.data, 'final-without-newline');
      },
    );

    test('does not emit comment-only keepalive records', () async {
      final events = await SseParser.parse(
        Stream.value(Uint8List.fromList(utf8.encode(': keep-alive\n\n'))),
      ).toList();

      expect(events, isEmpty);
    });
  });

  group('FirebaseStreamingMapper', () {
    test(
      'applies put, patch, deletion, and preserves emitted snapshots',
      () async {
        final snapshots = await FirebaseStreamingMapper.toSnapshots(
          Stream.fromIterable([
            _event('put', {
              'path': '/',
              'data': {
                'm1': {'content': 'hello'},
              },
            }),
            _event('patch', {
              'path': '/m1',
              'data': {'deliveredAt': 42, 'isSeen': true},
            }),
            _event('put', {'path': '/m1/content', 'data': null}),
          ]),
        ).toList();

        expect(snapshots, hasLength(3));
        expect(snapshots[0]['m1'], {'content': 'hello'});
        expect(snapshots[1]['m1'], {
          'content': 'hello',
          'deliveredAt': 42,
          'isSeen': true,
        });
        expect(snapshots[2]['m1'], {'deliveredAt': 42, 'isSeen': true});
        expect(snapshots[0]['m1'], {'content': 'hello'});
      },
    );

    test(
      'replaces the full snapshot and rejects Firebase terminal events',
      () async {
        final snapshots = await FirebaseStreamingMapper.toSnapshots(
          Stream.fromIterable([
            _event('put', {
              'path': '/',
              'data': {'old': 1},
            }),
            _event('put', {
              'path': '/',
              'data': {'new': 2},
            }),
          ]),
        ).toList();
        expect(snapshots, [
          {'old': 1},
          {'new': 2},
        ]);

        await expectLater(
          FirebaseStreamingMapper.toSnapshots(
            Stream.value(_event('auth_revoked', {'path': '/', 'data': null})),
          ),
          emitsError(isA<StateError>()),
        );
      },
    );

    test('rejects malformed JSON and invalid patch payloads', () async {
      await expectLater(
        FirebaseStreamingMapper.toSnapshots(
          Stream.value(const SseEventModel(event: 'put', data: 'not-json')),
        ),
        emitsError(isA<FormatException>()),
      );

      await expectLater(
        FirebaseStreamingMapper.toSnapshots(
          Stream.value(_event('patch', {'path': '/', 'data': 'not-an-object'})),
        ),
        emitsError(isA<FormatException>()),
      );
    });
  });

  test(
    'cancelling the chat request token cancels its active SSE attempt',
    () async {
      final cancelToken = CancelToken();
      final bodyController = StreamController<Uint8List>();
      final requestStarted = Completer<void>();
      CancelToken? attemptToken;
      final listenResult = await SseStreamingMethod.listen<int>(
        cancelToken: cancelToken,
        request: (token) async {
          attemptToken = token;
          requestStarted.complete();
          token.whenCancel.then((_) {
            if (!bodyController.isClosed) return bodyController.close();
          });
          return Right(
            Response<ResponseBody>(
              requestOptions: RequestOptions(path: '/events'),
              data: ResponseBody(bodyController.stream, 200),
            ),
          );
        },
        mapper: (events) => events.map((event) => event.data as int),
      );
      final subscription = listenResult
          .getOrElse(() => throw StateError('Expected event stream'))
          .listen((_) {});

      await requestStarted.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => throw StateError('The SSE request never started.'),
      );
      cancelToken.cancel('Chat closed');
      await subscription.cancel().timeout(
        const Duration(seconds: 2),
        onTimeout: () =>
            throw StateError('Cancelling the SSE request stalled.'),
      );

      expect(attemptToken, isNotNull);
      expect(attemptToken!.isCancelled, isTrue);
    },
  );
}

SseEventModel _event(String event, Map<String, dynamic> decoded) =>
    SseEventModel(event: event, data: jsonEncode(decoded));
