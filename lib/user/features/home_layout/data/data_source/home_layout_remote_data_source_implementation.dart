import 'dart:io';

import 'package:shopping/shared/features/authentication/data/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

import '../../../../../shared/network_services/refresh_token_helper.dart';
import '../../../../../shared/network_services/get_likes_helper.dart';
import '../../../../../shared/network_services/get_user_helper.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';
import '../../../../core/shared_entities_and_models/user/user/user_model.dart';


class HomeLayoutRemoteDataSourceImplementation implements AuthenticationRemoteDataSourceAbstraction{

  final RefreshTokenHelper refreshTokenHelper;
  final GetUserHelper getUserHelper;
  final GetLikesHelper getLikesHelper;

  const HomeLayoutRemoteDataSourceImplementation({
    required this.refreshTokenHelper,
    required this.getUserHelper,
    required this.getLikesHelper,
  });

  @override
  Future<RefreshTokenResultModel> refreshToken({required String refreshToken, required CancelToken cancelToken}) async {
    final Either<Failure,RefreshTokenResultModel> result = await refreshTokenHelper.refreshToken(refreshToken: refreshToken, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (RefreshTokenResultModel refreshTokenResultModel) => refreshTokenResultModel,
    );
  }

  @override
  Future<List<AddressHeadersAbstractClass>> getLikes({required String accessToken, required String userId, required CancelToken cancelToken})async {
    final Either<Failure,List<AddressHeadersAbstractClass>> result = await getLikesHelper.getLikes(accessToken: accessToken,userId:userId,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<AddressHeadersAbstractClass> likes) => likes,
    );
  }

  @override
  Future<UserModel> getUser({required String userId, required String accessToken, required CancelToken cancelToken})async {

    final Either<Failure,UserModel> result = await getUserHelper.getUser(userId: userId, accessToken: accessToken, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (UserModel userModel) => userModel,
    );
  }

  @override
  Future<bool> checkEmailExistence({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<bool> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<LoginOrSignUpResultModel> createAccount({required UserModel user, required String password, required File? image, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Unit> deleteFakeAuthAccount({required String accessToken, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Unit> deleteFakeImage({required String accessToken, required String fullPath, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({required String email, required String password, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<String> sendEmailVerification({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<String> sendPhoneVerification({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Unit> sendResetPasswordEmail({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Unit> setPin({required String accessToken, required String? pin, required String userId, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

}