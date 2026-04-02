import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/data/data_source/delete_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/models/delete_account_model.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/repository_abstraction/delete_account_repository_abstraction.dart';

class DeleteAccountRepoImplementation implements DeleteAccountRepoAbstraction {
  final DeleteAccountRemoteDataSourceAbstraction remoteDataSource;

  DeleteAccountRepoImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Unit>> deleteAccount({
    required DeleteAccountModel model,
    required CancelToken cancelToken,
  }) async {
    try {
      await remoteDataSource.deleteAccount(
        model: model,
        cancelToken: cancelToken,
      );
      return const Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
