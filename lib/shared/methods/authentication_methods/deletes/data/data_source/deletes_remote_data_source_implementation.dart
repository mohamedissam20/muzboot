import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/data/data_source/deletes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/network/deletes_helper.dart';

class DeletesRemoteDataSourceImplementation
    implements DeletesRemoteDataSourceAbstraction {
  final DeletesHelper deletesHelper;

  DeletesRemoteDataSourceImplementation({required this.deletesHelper});

  @override
  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deletesHelper.deleteAuthAccount(
      accessToken: accessToken,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deletesHelper.deleteImage(
      accessToken: accessToken,
      fullPath: fullPath,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deletesHelper
        .deleteDocumentAccount(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
