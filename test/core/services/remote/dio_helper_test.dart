import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/content_type_interceptor.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';

void main() {
  group('ContentTypeInterceptor', () {
    test('adds JSON only when a request body has no content type', () async {
      final RecordingAdapter adapter = RecordingAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(ContentTypeInterceptor());

      await dio.post<dynamic>('https://example.test/items', data: {'id': 3});

      expect(
        adapter.requests.single.headers['Content-Type'],
        'application/json',
      );
      dio.close(force: true);
    });

    test(
      'preserves explicit content types regardless of header casing',
      () async {
        final RecordingAdapter adapter = RecordingAdapter();
        final Dio dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(ContentTypeInterceptor());

        await dio.post<dynamic>(
          'https://example.test/upload',
          data: 'file bytes',
          options: Options(headers: {'cOnTeNt-TyPe': 'application/custom'}),
        );

        final MapEntry<String, dynamic> contentType = adapter
            .requests
            .single
            .headers
            .entries
            .singleWhere(
              (MapEntry<String, dynamic> entry) =>
                  entry.key.toLowerCase() == 'content-type',
            );
        expect(contentType.value, 'application/custom');
        dio.close(force: true);
      },
    );

    test(
      'does not invent a content type for a request without a body',
      () async {
        final RecordingAdapter adapter = RecordingAdapter();
        final Dio dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(ContentTypeInterceptor());

        await dio.get<dynamic>('https://example.test/items');

        expect(
          adapter.requests.single.headers.keys.any(
            (String key) => key.toLowerCase() == 'content-type',
          ),
          isFalse,
        );
        dio.close(force: true);
      },
    );
  });

  group('DioHelper', () {
    test('preserves caller extras and removes stale optional credentials', () {
      final DioHelper helper = DioHelper(dio: Dio());
      final Options merged = helper.mergeOptions(
        Options(
          extra: {
            'traceId': 'trace-1',
            DioHelper.apiKeyExtraKey: ApiKeyType.stored,
            DioHelper.apiKeyMapExtraKey: {'old': 'value'},
            DioHelper.tokenExtraKey: 'old-token',
          },
        ),
        jwt: JwtType.non,
      );

      expect(merged.extra?['traceId'], 'trace-1');
      expect(merged.extra?[DioHelper.jwtExtraKey], JwtType.non);
      expect(merged.extra!.containsKey(DioHelper.apiKeyExtraKey), isFalse);
      expect(merged.extra!.containsKey(DioHelper.apiKeyMapExtraKey), isFalse);
      expect(merged.extra!.containsKey(DioHelper.tokenExtraKey), isFalse);
    });

    test(
      'returns typed failures from request errors without throwing',
      () async {
        final Dio dio = Dio();
        final DioHelper helper = DioHelper(dio: dio);
        final Either<Failure, Response<dynamic>> result = await helper
            .request<dynamic>(
              () => Future<Response<dynamic>>.error(
                DioException(
                  requestOptions: RequestOptions(path: '/items'),
                  type: DioExceptionType.connectionTimeout,
                ),
              ),
            );

        expect(result.isLeft(), isTrue);
        dio.close(force: true);
      },
    );
  });
}

class RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.responseType == ResponseType.stream) {
      return ResponseBody(Stream<Uint8List>.empty(), 200);
    }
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
