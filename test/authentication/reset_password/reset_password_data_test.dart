import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/features/authentication/reset_password/data/data.dart';
import 'package:shopping/user/features/authentication/reset_password/domain/domain.dart';

import 'reset_password_test_fakes.dart';

void main() {
  group('Reset Password remote data source', () {
    late Dio dio;
    late RecordingResetPasswordHttpClientAdapter adapter;
    late RemoteDataSourceImplementation dataSource;

    setUp(() {
      adapter = RecordingResetPasswordHttpClientAdapter();
      dio = Dio()..httpClientAdapter = adapter;
      dataSource = RemoteDataSourceImplementation(
        dioHelper: DioHelper(dio: dio),
      );
    });

    tearDown(() => dio.close(force: true));

    test('posts the Firebase reset request without an auth header', () async {
      final Map<String, dynamic> data = <String, dynamic>{
        'requestType': 'PASSWORD_RESET',
        'email': 'person@example.test',
      };

      final Either<Failure, Response> result = await dataSource
          .sendResetPasswordEmail(data: data, cancelToken: CancelToken());

      expect(result.isRight(), isTrue);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.uri.host,
        'identitytoolkit.googleapis.com',
      );
      expect(adapter.requests.single.uri.path, '/v1/accounts:sendOobCode');
      expect(
        adapter.requests.single.uri.queryParameters['key'],
        SecureApiKeys.wepApiKey,
      );
      expect(adapter.requests.single.data, data);
      expect(adapter.requests.single.headers['Authorization'], isNull);
    });

    test('maps Firebase HTTP failures through DioHelper', () async {
      adapter.statusCode = 503;
      adapter.responseData = <String, Object?>{
        'error': <String, Object?>{'message': 'SERVICE_UNAVAILABLE'},
      };

      final Either<Failure, Response> result = await dataSource
          .sendResetPasswordEmail(
            data: <String, dynamic>{'email': 'person@example.test'},
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<ServiceUnavailableFailure>(),
      );
      expect(adapter.requests, hasLength(1));
    });

    test(
      'does not reach Dio when its request token is already cancelled',
      () async {
        final CancelToken cancelToken = CancelToken()..cancel('cancelled');

        final Either<Failure, Response> result = await dataSource
            .sendResetPasswordEmail(
              data: <String, dynamic>{'email': 'person@example.test'},
              cancelToken: cancelToken,
            );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          isA<CancelledRequestFailure>(),
        );
        expect(adapter.requests, isEmpty);
      },
    );
  });

  group('Reset Password repository', () {
    test('builds the request, validates success, and returns Unit', () async {
      final FakeResetPasswordRemoteDataSource remoteDataSource =
          FakeResetPasswordRemoteDataSource()
            ..responseData = <String, Object?>{'email': 'person@example.test'};
      final ResetPasswordRepositoryImplementation repository =
          ResetPasswordRepositoryImplementation(
            remoteDataSourceAbstraction: remoteDataSource,
          );
      final CancelToken cancelToken = CancelToken();

      final Either<Failure, Unit> result = await repository
          .sendResetPasswordEmail(
            email: 'person@example.test',
            cancelToken: cancelToken,
          );

      expect(result, const Right(unit));
      expect(remoteDataSource.requests.single, <String, dynamic>{
        'requestType': 'PASSWORD_RESET',
        'email': 'person@example.test',
      });
      expect(remoteDataSource.cancelTokens.single, same(cancelToken));
    });

    test('preserves a remote Failure unchanged', () async {
      final UnknownFailure failure = const UnknownFailure(
        message: 'Firebase unavailable',
      );
      final FakeResetPasswordRemoteDataSource remoteDataSource =
          FakeResetPasswordRemoteDataSource()..failure = failure;
      final ResetPasswordRepositoryImplementation repository =
          ResetPasswordRepositoryImplementation(
            remoteDataSourceAbstraction: remoteDataSource,
          );

      final Either<Failure, Unit> result = await repository
          .sendResetPasswordEmail(
            email: 'person@example.test',
            cancelToken: CancelToken(),
          );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(failure),
      );
    });

    test(
      'returns InvalidResponseFailure for malformed Firebase success data',
      () async {
        final FakeResetPasswordRemoteDataSource remoteDataSource =
            FakeResetPasswordRemoteDataSource();
        final ResetPasswordRepositoryImplementation repository =
            ResetPasswordRepositoryImplementation(
              remoteDataSourceAbstraction: remoteDataSource,
            );
        final List<Object?> malformedResponses = <Object?>[
          null,
          'unexpected response',
          <String, Object?>{},
          <String, Object?>{'email': 10},
          <String, Object?>{'email': ''},
          <String, Object?>{
            'email': 'person@example.test',
            'requestType': 'VERIFY_EMAIL',
          },
          <String, Object?>{'email': 'person@example.test', 'requestType': 12},
        ];

        for (final Object? responseBody in malformedResponses) {
          remoteDataSource.responseData = responseBody;

          final Either<Failure, Unit> result = await repository
              .sendResetPasswordEmail(
                email: 'person@example.test',
                cancelToken: CancelToken(),
              );

          expect(result.isLeft(), isTrue);
          expect(
            result.swap().getOrElse(() => throw StateError('Expected failure')),
            isA<InvalidResponseFailure>(),
          );
        }
        expect(remoteDataSource.requests, hasLength(malformedResponses.length));
      },
    );
  });

  test(
    'SendResetPasswordEmailUseCase forwards the repository result and token',
    () async {
      final FakeResetPasswordRepository repository =
          FakeResetPasswordRepository()..results.add(const Right(unit));
      final SendResetPasswordEmailUseCase useCase =
          SendResetPasswordEmailUseCase(
            resetPasswordRepositoryAbstraction: repository,
          );
      final CancelToken cancelToken = CancelToken();

      final Either<Failure, Unit> result = await useCase.call(
        email: 'person@example.test',
        cancelToken: cancelToken,
      );

      expect(result, const Right(unit));
      expect(repository.sentEmails, <String>['person@example.test']);
      expect(repository.cancelTokens.single, same(cancelToken));
    },
  );
}
