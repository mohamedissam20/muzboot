import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';

abstract class LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteImage({
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
