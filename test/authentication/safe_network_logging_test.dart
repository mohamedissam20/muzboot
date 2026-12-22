import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/services/remote/dio/dio_pretty_logger.dart';

void main() {
  test(
    'logs request metadata without bodies, headers, or query values',
    () async {
      final previousDebugPrint = debugPrint;
      final logs = <String>[];
      debugPrint = (message, {wrapWidth}) {
        if (message != null) logs.add(message);
      };

      final dio = Dio()..httpClientAdapter = _SuccessAdapter();
      dio.interceptors.add(DioPrettyLogger.interceptor);

      try {
        await dio.post<dynamic>(
          'https://identity.example.test/accounts:signIn',
          queryParameters: {'key': 'private-query-value'},
          data: {
            'email': 'person@example.test',
            'password': 'private-password',
          },
          options: Options(headers: {'Authorization': 'Bearer private-token'}),
        );
      } finally {
        dio.close(force: true);
        debugPrint = previousDebugPrint;
      }

      final combinedLogs = logs.join('\n');
      expect(combinedLogs, contains('identity.example.test'));
      expect(combinedLogs, isNot(contains('person@example.test')));
      expect(combinedLogs, isNot(contains('private-password')));
      expect(combinedLogs, isNot(contains('private-token')));
      expect(combinedLogs, isNot(contains('private-query-value')));
    },
  );
}

class _SuccessAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
