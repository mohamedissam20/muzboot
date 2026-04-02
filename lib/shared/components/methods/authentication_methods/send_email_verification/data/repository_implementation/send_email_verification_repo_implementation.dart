import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/data/data_source/send_email_verification_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/domain/repository_abstraction/send_email_verification_repo_abstraction.dart';

class SendEmailVerificationRepoImplementation
    implements SendEmailVerificationRepoAbstraction {
  final SendEmailVerificationRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  SendEmailVerificationRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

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
}
