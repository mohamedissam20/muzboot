import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/repository_implementation/email_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';

void main() {
  group('email verification repository', () {
    test(
      'creates a six-digit code and maps it into the email template',
      () async {
        final remote = _EmailRemoteDataSource();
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
      final remote = _EmailRemoteDataSource()
        ..existenceResponseData = {'unexpected': true};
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
  });

  group('phone verification repository', () {
    test(
      'normalizes recipient and puts the generated code in the request',
      () async {
        final remote = _PhoneRemoteDataSource();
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
      final remote = _PhoneRemoteDataSource()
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

Response _response(Object? data) => Response(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
);

class _EmailRemoteDataSource
    extends EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  Object? existenceResponseData = <dynamic>[];
  Map<String, dynamic>? sentData;

  @override
  Future<Either<Failure, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(_response(existenceResponseData));

  @override
  Future<Either<Failure, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    sentData = data;
    return Right(_response('OK'));
  }

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(_response('OK'));
}

class _PhoneRemoteDataSource
    extends PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  Object? existenceResponseData = <dynamic>[];
  Map<String, dynamic>? sentData;

  @override
  Future<Either<Failure, Response>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(_response(existenceResponseData));

  @override
  Future<Either<Failure, Response>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required String smsCode,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    sentData = data;
    return Right(_response({'status': 'sent'}));
  }
}
