import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

abstract class LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });
}

