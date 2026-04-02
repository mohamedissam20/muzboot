import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/data/data_source/delete_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/models/delete_account_model.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/network/delete_account_helper.dart';

class DeleteAccountRemoteDataSourceImplementation
    implements DeleteAccountRemoteDataSourceAbstraction {
  final DeleteAccountHelper helper;

  DeleteAccountRemoteDataSourceImplementation({required this.helper});

  @override
  Future<Unit> deleteAccount({
    required DeleteAccountModel model,
    required CancelToken cancelToken,
  }) async {
    // 1. Delete Images
    if (model.isBrand) {
      if (model.mainImagePath != null) {
        await _deleteImage(
          fullPath: model.mainImagePath!,
          accessToken: model.accessToken,
          cancelToken: cancelToken,
        );
      }
      if (model.coverImagePath != null) {
        await _deleteImage(
          fullPath: model.coverImagePath!,
          accessToken: model.accessToken,
          cancelToken: cancelToken,
        );
      }
    } else {
      if (model.userImagePath != null) {
        await _deleteImage(
          fullPath: model.userImagePath!,
          accessToken: model.accessToken,
          cancelToken: cancelToken,
        );
      }
    }

    // 2. Delete Auth Account
    final Either<Failure, Unit> authResult = await helper.deleteAuthAccount(
      accessToken: model.accessToken,
      cancelToken: cancelToken,
    );

    return authResult.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  Future<void> _deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await helper.deleteImage(
      fullPath: fullPath,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );

    result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => null,
    );
  }
}
