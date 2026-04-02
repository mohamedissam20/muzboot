import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_user_data/domain/repository_abstraction/get_user_data_repo_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class GetUserDataRepoImplementation implements GetUserDataRepoAbstraction {
  final GetUserDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  GetUserDataRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, UserEntity>> getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final UserModel result = await remoteDataSourceAbstraction.getUserData(
        userId: userId,
        accessToken: accessToken,
        cancelToken: cancelToken,
      );
      return Right(
        UserEntity(
          firstname: result.firstname,
          lastname: result.lastname,
          phone: result.phone,
          email: result.email,
          lat: result.lat,
          lng: result.lng,
          id: result.id,
          writtenLocation: result.writtenLocation,
          image: result.image,
          pin: result.pin,
          countryKey: result.countryKey,
          countryCode: result.countryCode,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
