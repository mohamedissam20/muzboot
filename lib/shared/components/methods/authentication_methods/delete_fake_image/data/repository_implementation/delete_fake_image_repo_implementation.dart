import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_image/data/data_source/delete_fake_image_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_image/domain/repository_abstraction/delete_fake_image_repo_abstraction.dart';

class DeleteFakeImageRepoImplementation
    implements DeleteFakeImageRepoAbstraction {
  final DeleteFakeImageRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  DeleteFakeImageRepoImplementation({
    required this.remoteDataSourceAbstraction,
  });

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
}
