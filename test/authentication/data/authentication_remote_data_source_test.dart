import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/remote/refresh_token_remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_transport_failures.dart';
import 'package:shopping/user/core/failures/network_failures/http/server_error_failures.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_implementation.dart';

void main() {
  late Dio dio;
  late RecordingAuthenticationAdapter adapter;
  late DioHelper dioHelper;
  late AuthenticationRemoteDataSourceImplementation dataSource;

  setUp(() {
    adapter = RecordingAuthenticationAdapter();
    dio = Dio()..httpClientAdapter = adapter;
    dioHelper = DioHelper(dio: dio);
    dataSource = AuthenticationRemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );
  });

  tearDown(() => dio.close(force: true));

  test(
    'login posts credentials with password grant and stored API key mode',
    () async {
      final Either<Failure, Response> result = await dataSource.login(
        email: 'person@example.test',
        password: 'test-password',
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(result.isRight(), isTrue);
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/v1/token');
      expect(request.uri.queryParameters, <String, String>{
        'grant_type': 'password',
      });
      expect(request.data, <String, String>{
        'email': 'person@example.test',
        'password': 'test-password',
      });
      expect(request.extra[DioHelper.jwtExtraKey], JwtType.non);
      expect(request.extra[DioHelper.apiKeyExtraKey], ApiKeyType.stored);
    },
  );

  test(
    'signup posts email, password, and initial metadata to the signup endpoint',
    () async {
      await dataSource.createAccount(
        email: 'new@example.test',
        password: 'test-password',
        registrationAttemptId: 'registration-attempt-1',
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/v1/signup');
      expect(request.data, <String, dynamic>{
        'email': 'new@example.test',
        'password': 'test-password',
        'data': <String, dynamic>{
          'remote_preferences': <String, bool>{
            'basic_info_skipped': false,
            'at_least_one_location_skipped': false,
          },
          'registration_attempt_id': 'registration-attempt-1',
        },
      });
      expect(request.extra[DioHelper.jwtExtraKey], JwtType.non);
    },
  );

  test('anonymous signup sends an empty JSON object', () async {
    await dataSource.signInAnonymously(cancelToken: CancelToken());

    final RequestOptions request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/auth/v1/signup');
    expect(request.data, <String, dynamic>{});
    expect(request.extra[DioHelper.jwtExtraKey], JwtType.non);
  });

  test('resend confirmation sends signup type and optional redirect', () async {
    await dataSource.resendSignupConfirmation(
      email: 'person@example.test',
      redirectTo: 'shopping://verified',
      cancelToken: CancelToken(),
    );

    final RequestOptions request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/auth/v1/resend');
    expect(request.uri.queryParameters, <String, String>{
      'redirect_to': 'shopping://verified',
    });
    expect(request.data, <String, String>{
      'type': 'signup',
      'email': 'person@example.test',
    });
  });

  test(
    'OTP verification sends the exact email, token, and requested type',
    () async {
      await dataSource.verifyOtp(
        email: 'person@example.test',
        otp: '123456',
        type: 'recovery',
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/v1/verify');
      expect(request.data, <String, String>{
        'email': 'person@example.test',
        'token': '123456',
        'type': 'recovery',
      });
    },
  );

  test('password recovery sends email and optional redirect', () async {
    await dataSource.requestPasswordRecovery(
      email: 'person@example.test',
      redirectTo: 'shopping://reset-password',
      cancelToken: CancelToken(),
    );

    final RequestOptions request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/auth/v1/recover');
    expect(request.uri.queryParameters, <String, String>{
      'redirect_to': 'shopping://reset-password',
    });
    expect(request.data, <String, String>{'email': 'person@example.test'});
  });

  test(
    'password update uses the special access token and stored API key',
    () async {
      await dataSource.resetPassword(
        password: 'new-test-password',
        accessToken: 'recovery-access-token',
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.uri.path, '/auth/v1/user');
      expect(request.data, <String, String>{'password': 'new-test-password'});
      expect(request.extra[DioHelper.jwtExtraKey], JwtType.special);
      expect(request.extra[DioHelper.tokenExtraKey], 'recovery-access-token');
      expect(request.extra[DioHelper.apiKeyExtraKey], ApiKeyType.stored);
    },
  );

  test(
    'refresh uses the refresh-token grant and excludes itself from retries',
    () async {
      final RefreshTokenRemoteDataSourceImplementation refreshTokenDataSource =
          RefreshTokenRemoteDataSourceImplementation(dioHelper: dioHelper);
      await refreshTokenDataSource.refreshSession(
        refreshToken: 'test-refresh-token',
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/v1/token');
      expect(request.uri.queryParameters, <String, String>{
        'grant_type': 'refresh_token',
      });
      expect(request.data, <String, String>{
        'refresh_token': 'test-refresh-token',
      });
      expect(request.extra[DioHelper.jwtExtraKey], JwtType.non);
      expect(request.extra[DioHelper.refreshSessionRequestExtraKey], isTrue);
    },
  );

  test(
    'local logout sends scope=local with the stored access token mode',
    () async {
      final Either<Failure, Unit> result = await dataSource.logout(
        cancelToken: CancelToken(),
      );

      final RequestOptions request = adapter.requests.single;
      expect(result.isRight(), isTrue);
      expect(request.method, 'POST');
      expect(request.uri.path, '/auth/v1/logout');
      expect(request.uri.queryParameters, <String, String>{'scope': 'local'});
      expect(request.extra[DioHelper.jwtExtraKey], JwtType.stored);
    },
  );

  test(
    'maps Supabase missing-refresh-token response to typed expiry failure',
    () async {
      adapter.replies.add(
        AdapterReply(
          statusCode: 400,
          body: <String, Object?>{
            'code': 'refresh_token_not_found',
            'message': 'Refresh token not found',
          },
        ),
      );

      final RefreshTokenRemoteDataSourceImplementation refreshTokenDataSource =
          RefreshTokenRemoteDataSourceImplementation(dioHelper: dioHelper);
      final Either<Failure, Response> result = await refreshTokenDataSource
          .refreshSession(
            refreshToken: 'stale-refresh-token',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected refresh failure'),
        ),
        isA<RefreshTokenInvalidFailure>(),
      );
    },
  );

  test('maps an already-used refresh token but preserves unrelated provider errors', () async {
    adapter.replies.add(
      AdapterReply(
        statusCode: 400,
        body: <String, Object?>{'code': 'refresh_token_already_used'},
      ),
    );
    final RefreshTokenRemoteDataSourceImplementation refreshTokenDataSource =
        RefreshTokenRemoteDataSourceImplementation(dioHelper: dioHelper);
    final Either<Failure, Response> rotatedResult = await refreshTokenDataSource
        .refreshSession(
          refreshToken: 'used-refresh-token',
          cancelToken: CancelToken(),
        );

    adapter.replies.add(
      AdapterReply(
        statusCode: 400,
        body: <String, Object?>{'code': 'invalid_request'},
      ),
    );
    final Either<Failure, Response> otherResult = await refreshTokenDataSource
        .refreshSession(
          refreshToken: 'other-refresh-token',
          cancelToken: CancelToken(),
        );

    expect(
      rotatedResult.swap().getOrElse(
        () => throw StateError('Expected failure'),
      ),
      isA<RefreshTokenInvalidFailure>(),
    );
    expect(otherResult.isLeft(), isTrue);
    expect(
      otherResult.swap().getOrElse(() => throw StateError('Expected failure')),
      isNot(isA<RefreshTokenInvalidFailure>()),
    );
  });

  test('preserves centralized service failures from DioHelper', () async {
    adapter.replies.add(
      AdapterReply(
        statusCode: 503,
        body: <String, Object?>{'message': 'temporarily unavailable'},
      ),
    );

    final Either<Failure, Response> result = await dataSource.login(
      email: 'person@example.test',
      password: 'test-password',
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('Expected failure')),
      isA<ServiceUnavailableFailure>(),
    );
  });

  test('already-cancelled requests do not reach the adapter', () async {
    final CancelToken cancelToken = CancelToken()..cancel('test cancellation');

    final Either<Failure, Response> result = await dataSource.login(
      email: 'person@example.test',
      password: 'test-password',
      cancelToken: cancelToken,
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('Expected cancellation')),
      isA<CancelledRequestFailure>(),
    );
    expect(adapter.requests, isEmpty);
  });
}

class AdapterReply {
  final int statusCode;
  final Object? body;

  const AdapterReply({required this.statusCode, required this.body});
}

class RecordingAuthenticationAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  final List<AdapterReply> replies = <AdapterReply>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final AdapterReply reply = replies.isEmpty
        ? const AdapterReply(statusCode: 200, body: <String, Object?>{})
        : replies.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
