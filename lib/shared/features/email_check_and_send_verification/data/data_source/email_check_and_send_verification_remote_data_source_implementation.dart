import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/network/email_check_and_send_verification_helper.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../failures/failure_mapper.dart';
import 'email_check_and_send_verification_remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRemoteDataSourceImplementation
    extends EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  final EmailCheckAndSendVerificationHelper helper;

  EmailCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.helper,
  });

  @override
  Future<bool> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await helper.checkEmailExistence(
      email: email,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedEmail) => isExistedEmail,
    );
  }

  @override
  Future<String> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await helper
        .postDataToSendEmailVerification(
          email: email,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String smsCode) => smsCode,
    );
  }

  @override
  Future<Unit> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await helper.sendResetPasswordEmail(
      email: email,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
