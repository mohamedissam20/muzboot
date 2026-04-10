import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../failures/failure_mapper.dart';
import '../data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRepositoryImplementation
    extends EmailCheckAndSendVerificationRepositoryAbstraction {
  final EmailCheckAndSendVerificationRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  EmailCheckAndSendVerificationRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    try {
      final bool result = await remoteDataSourceAbstraction.checkEmailExistence(
        email: email,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    try {
      final String result = await remoteDataSourceAbstraction
          .sendEmailVerification(email: email, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction
          .sendResetPasswordEmail(email: email, cancelToken: cancelToken);
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
