import 'package:shopping/user/core/failures/failure.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

import '../data_source/create_account_remote_data_source_abstraction.dart';

class CreateAccountRepoImplementation implements CreateAccountRepoAbstraction {
  final CreateAccountRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  CreateAccountRepoImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": user.email,
      "password": password,
      "returnSecureToken": true,
    };

    final result = await remoteDataSourceAbstraction.createAccount(
      data: data,
      image: image,
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (Response response) async {
      final LoginOrSignUpResultModel loginModel =
          LoginOrSignUpResultModel.fromJson(response.data);
      if (image != null) {
        final Either<Failure, String>
        result = await sharedRepositoryImplementationMethods.uploadImage(
          fullPath:
              "${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}/${image.path}",
          image: image,
          cancelToken: cancelToken,
        );

        return await result.fold((Failure failure) => Left(failure), (
          String imageUrl,
        ) async {
          final Map<String, dynamic> data = {
            "fields": {
              UserModel.emailEndPoint: FirestoreMapper.firestoreValue(
                user.email,
              ),
              UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
                user.firstname,
              ),
              UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
                user.lastname,
              ),
              UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(
                user.phone,
              ),
              UserModel.idEndPoint: FirestoreMapper.firestoreValue(
                loginModel.createdId,
              ),
              UserModel.pinEndPoint: FirestoreMapper.firestoreValue(null),
              UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
                user.countryKey,
              ),
              UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
                user.countryCode,
              ),
              UserModel.imageEndPoint: FirestoreMapper.firestoreValue(imageUrl),
              UserModel.latEndPoint: FirestoreMapper.firestoreValue(user.lat),
              UserModel.lngEndPoint: FirestoreMapper.firestoreValue(user.lng),
              UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
                user.writtenLocation,
              ),
            },
          };

          Either<Failure, Response> createAccount = await remoteDataSourceAbstraction.createDocumentUser(
            accessToken: loginModel.accessToken,
            userId: loginModel.createdId,
            data: data,
            cancelToken: cancelToken,
          );

          return await createAccount.fold((Failure failure) => Left(failure),(_){
            final LoginOrSignUpResultEntity loginOrSignUpResultEntity =
            LoginOrSignUpResultEntity(
              accessToken: loginModel.accessToken,
              refreshToken: loginModel.refreshToken,
              createdId: loginModel.createdId,
              imageUrl: imageUrl,
            );

            return Right(loginOrSignUpResultEntity);
          });
        });
      } else {
        Either<Failure, Response> createAccount = await remoteDataSourceAbstraction.createDocumentUser(
          accessToken: loginModel.accessToken,
          userId: loginModel.createdId,
          data: data,
          cancelToken: cancelToken,
        );

        return await createAccount.fold((Failure failure) => Left(failure),(_){
          final LoginOrSignUpResultEntity loginOrSignUpResultEntity = loginModel
              .toEntity();

          return Right(loginOrSignUpResultEntity);
        });
      }
    });
  }
}
