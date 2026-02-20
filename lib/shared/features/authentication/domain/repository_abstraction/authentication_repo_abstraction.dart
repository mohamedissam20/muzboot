import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../../../../shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';
import '../../../../../user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:dio/dio.dart';

abstract class AuthenticationRepoAbstraction{
  Future<Either<Failure,LoginOrSignUpResultEntity>> loginWithEmailAndPassword({required String email,required String password, required CancelToken cancelToken,});
  Future<Either<Failure,bool>> checkEmailExistence({required String email, required CancelToken cancelToken,});
  Future<Either<Failure,String>> sendEmailVerification({required String email, required CancelToken cancelToken,});
  Future<Either<Failure,bool>> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
  Future<Either<Failure,String>> sendPhoneVerification({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken,});
  Future<Either<Failure,LoginOrSignUpResultEntity>> createAccount({required UserEntity user,required String password,required File? image, required CancelToken cancelToken,});
  Future<Either<Failure,Unit>> setPin({required String accessToken,required String? pin,required String userId, required CancelToken cancelToken,});
  Future<Either<Failure,Unit>> sendResetPasswordEmail({required String email,required CancelToken cancelToken,});
  Future<Either<Failure,UserEntity>> getUser({required String userId,required String accessToken,required CancelToken cancelToken});
  Future<Either<Failure,List<AddressHeadersAbstractClass>>> getLikes({required String accessToken,required String userId,required CancelToken cancelToken});
  Future<Either<Failure,Unit>> deleteFakeAuthAccount({required String accessToken,required CancelToken cancelToken,});
  Future<Either<Failure,Unit>> deleteFakeImage({required String accessToken,required String fullPath,required CancelToken cancelToken,});
  Future<Either<Failure,RefreshTokenResultEntity>> refreshToken({required String refreshToken,required CancelToken cancelToken});
}