import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/data/data_source/deletes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/network/delete_auth_account_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/network/delete_document_helper.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/network/delete_fake_image_helper.dart';

class DeletesRemoteDataSourceImplementation
    implements DeletesRemoteDataSourceAbstraction {
  final DeleteAuthAccountHelper deleteAuthAccountHelper;
  final DeleteFakeImageHelper deleteFakeImageHelper;
  final DeleteDocumentHelper deleteDocumentHelper;

  DeletesRemoteDataSourceImplementation({
    required this.deleteAuthAccountHelper,
    required this.deleteFakeImageHelper,
    required this.deleteDocumentHelper,
  });

  @override
  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteAuthAccountHelper
        .deleteAuthAccount(accessToken: accessToken, cancelToken: cancelToken);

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
    final Either<Failure, Unit> result = await deleteFakeImageHelper
        .deleteFakeImage(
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
    required String documentPath,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteDocumentHelper
        .deleteDocument(
          accessToken: accessToken,
          documentPath: documentPath,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
