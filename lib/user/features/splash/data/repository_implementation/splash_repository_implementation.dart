import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/authentication/data/authentication_remote_data_source_abstraction.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

class SplashRepositoryImplementation extends AuthenticationRepoAbstraction{

  final AuthenticationRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SplashRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({required String refreshToken, required CancelToken cancelToken}) async {
    try {
      final RefreshTokenResultModel result = await remoteDataSourceAbstraction.refreshToken(refreshToken: refreshToken, cancelToken: cancelToken);

      final RefreshTokenResultEntity refreshTokenResultEntity = RefreshTokenResultEntity(
        accessToken: result.accessToken,
        userId: result.userId,
      );

      return Right(refreshTokenResultEntity);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure,List<AddressHeadersAbstractClass>>> getLikes({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    try{
      final List<AddressHeadersAbstractClass> result = await remoteDataSourceAbstraction.getLikes(accessToken: accessToken,userId: userId,cancelToken: cancelToken);

      final List<AddressHeadersAbstractClass> finalResult = result.map((element){
        if(element is ProductAddressHeadersModel) {
          return ProductAddressHeadersEntity(productPartition: element.productPartition, productBrand: element.productBrand, productCategory: element.productCategory, productId: element.productId,);
        }
        else if(element is OfferAddressHeadersModel){
          return OfferAddressHeadersEntity(offerPartition: element.offerPartition, offerBrand: element.offerBrand, offerId: element.offerId,);
        }
        else{
          throw ArgumentError("Unknown element type: ${element.runtimeType}");
        }
      }).toList();

      return Right(finalResult);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getUser({required String userId, required String accessToken, required CancelToken cancelToken}) async {
    try{
      final UserEntity result = await remoteDataSourceAbstraction.getUser(userId: userId, accessToken: accessToken, cancelToken: cancelToken,);
      return Right(
        UserEntity(
          firstname: result.firstname,
          lastname: result.lastname,
          phone: result.phone,
          email: result.email,
          lat: result.lat,
          lng: result.lng,
          id: result.id,
          writtenLocation: result.writtenLocation,
          image: result.image,
          pin: result.pin,
          countryKey: result.countryKey,
          countryCode: result.countryCode,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkEmailExistence({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> createAccount({required UserEntity user, required String password, required File? image, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Unit>> deleteFakeAuthAccount({required String accessToken, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Unit>> deleteFakeImage({required String accessToken, required String fullPath, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({required String email, required String password, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, String>> sendEmailVerification({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, String>> sendPhoneVerification({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({required String email, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Unit>> setPin({required String accessToken, required String? pin, required String userId, required CancelToken cancelToken}) {
    throw UnimplementedError();
  }
}