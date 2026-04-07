import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/data/data_source/deletes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/repository_abstraction/deletes_repo_abstraction.dart';

class DeletesRepoImplementation implements DeletesRepoAbstraction {
  final DeletesRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  DeletesRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteAuthAccount(
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteFakeImage(
        accessToken: accessToken,
        fullPath: fullPath,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteDocument({
    required String accessToken,
    required String documentPath,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction.deleteDocument(
        accessToken: accessToken,
        documentPath: documentPath,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
