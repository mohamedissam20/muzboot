import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_auth_account/data/data_source/delete_auth_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_auth_account/domain/repository_abstraction/delete_auth_account_repo_abstraction.dart';

class DeleteAuthAccountRepoImplementation
    implements DeleteAuthAccountRepoAbstraction {
  final DeleteAuthAccountRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  DeleteAuthAccountRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction
          .deleteAuthAccount(
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
