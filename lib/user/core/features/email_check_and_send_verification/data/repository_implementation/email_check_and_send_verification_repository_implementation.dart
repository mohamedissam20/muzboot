import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../error/app_error.dart';
import '../../domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import '../data_source/email_check_and_send_verification_remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRepositoryImplementation extends EmailCheckAndSendVerificationRepositoryAbstraction {
  final EmailCheckAndSendVerificationRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  EmailCheckAndSendVerificationRepositoryImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, bool>> checkEmailExistence({required String email, required CancelToken cancelToken}) async {
    final Either<AppError, bool> result = await remoteDataSourceAbstraction.checkEmailExistence(email: email, cancelToken: cancelToken);
    return result.fold((AppError failure) => Left(failure), (bool isExists) => Right(isExists));
  }

  @override
  Future<Either<AppError, String>> sendEmailVerification({required String email, required CancelToken cancelToken}) async {
    final Either<AppError, String> result = await remoteDataSourceAbstraction.sendEmailVerification(email: email, cancelToken: cancelToken);
    return result.fold((AppError failure) => Left(failure), (String sms) => Right(sms));
  }

  @override
  Future<Either<AppError, Unit>> sendResetPasswordEmail({required String email, required CancelToken cancelToken}) async {
    final Either<AppError, Unit> result = await remoteDataSourceAbstraction.sendResetPasswordEmail(email: email, cancelToken: cancelToken);
    return result.fold((AppError failure) => Left(failure), (Unit unit) => Right(unit));
  }
}
