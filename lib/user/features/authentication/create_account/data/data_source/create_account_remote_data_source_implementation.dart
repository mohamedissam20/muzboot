import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import 'create_account_remote_data_source_abstraction.dart';

class CreateAccountRemoteDataSourceImplementation
    implements CreateAccountRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  CreateAccountRemoteDataSourceImplementation({required this.dioHelper});

  Future<Unit> _createDocumentUser({
    required String accessToken,
    required String userId,
    required UserModel userModel,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        UserModel.emailEndPoint: dioHelper.firestoreValue(userModel.email),
        UserModel.firstnameEndPoint: dioHelper.firestoreValue(
          userModel.firstname,
        ),
        UserModel.lastnameEndPoint: dioHelper.firestoreValue(
          userModel.lastname,
        ),
        UserModel.phoneEndPoint: dioHelper.firestoreValue(userModel.phone),
        UserModel.idEndPoint: dioHelper.firestoreValue(userId),
        UserModel.pinEndPoint: dioHelper.firestoreValue(userModel.pin),
        UserModel.countryKeyEndPoint: dioHelper.firestoreValue(
          userModel.countryKey,
        ),
        UserModel.countryCodeEndPoint: dioHelper.firestoreValue(
          userModel.countryCode,
        ),
        UserModel.imageEndPoint: dioHelper.firestoreValue(userModel.image),
        UserModel.latEndPoint: dioHelper.firestoreValue(userModel.lat),
        UserModel.lngEndPoint: dioHelper.firestoreValue(userModel.lng),
        UserModel.writtenLocationEndPoint: dioHelper.firestoreValue(
          userModel.writtenLocation,
        ),
      },
    };

    final Either<Failure, Response> result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}",
      data: data,
      accessToken: SpecialAccessToken(accessToken),
      queryParameters: {"documentId": userId},
      cancelToken: cancelToken,
    );
    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<LoginOrSignUpResultModel> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> creationResult =
        await dioHelper.signUpWithEmailAndPassword(
          email: user.email,
          password: password,
          cancelToken: cancelToken,
          isBrand: false,
        );

    return await creationResult.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (LoginOrSignUpResultModel loginModel) async {
        if (image != null) {
          final Either<Failure, String> result = await dioHelper.uploadImage(
            fullPath:
                "${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}",
            image: image,
            cancelToken: cancelToken,
            accessToken: SpecialAccessToken(loginModel.accessToken),
          );

          return await result.fold(
            (Failure failure) => throw FailureMapper.toException(failure),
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

              return loginModel;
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

          return loginModel;
        }
      },
    );
  }
}
