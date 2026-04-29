import 'package:shopping/user/core/error/app_error.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/emtities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../data_source/create_account_remote_data_source_abstraction.dart';

class CreateAccountRepoImplementation implements CreateAccountRepoAbstraction {
  final CreateAccountRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  CreateAccountRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, LoginOrSignUpResultEntity>> createAccount({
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

    final result = await remoteDataSourceAbstraction.createAccount(
      user: userModel,
      password: password,
      image: image,
      cancelToken: cancelToken,
    );
    return result.fold(
      (error) => Left(error),
      (result) => Right(
        LoginOrSignUpResultEntity(
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
          createdId: result.createdId,
        ),
      ),
    );
  }
}
