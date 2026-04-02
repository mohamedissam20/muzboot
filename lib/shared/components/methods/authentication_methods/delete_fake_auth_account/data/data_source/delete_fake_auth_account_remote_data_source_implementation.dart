import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/data/data_source/delete_fake_auth_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/network/delete_fake_auth_account_helper.dart';

class DeleteFakeAuthAccountRemoteDataSourceImplementation
    implements DeleteFakeAuthAccountRemoteDataSourceAbstraction {
  final DeleteFakeAuthAccountHelper deleteFakeAuthAccountHelper;

  DeleteFakeAuthAccountRemoteDataSourceImplementation({
    required this.deleteFakeAuthAccountHelper,
  });

  @override
  Future<Unit> deleteFakeAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteFakeAuthAccountHelper
        .deleteFakeAuthAccount(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
