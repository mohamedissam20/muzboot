import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/upload_image_mixin.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';
import 'package:dartz/dartz.dart';

class CreateAccountHelper
    with
        ToFirestoreValueMixin,
        UploadImageMixin,
        SignUpWithEmailAndPasswordMixin {
  final Dio dio;

  CreateAccountHelper({required this.dio});

  Future<Either<Failure, Unit>> createDocumentUser({
    required String accessToken,
    required String userId,
    required UserModel userModel,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        UserModel.emailEndPoint: firestoreValue(userModel.email),
        UserModel.firstnameEndPoint: firestoreValue(userModel.firstname),
        UserModel.lastnameEndPoint: firestoreValue(userModel.lastname),
        UserModel.phoneEndPoint: firestoreValue(userModel.phone),
        UserModel.idEndPoint: firestoreValue(userId),
        UserModel.pinEndPoint: firestoreValue(userModel.pin),
        UserModel.countryKeyEndPoint: firestoreValue(userModel.countryKey),
        UserModel.countryCodeEndPoint: firestoreValue(userModel.countryCode),
        UserModel.imageEndPoint: firestoreValue(userModel.image),
        UserModel.latEndPoint: firestoreValue(userModel.lat),
        UserModel.lngEndPoint: firestoreValue(userModel.lng),
        UserModel.writtenLocationEndPoint: firestoreValue(
          userModel.writtenLocation,
        ),
      },
    };

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {"documentId": userId},
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, LoginOrSignUpResultModel>> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> creationResult =
        await signUpWithEmailAndPassword(
          dio: dio,
          email: user.email,
          password: password,
          cancelToken: cancelToken,
          isBrand: false,
        );

    return await creationResult.fold((Failure failure) => Left(failure), (
      LoginOrSignUpResultModel loginModel,
    ) async {
      if (image != null) {
        final Either<Failure, String> result = await uploadImage(
          fullPath:
              "${ServerEndPoints.userImageEndPoint}/${loginModel.createdId}/${ServerEndPoints.userImageFolder}",
          image: image,
          cancelToken: cancelToken,
          accessToken: loginModel.accessToken,
          dio: dio,
        );

        return await result.fold((Failure failure) => Left(failure), (
          String imageUrl,
        ) async {
          final Either<Failure, Unit> createDocUser = await createDocumentUser(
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

          return createDocUser.fold(
            (Failure failure) => Left(failure),
            (_) => Right(loginModel),
          );
        });
      } else {
        final Either<Failure, Unit> createDocUser = await createDocumentUser(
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

        return createDocUser.fold(
          (Failure failure) => Left(failure),
          (_) => Right(loginModel),
        );
      }
    });
  }
}
