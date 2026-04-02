import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_image/data/data_source/delete_fake_image_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_image/network/delete_fake_image_helper.dart';

class DeleteFakeImageRemoteDataSourceImplementation
    implements DeleteFakeImageRemoteDataSourceAbstraction {
  final DeleteFakeImageHelper deleteFakeImageHelper;

  DeleteFakeImageRemoteDataSourceImplementation({
    required this.deleteFakeImageHelper,
  });

  @override
  Future<Unit> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteFakeImageHelper
        .deleteFakeImage(
          fullPath: fullPath,
          cancelToken: cancelToken,
          accessToken: accessToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
