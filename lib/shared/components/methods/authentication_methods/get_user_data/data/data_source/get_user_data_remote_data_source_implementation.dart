import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_user_data/network/get_user_data_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class GetUserDataRemoteDataSourceImplementation
    implements GetUserDataRemoteDataSourceAbstraction {
  final GetUserDataHelper getUserDataHelper;

  GetUserDataRemoteDataSourceImplementation({required this.getUserDataHelper});

  @override
  Future<UserModel> getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserModel> result = await getUserDataHelper
        .getUserData(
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
