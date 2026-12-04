import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data.dart';
import 'package:shopping/user/features/authentication/reset_password/data/data.dart'
    as reset_password;
import 'package:shopping/user/features/check_phone_and_send_verification/data/data_source/remote/remote_data_source_abstraction.dart'
    as phone_data;
import 'package:shopping/user/features/check_phone_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';

void main() {
  group('email and password reset repositories', () {
    test('checks existence with the configured Firestore query', () async {
      final remote = EmailRemoteDataSourceFake();
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkEmailExistence(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(
        result.getOrElse(() => throw StateError('expected result')),
        isFalse,
      );
      expect(remote.existenceData, {
        'structuredQuery': {
          'from': [
            {'collectionId': ServerEndPoints.usersCollection},
          ],
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': UserModel.emailEndPoint},
              'op': 'EQUAL',
              'value': {'stringValue': 'person@example.test'},
            },
          },
        },
      });
    });

    test(
      'reports an email as existing when Firestore returns a document',
      () async {
        final remote = EmailRemoteDataSourceFake()
          ..existenceResult = Right(
            createResponse([
              {
                'document': {'name': 'users/user-1'},
              },
            ]),
          );
        final repository =
            EmailCheckAndSendVerificationRepositoryImplementation(
              remoteDataSourceAbstraction: remote,
            );

        final result = await repository.checkEmailExistence(
          email: 'person@example.test',
          cancelToken: CancelToken(),
        );

        expect(
          result.getOrElse(() => throw StateError('expected result')),
          isTrue,
        );
      },
    );

    test(
      'creates a six-digit code and maps it into the email template',
      () async {
        final EmailRemoteDataSourceFake remote = EmailRemoteDataSourceFake();
        final repository =
            EmailCheckAndSendVerificationRepositoryImplementation(
              remoteDataSourceAbstraction: remote,
            );

        final result = await repository.sendEmailVerification(
          email: 'person@example.test',
          cancelToken: CancelToken(),
        );

        final code = result.getOrElse(() => throw StateError('expected code'));
        final data = remote.sentData!;
        final templateParams = data['template_params'] as Map<String, dynamic>;
        expect(code, matches(RegExp(r'^\d{6}$')));
        expect(templateParams['message'], code);
        expect(templateParams['to_email'], 'person@example.test');
      },
    );

    test('malformed Firestore payload returns a typed failure', () async {
      final remote = EmailRemoteDataSourceFake()
        ..existenceResult = Right(createResponse({'unexpected': true}));
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkEmailExistence(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test('malformed Firestore list entries return a typed failure', () async {
      final remote = EmailRemoteDataSourceFake()
        ..existenceResult = Right(createResponse(['invalid']));
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkEmailExistence(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test('a malformed Firestore document returns a typed failure', () async {
      final remote = EmailRemoteDataSourceFake()
        ..existenceResult = Right(
          createResponse([
            {'document': null},
          ]),
        );
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkEmailExistence(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test(
      'valid document entries do not hide later malformed entries',
      () async {
        final remote = EmailRemoteDataSourceFake()
          ..existenceResult = Right(
            createResponse([
              {
                'document': {'name': 'users/user-1'},
              },
              {'document': null},
            ]),
          );
        final repository =
            EmailCheckAndSendVerificationRepositoryImplementation(
              remoteDataSourceAbstraction: remote,
            );

        final result = await repository.checkEmailExistence(
          email: 'person@example.test',
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('expected failure')),
          isA<InvalidResponseFailure>(),
        );
      },
    );

    test('preserves a remote existence-check failure', () async {
      const failure = UnknownFailure(message: 'offline');
      final remote = EmailRemoteDataSourceFake()
        ..existenceResult = const Left(failure);
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkEmailExistence(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        same(failure),
      );
    });

    test('preserves an EmailJS send failure', () async {
      const failure = UnknownFailure(message: 'provider unavailable');
      final remote = EmailRemoteDataSourceFake()
        ..sendEmailResult = const Left(failure);
      final repository = EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.sendEmailVerification(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        same(failure),
      );
    });

    test('rejects a non-OK EmailJS response body', () async {
      final EmailRemoteDataSourceFake remote = EmailRemoteDataSourceFake()
        ..sendEmailResult = Right(createResponse('accepted'));
      final EmailCheckAndSendVerificationRepositoryImplementation repository =
          EmailCheckAndSendVerificationRepositoryImplementation(
            remoteDataSourceAbstraction: remote,
          );

      final Either<Failure, String> result = await repository
          .sendEmailVerification(
            email: 'person@example.test',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });

    test(
      'sends the Firebase password-reset request and returns Unit',
      () async {
        final ResetPasswordRemoteDataSourceFake remote =
            ResetPasswordRemoteDataSourceFake();
        final reset_password.ResetPasswordRepositoryImplementation repository =
            reset_password.ResetPasswordRepositoryImplementation(
              remoteDataSourceAbstraction: remote,
            );

        final result = await repository.sendResetPasswordEmail(
          email: 'person@example.test',
          cancelToken: CancelToken(),
        );

        expect(
          result.getOrElse(() => throw StateError('expected result')),
          unit,
        );
        expect(remote.requestData, {
          'requestType': 'PASSWORD_RESET',
          'email': 'person@example.test',
        });
      },
    );

    test('preserves a Firebase password-reset failure', () async {
      const failure = UnknownFailure(message: 'Firebase unavailable');
      final ResetPasswordRemoteDataSourceFake remote =
          ResetPasswordRemoteDataSourceFake()
        ..resetPasswordResult = const Left(failure);
      final reset_password.ResetPasswordRepositoryImplementation repository =
          reset_password.ResetPasswordRepositoryImplementation(
            remoteDataSourceAbstraction: remote,
          );

      final result = await repository.sendResetPasswordEmail(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        same(failure),
      );
    });
  });

  group('phone verification repository', () {
    test(
      'normalizes recipient and puts the generated code in the request',
      () async {
        final remote = PhoneRemoteDataSourceFake();
        final repository =
            PhoneCheckAndSendVerificationRepositoryImplementation(
              remoteDataSourceAbstraction: remote,
            );

        final result = await repository.sendPhoneVerification(
          fullPhoneNumberWithPlusAndCountryKey: '+201069784231',
          cancelToken: CancelToken(),
        );

        final code = result.getOrElse(() => throw StateError('expected code'));
        final data = remote.sentData!;
        expect(code, matches(RegExp(r'^\d{6}$')));
        expect(data['phone_number_or_group_id'], '201069784231');
        expect(data['is_group'], isFalse);
        expect(data['message'], 'the code is -> $code');
      },
    );

    test('malformed Firestore payload returns a typed failure', () async {
      final remote = PhoneRemoteDataSourceFake()
        ..existenceResponseData = {'unexpected': true};
      final repository = PhoneCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction: remote,
      );

      final result = await repository.checkPhoneExistence(
        fullPhoneNumberWithPlusAndCountryKey: '+201069784231',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    });
  });
}

Response createResponse(Object? data) => Response(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
);

class EmailRemoteDataSourceFake extends RemoteDataSourceAbstraction {
  Either<Failure, Response> existenceResult = Right(
    createResponse(<dynamic>[]),
  );
  Either<Failure, Response> sendEmailResult = Right(createResponse('OK'));
  Map<String, dynamic>? existenceData;
  Map<String, dynamic>? sentData;

  @override
  Future<Either<Failure, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    existenceData = data;
    return existenceResult;
  }

  @override
  Future<Either<Failure, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    sentData = data;
    return sendEmailResult;
  }

}

class ResetPasswordRemoteDataSourceFake
    extends reset_password.RemoteDataSourceAbstraction {
  Either<Failure, Response> resetPasswordResult = Right(
    createResponse({
      'email': 'person@example.test',
      'requestType': 'PASSWORD_RESET',
    }),
  );
  Map<String, dynamic>? requestData;

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    requestData = data;
    return resetPasswordResult;
  }
}

class PhoneRemoteDataSourceFake
    implements phone_data.RemoteDataSourceAbstraction {
  Object? existenceResponseData = <dynamic>[];
  Map<String, dynamic>? sentData;

  @override
  Future<Either<Failure, Response>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(createResponse(existenceResponseData));

  @override
  Future<Either<Failure, Response>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required String smsCode,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    sentData = data;
    return Right(createResponse({'status': 'sent'}));
  }
}
