import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/login_with_email_and_password/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

class LoginWithEmailAndPasswordRemoteDataSourceImplementation
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  LoginWithEmailAndPasswordRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true,
    };

    final Either<Failure, Response> result = await dioHelper.post(
      url:
          "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword",
      data: data,
      options: Options(headers: {"Content-Type": "application/json"}),
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) => LoginOrSignUpResultModel.fromJson(response.data),
    );
  }
}
