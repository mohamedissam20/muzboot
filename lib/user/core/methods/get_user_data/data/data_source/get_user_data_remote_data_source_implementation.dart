import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/core/methods/get_user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/methods/get_user_data/network/get_user_data_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user_model.dart';

class GetUserDataRemoteDataSourceImplementation
    extends GetUserDataRemoteDataSourceAbstraction {
  final GetUserDataHelper getUserDataHelper;
  GetUserDataRemoteDataSourceImplementation({required this.getUserDataHelper});

  @override
  Future<List<AddressHeadersAbstractClass>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<AddressHeadersAbstractClass>> result =
        await getUserDataHelper.getLikes(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<AddressHeadersAbstractClass> likes) => likes,
    );
  }

  @override
  Future<UserModel> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserModel> result = await getUserDataHelper.getUser(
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
