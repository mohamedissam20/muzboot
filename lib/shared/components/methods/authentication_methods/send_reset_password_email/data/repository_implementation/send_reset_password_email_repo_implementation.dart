import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/data/data_source/send_reset_password_email_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/domain/repository_abstraction/send_reset_password_email_repo_abstraction.dart';

class SendResetPasswordEmailRepoImplementation
    implements SendResetPasswordEmailRepoAbstraction {
  final SendResetPasswordEmailRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  SendResetPasswordEmailRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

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
