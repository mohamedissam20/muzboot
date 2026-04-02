import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/data/data_source/check_email_existence_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/domain/repository_abstraction/check_email_existence_repo_abstraction.dart';

class CheckEmailExistenceRepoImplementation
    implements CheckEmailExistenceRepoAbstraction {
  final CheckEmailExistenceRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  CheckEmailExistenceRepoImplementation({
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
}
