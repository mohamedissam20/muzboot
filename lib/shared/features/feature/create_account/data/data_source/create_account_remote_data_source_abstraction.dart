import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

abstract class CreateAccountRemoteDataSourceAbstraction {
  Future<LoginOrSignUpResultModel> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  });
}

