import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/data/data_source/delete_fake_auth_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/domain/repository_abstraction/delete_fake_auth_account_repo_abstraction.dart';

class DeleteFakeAuthAccountRepoImplementation
    implements DeleteFakeAuthAccountRepoAbstraction {
  final DeleteFakeAuthAccountRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

  DeleteFakeAuthAccountRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> deleteFakeAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction
          .deleteFakeAuthAccount(
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
