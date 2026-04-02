import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

class RefreshTokenRemoteDataSourceImplementation
    implements RefreshTokenRemoteDataSourceAbstraction {
  final RefreshTokenHelper refreshTokenHelper;

  RefreshTokenRemoteDataSourceImplementation({
    required this.refreshTokenHelper,
  });

  @override
  Future<RefreshTokenResultModel> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, RefreshTokenResultModel> result =
        await refreshTokenHelper.refreshToken(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (RefreshTokenResultModel refreshTokenResultModel) =>
          refreshTokenResultModel,
    );
  }
}
