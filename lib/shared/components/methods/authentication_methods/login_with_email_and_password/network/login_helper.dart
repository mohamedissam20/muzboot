import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class LoginHelper{
  final Dio dio;
  LoginHelper({required this.dio});

  Future<Either<Failure,LoginOrSignUpResultModel>> loginWithEmailAndPassword({required String email,required String password,required CancelToken cancelToken}) async {

    final Map<String,dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true
    };

    try{

      final Response result = await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
          }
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

}
