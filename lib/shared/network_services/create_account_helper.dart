import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/upload_image_mixin.dart';
import '../secure/secure_api_keys.dart';
import '../shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import '../../user/core/shared_entities_and_models/user/user/user_model.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:dartz/dartz.dart';

class CreateAccountHelper with ToFirestoreValueMixin,UploadImageMixin{
  final Dio dio;
  CreateAccountHelper({required this.dio});

  Future<Either<Failure,Unit>> createDocumentUser({required String accessToken,required String userId,required UserModel userModel,required CancelToken cancelToken})async {

    final Map<String,dynamic> data = {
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
        UserModel.writtenLocationEndPoint: firestoreValue(userModel.writtenLocation),
      }
    };

    try{
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization" : 'Bearer $accessToken'
          }
        ),
        queryParameters: {
          "documentId" : userId,
        },
        cancelToken: cancelToken,
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure,LoginOrSignUpResultModel>> signUpWithEmailAndPassword({required String email,required String password,required CancelToken cancelToken}) async {

    final Map<String,dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true
    };

    try{

      final Response result = await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:signUp",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
          },
        ),
        queryParameters: {
          "key" : SecureApiKeys.wepApiKey,
        },
        cancelToken: cancelToken,
      );

      final LoginOrSignUpResultModel loginModel = LoginOrSignUpResultModel.fromJson(result.data);

      return Right(loginModel);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure,LoginOrSignUpResultModel>> createAccount({required UserModel user,required String password,required File? image,required CancelToken cancelToken}) async {

    final Either<Failure,LoginOrSignUpResultModel> creationResult = await signUpWithEmailAndPassword(email: user.email, password: password, cancelToken: cancelToken,);

    return await creationResult.fold(
          (Failure failure)=> Left(failure),
          (LoginOrSignUpResultModel loginModel)async{

        if(image != null) {
          final Either<Failure, String> result = await uploadImage(
            fullPath: "${ServerEndPoints.userImageEndPoint}/${loginModel.userId}/${ServerEndPoints.userImageName}",
            image: image,
            cancelToken: cancelToken,
            accessToken: loginModel.accessToken,
            dio: dio,
          );

          return await result.fold(
                (Failure failure)=> Left(failure),
                (String imageUrl) async {

              final Either<Failure, Unit> createDocUser = await createDocumentUser(
                  accessToken: loginModel.accessToken,
                  userId: loginModel.userId,
                  userModel: UserModel(
                    firstname: user.firstname,
                    lastname: user.lastname,
                    phone: user.phone,
                    email: user.email,
                    lat: user.lat,
                    lng: user.lng,
                    writtenLocation: user.writtenLocation,
                    id: loginModel.userId,
                    image: imageUrl,
                    pin: null,
                    countryKey: user.countryKey,
                    countryCode: user.countryCode,
                  ),
                  cancelToken: cancelToken
              );


              return createDocUser.fold(
                    (Failure failure)=> Left(failure),
                    (_)=> Right(loginModel),
              );
            },
          );

        }
        else
        {
          final Either<Failure, Unit> createDocUser = await createDocumentUser(
              accessToken: loginModel.accessToken,
              userId: loginModel.userId,
              userModel: UserModel(
                firstname: user.firstname,
                lastname: user.lastname,
                phone: user.phone,
                email: user.email,
                lat: user.lat,
                lng: user.lng,
                writtenLocation: user.writtenLocation,
                id: loginModel.userId,
                image: null,
                pin: null,
                countryKey: user.countryKey,
                countryCode: user.countryCode,
              ),
              cancelToken: cancelToken
          );


          return createDocUser.fold(
                (Failure failure)=> Left(failure),
                (_)=> Right(loginModel),
          );
        }
      },
    );

  }
}