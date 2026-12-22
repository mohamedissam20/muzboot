import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/modules/authentication/core/services/remote/token_manager_interceptor.dart';

void main() {
  group('TokenManagerInterceptor request credentials', () {
    test(
      'applies stored and special tokens and leaves public requests alone',
      () async {
        final StatusSequenceAdapter adapter = StatusSequenceAdapter();
        final Dio dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(
          TokenManagerInterceptor(
            dio: dio,
            getStoredAccessTokenUseCase: () async =>
                const Right('stored-token'),
          ),
        );
        final DioHelper helper = DioHelper(dio: dio);

        await helper.get<dynamic>(
          url: 'https://example.test/stored',
          jwt: JwtType.stored,
        );
        await helper.get<dynamic>(
          url: 'https://example.test/special',
          jwt: JwtType.special,
          token: ' special-token ',
        );
        await helper.get<dynamic>(
          url: 'https://example.test/public',
          jwt: JwtType.non,
        );

        expect(
          adapter.requests[0].headers['Authorization'],
          'Bearer stored-token',
        );
        expect(
          adapter.requests[1].headers['Authorization'],
          'Bearer special-token',
        );
        expect(
          adapter.requests[2].headers.keys.any(
            (String name) => name.toLowerCase() == 'authorization',
          ),
          isFalse,
        );
        dio.close(force: true);
      },
    );

    test(
      'rejects missing or invalid credential configuration before I/O',
      () async {
        final StatusSequenceAdapter adapter = StatusSequenceAdapter();
        final Dio dio = Dio()..httpClientAdapter = adapter;
        dio.interceptors.add(TokenManagerInterceptor(dio: dio));
        final DioHelper helper = DioHelper(dio: dio);

        final Either<Failure, Response<dynamic>> missingStoredTokenResult =
            await helper.get<dynamic>(
              url: 'https://example.test/stored',
              jwt: JwtType.stored,
            );
        final Either<Failure, Response<dynamic>> missingSpecialTokenResult =
            await helper.get<dynamic>(
              url: 'https://example.test/special',
              jwt: JwtType.special,
            );
        final Either<Failure, Response<dynamic>> missingApiKeyMapResult =
            await helper.get<dynamic>(
              url: 'https://example.test/api-key',
              jwt: JwtType.non,
              apiKey: ApiKeyType.special,
            );

        expect(missingStoredTokenResult.isLeft(), isTrue);
        expect(missingSpecialTokenResult.isLeft(), isTrue);
        expect(missingApiKeyMapResult.isLeft(), isTrue);
        expect(adapter.requests, isEmpty);
        dio.close(force: true);
      },
    );

    test('rejects blank API-key header names and values before I/O', () async {
      final StatusSequenceAdapter adapter = StatusSequenceAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(TokenManagerInterceptor(dio: dio));
      final DioHelper helper = DioHelper(dio: dio);
      final Either<Failure, Response<dynamic>> result = await helper
          .get<dynamic>(
            url: 'https://example.test/api-key',
            jwt: JwtType.non,
            apiKey: ApiKeyType.special,
            apiKeyMap: <String, String>{' ': 'fake-key'},
          );

      expect(result.isLeft(), isTrue);
      expect(adapter.requests, isEmpty);
      dio.close(force: true);
    });

    test('applies validated special API-key headers', () async {
      final StatusSequenceAdapter adapter = StatusSequenceAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(TokenManagerInterceptor(dio: dio));
      final DioHelper helper = DioHelper(dio: dio);

      await helper.get<dynamic>(
        url: 'https://example.test/private',
        jwt: JwtType.non,
        apiKey: ApiKeyType.special,
        apiKeyMap: <String, String>{'X-Client-Key': 'fake-key'},
      );

      expect(adapter.requests.single.headers['X-Client-Key'], 'fake-key');
      dio.close(force: true);
    });
  });

  group('TokenManagerInterceptor refresh and replay', () {
    test(
      'refreshes once, replays a request, and cancels its refresh token',
      () async {
        final StatusSequenceAdapter adapter = StatusSequenceAdapter(
          unauthorizedResponses: 1,
        );
        final Dio dio = Dio()..httpClientAdapter = adapter;
        int refreshCallCount = 0;
        CancelToken? receivedCancelToken;
        dio.interceptors.add(
          TokenManagerInterceptor(
            dio: dio,
            getStoredAccessTokenUseCase: () async => const Right('old-token'),
            refreshAccessTokenUseCase:
                ({required CancelToken cancelToken}) async {
                  refreshCallCount++;
                  receivedCancelToken = cancelToken;
                  return const Right(unit);
                },
          ),
        );
        final DioHelper helper = DioHelper(dio: dio);

        final Either<Failure, Response<dynamic>> result = await helper
            .get<dynamic>(
              url: 'https://example.test/private',
              jwt: JwtType.stored,
            );

        expect(result.isRight(), isTrue);
        expect(refreshCallCount, 1);
        expect(adapter.requests, hasLength(2));
        expect(adapter.requests.last.extra[DioHelper.retryExtraKey], isTrue);
        expect(receivedCancelToken?.isCancelled, isTrue);
        dio.close(force: true);
      },
    );

    test(
      'shares one refresh across simultaneous unauthorized requests',
      () async {
        final StatusSequenceAdapter adapter = StatusSequenceAdapter(
          unauthorizedResponses: 2,
        );
        final Dio dio = Dio()..httpClientAdapter = adapter;
        final Completer<Either<Failure, Unit>> refreshCompleter =
            Completer<Either<Failure, Unit>>();
        int refreshCallCount = 0;
        dio.interceptors.add(
          TokenManagerInterceptor(
            dio: dio,
            getStoredAccessTokenUseCase: () async => const Right('old-token'),
            refreshAccessTokenUseCase: ({required CancelToken cancelToken}) {
              refreshCallCount++;
              return refreshCompleter.future;
            },
          ),
        );
        final DioHelper helper = DioHelper(dio: dio);

        final Future<Either<Failure, Response<dynamic>>> firstRequest = helper
            .get<dynamic>(
              url: 'https://example.test/first',
              jwt: JwtType.stored,
            );
        final Future<Either<Failure, Response<dynamic>>> secondRequest = helper
            .get<dynamic>(
              url: 'https://example.test/second',
              jwt: JwtType.stored,
            );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(refreshCallCount, 1);
        refreshCompleter.complete(const Right(unit));
        final List<Either<Failure, Response<dynamic>>> results =
            await Future.wait(<Future<Either<Failure, Response<dynamic>>>>[
              firstRequest,
              secondRequest,
            ]);

        expect(
          results.every(
            (Either<Failure, Response<dynamic>> result) => result.isRight(),
          ),
          isTrue,
        );
        expect(refreshCallCount, 1);
        expect(adapter.requests, hasLength(4));
        dio.close(force: true);
      },
    );

    test(
      'does not replay a multipart request after an unauthorized response',
      () async {
        final StatusSequenceAdapter adapter = StatusSequenceAdapter(
          unauthorizedResponses: 1,
        );
        final Dio dio = Dio()..httpClientAdapter = adapter;
        int refreshCallCount = 0;
        dio.interceptors.add(
          TokenManagerInterceptor(
            dio: dio,
            getStoredAccessTokenUseCase: () async => const Right('old-token'),
            refreshAccessTokenUseCase:
                ({required CancelToken cancelToken}) async {
                  refreshCallCount++;
                  return const Right(unit);
                },
          ),
        );
        final DioHelper helper = DioHelper(dio: dio);

        final Either<Failure, Response<dynamic>> result = await helper
            .post<dynamic>(
              url: 'https://example.test/upload',
              data: FormData.fromMap(<String, String>{'name': 'item'}),
              jwt: JwtType.stored,
            );

        expect(result.isLeft(), isTrue);
        expect(refreshCallCount, 0);
        expect(adapter.requests, hasLength(1));
        dio.close(force: true);
      },
    );
  });
}

class StatusSequenceAdapter implements HttpClientAdapter {
  StatusSequenceAdapter({this.unauthorizedResponses = 0});

  final int unauthorizedResponses;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final bool unauthorized = requests.length <= unauthorizedResponses;
    return ResponseBody.fromString(
      jsonEncode(<String, Object>{'ok': !unauthorized}),
      unauthorized ? 401 : 200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
