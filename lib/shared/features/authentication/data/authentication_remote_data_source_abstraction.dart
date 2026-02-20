import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import '../../../shared_entities_and_models/refresh_token/refresh_token_result_model.dart';
import '../../../../user/core/shared_entities_and_models/user/user/user_model.dart';

abstract class AuthenticationRemoteDataSourceAbstraction{
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({required String email,required String password, required CancelToken cancelToken,});
  Future<bool> checkEmailExistence({required String email, required CancelToken cancelToken,});
  Future<String> sendEmailVerification({required String email, required CancelToken cancelToken,});
  Future<bool> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
  Future<String> sendPhoneVerification({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
  Future<LoginOrSignUpResultModel> createAccount({required UserModel user,required String password,required File? image, required CancelToken cancelToken,});
  Future<Unit> setPin({required String accessToken,required String? pin,required String userId, required CancelToken cancelToken,});
  Future<Unit> sendResetPasswordEmail({required String email,required CancelToken cancelToken});
  Future<UserModel> getUser({required String userId,required String accessToken,required CancelToken cancelToken});
  Future<List<AddressHeadersAbstractClass>> getLikes({required String accessToken,required String userId,required CancelToken cancelToken});
  Future<Unit> deleteFakeAuthAccount({required String accessToken,required CancelToken cancelToken,});
  Future<Unit> deleteFakeImage({required String accessToken,required String fullPath,required CancelToken cancelToken,});
  Future<RefreshTokenResultModel> refreshToken({required String refreshToken , required CancelToken cancelToken});
}