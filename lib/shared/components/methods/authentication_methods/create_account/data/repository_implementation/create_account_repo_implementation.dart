import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/data/data_source/create_account_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

class CreateAccountRepoImplementation implements CreateAccountRepoAbstraction {
  final CreateAccountRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  CreateAccountRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final UserModel userModel = UserModel(
      firstname: user.firstname,
      lastname: user.lastname,
      phone: user.phone,
      email: user.email,
      lat: user.lat,
      lng: user.lng,
      id: user.id,
      writtenLocation: user.writtenLocation,
      image: user.image,
      pin: user.pin,
      countryKey: user.countryKey,
      countryCode: user.countryCode,
    );

    try {
      final LoginOrSignUpResultModel result = await remoteDataSourceAbstraction
          .createAccount(
            user: userModel,
            password: password,
            image: image,
            cancelToken: cancelToken,
          );

      return Right(
        LoginOrSignUpResultEntity(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
          createdId: result.createdId,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
