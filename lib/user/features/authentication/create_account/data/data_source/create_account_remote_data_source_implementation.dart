import 'package:shopping/user/core/error/app_error.dart';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';

import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'create_account_remote_data_source_abstraction.dart';

class CreateAccountRemoteDataSourceImplementation
    implements CreateAccountRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;

  CreateAccountRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  Future<Either<AppError, Unit>> _createDocumentUser({
    required String accessToken,
    required String userId,
    required UserModel userModel,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        UserModel.emailEndPoint: FirestoreMapper.firestoreValue(
          userModel.email,
        ),
        UserModel.firstnameEndPoint: FirestoreMapper.firestoreValue(
          userModel.firstname,
        ),
        UserModel.lastnameEndPoint: FirestoreMapper.firestoreValue(
          userModel.lastname,
        ),
        UserModel.phoneEndPoint: FirestoreMapper.firestoreValue(
          userModel.phone,
        ),
        UserModel.idEndPoint: FirestoreMapper.firestoreValue(userId),
        UserModel.pinEndPoint: FirestoreMapper.firestoreValue(userModel.pin),
        UserModel.countryKeyEndPoint: FirestoreMapper.firestoreValue(
          userModel.countryKey,
        ),
        UserModel.countryCodeEndPoint: FirestoreMapper.firestoreValue(
          userModel.countryCode,
        ),
        UserModel.imageEndPoint: FirestoreMapper.firestoreValue(
          userModel.image,
        ),
        UserModel.latEndPoint: FirestoreMapper.firestoreValue(userModel.lat),
        UserModel.lngEndPoint: FirestoreMapper.firestoreValue(userModel.lng),
        UserModel.writtenLocationEndPoint: FirestoreMapper.firestoreValue(
          userModel.writtenLocation,
        ),
      },
    };

    final Either<AppError, Response> result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}",
      data: data,
      accessToken: SpecialAccessToken(accessToken),
      queryParameters: {"documentId": userId},
      cancelToken: cancelToken,
    );
    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<AppError, LoginOrSignUpResultModel>> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": user.email,
      "password": password,
      "returnSecureToken": true,
    };

    final Either<AppError, Response> creationResult = await dioHelper
        .postAppError(
          url: "https://identitytoolkit.googleapis.com/v1/accounts:signUp",
          data: data,
          queryParameters: {"key": SecureApiKeys.wepApiKey},
          accessToken: NoAccessToken(),
          cancelToken: cancelToken,
        );

    return await creationResult.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) async {
        final LoginOrSignUpResultModel loginModel =
            LoginOrSignUpResultModel.fromJson(response.data);
        if (image != null) {
          final Either<AppError, String>
          result = await firebaseSharedService.uploadImage(
            fullPath:
                "${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}",
            image: image,
            cancelToken: cancelToken,
          );

          return await result.fold(
            (AppError failure) => Left(FailureMapper.fromObject(failure)),
            (String imageUrl) async {
              await _createDocumentUser(
                accessToken: loginModel.accessToken,
                userId: loginModel.createdId,
                userModel: UserModel(
                  firstname: user.firstname,
                  lastname: user.lastname,
                  phone: user.phone,
                  email: user.email,
                  lat: user.lat,
                  lng: user.lng,
                  writtenLocation: user.writtenLocation,
                  id: loginModel.createdId,
                  image: imageUrl,
                  pin: null,
                  countryKey: user.countryKey,
                  countryCode: user.countryCode,
                ),
                cancelToken: cancelToken,
              );

              return Right(loginModel);
            },
          );
        } else {
          await _createDocumentUser(
            accessToken: loginModel.accessToken,
            userId: loginModel.createdId,
            userModel: UserModel(
              firstname: user.firstname,
              lastname: user.lastname,
              phone: user.phone,
              email: user.email,
              lat: user.lat,
              lng: user.lng,
              writtenLocation: user.writtenLocation,
              id: loginModel.createdId,
              image: null,
              pin: null,
              countryKey: user.countryKey,
              countryCode: user.countryCode,
            ),
            cancelToken: cancelToken,
          );

          return Right(loginModel);
        }
      },
    );
  }
}
