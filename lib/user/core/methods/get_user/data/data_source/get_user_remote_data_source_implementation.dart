import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/methods/get_user/data/data_source/get_user_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/methods/get_user/network/get_user_data_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class GetUserRemoteDataSourceImplementation
    implements GetUserRemoteDataSourceAbstraction {
  final GetUserHelper getUserHelper;

  GetUserRemoteDataSourceImplementation({required this.getUserHelper});

  @override
  Future<UserModel> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserModel> result = await getUserHelper
        .getUser(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (UserModel userModel) => userModel,
    );
  }
}
