import 'dart:io';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/network/check_email_existence_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/network/check_phone_existence_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/network/create_account_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/network/delete_fake_auth_account_helper.dart';

import 'package:shopping/shared/features/authentication/data/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_image/network/delete_fake_image_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/network/get_likes_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_user_data/network/get_user_data_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/network/send_email_verification_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_phone_verification/network/send_phone_verification_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/network/send_reset_password_email_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/set_pin/network/set_pin_helper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/network/login_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import '../../../../../shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

class AuthenticationRemoteDataSourceImplementation
    implements AuthenticationRemoteDataSourceAbstraction {
  final CheckEmailExistenceHelper checkEmailExistenceHelper;
  final CheckPhoneExistenceHelper checkPhoneExistenceHelper;
  final SendEmailVerificationHelper sendEmailVerificationHelper;
  final SendWhatsappVerificationHelper sendWhatsappVerificationHelper;
  final SetPinHelper setPinHelper;
  final LoginHelper loginHelper;
  final CreateAccountHelper createAccountHelper;
  final SendResetPasswordEmailHelper sendResetPasswordEmailHelper;
  final GetUserDataHelper getUserDataHelper;
  final GetLikesHelper getLikesHelper;
  final DeleteFakeAuthAccountHelper deleteFakeAuthAccountHelper;
  final DeleteFakeImageHelper deleteFakeImageHelper;
  final RefreshTokenHelper refreshTokenHelper;

  AuthenticationRemoteDataSourceImplementation({
    required this.checkEmailExistenceHelper,
    required this.checkPhoneExistenceHelper,
    required this.sendEmailVerificationHelper,
    required this.sendWhatsappVerificationHelper,
    required this.setPinHelper,
    required this.loginHelper,
    required this.createAccountHelper,
    required this.sendResetPasswordEmailHelper,
    required this.getUserDataHelper,
    required this.getLikesHelper,
    required this.deleteFakeAuthAccountHelper,
    required this.deleteFakeImageHelper,
    required this.refreshTokenHelper,
  });

  @override
  Future<bool> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkEmailExistenceHelper
        .checkEmailExistence(email: email, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedEmail) => isExistedEmail,
    );
  }

  @override
  Future<bool> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkPhoneExistenceHelper
        .checkPhoneExistence(
          phone: fullPhoneNumberWithPlusAndCountryKey,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExistedPhone) => isExistedPhone,
    );
  }

  @override
  Future<LoginOrSignUpResultModel> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> result =
        await createAccountHelper.createAccount(
          user: user,
          password: password,
          image: image,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (LoginOrSignUpResultModel loginModel) => loginModel,
    );
  }

  @override
  Future<LoginOrSignUpResultModel> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultModel> result = await loginHelper
        .loginWithEmailAndPassword(
          email: email,
          password: password,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (LoginOrSignUpResultModel loginModel) => loginModel,
    );
  }

  @override
  Future<String> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await sendEmailVerificationHelper
        .postDataToSendEmailVerification(
          email: email,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String smsCode) => smsCode,
    );
  }

  @override
  Future<String> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String> result = await sendWhatsappVerificationHelper
        .postDataToSendWhatsappVerification(
          fullPhoneNumberWithPlusAndCountryKey:
              fullPhoneNumberWithPlusAndCountryKey,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (String smsCode) => smsCode,
    );
  }

  @override
  Future<Unit> setPin({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await setPinHelper.setPin(
      accessToken: accessToken,
      pin: pin,
      userId: userId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await sendResetPasswordEmailHelper
        .sendResetPasswordEmail(email: email, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<List<AddressHeadersAbstractClass>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<AddressHeadersAbstractClass>> result =
        await getLikesHelper.getLikes(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<AddressHeadersAbstractClass> likes) => likes,
    );
  }

  @override
  Future<UserModel> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserModel> result = await getUserDataHelper
        .getUserData(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (UserModel userModel) => userModel,
    );
  }

  @override
  Future<Unit> deleteFakeAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteFakeAuthAccountHelper
        .deleteFakeAuthAccount(
          accessToken: accessToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await deleteFakeImageHelper
        .deleteFakeImage(
          fullPath: fullPath,
          cancelToken: cancelToken,
          accessToken: accessToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<RefreshTokenResultModel> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, RefreshTokenResultModel> result =
        await refreshTokenHelper.refreshToken(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (RefreshTokenResultModel refreshTokenResultModel) =>
          refreshTokenResultModel,
    );
  }
}
